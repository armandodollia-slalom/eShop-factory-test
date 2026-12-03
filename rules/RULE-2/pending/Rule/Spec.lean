import Rule.Model

namespace Rule

/-- A line created by the constructor has more than zero units. -/
def CreateHasUnit : Prop :=
  ∀ (productId : Int) (productName : String) (unitPrice discount : Int) (pictureUrl : String)
    (units : Int) (item : OrderItem),
    mkOrderItem productId productName unitPrice discount pictureUrl units = .ok item →
    0 < item.units

/-- Adding a negative number of units always fails and never yields a changed line. -/
def AddUnitsRejectsNegative : Prop :=
  ∀ (item : OrderItem) (units : Int) (item' : OrderItem),
    units < 0 → addUnits item units ≠ .ok item'

/-- A1: the new total of units fits in a C# `int` (no wrap-around). -/
def A1 (item : OrderItem) (units : Int) : Prop :=
  item.units + units ≤ int32Max

/-- With A1, adding units to a line that has at least one unit leaves at least one unit. -/
def AddUnitsKeepsUnit : Prop :=
  ∀ (item : OrderItem) (units : Int) (item' : OrderItem),
    A1 item units →
    0 < item.units →
    addUnits item units = .ok item' →
    0 < item'.units

/-- The same without A1: adding any accepted number of units leaves at least one unit. -/
def AddUnitsKeepsUnitUnbounded : Prop :=
  ∀ (item : OrderItem) (units : Int) (item' : OrderItem),
    0 < item.units →
    item.units ≤ int32Max →
    addUnits item units = .ok item' →
    0 < item'.units

end Rule
