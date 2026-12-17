# E-commerce database in SQLite

**LUT University · Database course project · SQL and SQLite**

I built this database to model how an online shop keeps track of products, customers and deliveries. I had already used SQLite in a Python application. In this project, I worked on the database itself, from deciding how to connect the tables to writing queries that answer questions about the shop.

One question ties several parts of the project together. **How many orders did each worker deliver in March, including workers who delivered none?** I used a join to calculate the answer from delivery records and a trigger to maintain a separate running total. The difference between those two counts is a useful way to explore the database.

[Run the project](#run-the-project) · [Database design](#database-design) · [Five reports](#five-reports) · [Test the trigger](#test-the-trigger) · [What I would change](#what-i-would-change)

## Run the project

The project contains eight tables, 80 sample rows, two product indexes, one trigger and five reporting queries. All four source files are SQL scripts. You can run them with the SQLite command-line shell or a graphical SQLite client.

> [!WARNING]
> Use a new database for this project. Both setup scripts drop and recreate the eight project tables. Running either one again replaces any changes you have made to those tables.

### Recommended setup

Open a terminal in the directory containing the SQL files. Start SQLite with a new database file.

```sh
sqlite3 shop-demo.db
```

At the SQLite prompt, run these commands in order.

```text
.bail on
.headers on
.mode column
.read project_creating_bd.sql
.read project_creating_indices_and_triggers.sql
.read project_creating_queries.sql
```

The first script builds and populates the database. The second creates the indexes and trigger, then counts deliveries that were already complete when the data was loaded. The third prints five result sets with **1, 1, 10, 3 and 4 rows**, respectively.

To repeat the reports, run only the last `.read` command. Use `.quit` to leave the shell.

If you use a graphical client, create a blank SQLite database and execute the three files as scripts in the same order. The commands beginning with a dot belong to the SQLite shell. Leave them out of the SQL editor.

### Files and execution order

| File | Purpose | When to run |
| --- | --- | --- |
| [project_creating_bd.sql](./project_creating_bd.sql) | Enables foreign keys, creates the schema and inserts ten rows per table | First, on a fresh database |
| [project_creating_indices_and_triggers.sql](./project_creating_indices_and_triggers.sql) | Creates two indexes and a trigger, then initialises worker totals | Once after loading the sample data |
| [project_creating_queries.sql](./project_creating_queries.sql) | Runs five read-only reports | Whenever you want to inspect the data |
| [project_final.sql](./project_final.sql) | Combines the schema, indexes, trigger, sample rows and reports | An alternative to the three steps above |

### Using the combined script

For a quick look at the reports, open a separate blank database and run `.read project_final.sql` in the SQLite shell. Both setup paths return the same five reports. They differ in how they initialise `Workers.orders_processed`.

The combined script inserts six deliveries with the status `Delivered`. The trigger responds to updates, so those inserts leave the stored total at zero. The separate scripts include a one-time calculation that sets the total to six. If you have already used the combined script, run the [recount](#recalculate-worker-totals) below. Running the entire index script again would try to create objects that already exist.

### Check the installation

The setup script enables foreign keys for its connection. When reopening the database, enable them again before starting a transaction.

```sql
PRAGMA foreign_keys = ON;
PRAGMA foreign_keys;
PRAGMA foreign_key_check;
PRAGMA integrity_check;
```

The first check should return `1`. The foreign key check should return no rows, and the integrity check should return `ok`.

```sql
SELECT
    (SELECT COUNT(*) FROM Orders) AS orders,
    (SELECT COUNT(*) FROM Delivery
     WHERE delivery_status = 'Delivered') AS delivered,
    (SELECT SUM(orders_processed) FROM Workers) AS worker_total;
```

| Setup | orders | delivered | worker_total |
| --- | ---: | ---: | ---: |
| Separate scripts | 10 | 6 | 6 |
| Combined script before recount | 10 | 6 | 0 |

## Database design

I kept the shopping basket separate from confirmed orders. A client can change the quantity of a product in their basket without changing their order history. Once an order has a delivery record, the shop can track shipping progress separately from the order status.

### Relationships

The diagram follows the foreign keys in the schema. A circle at the parent end means that the reference can be empty. For example, a product can stay in the catalogue after its supplier has been removed.

```mermaid
erDiagram
    Suppliers |o..o{ Products : supplies
    Clients |o..o{ Orders : places
    Products |o..o{ Orders : appears_in
    Orders |o..o| Delivery : has
    Workers |o..o{ Delivery : handles
    Clients |o--o{ Basket : owns
    Products |o--o{ Basket : appears_in
    Clients |o..o{ Reviews : writes
    Products |o..o{ Reviews : receives
```

### Table guide

| Table | What one row represents | Key and important fields |
| --- | --- | --- |
| `Clients` | A customer account | `client_id`, first and last names, unique email, phone and registration date |
| `Suppliers` | A company supplying products | `supplier_id`, unique company name, contact person, phone and country |
| `Products` | A catalogue item | `product_id`, supplier, name, category, price and stock quantity |
| `Basket` | A product and quantity in one client's basket | Composite primary key on `(client_id, product_id)` |
| `Orders` | A purchase of one product type in a specified quantity | `order_id`, client, product, quantity, order status and date |
| `Reviews` | A customer's rating and optional comment | `review_id`, client, product, rating, comment and review date |
| `Workers` | A staff member who can handle deliveries | `worker_id`, unique personnel number, name, base salary, processed orders and hire date |
| `Delivery` | The shipping record for an order | `delivery_id`, unique order reference, worker, status, shipping date and delivery date |

Seven tables use an auto-incrementing integer primary key. In `Basket`, the client and product IDs together identify an entry. For a given pair of non-null IDs, adding another unit means increasing the quantity in the existing row.

### What the database enforces

- **Prices and quantities.** A product needs a positive price, and an order needs a positive quantity. Stock, salaries and processed-order counts cannot be negative.
- **Reviews.** A rating is required and must be between 1 and 5. The comment is optional.
- **Delivery records.** The unique constraint on `Delivery.order_id` allows at most one delivery record per order. An order can exist before a delivery is assigned.
- **Status values.** Orders default to `Pending` and also accept `Shipped`, `Delivered` and `Cancelled`. Deliveries default to `In Transit` and also accept `Out for Delivery`, `Delivered` and `Failed`.

The status checks restrict the labels that can be stored. They do not enforce a sequence of events. In the sample data, order 10 is still marked `Pending` while its delivery is already `Out for Delivery`. Updating one field leaves the other unchanged.

Some columns have a default and a `CHECK` constraint but allow an explicit `NULL`. For example, omitting `stock_quantity` gives a stock count of zero, while explicitly inserting `NULL` leaves the count unknown.

### What happens when a record is deleted?

All foreign keys use `ON UPDATE CASCADE`, so a change to a referenced ID propagates to related rows. The deletion rules depend on what the related data represents.

| Deleted record | Rule | Effect |
| --- | --- | --- |
| Supplier | `SET NULL` | Products remain in the catalogue with no supplier assigned. |
| Worker | `SET NULL` | Delivery history remains available without the worker reference. |
| Client or product with existing orders | `RESTRICT` | The database blocks the deletion to preserve order history. |
| Client or product whose deletion is allowed | `CASCADE` | Related basket entries and reviews are removed. |
| Order | `CASCADE` | The associated delivery record is removed. |

### Product indexes

I added `idx_products_name` for searches by product name and `idx_products_category` for category filters such as the one in the first report. To see which access path SQLite chooses, run the following query.

```sql
EXPLAIN QUERY PLAN
SELECT product_id, product_name, price
FROM Products
WHERE category = 'Electronics';
```

Look for `idx_products_category` in the plan. With only ten products, a table scan is also a reasonable choice. This example shows how to inspect a plan. The sample is too small to draw conclusions about performance at scale.

## Five reports

The [query file](./project_creating_queries.sql) contains all five statements in the order below. The results here use the original sample data, with selected columns shown for readability.

### 1. Which electronics have an average rating above 4.5?

I joined products to reviews, used `WHERE` to select electronics and grouped the remaining rows by product. The `HAVING` clause applies the threshold to each group's average before rounding it for display.

| Product ID | Product | Price | Average rating |
| ---: | --- | ---: | ---: |
| 1 | Laptop Pro 15 | 1200.00 | 5.00 |

A product with an average of exactly 4.5 falls outside the result. Products without reviews are also excluded by the inner join.

### 2. What has a particular customer ordered?

The query looks up `anna.smith@example.com` and joins `Clients`, `Orders`, `Products` and `Delivery`. It shows the most recent order first.

| Order | Product | Quantity | Order status | Delivery status | Ordered at |
| ---: | --- | ---: | --- | --- | --- |
| 2 | Wireless Mouse | 2 | Delivered | Delivered | 2026-03-06 11:15:00 |

The inner join to `Delivery` means a newly placed order will only appear once it has a delivery record. For a complete purchase history, I would change that join to a `LEFT JOIN`.

### 3. How many deliveries did each worker complete in March 2026?

This query starts with every worker and filters deliveries inside the join. The date is fixed to March 2026 so the report gives the same answer whenever it runs.

```sql
SELECT
    w.worker_id,
    w.first_name,
    w.last_name,
    COUNT(d.delivery_id) AS orders_processed_this_month
FROM Workers w
LEFT JOIN Delivery d ON w.worker_id = d.worker_id
    AND d.delivery_status = 'Delivered'
    AND d.delivery_date LIKE '2026-03%'
GROUP BY w.worker_id, w.first_name, w.last_name
ORDER BY orders_processed_this_month DESC;
```

| Worker | Completed deliveries |
| --- | ---: |
| James Wilson | 2 |
| Mary Johnson | 2 |
| Robert Miller | 2 |
| Each of the other seven workers | 0 |

The query returns ten individual rows. Moving the delivery filters into `WHERE` would remove the seven workers without matches. Using `COUNT(d.delivery_id)` counts only matching deliveries. With `COUNT(*)`, each unmatched worker would get a count of one.

This report calculates its values directly from dated delivery records. It remains accurate even if the running counter in `Workers` falls out of sync.

### 4. Which products need restocking, and who supplies them?

The stock report lists products with fewer than ten units, starting with the lowest stock. It also retrieves each supplier's phone number.

| Product | Units left | Supplier |
| --- | ---: | --- |
| Gaming Desk | 3 | Americas Wholesale |
| Smartphone X | 5 | TechSupply Corp |
| Mechanical Keyboard | 8 | Global Trade Ltd |

The query requires a matching supplier. If a supplier is deleted, the product stays in the catalogue but drops out of this report. A left join would make unassigned products visible to the person handling restocking.

### 5. Which completed deliveries took longer than 24 hours?

The query subtracts two timestamps using `julianday()`. The difference is measured in days, so multiplying by 24 gives hours. The filter uses the unrounded difference and the output shows one decimal place.

| Delivery | Order | Worker | Hours |
| ---: | ---: | --- | ---: |
| 7 | 8 | Mary Johnson | 43.0 |
| 2 | 2 | Mary Johnson | 27.5 |
| 5 | 6 | James Wilson | 26.8 |
| 1 | 1 | James Wilson | 26.0 |

Four of the six completed deliveries took longer than a day. The longest left at 15:00 on 16 March and arrived at 10:00 on 18 March, a total of 43 hours. The calculation measures time from shipment to delivery, excluding the time spent preparing the order.

## Test the trigger

The trigger `trg_update_worker_orders` runs after an update to `Delivery.delivery_status`. It adds one to the assigned worker's counter when the previous status was a non-null value other than `Delivered` and the new status is `Delivered`.

Delivery 4 starts out in transit and belongs to Patricia Davis. Run this example on the original sample data in a single connection. The rollback restores both the delivery and the worker's counter.

```sql
BEGIN;

SELECT orders_processed FROM Workers WHERE worker_id = 4;

UPDATE Delivery
SET delivery_status = 'Delivered',
    delivery_date = '2026-03-11 12:00:00'
WHERE delivery_id = 4;

SELECT orders_processed FROM Workers WHERE worker_id = 4;

UPDATE Delivery
SET delivery_status = 'Delivered'
WHERE delivery_id = 4;

SELECT orders_processed FROM Workers WHERE worker_id = 4;

ROLLBACK;

SELECT orders_processed FROM Workers WHERE worker_id = 4;
```

The expected sequence is **0 → 1 → 1 → 0**. Marking the same delivery as delivered a second time leaves the counter at one because the previous status was already `Delivered`.

### Recalculate worker totals

The trigger handles a specific change of status. It misses deliveries inserted as complete and does not subtract from the total if someone deletes, reassigns or reopens a completed delivery. Reopening and completing the same delivery can therefore count it twice.

The following statement comes from the separate trigger script. It replaces each worker's counter with the current number of completed deliveries assigned to them, across all dates.

```sql
UPDATE Workers
SET orders_processed = (
    SELECT COUNT(*)
    FROM Delivery
    WHERE Delivery.worker_id = Workers.worker_id
      AND Delivery.delivery_status = 'Delivered'
);
```

The subquery refers to the worker in the outer update. That gives each worker an individual count, including zero for workers with no completed deliveries.

To find any remaining differences, compare each stored value with the corresponding delivery count. An empty result means they agree.

```sql
SELECT w.worker_id,
       w.orders_processed AS stored_total,
       COUNT(d.delivery_id) AS actual_total
FROM Workers AS w
LEFT JOIN Delivery AS d
  ON d.worker_id = w.worker_id
 AND d.delivery_status = 'Delivered'
GROUP BY w.worker_id, w.orders_processed
HAVING w.orders_processed IS NOT COUNT(d.delivery_id);
```

## What I would change

The first change I would make is to support several products in a single order. The current model handles two wireless mice in one order, but buying a mouse and a keyboard requires two separate orders. I would keep the customer, date and status in `Orders` and move each product, quantity and purchase price into an `OrderItems` table. Saving the price at checkout would also preserve the original order value when catalogue prices change.

I would then make three smaller changes.

- **Stock updates.** Check availability and reduce stock in the same transaction that records the purchase. At the moment, entering an order leaves stock unchanged.
- **Worker totals.** Calculate totals in a view so that corrections and reassignments appear immediately. I would keep the trigger example separately to demonstrate how status changes work.
- **Money.** Store prices and salaries in integer minor units, such as cents, to avoid rounding errors in financial calculations.

## SQLite references

- [Command-line shell](https://www.sqlite.org/cli.html) — running SQL files and formatting results.
- [Foreign key support](https://www.sqlite.org/foreignkeys.html) — enabling enforcement and choosing deletion rules.
- [CREATE TRIGGER](https://www.sqlite.org/lang_createtrigger.html) — update events and the use of `OLD` and `NEW`.
- [Date and time functions](https://www.sqlite.org/lang_datefunc.html) — calculating elapsed time with `julianday()`.
