namespace Rule

/-- `OrderStatus` in OrderStatus.cs (Submitted = 1 … Cancelled = 6). -/
inductive Status where
  | Submitted
  | AwaitingValidation
  | StockConfirmed
  | Paid
  | Shipped
  | Cancelled
  deriving DecidableEq, Repr

/-- The public methods of `Order` that write `_orderStatus`. -/
inductive Op where
  | setAwaitingValidation
  | setStockConfirmed
  | setPaid
  | setShipped
  | setCancelled
  | setCancelledWhenStockIsRejected
  deriving DecidableEq, Repr

/-- `_orderStatus` field initialiser: every `Order` (constructor or `NewDraft`) starts here. -/
def initial : Status := Status.Submitted

/-- One method call on an order in status `s`. `none` means the method throws
    `OrderingDomainException` before writing `_orderStatus`; `some s'` is the status after the call. -/
def step (s : Status) : Op → Option Status
  | Op.setAwaitingValidation =>
      if s = Status.Submitted then some Status.AwaitingValidation else some s
  | Op.setStockConfirmed =>
      if s = Status.AwaitingValidation then some Status.StockConfirmed else some s
  | Op.setPaid =>
      if s = Status.StockConfirmed then some Status.Paid else some s
  | Op.setShipped =>
      if s ≠ Status.Paid then none else some Status.Shipped
  | Op.setCancelled =>
      if s = Status.Paid ∨ s = Status.Shipped then none else some Status.Cancelled
  | Op.setCancelledWhenStockIsRejected =>
      if s = Status.AwaitingValidation then some Status.Cancelled else some s

/-- A sequence of calls; a throwing call stops the sequence. -/
def run (s : Status) : List Op → Option Status
  | [] => some s
  | op :: ops =>
      match step s op with
      | none => none
      | some s' => run s' ops

end Rule
