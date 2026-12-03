import Rule.Spec

namespace Rule

/-- Counterexample: unit price 0, one unit, discount -1. The constructor never checks the sign
    of the discount, and 0 * 1 < -1 is false, so it accepts the line. -/
theorem create_discount_non_negative_false : ¬ CreateDiscountNonNegative := by
  intro h
  have := h 0 "" 0 (-1) "" 1
    { productId := 0, productName := "", unitPrice := 0, discount := -1,
      pictureUrl := "", units := 1 }
    (by first | rfl | simp [mkOrderItem])
  first | (revert this; decide) | (simp at this)

theorem create_discount_within_total : CreateDiscountWithinTotal := by
  intro productId productName unitPrice discount pictureUrl units item h
  unfold mkOrderItem at h
  split at h
  · cases h
  · split at h
    · cases h
    · cases h
      show discount ≤ unitPrice * units
      omega

theorem set_new_discount_non_negative : SetNewDiscountNonNegative := by
  intro item discount item' h
  unfold setNewDiscount at h
  split at h
  · cases h
  · cases h
    show 0 ≤ discount
    omega

/-- Counterexample: a line with unit price 1, one unit and discount 0 (valid), then
    SetNewDiscount(5): it only checks 5 ≥ 0, so the discount becomes 5 > 1 = the line total. -/
theorem set_new_discount_within_total_false : ¬ SetNewDiscountWithinTotal := by
  intro h
  have := h
    { productId := 0, productName := "", unitPrice := 1, discount := 0,
      pictureUrl := "", units := 1 } 5
    { productId := 0, productName := "", unitPrice := 1, discount := 5,
      pictureUrl := "", units := 1 }
    (by unfold DiscountValid lineTotal; decide)
    (by first | rfl | simp [setNewDiscount])
  first | (revert this; unfold lineTotal; decide) | (simp [lineTotal] at this)

theorem add_units_keeps_discount_valid : AddUnitsKeepsDiscountValid := by
  intro item units item' h1 h2 hv h
  unfold addUnits at h
  split at h
  · cases h
  · cases h
    unfold A1 int32Max at h1
    unfold A2 at h2
    unfold DiscountValid lineTotal at hv
    obtain ⟨hd0, hdt⟩ := hv
    have hw : wrap32 (item.units + units) = item.units + units := by
      unfold wrap32
      omega
    have hp : 0 ≤ item.unitPrice := by
      refine Classical.byContradiction fun hneg => ?_
      have : item.unitPrice * item.units < 0 :=
        Int.mul_neg_of_neg_of_pos (by omega) h2
      omega
    have hmono : item.unitPrice * item.units ≤ item.unitPrice * (item.units + units) :=
      Int.mul_le_mul_of_nonneg_left (by omega) hp
    unfold DiscountValid lineTotal
    show 0 ≤ item.discount ∧ item.discount ≤ item.unitPrice * wrap32 (item.units + units)
    rw [hw]
    exact ⟨hd0, Int.le_trans hdt hmono⟩

/-- Counterexample: a line with unit price 1, discount 1 and 2147483647 units (valid), then
    AddUnits(1): the int sum wraps to -2147483648, so the line total becomes negative and the
    discount 1 exceeds it. -/
theorem add_units_keeps_discount_valid_unbounded_false :
    ¬ AddUnitsKeepsDiscountValidUnbounded := by
  intro h
  have := h
    { productId := 0, productName := "", unitPrice := 1, discount := 1,
      pictureUrl := "", units := 2147483647 } 1
    { productId := 0, productName := "", unitPrice := 1, discount := 1,
      pictureUrl := "", units := wrap32 (2147483647 + 1) }
    (by unfold A2; decide)
    (by unfold int32Max; decide)
    (by unfold DiscountValid lineTotal; decide)
    (by first | rfl | simp [addUnits])
  first
    | (revert this; unfold DiscountValid lineTotal wrap32; decide)
    | (simp [DiscountValid, lineTotal, wrap32] at this)

end Rule
