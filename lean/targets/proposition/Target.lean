import Mathlib

/-!
The oracle-free promise-problem forms of QMA and QMA(2).
The classical generator uses Mathlib's deterministic finite-stack Turing machine model.
-/

open scoped BigOperators Classical

abbrev QMAStrictQMATwo.BitString := List Bool
abbrev QMAStrictQMATwo.BitConfig (n : ℕ) := Fin n → Bool
abbrev QMAStrictQMATwo.Amplitude (n : ℕ) := QMAStrictQMATwo.BitConfig n → ℂ

open QMAStrictQMATwo

def QMAStrictQMATwo.IsUnit {n : ℕ} (ψ : Amplitude n) : Prop :=
  (∑ z : BitConfig n, Complex.normSq (ψ z)) = 1

inductive QMAStrictQMATwo.Gate (n : ℕ)
  | hadamard (wire : Fin n)
  | phaseT (wire : Fin n)
  | cnot (control target : Fin n) (distinct : control ≠ target)

noncomputable def QMAStrictQMATwo.Gate.apply {n : ℕ} (g : Gate n) (ψ : Amplitude n) :
    Amplitude n := fun z =>
  match g with
  | .hadamard wire =>
    (ψ (Function.update z wire false) +
      (if z wire then -(ψ (Function.update z wire true)) else ψ (Function.update z wire true))) /
      (↑(Real.sqrt 2) : ℂ)
  | .phaseT wire =>
    if z wire then ((1 + Complex.I) / (↑(Real.sqrt 2) : ℂ)) * ψ z else ψ z
  | .cnot control target _ =>
    ψ (Function.update z target (if z control then !(z target) else z target))

/-- The first two wire blocks hold the proofs. The work wires and the final output
wire start at zero. All measurements are deferred to the final output wire. -/
structure QMAStrictQMATwo.Circuit where
  firstProofQubits : ℕ
  secondProofQubits : ℕ
  workQubits : ℕ
  gates : List (Gate (firstProofQubits + secondProofQubits + workQubits + 1))

abbrev QMAStrictQMATwo.Circuit.proofQubits (c : Circuit) : ℕ :=
  c.firstProofQubits + c.secondProofQubits

abbrev QMAStrictQMATwo.Circuit.wires (c : Circuit) : ℕ :=
  c.proofQubits + c.workQubits + 1

def QMAStrictQMATwo.unary (n : ℕ) : BitString :=
  List.replicate n true ++ [false]

def QMAStrictQMATwo.Gate.encode {n : ℕ} : Gate n → BitString
  | .hadamard i => [false, false] ++ unary i.val
  | .phaseT i => [false, true] ++ unary i.val
  | .cnot i j _ => [true, false] ++ unary i.val ++ unary j.val

def QMAStrictQMATwo.Circuit.encode (c : Circuit) : BitString :=
  unary c.firstProofQubits ++ unary c.secondProofQubits ++ unary c.workQubits ++
    c.gates.flatMap (fun gate => gate.encode)

/-- Every stack alphabet is finite, including the work stacks. The output encoding
lists all gates and uses unary register sizes, so the polynomial time bound also
bounds the gate and qubit counts. -/
def QMAStrictQMATwo.IsUniform (V : BitString → Circuit) : Prop :=
  ∃ gen : Turing.TM2ComputableInPolyTime (fun x : BitString => x) Circuit.encode V,
    ∀ k : gen.tm.K, Finite (gen.tm.Γ k)

def QMAStrictQMATwo.basisBlock {n : ℕ} (start len : ℕ) (fits : start + len ≤ n)
    (z : BitConfig n) : BitConfig len := fun i =>
  z ⟨start + i.val, Nat.lt_of_lt_of_le (Nat.add_lt_add_left i.isLt start) fits⟩

noncomputable def QMAStrictQMATwo.initialAmplitude (c : Circuit) (ψ : Amplitude c.proofQubits) :
    Amplitude c.wires := fun z =>
  if ∀ i : Fin c.wires, c.proofQubits ≤ i.val → z i = false then
    ψ (basisBlock (n := c.wires) 0 c.proofQubits (by
      change 0 + c.proofQubits ≤ c.proofQubits + c.workQubits + 1
      omega) z)
  else 0

noncomputable def QMAStrictQMATwo.accept (c : Circuit) (ψ : Amplitude c.proofQubits) : ℝ :=
  let final := c.gates.foldl (fun state gate => gate.apply state) (initialAmplitude c ψ)
  ∑ z : BitConfig c.wires,
    if z (Fin.last (c.proofQubits + c.workQubits)) then Complex.normSq (final z) else 0

noncomputable def QMAStrictQMATwo.productProof {a b : ℕ} (ψ : Amplitude a) (φ : Amplitude b) :
    Amplitude (a + b) := fun z =>
  ψ (basisBlock (n := a + b) 0 a (by omega) z) *
    φ (basisBlock (n := a + b) a b (le_refl (a + b)) z)

/-- A binary promise problem has disjoint sets of yes- and no-instances. -/
structure QMAStrictQMATwo.PromiseProblem where
  yesInstances : Set BitString
  noInstances : Set BitString
  disjoint : Disjoint yesInstances noInstances

/-- The generator is polynomial-time on every input. Acceptance guarantees
apply only to the promised yes- and no-instances. -/
def QMAStrictQMATwo.QMA : Set PromiseProblem :=
  {P | ∃ V : BitString → Circuit,
    IsUniform V ∧
    (∀ x ∈ P.yesInstances, ∃ ψ : Amplitude (V x).proofQubits,
      IsUnit ψ ∧ (2 / 3 : ℝ) ≤ accept (V x) ψ) ∧
    (∀ x ∈ P.noInstances, ∀ ψ : Amplitude (V x).proofQubits,
      IsUnit ψ → accept (V x) ψ ≤ (1 / 3 : ℝ))}

/-- Each proof register receives a pure state. The verifier acts on their
tensor product and may apply gates jointly across the two registers. -/
def QMAStrictQMATwo.QMA2 : Set PromiseProblem :=
  {P | ∃ V : BitString → Circuit,
    IsUniform V ∧
    (∀ x ∈ P.yesInstances, ∃ (ψ : Amplitude (V x).firstProofQubits)
        (φ : Amplitude (V x).secondProofQubits),
      IsUnit ψ ∧ IsUnit φ ∧ (2 / 3 : ℝ) ≤ accept (V x) (productProof ψ φ)) ∧
    (∀ x ∈ P.noInstances, ∀ (ψ : Amplitude (V x).firstProofQubits)
        (φ : Amplitude (V x).secondProofQubits),
      IsUnit ψ → IsUnit φ → accept (V x) (productProof ψ φ) ≤ (1 / 3 : ℝ))}

/-- Strict containment of QMA in QMA(2) on binary promise problems. -/
def wishpool_target_prop : Prop :=
  QMAStrictQMATwo.QMA ⊂ QMAStrictQMATwo.QMA2
