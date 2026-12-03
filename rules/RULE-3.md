---
id: RULE-3
title: A line's discount is never negative and never exceeds the line total
status: proposed
area:
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/OrderItem.cs
enforcedAt:
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/OrderItem.cs:30
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/OrderItem.cs:46
source:
  kind: codebase-pass
  ref: "#386"
history:
  - at: 2026-12-03
    by: rule-discoverer
    change: "proposed for #386"
---

The discount on an order line must be zero or more and must not be greater than unit price times units.
