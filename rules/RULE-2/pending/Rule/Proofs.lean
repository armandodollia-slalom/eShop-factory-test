import Rule.Spec

namespace Rule

theorem create_has_unit : CreateHasUnit := by
  intro productId productName unitPrice discount pictureUrl units item h
  unfold mkOrderItem at h
  by_cases hu : units ≤ 0
  · rw [if_pos hu] at h
    cases h
  · rw [if_neg hu] at h
    by_cases hd : unitPrice * units < discount
    · rw [if_pos hd] at h
      cases h
    · rw [if_neg hd] at h
      cases h
      show 0 < units
      omega

theorem addUnits_rejects_negative : AddUnitsRejectsNegative := by
  intro item units item' hneg h
  unfold addUnits at h
  rw [if_pos hneg] at h
  cases h

theorem addUnits_keeps_unit : AddUnitsKeepsUnit := by
  intro item units item' hA hpos h
  unfold A1 int32Max at hA
  unfold addUnits at h
  by_cases hneg : units < 0
  · rw [if_pos hneg] at h
    cases h
  · rw [if_neg hneg] at h
    cases h
    show 0 < wrap32 (item.units + units)
    unfold wrap32
    omega

/-- Counterexample: a line with 2147483647 units (the largest C# `int`) plus 1 unit wraps to -2147483648. -/
theorem addUnits_keeps_unit_unbounded_false : ¬ AddUnitsKeepsUnitUnbounded := by
  intro h
  have hadd : addUnits ⟨0, "", 0, 0, "", 2147483647⟩ 1 =
      .ok ⟨0, "", 0, 0, "", wrap32 (2147483647 + 1)⟩ := by
    unfold addUnits
    rw [if_neg (show ¬ ((1 : Int) < 0) by omega)] <;> rfl
  have hpos : (0 : Int) < 2147483647 := by omega
  have hle : (2147483647 : Int) ≤ int32Max := by unfold int32Max; omega
  have hres := h ⟨0, "", 0, 0, "", 2147483647⟩ 1 ⟨0, "", 0, 0, "", wrap32 (2147483647 + 1)⟩
    hpos hle hadd
  have hw : 0 < wrap32 (2147483647 + 1) := hres
  unfold wrap32 at hw
  omega

end Rule
