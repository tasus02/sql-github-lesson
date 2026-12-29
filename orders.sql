-- SQLite. Выполняйте блоки по очереди в новой пустой базе.
PRAGMA foreign_keys=ON;

-- 1. Первая нормальная форма
CREATE TABLE flat (
 order_id INTEGER, product_id INTEGER, customer_id INTEGER NOT NULL,
 customer_name TEXT NOT NULL, product_name TEXT NOT NULL,
 qty INTEGER NOT NULL CHECK(qty>0), price INTEGER NOT NULL CHECK(price>=0),
 PRIMARY KEY(order_id,product_id)
) WITHOUT ROWID;
INSERT INTO flat VALUES
 (101,1,7,'Ирина','Кофе',2,300),
 (101,2,7,'Ирина','Чай',1,200),
 (102,1,7,'Ирина','Кофе',1,350);
SELECT * FROM flat;
SELECT SUM(qty) FROM flat WHERE product_id=1;

-- 2. Вторая нормальная форма
CREATE TABLE orders_2(id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL, customer_name TEXT NOT NULL);
CREATE TABLE products(id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE lines_2(
 order_id INTEGER REFERENCES orders_2(id),
 product_id INTEGER REFERENCES products(id),
 qty INTEGER NOT NULL CHECK(qty>0), price INTEGER NOT NULL CHECK(price>=0),
 PRIMARY KEY(order_id,product_id)
) WITHOUT ROWID;
INSERT INTO orders_2 SELECT DISTINCT order_id,customer_id,customer_name FROM flat;
INSERT INTO products SELECT DISTINCT product_id,product_name FROM flat;
INSERT INTO lines_2 SELECT order_id,product_id,qty,price FROM flat;
SELECT * FROM orders_2;
SELECT * FROM products;
SELECT * FROM lines_2;

-- 3. Третья нормальная форма
CREATE TABLE customers(id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE orders(id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL REFERENCES customers(id));
CREATE TABLE lines(
 order_id INTEGER REFERENCES orders(id),
 product_id INTEGER REFERENCES products(id),
 qty INTEGER NOT NULL CHECK(qty>0), price INTEGER NOT NULL CHECK(price>=0),
 PRIMARY KEY(order_id,product_id)
) WITHOUT ROWID;
INSERT INTO customers SELECT DISTINCT customer_id,customer_name FROM orders_2;
INSERT INTO orders SELECT id,customer_id FROM orders_2;
INSERT INTO lines SELECT * FROM lines_2;
-- Проверка сохранности данных. Ожидаем 0 строк.
SELECT * FROM flat
EXCEPT
SELECT o.id,p.id,c.id,c.name,p.name,l.qty,l.price
FROM lines l JOIN orders o ON o.id=l.order_id
JOIN customers c ON c.id=o.customer_id
JOIN products p ON p.id=l.product_id;
UPDATE customers SET name='Ирина Петрова' WHERE id=7;
SELECT o.id,c.name FROM orders o JOIN customers c ON c.id=o.customer_id;

-- 4. Отчёт
INSERT INTO orders VALUES(103,7);
SELECT o.id,c.name,p.name,l.qty,l.price
FROM orders o JOIN customers c ON c.id=o.customer_id
LEFT JOIN lines l ON l.order_id=o.id
LEFT JOIN products p ON p.id=l.product_id;
-- Напишите свой запрос с GROUP BY.
-- Для проверки внешнего ключа выполните отдельно:
-- INSERT INTO lines VALUES(101,99,1,100);
