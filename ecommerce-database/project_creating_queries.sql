-- Query 1
SELECT 
    p.product_id, 
    p.product_name, 
    p.category, 
    p.price,
    ROUND(AVG(r.rating), 2) AS average_rating
FROM Products p
JOIN Reviews r ON p.product_id = r.product_id
WHERE p.category = 'Electronics'
GROUP BY p.product_id, p.product_name, p.category, p.price
HAVING AVG(r.rating) > 4.5;

-- Query 2
SELECT 
    o.order_id, 
    p.product_name, 
    o.quantity, 
    o.order_status, 
    d.delivery_status, 
    o.order_date
FROM Orders o
JOIN Products p ON o.product_id = p.product_id
JOIN Delivery d ON o.order_id = d.order_id
JOIN Clients c ON o.client_id = c.client_id
WHERE c.email = 'anna.smith@example.com'
ORDER BY o.order_date DESC;

-- Query 3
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

-- Query 4
SELECT 
    p.product_id, 
    p.product_name, 
    p.stock_quantity, 
    s.company_name AS supplier_name, 
    s.phone AS supplier_phone
FROM Products p
JOIN Suppliers s ON p.supplier_id = s.supplier_id
WHERE p.stock_quantity < 10
ORDER BY p.stock_quantity ASC;

-- Query 5
SELECT 
    d.delivery_id, 
    d.order_id, 
    w.first_name || ' ' || w.last_name AS worker_name,
    d.shipping_date, 
    d.delivery_date,
    ROUND((julianday(d.delivery_date) - julianday(d.shipping_date)) * 24, 1) AS duration_hours
FROM Delivery d
JOIN Workers w ON d.worker_id = w.worker_id
JOIN Orders o ON d.order_id = o.order_id
WHERE d.delivery_status = 'Delivered' 
  AND (julianday(d.delivery_date) - julianday(d.shipping_date)) > 1.0
ORDER BY duration_hours DESC;