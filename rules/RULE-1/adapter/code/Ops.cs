// RULE-1's operations: one case runs on a new order (Order.NewDraft) through Order's own status methods, in order.
// The answer matches lean/Main.lean: the status after each call, and whether a call threw OrderingDomainException
// (a throwing call ends the case, as Rule.run stops at `none`). Every operation is read before any runs, as the model
// parses the whole case first: an unknown operation anywhere makes the case an error, even after a throwing call.
using System.Text.Json.Nodes;
using eShop.Ordering.Domain.AggregatesModel.OrderAggregate;
using eShop.Ordering.Domain.Exceptions;

public static class Ops
{
    public static JsonNode Run(JsonArray ops)
    {
        var calls = ops.Select(Read).ToList();
        var order = Order.NewDraft();
        var trace = new JsonArray();
        var threw = false;
        foreach (var call in calls)
        {
            try
            {
                call(order);
            }
            catch (OrderingDomainException)
            {
                threw = true;
                break;
            }
            trace.Add(order.OrderStatus.ToString());
        }
        return new JsonObject
        {
            ["trace"] = trace,
            ["threw"] = threw,
            ["status"] = threw ? null : order.OrderStatus.ToString(),
        };
    }

    static Action<Order> Read(JsonNode node)
    {
        var op = node?["op"]?.GetValue<string>();
        var args = node?["args"]?.AsArray() ?? new JsonArray();
        return op switch
        {
            "setAwaitingValidation" => order => order.SetAwaitingValidationStatus(),
            "setStockConfirmed" => order => order.SetStockConfirmedStatus(),
            "setPaid" => order => order.SetPaidStatus(),
            "setShipped" => order => order.SetShippedStatus(),
            "setCancelled" => order => order.SetCancelledStatus(),
            "setCancelledWhenStockIsRejected" => RejectStock(args.Count > 0 ? args[0]?.GetValue<string>() : null),
            _ => throw new UnknownOperation(op ?? "(none)"),
        };
    }

    static Action<Order> RejectStock(string rejectedProductNames) =>
        order => order.SetCancelledStatusWhenStockIsRejected(rejectedProductNames);
}
