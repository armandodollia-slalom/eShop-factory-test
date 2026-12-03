namespace Rule

/-- Smallest and largest value of a C# `int` (System.Int32). -/
def int32Min : Int := -2147483648
def int32Max : Int := 2147483647

/-- C# `int` arithmetic is unchecked by default: a result wraps modulo 2^32 into the signed range. -/
def wrap32 (x : Int) : Int := (x + 2147483648) % 4294967296 - 2147483648

/-- The state of `OrderItem` (OrderItem.cs). `decimal` fields are modelled as `Int`
    counts of one common smallest decimal step (see the read-back). -/
structure OrderItem where
  productId : Int
  productName : String
  unitPrice : Int
  discount : Int
  pictureUrl : String
  units : Int

/-- The line total the rule speaks of: unit price times units, as the constructor computes it
    (`unitPrice * units`, a decimal product, so no int wrap-around). -/
def lineTotal (item : OrderItem) : Int := item.unitPrice * item.units

/-- The constructor `OrderItem(productId, productName, unitPrice, discount, pictureUrl, units)`.
    A thrown `OrderingDomainException` is `.error`. -/
def mkOrderItem (productId : Int) (productName : String) (unitPrice discount : Int)
    (pictureUrl : String) (units : Int) : Except String OrderItem :=
  if units ≤ 0 then
    .error "Invalid number of units"
  else if unitPrice * units < discount then
    .error "The total of order item is lower than applied discount"
  else
    .ok { productId := productId, productName := productName, unitPrice := unitPrice,
          discount := discount, pictureUrl := pictureUrl, units := units }

/-- `OrderItem.SetNewDiscount(discount)`: rejects a negative discount, otherwise replaces it. -/
def setNewDiscount (item : OrderItem) (discount : Int) : Except String OrderItem :=
  if discount < 0 then
    .error "Discount is not valid"
  else
    .ok { item with discount := discount }

/-- `OrderItem.AddUnits(units)`: rejects a negative count, otherwise `Units += units` with int wrap-around. -/
def addUnits (item : OrderItem) (units : Int) : Except String OrderItem :=
  if units < 0 then
    .error "Invalid units"
  else
    .ok { item with units := wrap32 (item.units + units) }

end Rule
