using EF11.LinqTranslations;
using EF11.LinqTranslations.Entities;
using Microsoft.EntityFrameworkCore;

// EF Core 11 - Translate more LINQ and generate leaner SQL.
// Introduced: Preview 2 (MaxBy/MinBy); Preview 3 (join
// pruning); Preview 5 (cleaner SQL);
// Preview 6 (FullJoin); Preview 7 (GroupBy enhancements).
//
// EF Core 11 adds relational FullJoin translation, expands
// GroupBy, and translates
// MaxBy/MinBy. The query pipeline also prunes redundant joins,
// ordering keys and no-op casts,
// so the generated SQL is noticeably leaner.
//
// Source:
// https://learn.microsoft.com/en-us/ef/core/what-is-new/ef-core-11.0/whatsnew#linq-and-sql-translation
//
// This demo only prints the translated SQL via ToQueryString(),
// so it never opens a connection.

using var dbContext = new MyDbContext();

Show("FullJoin - both sides are kept, new in Preview 6",
    dbContext.Customers
        .FullJoin(
            dbContext.Orders,
            customer => customer.Id,
            order => order.CustomerId,
            // FullJoin keeps unmatched rows on both sides, so
            // either element can be null.
            (customer, order) => new
            {
                CustomerName = customer != null ? customer.Name : null,
                OrderTotal = order != null ? (decimal?)order.Total : null,
            })
        .ToQueryString());

Show("MaxBy / MinBy now translate to SQL",
    dbContext.Customers
        .Select(c => new
        {
            c.Name,
            BiggestOrder = c.Orders.MaxBy(o => o.Total)!.Total,
            FirstOrder = c.Orders.MinBy(o => o.PlacedOn)!.PlacedOn,
        })
        .ToQueryString());

// "Expanded" means EF11 can translate more LINQ query shapes involving
// GroupBy; it is not a new operator or a change to how grouping works.
// Improvements include:
// - Composing navigation access and joins after selecting a top result
//   per group, e.g. the latest order per customer, then its Customer.
// - Aggregating reference-navigation values with joins before grouping,
//   rather than correlated subqueries.
// - Correctly materializing left-joined anonymous types / DTOs through
//   joins and grouping, including cases where the joined row is absent.
//
// The query below is a basic illustration, not an EF11-only query shape:
// group orders by the customer's country AND the order's calendar year,
// then return one summary row per country/year pair. Count, Sum and Max
// become SQL aggregates, and sorting by Revenue becomes ORDER BY SUM(...).
// Customer.Country requires a join to Customers; PlacedOn.Year becomes
// a database year expression. Aggregation happens in the database, not
// by loading all orders and grouping them in application memory.
// Here ToQueryString() only prints that SQL; it does not execute it.
Show("Expanded GroupBy support",
    dbContext.Orders
        .GroupBy(o => new { o.Customer.Country, Year = o.PlacedOn.Year })
        .Select(g => new
        {
            g.Key.Country,
            g.Key.Year,
            Orders = g.Count(),
            Revenue = g.Sum(o => o.Total),
            Largest = g.Max(o => o.Total),
        })
        .OrderByDescending(x => x.Revenue)
        .ToQueryString());

Show("Join pruning - the Customer join is not needed and disappears",
    dbContext.Orders
        .Where(o => o.Total > 100m)
        .Select(o => new { o.Id, o.CustomerId })
        .ToQueryString());

Show("No-op casts are removed",
    dbContext.Orders
        .Where(o => (decimal)o.Total > 10m)
        .Select(o => (int)o.Id)
        .ToQueryString());

static void Show(string title, string sql)
{
    Console.WriteLine($"== {title} ==");
    Console.WriteLine(sql);
    Console.WriteLine();
}
