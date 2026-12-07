import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Basic

namespace VerifiedPATEDP.DisjointTeacherVoteSensitivity

variable {M C : ℕ} [DecidableEq (Fin C)]

/-- Number of teachers (among `Fin M`) who vote for class `c`. -/
def voteCount (votes : Fin M → Fin C) (c : Fin C) : Int :=
  (Finset.univ.filter (fun m => votes m = c)).card

/-- Teachers other than `mStar` contribute the same class filter when the two vote maps agree off `mStar`. -/
lemma filter_erase_agree
    (votes1 votes2 : Fin M → Fin C) (mStar : Fin M)
    (hagree : ∀ m : Fin M, m ≠ mStar → votes1 m = votes2 m) (c : Fin C) :
    (Finset.univ.erase mStar).filter (fun m => votes1 m = c) =
      (Finset.univ.erase mStar).filter (fun m => votes2 m = c) := by
  refine Finset.filter_congr ?_
  intro m hm
  have hmne : m ≠ mStar := Finset.ne_of_mem_erase hm
  exact iff_of_eq (congrArg (fun v => v = c) (hagree m hmne))

/-- Splitting out teacher `mStar` changes the class count by `0` or `1`. -/
lemma voteCount_eq_erase_add_bit
    (votes : Fin M → Fin C) (mStar : Fin M) (c : Fin C) :
    voteCount votes c =
      ((Finset.univ.erase mStar).filter (fun m => votes m = c)).card +
        (if votes mStar = c then (1 : Int) else 0) := by
  classical
  let rest : Finset (Fin M) := Finset.univ.erase mStar
  have hsplit : Finset.univ = insert mStar rest :=
    (Finset.insert_erase (Finset.mem_univ mStar)).symm
  have hnot : mStar ∉ rest := Finset.notMem_erase mStar Finset.univ
  simp only [voteCount]
  rw [hsplit, Finset.filter_insert]
  by_cases hv : votes mStar = c
  · have hnotin : mStar ∉ rest.filter (fun m => votes m = c) :=
      fun hmem => hnot (Finset.mem_of_mem_filter _ hmem)
    simp [hv, rest, Finset.card_insert_of_notMem hnotin]
  · simp [hv, rest]

/-- Changing a single teacher's vote moves every class count by at most one. -/
theorem single_teacher_vote_change_shifts_any_class_count_by_at_most_one
    (votes1 votes2 : Fin M → Fin C) (mStar : Fin M)
    (hagree : ∀ m : Fin M, m ≠ mStar → votes1 m = votes2 m) (c : Fin C) :
    -1 ≤ voteCount votes1 c - voteCount votes2 c ∧
      voteCount votes1 c - voteCount votes2 c ≤ 1 := by
  have hrest := filter_erase_agree votes1 votes2 mStar hagree c
  have h1 := voteCount_eq_erase_add_bit votes1 mStar c
  have h2 := voteCount_eq_erase_add_bit votes2 mStar c
  rw [hrest] at h1
  by_cases hv1 : votes1 mStar = c <;> by_cases hv2 : votes2 mStar = c
  · simp [h1, h2, hv1, hv2]
  · simp [h1, h2, hv1, hv2]
  · simp [h1, h2, hv1, hv2]
  · simp [h1, h2, hv1, hv2]

end VerifiedPATEDP.DisjointTeacherVoteSensitivity
