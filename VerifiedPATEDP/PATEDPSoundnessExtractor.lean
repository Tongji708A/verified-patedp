namespace VerifiedPATEDP.PATEDPSoundnessExtractor

/-- Teachers that contain one private record under overlapping bootstrap shards. -/
def bootstrapTeacherHits : Nat := 50

/-- Teachers that contain one private record under a disjoint partition. -/
def disjointTeacherHits : Nat := 1

/-- Vote-count sensitivity is the number of teachers hit by one record. -/
def voteCountSensitivity (hits : Nat) : Nat := hits

/-- Gaussian noise variance scales with the square of the vote-count sensitivity. -/
def gaussianVarianceScale (sensitivity : Nat) : Nat := sensitivity ^ 2

/-- Winning-class margin published in the clear: `n_win - n_run`. -/
def rawVoteGap (nWin nRun : Nat) : Nat := nWin - nRun

/-- Overlap `k = 50` lifts sensitivity from `1` to `50`, so `σ² ∝ Δ²` grows by `50² = 2500`. -/
theorem fifty_overlapping_teachers_inflate_gaussian_noise_variance_by_2500x :
    gaussianVarianceScale (voteCountSensitivity bootstrapTeacherHits) =
        50 ^ 2 ∧
      50 ^ 2 = 2500 ∧
      2500 >
        gaussianVarianceScale (voteCountSensitivity disjointTeacherHits) ∧
      gaussianVarianceScale (voteCountSensitivity disjointTeacherHits) = 1 ∧
      2500 > 1 := by
  decide

/-- Exact gaps `250 - 0` and `249 - 1` differ, so a one-record change is visible without smoothing. -/
theorem raw_unsanitized_margin_dependent_epsilon_distinguishes_unanimous_from_split_votes :
    rawVoteGap 250 0 = 250 - 0 ∧
      rawVoteGap 249 1 = 249 - 1 ∧
      rawVoteGap 250 0 = 250 ∧
      rawVoteGap 249 1 = 248 ∧
      250 ≠ 248 ∧
      rawVoteGap 250 0 ≠ rawVoteGap 249 1 := by
  decide

/-- Both failures: overlap multiplies Gaussian variance by `2500`, and a raw margin leaks a one-record edit. -/
theorem bootstrap_overlap_and_raw_gap_each_break_private_reporting :
    gaussianVarianceScale (voteCountSensitivity bootstrapTeacherHits) =
        2500 * gaussianVarianceScale (voteCountSensitivity disjointTeacherHits) ∧
      voteCountSensitivity bootstrapTeacherHits = 50 ∧
      voteCountSensitivity disjointTeacherHits = 1 ∧
      rawVoteGap 250 0 = 250 ∧
      rawVoteGap 249 1 = 248 ∧
      rawVoteGap 250 0 ≠ rawVoteGap 249 1 := by
  decide

end VerifiedPATEDP.PATEDPSoundnessExtractor
