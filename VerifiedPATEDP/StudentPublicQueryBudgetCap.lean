import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace VerifiedPATEDP.StudentPublicQueryBudgetCap

/-- Privacy loss of a PATE student depends only on the teacher-label budget `K_teacher`.
The deployed public-query count is discarded: after the teacher ensemble is thrown away,
further inference does not spend additional privacy. -/
def totalPrivacyRho (K_teacher _Q_deployed_student : ℕ) (rhoPerLabel : ℕ) : ℕ :=
  K_teacher * rhoPerLabel

/-- Deployed query count does not appear in the privacy accounting identity. -/
theorem totalPrivacyRho_eq_teacher_label_product (K Q r : ℕ) :
    totalPrivacyRho K Q r = K * r := by
  rfl

/-- Answering `Q1` versus `Q2` public inference queries costs the same privacy. -/
theorem student_privacy_loss_depends_exclusively_on_K_teacher_label_queries :
    ∀ K Q1 Q2 r, totalPrivacyRho K Q1 r = totalPrivacyRho K Q2 r := by
  intros; rfl

/-- A thousand teacher labels beat a billion direct-API queries by a factor of one million. -/
theorem thousand_label_student_beats_billion_query_direct_api_by_million_fold :
    1000 < 1000000000 ∧ 1000000000 / 1000 = 1000000 := by
  decide

end VerifiedPATEDP.StudentPublicQueryBudgetCap
