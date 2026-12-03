import Rule.Model

namespace Rule

/-- The rule on one line: its discount is zero or more and at most unit price times units. -/
def DiscountValid (item : OrderItem) : Prop :=
  0 ≤ item.discount ∧ item.discount ≤ lineTotal item

/-- A line created by the constructor has a discount of zero or more. -/
def CreateDiscountNonNegative : Prop :=
  ∀ (productId : Int) (productName : String) (unitPrice discount : Int) (pictureUrl : String)
    (units : Int) (item : OrderItem),
    mkOrderItem productId productName unitPrice discount pictureUrl units = .ok item →
    0 ≤ item.discount

/-- A line created by the constructor has a discount no greater than unit price times units. -/
def CreateDiscountWithinTotal : Prop :=
  ∀ (productId : Int) (productName : String) (unitPrice discount : Int) (pictureUrl : String)
    (units : Int) (item : OrderItem),
    mkOrderItem productId productName unitPrice discount pictureUrl units = .ok item →
    item.discount ≤ lineTotal item

/-- After SetNewDiscount succeeds, the discount is zero or more. -/
def SetNewDiscountNonNegative : Prop :=
  ∀ (item : OrderItem) (discount : Int) (item' : OrderItem),
    setNewDiscount item discount = .ok item' →
    0 ≤ item'.discount

/-- After SetNewDiscount succeeds on a valid line, the discount is still at most the line total. -/
def SetNewDiscountWithinTotal : Prop :=
  ∀ (item : OrderItem) (discount : Int) (item' : OrderItem),
    DiscountValid item →
    setNewDiscount item discount = .ok item' →
    item'.discount ≤ lineTotal item'

/-- A1: the new total of units fits in a C# `int` (no wrap-around). -/
def A1 (item : OrderItem) (units : Int) : Prop :=
  item.units + units ≤ int32Max

/-- A2: the line has at least one unit before units are added. -/
def A2 (item : OrderItem) : Prop :=
  0 < item.units

/-- With A1 and A2, AddUnits on a valid line leaves it valid. -/
def AddUnitsKeepsDiscountValid : Prop :=
  ∀ (item : OrderItem) (units : Int) (item' : OrderItem),
    A1 item units →
    A2 item →
    DiscountValid item →
    addUnits item units = .ok item' →
    DiscountValid item'

/-- The same without A1: AddUnits with any accepted count on a valid line with a valid int
    number of units leaves it valid. -/
def AddUnitsKeepsDiscountValidUnbounded : Prop :=
  ∀ (item : OrderItem) (units : Int) (item' : OrderItem),
    A2 item →
    item.units ≤ int32Max →
    DiscountValid item →
    addUnits item units = .ok item' →
    DiscountValid item'

end Rule
