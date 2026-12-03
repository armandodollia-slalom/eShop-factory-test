import Rule.Model

namespace Rule

/-- The status changes the rule allows (a call that leaves the status as it was is not a change). -/
def Allowed : Status → Status → Prop
  | Status.Submitted, Status.AwaitingValidation => True
  | Status.AwaitingValidation, Status.StockConfirmed => True
  | Status.StockConfirmed, Status.Paid => True
  | Status.Paid, Status.Shipped => True
  | Status.Submitted, Status.Cancelled => True
  | Status.AwaitingValidation, Status.Cancelled => True
  | Status.StockConfirmed, Status.Cancelled => True
  | Status.Cancelled, Status.Cancelled => True
  | _, _ => False

/-- A new order starts as Submitted. -/
def StartsSubmitted : Prop := initial = Status.Submitted

/-- Every call either leaves the status unchanged, throws, or makes an allowed change. -/
def OnlyAllowedMoves : Prop :=
  ∀ (s s' : Status) (op : Op), step s op = some s' → s' = s ∨ Allowed s s'

/-- Cancelling because stock was rejected changes the status only from AwaitingValidation. -/
def StockRejectedCancelOnlyFromAwaitingValidation : Prop :=
  ∀ (s s' : Status), step s Op.setCancelledWhenStockIsRejected = some s' → s' ≠ s →
    s = Status.AwaitingValidation

/-- From Paid or Shipped, no sequence of calls ever ends Cancelled. -/
def PaidOrShippedNeverCancelled : Prop :=
  ∀ (s : Status) (ops : List Op), (s = Status.Paid ∨ s = Status.Shipped) →
    run s ops ≠ some Status.Cancelled

/-- Shipping succeeds only from Paid, and no call reaches Shipped from any status but Paid. -/
def ShippedOnlyFromPaid : Prop :=
  (∀ (s s' : Status), step s Op.setShipped = some s' → s = Status.Paid) ∧
  (∀ (s : Status) (op : Op), s ≠ Status.Shipped → step s op = some Status.Shipped →
    s = Status.Paid)

/-- Along any sequence of calls from a new order, every reached status is reached by allowed moves only:
    the final status is reachable in the allowed lifecycle. -/
inductive Reachable : Status → Prop where
  | start : Reachable Status.Submitted
  | move {a b : Status} : Reachable a → Allowed a b → Reachable b

def RunsStayInLifecycle : Prop :=
  ∀ (ops : List Op) (s : Status), run initial ops = some s → Reachable s

end Rule
