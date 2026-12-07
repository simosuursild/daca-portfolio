-- U0-2
-- Loen kokku kõik sales tabeli read
SELECT COUNT(*) AS ridu FROM sales;

-- U0-3
-- Teen tabelitest varukoopiad
CREATE TABLE sales_varu AS SELECT * FROM sales;
CREATE TABLE customers_varu AS SELECT * FROM customers;
CREATE TABLE products_varu AS SELECT * FROM products;

-- U0-4
-- Kustutan koopiad
DELETE FROM sales
WHERE id NOT IN (
  SELECT MIN(id) FROM sales GROUP BY invoice_id
);

-- U0-5
-- Ühtlustan linnade kirjaviisi customers tabelis
UPDATE customers
SET city = INITCAP(TRIM(city))
WHERE city IS NOT NULL;

-- Ühtlustan eesnimede ja perenimede kirjaviisi customers tabelis
UPDATE customers
SET first_name = INITCAP(TRIM(first_name))
WHERE first_name IS NOT NULL;
UPDATE customers
SET last_name = INITCAP(TRIM(last_name))
WHERE last_name IS NOT NULL;

-- U0-6
-- Kontrollin tulemus ühe päringuga
SELECT (SELECT COUNT(*) FROM sales) AS muuke,
       (SELECT COUNT(*) FROM sales WHERE customer_id IS NULL) AS kulalisoste,
       (SELECT COUNT(DISTINCT city) FROM customers) AS linnu,
       (SELECT COUNT(DISTINCT first_name) FROM customers) AS eesnimesid,
       (SELECT COUNT(DISTINCT last_name) FROM customers) AS perenimesid;


-- U1
SELECT c.first_name || ' ' || c.last_name AS nimi, s.total_price as kogu_hind
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id;

-- U1-1
-- Loe kokku müügid ja kliendiga müügid. 
SELECT COUNT(*) AS muuke,
       COUNT(customer_id) AS kliendiga_myyke
       FROM sales;

-- U1-2
-- Ühenda müügid klientidega
SELECT c.first_name || ' ' || c.last_name AS nimi, c.city as linn, s.sale_id, s.invoice_id, s.sale_date, s.total_price
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
ORDER BY total_price DESC, s.sale_id;

-- U1-3
-- Loe kokku JOIN-i read
SELECT COUNT(*) AS ridu
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id;

-- U1-4
-- Ühenda müügid toodetega
SELECT COUNT(*) AS ridu
FROM sales s
INNER JOIN products p ON s.product_id = p.product_id;

-- U1-5
-- Vaata toodete nimesid müükide kõrval
SELECT s.sale_id, p.product_name as tootenimi, p.category, p.retail_price as yhikuhind_toode, s.unit_price as yhikuhind_myyk, s.sale_date
FROM sales s
INNER JOIN products p ON s.product_id = p.product_id;

-- U1-6
-- Proovi viga
SELECT COUNT(*) AS ridu
FROM sales s
INNER JOIN customers c ON s.customer_id = c.first_name;  -- integrer ja tekst ei sobi kokku

-- U1-7
-- Proovi ise: Anna küsib, mitu müüki on tehtud Tartu klientidele
SELECT COUNT(*) AS myyke_Tartu_klientidele
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
WHERE c.city = 'Tartu' OR (s.store_location = 'Tartu' AND s.customer_id is NULL);


-- U2-1
-- Ühenda kõik kliendid müükidega
SELECT COUNT(*) AS ridu
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id;

-- U2-2
-- Loe kokku kliendid, kes pole kunagi ostnud
SELECT COUNT(*) AS kliente
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id is NULL;

-- U2-3
-- Loe kokku kliendid, kes on ostnud
SELECT COUNT(DISTINCT c.customer_id) AS kliente
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id;

-- U2-4
-- Vaata, kes need kliendid on - peaks olema vaata: kes on kliendid, kes pole kunagi ostnud
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS nimi,
       c.city, c.registration_date
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL
ORDER BY c.registration_date DESC, c.customer_id
LIMIT 10;

-- U2-5
-- Grupeeri need kliendid linnade kaupa.
SELECT c.city AS linn, COUNT(*) AS kliente
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id is NULL
GROUP BY c.city
ORDER BY kliente DESC;

-- U2-6
-- Leia tooted, mida pole kunagi müüdud
SELECT COUNT(*) AS ridu
FROM sales s
RIGHT JOIN products p ON s.product_id = p.product_id
WHERE s.sale_id is NULL;

SELECT p.product_id, p.product_name, p.category, p.created_at
FROM sales s
RIGHT JOIN products p ON s.product_id = p.product_id
WHERE s.sale_id is NULL
ORDER BY p.product_id;

-- U2-7
-- Anna saab kirja saata ainult neile, kellel on e-post. Kirjuta päring, mis loeb kokku ostuta kliendid, kelle e-post ei ole tühi.
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS nimi,
       c.email,
       c.city AS linn, 
       c.registration_date
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id is NULL AND c.email IS NOT NULL;


-- U3-1
-- kas ridu tuleb sama palju kui U2 sammus 1?
SELECT COUNT(*) AS ridu
FROM sales s
RIGHT JOIN customers c ON s.customer_id = c.customer_id;

-- U3-2
-- Ühenda kolm tabelit
SELECT c.first_name || ' ' || c.last_name AS klient,
       c.city AS linn,
       p.product_name AS toode,
       p.category AS kategooria,
       s.quantity AS kogus,
       s.total_price AS rea_summa
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY rea_summa DESC, s.sale_id
LIMIT 10;

-- U3-3
-- Loe kokku kolme tabeli read
SELECT COUNT(*) AS ridu
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id;

-- U3-4
-- Arvuta müük linna ja kategooria kaupa
SELECT c.city AS linn,
       p.category AS kategooria,
       SUM(s.total_price) AS kategooria_summa
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
GROUP BY c.city, p.category
ORDER BY linn, kategooria;

-- U3-5
-- Järjesta kõik kategooriad müügi järgi
SELECT p.category AS kategooria,
       SUM(s.total_price) AS kategooria_summa
FROM sales s
INNER JOIN products p ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY  kategooria_summa DESC;

-- U3-6
-- Proovi viga - alias on puudu SELECT customer_id juures ehk ei teata kumma tabeli veerust käib jutt
SELECT customer_id, first_name
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
LIMIT 5;

-- U3-7
-- Anna küsib, mitu jalanõude müüki on Pärnu klientidel
SELECT SUM(s.quantity) AS myyke
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
WHERE c.city = 'Pärnu' AND p.category = 'jalanõusid';
