import Lean.Data.Json
import Rule.Model

/-! RULE-1's model binary: the adapter contract over the locked model. Each case starts at `initial` and applies its
    operations with `step`; the trace is the status after every call, and "throws" where `step` is `none`, after which
    the case stops as `run` does. `final` is the status the order holds when the case ends: a throwing step leaves it
    unchanged. -/

open Lean Rule

def statusName : Status → String
  | Status.Submitted => "Submitted"
  | Status.AwaitingValidation => "AwaitingValidation"
  | Status.StockConfirmed => "StockConfirmed"
  | Status.Paid => "Paid"
  | Status.Shipped => "Shipped"
  | Status.Cancelled => "Cancelled"

def opOf? : String → Option Op
  | "setAwaitingValidation" => some Op.setAwaitingValidation
  | "setStockConfirmed" => some Op.setStockConfirmed
  | "setPaid" => some Op.setPaid
  | "setShipped" => some Op.setShipped
  | "setCancelled" => some Op.setCancelled
  | "setCancelledWhenStockIsRejected" => some Op.setCancelledWhenStockIsRejected
  | _ => none

def statusTrace (s : Status) : List Op → List String
  | [] => []
  | op :: ops =>
      match step s op with
      | none => ["throws"]
      | some s' => statusName s' :: statusTrace s' ops

def finalStatus (s : Status) : List Op → Status
  | [] => s
  | op :: ops =>
      match step s op with
      | none => s
      | some s' => finalStatus s' ops

def parseOps (c : Json) : Except String (List Op) := do
  let ops ← c.getObjValAs? (Array Json) "ops"
  ops.toList.mapM fun o => do
    let name ← o.getObjValAs? String "op"
    match opOf? name with
    | some op => pure op
    | none => throw s!"unknown operation {name}"

def answer (line : String) : Json :=
  match Json.parse line with
  | Except.error e => Json.mkObj [("id", Json.null), ("error", Json.str e)]
  | Except.ok c =>
      let id := c.getObjValD "id"
      match parseOps c with
      | Except.error e => Json.mkObj [("id", id), ("error", Json.str e)]
      | Except.ok ops =>
          Json.mkObj [("id", id), ("out", Json.mkObj [
            ("initial", Json.str (statusName initial)),
            ("trace", Json.arr ((statusTrace initial ops).toArray.map Json.str)),
            ("final", Json.str (statusName (finalStatus initial ops)))])]

partial def loop (stdin stdout : IO.FS.Stream) : IO Unit := do
  let line ← stdin.getLine
  if line.isEmpty then return
  let json := (line.toList.filter fun ch => ch ≠ '\n' ∧ ch ≠ '\r').asString
  unless json.all Char.isWhitespace do
    stdout.putStrLn (answer json).compress
    stdout.flush
  loop stdin stdout

def main : IO UInt32 := do
  loop (← IO.getStdin) (← IO.getStdout)
  return 0
