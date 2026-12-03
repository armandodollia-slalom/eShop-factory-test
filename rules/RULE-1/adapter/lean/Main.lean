import Lean.Data.Json
import Rule.Model

/-! RULE-1's model binary: the adapter contract over the locked model (`Rule.step`, `Rule.run`, `Rule.initial`).
    Its answer matches code/Ops.cs: the status after each call, whether a call threw (`step` gave `none`, which ends
    the case) and the final status (`run initial ops`). -/

open Lean
open Rule (Status Op)

def statusName : Status → String
  | .Submitted => "Submitted"
  | .AwaitingValidation => "AwaitingValidation"
  | .StockConfirmed => "StockConfirmed"
  | .Paid => "Paid"
  | .Shipped => "Shipped"
  | .Cancelled => "Cancelled"

def parseOp (j : Json) : Except String Op := do
  let name ← j.getObjValAs? String "op"
  match name with
  | "setAwaitingValidation" => pure .setAwaitingValidation
  | "setStockConfirmed" => pure .setStockConfirmed
  | "setPaid" => pure .setPaid
  | "setShipped" => pure .setShipped
  | "setCancelled" => pure .setCancelled
  | "setCancelledWhenStockIsRejected" => pure .setCancelledWhenStockIsRejected
  | other => throw s!"unknown operation {other}"

/-- The status after each call, up to the first call that throws. -/
def statusTrace : Status → List Op → Array Json → Array Json
  | _, [], acc => acc
  | s, op :: ops, acc =>
    match Rule.step s op with
    | none => acc
    | some s' => statusTrace s' ops (acc.push (Json.str (statusName s')))

def answer (ops : List Op) : Json :=
  let final := Rule.run Rule.initial ops
  Json.mkObj [
    ("trace", Json.arr (statusTrace Rule.initial ops #[])),
    ("threw", Json.bool final.isNone),
    ("status", match final with
      | some s => Json.str (statusName s)
      | none => Json.null)
  ]

def handle (line : String) : Json :=
  match Json.parse line.trim with
  | .error e => Json.mkObj [("id", Json.null), ("error", Json.str s!"unreadable case: {e}")]
  | .ok c =>
    let id := (c.getObjVal? "id").toOption.getD Json.null
    let ops : Except String (List Op) := do
      let arr ← c.getObjValAs? (Array Json) "ops"
      arr.toList.mapM parseOp
    match ops with
    | .ok ops => Json.mkObj [("id", id), ("out", answer ops)]
    | .error e => Json.mkObj [("id", id), ("error", Json.str e)]

partial def loop (stdin : IO.FS.Stream) (stdout : IO.FS.Stream) : IO Unit := do
  let line ← stdin.getLine
  if line.isEmpty then return
  unless line.all Char.isWhitespace do
    stdout.putStrLn (handle line).compress
    stdout.flush
  loop stdin stdout

def main : IO UInt32 := do
  loop (← IO.getStdin) (← IO.getStdout)
  return 0
