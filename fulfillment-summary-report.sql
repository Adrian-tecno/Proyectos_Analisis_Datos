SELECT
  Warehouse.warehouse_id,
  CONCAT(Warehouse.state, ': ', Warehouse.warehouse_alias) AS warehouse_name,
  COUNT(Orders.order_id) AS number_of_orders,
  (SELECT COUNT(*) FROM `mi-primer-proyectobq.warehouse_orders.orders `)
    AS total_orders,
  CASE
    WHEN
      COUNT(Orders.order_id)
        / (SELECT COUNT(*) FROM `mi-primer-proyectobq.warehouse_orders.orders `)
      <= 0.20
      THEN 'Fulfilled 0-20% of Orders'
    WHEN
      COUNT(Orders.order_id)
          / (
            SELECT COUNT(*) FROM `mi-primer-proyectobq.warehouse_orders.orders `
          )
        > 0.20
      AND COUNT(Orders.order_id)
        / (SELECT COUNT(*) FROM `mi-primer-proyectobq.warehouse_orders.orders `)
        <= 0.60
      THEN 'Fulfilled 21-60% of Orders'
    ELSE 'Fulfilled more than 60% of Orders'
    END
    AS fulfillment_summary
FROM `mi-primer-proyectobq.warehouse_orders.warehouse ` AS Warehouse
LEFT JOIN `mi-primer-proyectobq.warehouse_orders.orders ` AS Orders
  ON Orders.warehouse_id = Warehouse.warehouse_id
GROUP BY Warehouse.warehouse_id, warehouse_name
HAVING COUNT(Orders.order_id) > 0



WITH TotalOrders AS (
    SELECT COUNT(*) as grand_total 
    FROM `mi-primer-proyectobq.warehouse_orders.orders `
),
WarehouseMetrics AS (
    SELECT 
        w.warehouse_id,
        CONCAT(w.state, ': ', w.warehouse_alias) AS warehouse_name,
        COUNT(o.order_id) AS number_of_orders,
        ANY_VALUE(t.grand_total) AS total_orders
    FROM `mi-primer-proyectobq.warehouse_orders.warehouse ` AS w
    INNER JOIN `mi-primer-proyectobq.warehouse_orders.orders ` AS o 
        ON o.warehouse_id = w.warehouse_id
    CROSS JOIN TotalOrders AS t
    GROUP BY w.warehouse_id, warehouse_name
)
SELECT 
    *,
    CASE 
        WHEN number_of_orders / total_orders <= 0.20 THEN 'Fulfilled 0-20%'
        WHEN number_of_orders / total_orders <= 0.60 THEN 'Fulfilled 21-60%'
        ELSE 'Fulfilled > 60%'
    END AS fulfillment_summary
FROM WarehouseMetrics;