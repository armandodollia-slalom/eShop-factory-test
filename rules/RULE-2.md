---
id: RULE-2
title: An order line always has at least one unit
status: proposed
area:
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/OrderItem.cs
enforcedAt:
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/OrderItem.cs:25
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/OrderItem.cs:56
source:
  kind: codebase-pass
  ref: "#386"
history:
  - at: 2026-12-03
    by: rule-discoverer
    change: "proposed for #386"
---

An order line must be created with more than zero units. Adding units to an existing line must never use a negative number.
