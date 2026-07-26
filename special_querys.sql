-- 1) How will you find the total order count for each customer?

SELECT u.name, COUNT(o.order_id) AS total_order
FROM users u
LEFT JOIN orders o
ON u.user_id = o.user_id
GROUP BY u.name;

-- 2) What is the total number of products and their average price in the store
select product_name,price,
       count(product_id) over() total_products,
	   count(product_id) over (partition by product_id),
       avg(price) over() from products;
	-- OR
SELECT COUNT(Product_ID) AS TotalProducts, AVG(Price) AS AveragePrice FROM Products;


-- 3)Create a simple View that shows only 'Out of Stock' products (stock = 0).
create view all_stock as
select  product_id,stock_quantity, product_name from products
where stock_quantity = 0;

select * from all_stock;

-- 4)Create a procedure that lists all 'shipining' orders immediately when executed.

DELIMITER //

CREATE PROCEDURE orders()
BEGIN
    SELECT *
    FROM shipments
    WHERE ShipmentStatus = 'Shipped';
END //

DELIMITER ;
    
call orders();

-- 5)Write a basic CTE to select all orders whose status is 'Shipped'
WITH orders_ship AS (
    SELECT *
    FROM shipments
    WHERE shipmentstatus = 'Shipped'
)
SELECT *
FROM orders_ship;
 
 
-- 6) Get the list of categories that have more than 5 products.
select category, count(stock_quantity) 
from products
group by category
having count(stock_quantity) >5;

-- 7)How much total revenue was generated monthly for each year?
select year(o.order_date)as o_year,month(o.order_date) as month_name,sum(p.amount)
from payments p	
join orders o 
on p.user_id = o.user_id																									
where payment_status = 'success'
group by year(o.order_date), month(o.order_date)
order by o_year,month_name ;

-- 8)Create a complex View that joins Customers and Orders to show customer billing info
create view cust_with_ord as 
select u.user_id, u.name,u.email, u.city,o.order_id, o.order_date,o.status 
from users u
left join orders o
on u.user_id = o.user_id;

select * from cust_with_ord 

-- 9)Create a Parameterized procedure that takes a category ID as input and returns all products in it
delimiter //
create procedure category( in c_category varchar(50))
begin
select * from products
where category = c_category;
end;
delimiter ;

CALL category('Electronics');
   
   
-- 10) Use a CTE to filter customers whose average order value (AOV) is above 5,000.
with aov as (
select o.user_id, avg(p.amount) as avg from orders o 
join payments p
on o.user_id = p.user_id
where p.payment_status = 'success' and o.status = 'delivered'
group by user_id
)
select * from aov
where avg >= 5000;

