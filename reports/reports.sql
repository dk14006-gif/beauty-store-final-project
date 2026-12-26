-- report Best sellers
WITH sales AS (
 SELECT c.name AS category, p.product_id, p.name AS product,
        SUM(i.quantity) AS units, SUM(i.quantity*i.unit_price) AS order_value
 FROM orders o JOIN order_items i USING(order_id)
 JOIN product_variants v USING(variant_id) JOIN products p USING(product_id)
 JOIN categories c USING(category_id)
 WHERE o.status <> 'cancelled'
 GROUP BY c.name,p.product_id,p.name HAVING SUM(i.quantity)>0
)
SELECT category, RANK() OVER (PARTITION BY category ORDER BY units DESC) AS position,
 product, units, order_value, ROUND(100*order_value/NULLIF(SUM(order_value) OVER (),0),2) AS share_pct, SUM(order_value) OVER (PARTITION BY category) AS category_total
FROM sales ORDER BY category,position,product;

-- report Category tree
WITH RECURSIVE tree AS (
 SELECT category_id AS root_id, category_id, ARRAY[category_id] AS path FROM categories
 UNION ALL
 SELECT t.root_id,c.category_id,t.path || c.category_id
 FROM tree t JOIN categories c ON c.parent_id=t.category_id
 WHERE NOT (c.category_id=ANY(t.path))
)
SELECT COALESCE(parent.name,'Top level') AS parent_category, c.name AS category,
 COUNT(p.product_id) AS active_products
FROM categories c LEFT JOIN categories parent ON parent.category_id=c.parent_id
JOIN tree t ON t.root_id=c.category_id
LEFT JOIN products p ON p.category_id=t.category_id AND p.is_active
GROUP BY parent.name,c.name,c.category_id ORDER BY parent_category,category;

-- report Brand prices
SELECT b.name AS brand,COUNT(DISTINCT p.product_id) AS products,
 MIN(v.price) AS lowest,ROUND(AVG(v.price),2) AS average,MAX(v.price) AS highest,
 ROUND(STDDEV(v.price),2) AS std_dev, ROUND(VARIANCE(v.price),2) AS variance, ROUND(CORR(v.price::float8,v.volume_ml::float8)::numeric,3) AS price_volume_corr,
 STRING_AGG(DISTINCT p.name, ', ' ORDER BY p.name) AS assortment
FROM products p RIGHT JOIN brands b ON p.brand_id=b.brand_id AND p.is_active
LEFT JOIN product_variants v ON v.product_id=p.product_id
GROUP BY b.brand_id,b.name ORDER BY brand;

-- report Order status
WITH months AS (SELECT DISTINCT date_trunc('month',order_date)::date AS month FROM orders),
states AS (SELECT unnest(ARRAY['pending','processing','shipped','delivered','cancelled']) AS state)
SELECT m.month,s.state, COUNT(o.order_id) AS orders,
 COUNT(*) FILTER(WHERE o.payment_method='cash') AS cash,
 COUNT(*) FILTER(WHERE o.payment_method='card') AS card,
 COUNT(*) FILTER(WHERE o.payment_method='online') AS online
FROM months m CROSS JOIN states s LEFT JOIN orders o
 ON date_trunc('month',o.order_date)::date=m.month AND o.status=s.state
GROUP BY m.month,s.state ORDER BY m.month DESC,s.state;

-- report Sales and reviews
WITH sold AS (SELECT DISTINCT v.product_id FROM order_items i JOIN orders o USING(order_id)
 JOIN product_variants v USING(variant_id) WHERE o.status <> 'cancelled'),
rated AS (SELECT DISTINCT product_id FROM reviews),
groupset AS (
 SELECT product_id,'Sold and reviewed' AS segment FROM (SELECT * FROM sold INTERSECT SELECT * FROM rated) a
 UNION ALL SELECT product_id,'Sold only' FROM (SELECT * FROM sold EXCEPT SELECT * FROM rated) b
 UNION ALL SELECT product_id,'Reviewed only' FROM (SELECT * FROM rated EXCEPT SELECT * FROM sold) c
 UNION ALL SELECT product_id,'Neither' FROM (SELECT product_id FROM products EXCEPT (SELECT * FROM sold UNION SELECT * FROM rated)) d
)
SELECT g.segment,p.name AS product,ROUND(AVG(r.rating),2) AS rating
FROM groupset g JOIN products p USING(product_id) LEFT JOIN reviews r USING(product_id)
GROUP BY g.segment,p.product_id,p.name ORDER BY segment,product;

-- report Stock audit
WITH stock AS (SELECT variant_id,SUM(quantity) AS units FROM inventory GROUP BY variant_id)
SELECT v.sku,v.price,s.units,
 CASE WHEN s.units IS NULL THEN 'Missing record' WHEN s.units=0 THEN 'Sold out'
 WHEN s.units BETWEEN 1 AND 10 THEN 'Reorder' ELSE 'Available' END AS status,
 CASE WHEN v.sku ~ '^BS-[0-9]{4}-[0-9]+$' THEN 'OK' ELSE 'Check SKU' END AS sku_format
FROM product_variants v FULL OUTER JOIN stock s USING(variant_id)
ORDER BY s.units NULLS FIRST,v.sku;
