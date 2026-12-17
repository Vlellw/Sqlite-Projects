-- Index to speed up product searches by name
CREATE INDEX idx_products_name ON Products(product_name);

-- Index for faster filtering of products by category
CREATE INDEX idx_products_category ON Products(category);

-- Trigger for automatic updating of the employee's completed order counter
CREATE TRIGGER trg_update_worker_orders
AFTER UPDATE OF delivery_status ON Delivery
FOR EACH ROW
WHEN NEW.delivery_status = 'Delivered' AND OLD.delivery_status != 'Delivered'
BEGIN
    UPDATE Workers
    SET orders_processed = orders_processed + 1
    WHERE worker_id = NEW.worker_id;
END;

-- To sync the worker counters with the current database since test data was already inserted
UPDATE Workers
SET orders_processed = (
    SELECT COUNT(*) 
    FROM Delivery 
    WHERE Delivery.worker_id = Workers.worker_id 
      AND Delivery.delivery_status = 'Delivered'
);