-- pgAdmin. Run as a complete script in a disposable demo database.
-- Everything below uses a temporary copy and ends with a rollback.
BEGIN ISOLATION LEVEL REPEATABLE READ;
CREATE TEMP TABLE stock_trial (
 id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 sku text UNIQUE NOT NULL, units integer NOT NULL CHECK(units >= 0)
) ON COMMIT DROP;
INSERT INTO stock_trial(sku,units)
SELECT v.sku,SUM(i.quantity)::int FROM inventory i
JOIN product_variants v USING(variant_id) GROUP BY v.sku;
CREATE INDEX ON stock_trial(units);
SAVEPOINT before_order;
UPDATE stock_trial SET units=units-1 WHERE id=1 AND units>0 RETURNING sku,units;
ROLLBACK TO SAVEPOINT before_order;
SELECT sku,units AS restored FROM stock_trial WHERE id=1;
-- Convert the price range columns into rows.
WITH ranges AS (SELECT product_id,MIN(price) AS low,MAX(price) AS high
 FROM product_variants GROUP BY product_id)
SELECT product_id,'low' AS bound,low AS price FROM ranges
UNION ALL SELECT product_id,'high',high FROM ranges ORDER BY 1,2;
SELECT product_id,ARRAY_AGG(price ORDER BY price) AS prices
FROM product_variants GROUP BY product_id ORDER BY product_id;
SELECT pid,pg_blocking_pids(pid) AS blockers FROM pg_stat_activity
WHERE datname=current_database() AND cardinality(pg_blocking_pids(pid))>0;
ROLLBACK;
