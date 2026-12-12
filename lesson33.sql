# ==========================================
# ნაწილი 1 — ცხრილის შექმნა მას, yuy-ს გამოყენება მინდა
# ==========================================

DROP TABLE IF EXISTS books;

CREATE TABLE books (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100) NOT NULL,
    year SMALLINT,
    price NUMERIC(6, 2) NOT NULL,
    in_stock BOOLEAN NOT NULL DEFAULT TRUE
);

# ==========================================
# ნაწილი 2 — მონაცემების ჩაწერა და წაკითხვა
# ==========================================


INSERT INTO books (title, author, year, price, in_stock) VALUES

    ('ვეფხისტყაოსანი', 'შოთა რუსთაველი', 1966, 25.00, TRUE),

    ('დათა თუთაშხია', 'ჭაბუა ამირეჯიბი', 1975, 32.50, TRUE),

    ('მთვარის მოტაცება', 'კონსტანტინე გამსახურდია', 1935, 28.90, FALSE),

    ('ჯაყოს ხიზნები', 'მიხეილ ჯავახიშვილი', 1925, 18.00, TRUE),

    ('Clean Code', 'Robert C. Martin', 2008, 89.99, TRUE),

    ('Python Crash Course', 'Eric Matthes', 2019, 75.50, FALSE);


INSERT INTO books (title, author, price)

VALUES ('Fluent Python', 'Luciano Ramalho', 95.00)

RETURNING id, year, in_stock;

SELECT id, title, author, year, price, in_stock

FROM books

ORDER BY year;

# ==========================================
# ნაწილი 3 — განახლება
# ==========================================

UPDATE books
SET year = 2015
WHERE id = 7
RETURNING id, title, year;


SELECT id, title, year, price

FROM books

WHERE year < 1980;


UPDATE books

SET price = ROUND(price * 0.90, 2)

WHERE year < 1980

RETURNING title, price;


UPDATE books

SET in_stock = TRUE,

    price = 70.00

WHERE id = 6

RETURNING *;

# ==========================================
# ნაწილი 4 — წაშლა და საბოლოო მდგომარეობა
# ==========================================


SELECT id, title, in_stock

FROM books

WHERE in_stock = FALSE;


DELETE FROM books

WHERE in_stock = FALSE

RETURNING id, title;


SELECT id, title, year, price, in_stock

FROM books

ORDER BY id;

