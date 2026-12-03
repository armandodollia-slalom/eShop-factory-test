---
id: RULE-1
title: Order status only moves forward along the allowed lifecycle
status: approved
area:
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/Order.cs
  - src/Ordering.Domain/AggregatesModel/OrderAggregate/OrderStatus.cs
  - src/Ordering.Domain/Exceptions/OrderingDomainException.cs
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
  - at: 2026-12-03
    by: armandodollia-slalom
    change: "approved in the review of #386"
  - at: 2026-12-03
    by: armandodollia-slalom
    change: approved formal statement version 1 (7c91a6d3759d)
  - at: 2026-12-03
    by: armandodollia-slalom
    change: "widened the area to OrderStatus.cs and OrderingDomainException.cs, the code the status methods run (the area rule)"
approvedBy: armandodollia-slalom
approvedAt: 2026-12-03
review: 386
formal:
  tool: lean
  spec: Rule/Spec.lean
---

A new order starts as Submitted. It may only move Submitted -> AwaitingValidation -> StockConfirmed -> Paid -> Shipped. It may become Cancelled only if it is not Paid or Shipped, and when stock is rejected only from AwaitingValidation. A paid or shipped order can never be cancelled, and an order can only be shipped once it is paid.
