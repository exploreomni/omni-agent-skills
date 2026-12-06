-- Source values for the "Ecommerce Overview" dashboard in ecommerce_lookml_project.zip.
-- Each query is what the source dashboard's KPI row computes, written by hand from the
-- LookML (order_items.total_revenue, order_count, average_order_value), so its result
-- stands in for the number Looker shows. Run against the same warehouse the import reads.

-- State 1: the dashboard as it opens (no Created Date or Country value).
SELECT
  SUM(oi.sale_price)                                              AS total_revenue,
  COUNT(DISTINCT oi.order_id)                                     AS order_count,
  1.0 * SUM(oi.sale_price) / NULLIF(COUNT(DISTINCT oi.order_id), 0) AS average_order_value
FROM public.order_items oi;

-- State 2: the Country filter set to the country with the most customers.
-- The first column names that country; set the Omni filter to the same value.
SELECT
  u.country                                                       AS country,
  SUM(oi.sale_price)                                              AS total_revenue,
  COUNT(DISTINCT oi.order_id)                                     AS order_count,
  1.0 * SUM(oi.sale_price) / NULLIF(COUNT(DISTINCT oi.order_id), 0) AS average_order_value
FROM public.order_items oi
LEFT JOIN public.users u ON oi.user_id = u.id
WHERE u.country = (SELECT country FROM public.users GROUP BY country ORDER BY COUNT(*) DESC LIMIT 1)
GROUP BY u.country;
