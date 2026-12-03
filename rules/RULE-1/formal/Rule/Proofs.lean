import Rule.Spec

namespace Rule

theorem starts_submitted : StartsSubmitted := rfl

theorem only_allowed_moves : OnlyAllowedMoves := by
  intro s s' op h
  cases s <;> cases op <;> simp [step] at h <;> subst h <;>
    first | exact Or.inl rfl | exact Or.inr trivial

theorem stock_rejected_cancel_only_from_awaiting_validation :
    StockRejectedCancelOnlyFromAwaitingValidation := by
  intro s s' h hne
  cases s <;> simp [step] at h <;> first | rfl | (subst h; exact absurd rfl hne)

theorem paid_or_shipped_closed (s : Status) (ops : List Op) (t : Status)
    (hs : s = Status.Paid ∨ s = Status.Shipped) (h : run s ops = some t) :
    t = Status.Paid ∨ t = Status.Shipped := by
  induction ops generalizing s with
  | nil =>
    simp only [run] at h
    cases h
    exact hs
  | cons op ops ih =>
    cases hstep : step s op with
    | none => simp [run, hstep] at h
    | some s' =>
      simp only [run, hstep] at h
      refine ih s' ?_ h
      rcases hs with rfl | rfl <;> cases op <;> simp [step] at hstep <;> subst hstep <;> simp

theorem paid_or_shipped_never_cancelled : PaidOrShippedNeverCancelled := by
  intro s ops hs h
  rcases paid_or_shipped_closed s ops Status.Cancelled hs h with h' | h' <;> cases h'

theorem shipped_only_from_paid : ShippedOnlyFromPaid := by
  constructor
  · intro s s' h
    cases s <;> simp [step] at h ⊢
  · intro s op hne h
    cases s <;> cases op <;> simp [step] at h hne ⊢

theorem reachable_run (s : Status) (ops : List Op) (t : Status)
    (hs : Reachable s) (h : run s ops = some t) : Reachable t := by
  induction ops generalizing s with
  | nil =>
    simp only [run] at h
    cases h
    exact hs
  | cons op ops ih =>
    cases hstep : step s op with
    | none => simp [run, hstep] at h
    | some s' =>
      simp only [run, hstep] at h
      refine ih s' ?_ h
      rcases only_allowed_moves s s' op hstep with heq | hall
      · subst heq; exact hs
      · exact Reachable.move hs hall

theorem runs_stay_in_lifecycle : RunsStayInLifecycle := by
  intro ops s h
  exact reachable_run initial ops s Reachable.start h

end Rule
