namespace VerifiedPATEDP.ConsensusMarginDataDependentTightening

/-- A one-record change moves the winner and runner-up counts by at most one each,
so their consensus gap moves by at most two. -/
theorem winner_runner_up_gap_drops_by_at_most_2_on_neighbor_dataset
    (n_win n_run n_win' n_run' : Int)
    (h_win : -1 ≤ n_win' - n_win ∧ n_win' - n_win ≤ 1)
    (h_run : -1 ≤ n_run' - n_run ∧ n_run' - n_run ≤ 1) :
    (n_win - n_run) - 2 ≤ n_win' - n_run' ∧
      n_win' - n_run' ≤ (n_win - n_run) + 2 := by
  intros
  omega

/-- The same one-record bound written as a drop of the consensus gap by at most two. -/
theorem consensus_gap_drop_at_most_two
    (n_win n_run n_win' n_run' : Int)
    (h_win : -1 ≤ n_win' - n_win ∧ n_win' - n_win ≤ 1)
    (h_run : -1 ≤ n_run' - n_run ∧ n_run' - n_run ≤ 1) :
    (n_win - n_run) - (n_win' - n_run') ≤ 2 := by
  have h :=
    winner_runner_up_gap_drops_by_at_most_2_on_neighbor_dataset
      n_win n_run n_win' n_run' h_win h_run
  omega

/-- High consensus of 240 votes against a runner-up of 10 (gap 230, 250 teachers)
keeps a neighboring gap of at least 228, which is strictly above 5 * 40
(noise scale σ = 20). -/
theorem high_consensus_240_vs_10_retains_228_margin_after_worst_case_flip :
    ((240 : Int) - 10) - 2 = 228 ∧ (228 : Int) > 5 * 40 := by
  decide

end VerifiedPATEDP.ConsensusMarginDataDependentTightening
