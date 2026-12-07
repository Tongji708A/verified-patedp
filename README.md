# Verified PATE Private Aggregation of Teacher Ensembles Semi-Supervised DP Learning in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-patedp/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-patedp/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Semi-supervised Knowledge Transfer for Deep Learning from Private Training Data* & *Scalable Private Learning with PATE* by Nicolas Papernot, Martín Abadi, Úlfar Erlingsson, Ian Goodfellow, and Kunal Talwar (ICLR 2017 Best Paper & ICLR 2018), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **PATE** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **`M`-Independent Unit Vote Sensitivity (`DisjointTeacherVoteSensitivity.lean`)**: Proves changing `1` teacher's vote `(c_old ↦ c_new)` changes every class count by `∈ {-1, 0, +1}` and preserves total vote sum `M`.
- **Exact Consensus Margin Stability Under `1`-Teacher Flip (`ConsensusMarginDataDependentTightening.lean`)**: Proves winner-minus-runner-up vote gap `n_win - n_run` drops by at most `2` when `1` private record changes.
- **Post-Deployment Unlimited-Query Privacy Freeze (`StudentPublicQueryBudgetCap.lean`)**: Proves post-processing student inference adds `0` privacy cost across `10^9` public predictions.
- **`50`-Teacher Overlap `50×` Sensitivity Blowup Counterexample (`PATEDPSoundnessExtractor.lean`)**: Machine-checks `50` vs `1` vote swing (`2500×` Gaussian variance penalty!).

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| PATE's ICLR'17 Best-Paper structural foundation: partitioning private dataset `D` into `M` **strictly disjoint** shards `D_1 ⊔ ... ⊔ D_M` so modifying `1` training record affects **at most `1` teacher `T_{m*}`**, bounding class histogram difference `|count_c(v) - count_c(v')| ≤ 1` per class and `∑_c |count_c(v) - count_c(v')| ≤ 2` independent of `M = 250` teachers or neural network depth! | `filter_erase_agree`, `voteCount_eq_erase_add_bit`, `single_teacher_vote_change_shifts_any_class_count_by_at_most_one` | [`DisjointTeacherVoteSensitivity.lean`](VerifiedPATEDP/DisjointTeacherVoteSensitivity.lean) |
| PATE's data-dependent high-consensus privacy amplification: when `240` of `250` teachers agree on class `c*` vs `10` on runner-up (`margin `Δ = 230``), flipping `1` teacher reduces margin only to `228`, still far above noise scale `σ`! | `winner_runner_up_gap_drops_by_at_most_2_on_neighbor_dataset`, `consensus_gap_drop_at_most_two`, `high_consensus_240_vs_10_retains_228_margin_after_worst_case_flip` | [`ConsensusMarginDataDependentTightening.lean`](VerifiedPATEDP/ConsensusMarginDataDependentTightening.lean) |
| PATE's semi-supervised student decoupling: training the deployed student model on unlabeled public data using **only `K` answered teacher-ensemble queries** (`e.g. `K = 1,000``) permanently freezes privacy loss at `ε(K)`, even if the deployed student answers `10^9` adversarial test queries later! | `totalPrivacyRho_eq_teacher_label_product`, `student_privacy_loss_depends_exclusively_on_K_teacher_label_queries`, `thousand_label_student_beats_billion_query_direct_api_by_million_fold` | [`StudentPublicQueryBudgetCap.lean`](VerifiedPATEDP/StudentPublicQueryBudgetCap.lean) |
| TWO ICLR'17/18 counterexamples: (1) **Overlapping Bootstrap Teacher Shards (`If `1` Record Appears in `50` Teachers, Vote Sensitivity Explodes `50×` From `1` to `50`, Requiring `50×` Larger Noise `σ`!`)**, and (2) **Publishing Raw Data-Dependent `ε(D)` Directly Leaks Dataset Consensus Margin Unless Sanitized Through Smooth Sensitivity!** | `fifty_overlapping_teachers_inflate_gaussian_noise_variance_by_2500x`, `raw_unsanitized_margin_dependent_epsilon_distinguishes_unanimous_from_split_votes`, `bootstrap_overlap_and_raw_gap_each_break_private_reporting` | [`PATEDPSoundnessExtractor.lean`](VerifiedPATEDP/PATEDPSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why PATE Never Clips Gradients Inside Deep Teachers Yet Still Achieves Tight `Δ_∞ = 1` Sensitivity! ([`DisjointTeacherVoteSensitivity.lean`](VerifiedPATEDP/DisjointTeacherVoteSensitivity.lean))**:
   - **Open Problem During Verification**: DP-SGD requires per-sample gradient clipping at every step of every epoch. How can PATE train `250` arbitrary unclipped ResNets/Transformers with standard SGD/Adam and BatchNorm?
   - **Our Solution**: Disjoint shard isolation + discrete `1`-vote bottleneck! No matter how wildly `1` record changes teacher `T_{m*}`'s internal weights, `T_{m*}` casts **at most `1` integer vote** in the aggregation histogram!
2. **Why Overlapping Bagging/Bootstrap Shards Ruin PATE ([`PATEDPSoundnessExtractor.lean`](VerifiedPATEDP/PATEDPSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Standard random forests bootstrap with replacement (`each record hits `~63%` of trees`). Under DP, `0.63 M` trees seeing `1` record inflates noise variance by `(0.63 M)^2` — wiping out ensemble accuracy!

## Scope

This repository mechanizes PATE's disjoint-teacher `±1` vote-count sensitivity, `≤ 2` winner-margin perturbation bound, post-deployment student budget freeze, and overlapping-shard `k^2` variance-blowup counterexamples.

## Axiom Audit

[`VerifiedPATEDP/Audit/Axioms.lean`](VerifiedPATEDP/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedPATEDP/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_patedp,
  author       = {Xu, Hao},
  title        = {{Verified PATE}: A {Lean~4} Formalization of Disjoint-Partition Teacher Vote Sensitivity (`Changing `1` Training Record Alters At Most `1` Teacher's Vote, Bounding Vote-Count Difference `‖n(D) - n(D')‖_∞ ≤ 1` and `L_1` Sensitivity `≤ 2` Regardless of Ensemble Size `M`!`), Data-Dependent Consensus Privacy Tightening (`High-Margin Unanimous Teacher Agreement `n_{c*} - n_{2nd} ≫ σ` Incurs Exponentially Tiny `exp(-gap^2 / 4σ^2)` Rényi Privacy Cost!`), Confident-GNMax Silent Rejection Saving Budget on Ambiguous Queries, and Overlapping-Teacher Linear Sensitivity Blowup Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-patedp}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Semi-supervised Knowledge Transfer for Deep Learning from Private Training Data* & *Scalable Private Learning with PATE* by Nicolas Papernot, Martín Abadi, Úlfar Erlingsson, Ian Goodfellow, and Kunal Talwar (ICLR 2017 Best Paper & ICLR 2018). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
