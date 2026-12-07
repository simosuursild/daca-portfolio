-- 1.3
-- Ülesanne 1A
-- INNER JOIN: kliendid koos nende müükidega
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       c.city AS linn,
       s.sale_id AS müügi_id,
       s.total_price AS ostusumma,
       s.channel AS ostu_kanal,
       s.sale_date AS ostu_kuupäev
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
ORDER BY ostusumma DESC;

-- Ülesanne 1B
-- Kirjuta ise päring, mis ühendab sales ja products tabelid, et näha tootenimesid koos müüdud kogustega.
SELECT p.product_name AS toote_nimi, 
       p.category AS kategooria, 
       s.quantity AS müüdud_kogus, 
       s.unit_price AS ühikuhind
FROM sales s
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY müüdud_kogus DESC
LIMIT 15;

-- Ülesanne 1C
-- Millised kliendid tellisid viimase kuu jooksul?
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       SUM(s.total_price) AS ostusumma
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_date BETWEEN '2025-02-01' AND '2025-02-28'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY ostusumma DESC;

-- Milliste toodete tellimustes on kõrgeim ühikuhind? Klassikaline seemisnahkne jooksutossud
SELECT p.product_name AS toote_nimi, 
       p.category AS kategooria, 
       s.quantity AS müüdud_kogus, 
       s.unit_price AS ühikuhind
FROM sales s
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY ühikuhind DESC
LIMIT 15;

-- Millistest linnadest tulevad tellimused?
SELECT c.city AS kliendi_linn,
       SUM(s.quantity) AS müüdud_kogus,
       SUM(s.total_price) AS müügi_summa
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.city
ORDER BY müügi_summa DESC;


-- Ülesanne 2A
-- Leia kliendid, kes pole kunagi ostnud.
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       c.city AS linn,
       c.registration_date AS registreerimis_kp
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL
ORDER BY registreerimis_kp;

-- Leian kust linnast on kõige rohkem kadunud kliente.
SELECT c.city AS linn,
       COUNT(*) AS kogus
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL
GROUP BY c.city
ORDER BY kogus DESC;

-- Leian kliendid, kes on ostnud.
SELECT COUNT(DISTINCT c.customer_id) AS aktiivseid_kliente
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id;


-- Ülesanne 2B
-- Millised tooted on kataloogis, aga neid pole kunagi müüdud?
-- Näita: toote nimi, kategooria, hind
SELECT p.product_name AS toote_nimi,
       p.category AS kategooria,
       p.retail_price AS hind
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
WHERE s.sale_id IS NULL
ORDER BY kategooria, toote_nimi;


-- Ülesanne 2C
-- Kirjuta päring, mis grupeerib kadunud kliendid linnade kaupa ja näitab, mitu kadunud klienti on igas linnas.
SELECT c.city AS linn,
       COUNT(*) AS kogus
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL
GROUP BY c.city
ORDER BY kogus DESC;


-- Ülesanne 3A
-- ühenda 3 tabelit, et näha klient + tellimus + toode.
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       c.city AS kliendi_linn,
       s.sale_id AS müügi_id,
       p.product_name AS toote_nimi,
       p.category AS kategooria,
       s.total_price AS ostusumma,
       s.sale_date AS ostu_kuupäev
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY ostusumma DESC
LIMIT 20;


-- Ülesanne 3B
-- Millised tootekategooriad müüvad igas linnas kõige rohkem? 
-- Sorteeri kahanevalt
SELECT c.city AS kliendi_linn,
       p.category AS kategooria,
       SUM(s.total_price) AS kogumüük,
       SUM(s.quantity) AS müügi_kogus
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
GROUP BY c.city, p.category
ORDER BY kogumüük DESC;


-- Ülesanne 3C
-- Millised kliendid ostavad kõige kallimaid tooteid?
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       s.sale_id AS müügi_id,
       p.product_name AS toote_nimi,
       p.retail_price AS jaehind,
       s.sale_date AS ostu_kuupäev
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY jaehind DESC
LIMIT 20;

-- Millised kategooriad on populaarsed eri linnades?
SELECT c.city AS kliendi_linn,
       p.category AS kategooria,
       SUM(s.total_price) AS kogumüük,
       SUM(s.quantity) AS müügi_kogus
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
GROUP BY c.city, p.category
ORDER BY kogumüük DESC;

SELECT
FROM (  SELECT
        c.city AS kliendi_linn,
        p.category AS kategooria,
        SUM(s.total_price) AS kogumüük,
        SUM(s.quantity) AS müügi_kogus,
        ROW_NUMBER() OVER ( PARTITION BY c.city ORDER BY SUM(s.total_price) DESC) AS jarjestus
    FROM sales s
    INNER JOIN customers c ON s.customer_id = c.customer_id
    INNER JOIN products p ON s.product_id = p.product_id
    GROUP BY c.city, p.category
) AS kategooriad
WHERE jarjestus = 1
ORDER BY kogumüük DESC;

-- Millised tellimused sisaldavad enim erinevaid tooteid?
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       c.city AS kliendi_linn,
       s.sale_id AS müügi_id,
       p.product_name AS toote_nimi,
       s.quantity AS kogus,
       s.total_price AS ostusumma,
       s.sale_date AS ostu_kuupäev
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY s.quantity DESC
LIMIT 20;

-- Millised kliendid on ostnudkõige enam erinevaid tooteid?
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       COUNT(DISTINCT s.product_id) AS ostetud_tooteid
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY ostetud_tooteid DESC
LIMIT 20;


-- Süntees ülesanded
-- Ülesanne 1
-- TOP 20 klienti koos tootekategooriatega
-- Grupeeri kliendi ja kategooria kaupa. Näita: klient, linn, kategooria, kogumüük.
SELECT
    c.customer_id AS kliendikonto,
    c.first_name || ' ' || c.last_name AS klient,
    c.city AS kliendi_linn,
    p.category AS kategooria,
    SUM(s.total_price) AS ostusumma
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN products p ON s.product_id = p.product_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.city, p.category
ORDER BY ostusumma DESC
LIMIT 20;

-- Ülesanne 2
-- Kadunud kliendid linnade kaupa
-- Kasuta LEFT JOIN mustrit, et leida kadunud kliendid, ja grupeeri linnade kaupa.
-- Sinu päring (vihje: LEFT JOIN + WHERE IS NULL + GROUP BY).
SELECT c.city AS linn,
       COUNT(*) AS kogus
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL
GROUP BY c.city
ORDER BY kogus DESC;

-- Ülesanne 3
-- Müümata tooted kategooriate kaupa
-- Leia tooted, mida pole kunagi müüdud, ja grupeeri kategooria kaupa.
-- Sinu päring (vihje: products LEFT JOIN sales).
SELECT p.category AS müümata_kategooria,
       COUNT(*) AS müümata_tooteid
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
WHERE s.sale_id IS NULL
GROUP BY p.category
ORDER BY müümata_tooteid DESC;


-- Teadmiste kontroll
-- Küsimus 10
-- Kirjuta SQL päring, mis leiab TOP 5 tootekategooriat kogumüügi järgi. Kasuta sales ja products tabeleid.
SELECT p.category AS müümata_kategooria,
       SUM(s.total_price) AS kogumüük
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY kogumüük DESC;
