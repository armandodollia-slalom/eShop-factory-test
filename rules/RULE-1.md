---
id: RULE-1
title: Order status only moves forward along the allowed lifecycle
status: proposed
area:
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs
enforcedAt:
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs:19
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs:103
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs:112
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs:123
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs:134
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs:146
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs:159
source:
  kind: codebase-pass
  ref: "#386"
history:
  - at: 2026-12-03
    by: rule-discoverer
    change: "proposed for #386"
---

A new order starts as Submitted. It may only move Submitted -> AwaitingValidation -> StockConfirmed -> Paid -> Shipped. It may become Cancelled only if it is not Paid or Shipped, and when stock is rejected only from AwaitingValidation. A paid or shipped order can never be cancelled, and an order can only be shipped once it is paid.
