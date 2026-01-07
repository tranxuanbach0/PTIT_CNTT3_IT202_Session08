create database session8;
use session8;

create table customers (
	customer_id int primary key auto_increment ,
    customer_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(10) not null unique
);

create table categories (
	category_id int primary key auto_increment,
    category_name varchar(100) not null unique
);

create table products (
	product_id int primary key auto_increment,
    product_name varchar(255) not null unique,
    price decimal (10,2) not null check(price >0),
    category_id int not null,
    foreign key (category_id) references categories(category_id)
);

create table orders (
	order_id int primary key auto_increment,
    customer_id int not null,
    order_date datetime default current_timestamp,
    status enum('Pending','Completed','Cancel') default 'Pending',
    foreign key (customer_id) references customers(customer_id)
);

create table order_items (
	order_item_id int auto_increment,
    order_id int not null ,
    product_id int not null,
    quantity int not null check (quantity>0),
    primary key (order_item_id),
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references Products(product_id)
);

insert into categories (category_name)
values
    ('Điện thoại'),
    ('Laptop'),
    ('Tai nghe'),
    ('Chuột & Bàn phím'),
    ('Màn hình'),
    ('Phụ kiện khác');

insert into products (product_name, price, category_id)
values
    ('iPhone', 35000000.00, 1),
    ('Samsung Galaxy', 32000000.00, 1),
    ('MacBook', 55000000.00, 2),
    ('Dell XPS', 38000000.00, 2),
    ('Sony WH', 8500000.00, 3),
    ('AirPods', 6500000.00, 3),
    ('Logitech MX', 2800000.00, 4),
    ('Keychron K8', 2500000.00, 4);

insert into customers (customer_name, email, phone)
values
    ('VH', 'vh@gmail.com', '0901234561'),
    ('Tttt', 'tttt@yahoo.com', '0912345678'),
    ('vd', 'vd@gmail.com', '0923456789'),
    ('Cct', 'cct@hotmail.com', '0934567890'),
    ('Tat', 'tat@gmail.com', '0945678901'),
    ('Hh', 'Hh@gmail.com', '0956789012');

insert into orders (customer_id, order_date, status)
values
    (1, '2025-01-10 08:30:00', 'Completed'),
    (2, '2025-01-11 14:20:00', 'Completed'),
    (3, '2025-01-12 09:15:00', 'Pending'),
    (1, '2025-01-13 16:45:00', 'Completed'),
    (4, '2025-01-14 11:00:00', 'Completed'),
    (5, '2025-01-15 13:30:00', 'Cancel'),
    (2, '2025-01-16 10:10:00', 'Completed'),
    (6, '2025-01-17 15:55:00', 'Pending'),
    (1, '2025-01-18 12:40:00', 'Completed'),
    (3, '2025-01-19 09:25:00', 'Completed');

insert into order_items (order_id, product_id, quantity)
values
    (1, 1, 1), (1, 5, 2),
    (2, 2, 1), (2, 3, 1),
    (3, 4, 1),
    (4, 3, 1), (4, 7, 1),
    (5, 6, 3),
    (7, 1, 1), (7, 8, 1),
    (9, 5, 1),
    (10, 2, 1), (10, 4, 2);

select * from categories;

select * from orders 
where status ='completed';

select * from products 
order by price desc;

select * from products 
order by price desc
limit 5 offset 2;

-- Lấy danh sách sản phẩm kèm tên danh mục
select products.*,categories.category_name from products 
inner join categories on categories.category_id = products.category_id;
-- Lấy danh sách đơn hàng gồm:
select orders.order_id, orders.order_date,customers.customer_name,orders.status
from orders 
inner join customers on customers.customer_id=orders.customer_id;
-- Tính tổng số lượng sản phẩm trong từng đơn hàng
select order_id ,sum(quantity) as total_quantity
from order_items
group by order_id;
-- Thống kê số đơn hàng của mỗi khách hàng
select customers.customer_id ,customers.customer_name,count(order_id) 
from customers
left join orders on customers.customer_id=orders.customer_id
group by customers.customer_id ,customers.customer_name;
-- Lấy danh sách khách hàng có tổng số đơn hàng ≥ 2
select customers.customer_id ,customer_name,count(order_id) as total_order
from customers
left join orders on customers.customer_id=orders.customer_id
group by customers.customer_id,customers.customer_name
having count(order_id)>2;
-- Thống kê giá trung bình, thấp nhất và cao nhất của sản phẩm theo danh mục
select categories.category_id,categories.category_name, avg(products.price) as TrungBinh,min(products.price) as ThapNhat,max(products.price) as LonNhat
from categories 
inner join products on categories.category_id=products.category_id
group by categories.category_id,categories.category_name;
-- Lấy danh sách sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm
select * from products 
where price >
	(select avg(price) from products);
    
-- Lấy danh sách khách hàng đã từng đặt ít nhất một đơn hàng
select * from customers
where customer_id in (select distinct customer_id from orders);

-- Lấy đơn hàng có tổng số lượng sản phẩm lớn nhất
select orders.order_id,orders.order_date,orders.status
from orders
inner join order_items on orders.order_id=order_items.order_id
group by orders.order_id,orders.order_date,orders.status
having sum(order_items.quantity) =(
	select max(total_quantity)
	from (
		select sum(quantity) as total_quantity
        from order_items
        group by order_id
	)t
);

-- Lấy tên khách hàng đã mua sản phẩm thuộc danh mục có giá trung bình cao nhất
select distinct customers.customer_name
from customers
-- danh mục , đơn hàng , chi tiết đơn hàng, sản phẩm 
where customers.customer_id in(
	select orders.customer_id
    from orders 
		inner join order_items on order_items.order_id = orders.order_id
        inner join products on products.product_id= order_items.product_id
	where products.category_id =(
		select category_id
        from(
			select category_id,avg(price) as avg_price
            from products 
            group by category_id
            order by avg_price desc
            limit 1
			)as top_cat
    )
);

-- Từ bảng tạm (subquery), thống kê tổng số lượng sản phẩm đã mua của từng khách hàng
select cu.customer_name, temp.tong_sl_mua
from customers cu
         join (
    select o.customer_id, sum(oi.quantity) as tong_sl_mua
    from orders o
             join order_items oi on o.order_id = oi.order_id
    group by o.customer_id
) as temp on cu.customer_id = temp.customer_id;

-- Viết lại truy vấn lấy sản phẩm có giá cao nhất
select product_id, product_name, price
from products
where price = (select max(price) from products);