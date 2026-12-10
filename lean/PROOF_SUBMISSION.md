# Exact-target proof submission: human and AI template

Choose one ready target from this paper. Read its complete statement, source and
mathematical value in `lean/targets.json` and the exact proposition in
`lean/targets/TARGET_ID/Target.lean`. Work with your editor, your own AI, or both;
submit an ordinary Git pull request to this paper repository. Shared-request
registration is optional for independent paper targets. For Lean4Human topics,
choose the proof repository using the [formalization skill](skills/lean4human-formalize/SKILL.md). Mathesis discovers paper targets and original proof evidence in its
global task pool and contribution leaderboard.

## Prepare and submit

Fork the paper repository if needed, clone your fork, and branch from the current
protected default branch. Replace the capitalized values below with the actual
repository, branch and target ID. Run Git commands from the repository root.

```sh
git clone YOUR_FORK_URL paper-proof
cd paper-proof
git remote add upstream PAPER_REPOSITORY_URL
git fetch upstream
git switch -c feat/lean-proof upstream/DEFAULT_BRANCH
```

With the paper's pinned native CLI already available, run:

```sh
mathesis-proof-harness paper-prepare . TARGET_ID
```

Preparation creates a linked editor workspace at `lean/.proof-work/TARGET_ID/`
with the native editor instructions, the proposition worksheet and the local
environment files. Use the topic repository’s `lean/PROOF_SUBMISSION.md` when
submitting the PR.
Edit `lean/proofs/TARGET_ID/Solution.lean`; the workspace's `Solution.lean` links
to that same file. Rerun preparation after adding helper roots. Optional local
Lean commands are printed by preparation; local compilation issues no CI receipt.

The CLI is optional. Without it, create `lean/proofs/TARGET_ID/Solution.lean`
directly with your editor or AI and use the trusted PR check. The
[native CLI setup](https://github.com/the-omega-institute/mathesis/blob/develop/sdk/proof-harness/README.md#optional-native-cli-for-paper-workspaces)
explains how to build at the paper's exact `harness_revision`. GitHub's browser
editor is another optional way to edit these same files.

```lean
import Target

theorem wishpool_solution : wishpool_target_prop := by
  -- Replace this unfinished body with the complete proof.
  sorry
```

For a disproof, declare `wishpool_disproof : ¬ wishpool_target_prop` instead.
Helpers belong under `lean/proofs/TARGET_ID/Modules/`; a helper at
`Modules/Helpers/Bounds.lean` is imported as `Helpers.Bounds`. Submit one target
per PR, including all helpers needed by the proof. Do not leave `sorry`, proof
holes or new axioms. Keep source, target, registry, dependencies and workflow
policy fixed. Changes to those require the owner's separate maintenance route.

Enable Actions in your fork. Review the diff, stage the intended proof files and
push your branch:

```sh
git diff -- lean/proofs/TARGET_ID/
git add lean/proofs/TARGET_ID/Solution.lean
# If used, also stage the intended .lean files under this target's Modules/.
git diff --cached --stat
git diff --cached
git commit -m "feat(proof): prove TARGET_ID"
git push -u origin HEAD
```

Open **Paper target contribution** in your fork’s Actions tab. Choose the run
for the branch and commit you pushed and open its **Fork proof precheck** job. If you enabled Actions after the push, select
**Run workflow** and choose that branch. Read the failed Lean step to fix a
rejected solution, then push the correction. Once the precheck succeeds, open
a PR against the topic’s registered default branch.

If you opened a PR early, wait for the precheck to pass on your latest commit.
Then close the old PR and open a new one from the same branch, or click
**Reopen pull request** on the closed PR to keep its discussion. The topic
looks up the fork run on GitHub automatically. If the topic’s base has advanced, sync your branch with the
upstream default branch, then push and check the new run.

Use the commit summary as the PR title. For a disproof, use
`feat(proof): disprove TARGET_ID`. Keep the title within 100 characters by shortening the
description of a long target. The topic checks the PR title and source branch
against its [contribution conventions](../CONTRIBUTING.md).

Read **Mathesis paper proof** on the PR's current head. A rejection is actionable:
read its linked workflow and original receipt/log, fix the proof in the same PR,
and read the new head's check. If the base target or policy changed, update from
the protected branch before retrying. A previous head's green check is insufficient.

## Use a theorem from trureturing

The default proof environment uses Mathlib. To enable official trureturing for one proof, put `-- trureturing-ref: dev` on the first line of `Solution.lean`. You can replace `dev` with another official branch, tag or full commit. Import each upstream module on its own line in the solution or a helper. The fork precheck records the resolved commit, and the topic checks the submitted proof against that same commit.

This example proves Euclid’s lemma for natural numbers. The admitted target says that when a prime divides a product, it divides at least one factor. The solution imports one D5 module and uses the OmegaMath definition of primality that the module brings into scope. [Upstream theorem](https://github.com/the-omega-institute/trureturing/blob/8ec9d308d732c0a05e77de302dd3a39139443d17/D5/S3/Arith/EuclidLemma.lean)

```lean
-- trureturing-ref: dev
import Target
import D5.S3.Arith.EuclidLemma
theorem wishpool_solution : wishpool_target_prop :=
  fun p a b hp h => D5.S3.Arith.EuclidLemma.euclid_prime_dvd_mul (Omega.Nat.prime_def.mpr hp) h
```

To reproduce the verified run, replace `dev` with `8ec9d308d732c0a05e77de302dd3a39139443d17` on the first line. The original fork input includes the full target and solution. [Linux verification](https://github.com/the-omega-institute/mathesis/actions/runs/47692429437)

## Copy to your own AI

> Work on this paper’s TARGET_ID. First apply lean/skills/lean4human-formalize/SKILL.md
> to choose where to develop the proof. Read lean/targets.json, its source
> locator, lean/targets/TARGET_ID/Target.lean and the installed standards.
> Explain what must be proved and which admitted facts may be used. Complete
> lean/proofs/TARGET_ID/Solution.lean and optional helpers in that target's Modules
> directory. Preserve the exact target, source, environment and trusted CI. Use
> wishpool_solution for the exact proposition or wishpool_disproof for its
> negation. Submit no sorry, proof holes or new axioms. Review the complete Git
> diff and report actual checks and remaining failures. A local check or an AI's
> statement of success is not a trusted proof receipt. Open an ordinary proof PR
> only when authorized by the contributor.

## Copy to the proof PR description

The contributor confirms they license their original contributions under CC BY 4.0 in the PR body. Record any third-party sources and applicable licenses. The PR author completes the declaration. [Content contribution terms](../PROJECT.md#content-contribution-terms)

```text
Target ID:
Direction: proof / disproof
Exact target digest (lean/targets.json):
Proof idea and helper files:
Checks actually run (or "trusted CI pending"):
Source/target/environment/workflow changes: none
Remaining limitations, if any:
Third-party sources and licenses, if any:
- [ ] I have the rights to license my original contributions in this proof PR under CC BY 4.0. I grant that license and have identified any incorporated third-party material and its license.
```

- [ ] Only this target's `Solution.lean` and optional `Modules/**/*.lean` changed.
- [ ] The declaration has the full fixed proposition or its exact negation.
- [ ] Every helper is included; no target/policy edits, holes or new axioms.
- [ ] Read the actual head's **Mathesis paper proof** outcome and linked evidence.

## What the trusted CI standard requires

| Check | Actual success / meaningful failure |
| --- | --- |
| Exact trusted input | The base registry, original source blob, fixed target bytes/digest, environment and checker pin bind repository, PR, contributor, base/head and input digest. A stale or changed binding fails. |
| Proof-only scope | One ready target and its proof/helpers. A proof mixed with a target, source, dependency, workflow or other target edit fails planning. A maintenance-only green check has no proof shard and awards no proof credit. |
| Restricted execution | The trusted base workflow reads candidate Git objects as data. Candidate Lean runs in a credential-free offline, resource-bounded sandbox; candidate scripts and workflows never execute on the host. |
| Exact theorem and escapes | Comparator requires the exact proposition or negation, Lean kernel and NanoDa acceptance, permitted standard axioms only, and the existing independent compiler checks. Wrong types, `sorry`, new axioms, forbidden syntax/imports or a missing sandbox/checker fail closed. |
| Original evidence | Preserve `plan.json`, `receipt.json`, `kernel.log`, actual workflow/run/attempt and artifact digest. The publisher validates and retains the original assets at `paper-proof-pr-<number>-<head>`; another target/head's receipt cannot substitute. |
| Contribution and credit | A conforming proof needs no repeated mathematical approval. Mathesis consumes the preserved original evidence, attributes the actual contributor and applies existing eligibility/deduplication rules. A green badge alone is not the evidence or a promise of a ranked point. |

For an `open-question`, the verified outcomes are `proved` or `disproved`. A
verified negation of a `written-result` is `source-conflict`: evidence for owner
investigation, not a positive proof of the written result. An infrastructure
failure or pending publication is not a mathematical refutation. Preserve the
original run/attempt; use the existing receipt workflow's recovery input rather
than replacing original proof evidence. Automatic merge, when enabled, still
follows the paper's strict branch gates and happens after evidence preservation.
Tests, fixtures, replays and ineligible self-work do not gain new competitive
points. Existing request aliases retain their original completion/credit rules.

## Worked proof and failures (synthetic; no research credit)

For the harness's existing sample target `∀ n : Nat, n + 0 = n`, a complete
solution is:

```lean
import Target
theorem wishpool_solution : wishpool_target_prop := by
  intro n
  exact Nat.add_zero n
```

`theorem wishpool_solution : True := by trivial` proves the wrong proposition
and must fail even though it elaborates. Leaving `sorry` must fail; adding an
axiom must fail; changing `Target.lean` to make a proof work must fail planning.
The existing `paper-self-test` exercises a real correct proof and a wrong-type
proof in the prepared Linux sandbox. Native tests cover tampering and stale
receipt bindings. The examples here are not records of running those checks.

### 使用 trureturing 定理

题仓默认使用 Mathlib。在本题 `Solution.lean` 的第一行写 `-- trureturing-ref: dev`，即可为这份证明启用官方 trureturing 的 `dev` 分支。也可以将 `dev` 替换为官方分支、标签或完整提交 SHA。把要用的模块导入本题解答或辅助文件。Fork 预检解析上游提交，题仓正式验证使用同一提交。要复验旧证明，可填入原始证明计划中的完整 SHA。上面的欧几里得引理示例只需导入 `D5.S3.Arith.EuclidLemma`，其中用到的素数定义来自 OmegaMath。[完整解答](#use-a-theorem-from-trureturing)

中文：选择一个已就绪的目标，阅读完整命题、用途和原始来源。可使用自己的
编辑器或 AI，只修改该目标的 Solution.lean 和 Modules 辅助证明文件，然后
向论文仓库提交普通 PR。无需先去上游认领；浏览器编辑器只是可选工具。
PR 作者在正文确认对原创贡献采用 CC BY 4.0，并列出纳入的第三方材料及其许可。[内容共创协议](../PROJECT.md#内容共创协议)

以当前提交的 Mathesis paper proof 检查及原始证据为准；失败后在同一 PR
修正。CI 核验准确命题，贡献归属和榜单资格按现有规则处理。
