// RULE-1's operations: each case starts a new order (Order.NewDraft) and calls its status methods in order. The trace
// is the order's status after every call, the way the model's `step` reports it; a call that throws
// OrderingDomainException ends the trace with "throws", as the model's `run` stops at `none`. `final` is the status the
// order holds when the case ends, read after the throw too, so a method that writes the status and then throws
// disagrees with the model, whose throwing step leaves the status unchanged. Every operation is read before any runs,
// as the model parses the whole case first: an unknown operation anywhere makes the case an error.
using System.Text.Json.Nodes;
using eShop.Ordering.Domain.AggregatesModel.OrderAggregate;
using eShop.Ordering.Domain.Exceptions;

public static class Ops
{
    public static JsonNode Run(JsonArray ops)
    {
        var calls = ops.Select(Operation).ToList();
        var order = Order.NewDraft();
        var initial = order.OrderStatus.ToString();
        var trace = new JsonArray();
        foreach (var call in calls)
        {
            try
            {
                call(order);
            }
            catch (OrderingDomainException)
            {
                trace.Add("throws");
                break;
            }
            trace.Add(order.OrderStatus.ToString());
        }
        return new JsonObject { ["initial"] = initial, ["trace"] = trace, ["final"] = order.OrderStatus.ToString() };
    }

    static Action<Order> Operation(JsonNode node)
    {
        var name = node?["op"]?.GetValue<string>();
        var args = node?["args"]?.AsArray();
        return name switch
        {
            "setAwaitingValidation" => order => order.SetAwaitingValidationStatus(),
            "setStockConfirmed" => order => order.SetStockConfirmedStatus(),
            "setPaid" => order => order.SetPaidStatus(),
            "setShipped" => order => order.SetShippedStatus(),
            "setCancelled" => order => order.SetCancelledStatus(),
            "setCancelledWhenStockIsRejected" => order => order.SetCancelledStatusWhenStockIsRejected(args?[0]?.GetValue<string>()),
            _ => throw new UnknownOperation(name ?? "(missing op)"),
        };
    }
}
