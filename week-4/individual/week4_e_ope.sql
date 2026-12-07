-- Nädal 4 e-õpe
-- Kontroll ennem algust:
SELECT (SELECT COUNT(*) FROM sales) AS muuke, -- 10118
       (SELECT COUNT(*) FROM sales WHERE customer_id IS NULL) AS kulalisoste, -- 988
       (SELECT COUNT(DISTINCT city) FROM customers) AS linnu; -- 12

-- U1-1
-- Loe müüke kolmel viisil - materjalide näide:
SELECT COUNT(*) AS muuke, -- kokku müüke
       COUNT(customer_id) AS kliendiga, -- ilma külalisostudeta müügid
       COUNT(DISTINCT customer_id) AS kliente -- kliendid, kes on osdu sooritanud
FROM sales;

-- U1-2
-- Arvuta käive, keskmine ost ja suurim ost
SELECT sum(total_price) AS käive,
       round(avg(total_price),2) AS keskmine_ost,
       max(total_price) AS suurim_ost
FROM sales;

-- U1-3
-- Grupeeri müügid kanali järgi
SELECT channel as kanal, 
       COUNT(*) as oste, 
       SUM(total_price) as käive 
FROM sales 
GROUP BY channel;

-- U1-4
-- Grupeeri 2024. aasta müügid kuude kaupa
SELECT DATE_TRUNC('month', sale_date) AS kuu,
       SUM(total_price) as käive,
       ROUND(AVG(total_price), 2) AS keskmine_ost,
       COUNT(*) AS oste
FROM sales
WHERE sale_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY DATE_TRUNC('month', sale_date)
ORDER BY kuu;

-- U1-5
-- Grupeeri müügid linnade kaupa (Milliste linnade?)
-- Minu lahendus, jagades müügid linnadesse vastavalt poodide asukohtadele:
SELECT COALESCE(store_location, 'e-pood') as linn,
       SUM(total_price) as käive,
       ROUND(AVG(total_price), 2) as keskmine_ost,
       COUNT(*) as oste
FROM sales
GROUP BY store_location
ORDER BY store_location;

-- Materjalide lahendus, jagades müügid linnadesse vastavalt kuhu kliendid on end registreerinud:
SELECT c.city AS linn,
       COUNT(s.sale_id) AS muuke,
       SUM(s.total_price) AS kaive,
       ROUND(AVG(s.total_price), 2) AS keskmine
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.city
ORDER BY kaive DESC;

-- U1-6
-- Proovi viga - kui kasutada agregeerimist tuleb SELECTis valitud väljad kõik agregeerida, antud juhul product_name ei ole
SELECT category, product_name, COUNT(*) AS tooteid
FROM products
GROUP BY category;

-- U1-7
-- Kristi küsib, milline makseviis on kõige levinum: ostude arvu järgi - sularaha, 3401 ostu; käibe järgi - järelmaks, 971983.5
SELECT payment_method as maksemeetod,
       SUM(total_price) as käive,
       ROUND(AVG(total_price), 2) as keskmine_ost,
       COUNT(*) as oste
FROM sales
GROUP BY payment_method
ORDER BY maksemeetod;

-- U1-8
-- Kristi küsib, mitu erinevat klienti ostis igas kanalis:
SELECT channel as müügikanal,
       COUNT(DISTINCT customer_id) as unikaalseid_kliente,
       SUM(total_price) as käive,
       ROUND(AVG(total_price), 2) as keskmine_ost,
       COUNT(*) as oste
FROM sales
GROUP BY channel;


-- U2-1
-- Vaata kategooriate müüki
SELECT p.category as kategooria,
       SUM(s.quantity) as müüdud_ühikuid,
       SUM(s.total_price) as käive,
       ROUND(AVG(s.unit_price), 2) as keskmine_müügihind
FROM products p
INNER JOIN sales s ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY müüdud_ühikuid DESC;

-- U2-2
-- Jäta alles kategooriad, kus on müüdud üle 3650 ühiku
SELECT p.category as kategooria,
       SUM(s.quantity) as müüdud_ühikuid,
       SUM(s.total_price) as käive,
       ROUND(AVG(s.unit_price), 2) as keskmine_müügihind
FROM products p
INNER JOIN sales s ON p.product_id = s.product_id
GROUP BY p.category
HAVING SUM(s.quantity) > 3650
ORDER BY müüdud_ühikuid DESC;

-- U2-3
-- Leia kliendid, kes on kokku ostnud üle 500 € eest: 1722
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       COUNT(*) as oste,
       SUM(s.total_price) as kliendi_käive,
       ROUND(AVG(s.total_price), 2) as keskmine_ost
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(s.total_price) > 500
ORDER BY kliendi_käive DESC;

-- U2-4
-- Leia kliendid, kellel on vähemalt 70 ostu: 8
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       COUNT(*) as oste,
       SUM(s.total_price) as kliendi_käive,
       ROUND(AVG(s.total_price), 2) as keskmine_ost
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(*) >= 70
ORDER BY oste DESC;

-- U2-5
-- Kasuta WHERE-d ja HAVING-ut koos
SELECT c.city AS linn,
       COUNT(s.sale_id) AS oste
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_date >= '2024-01-01' AND s.sale_date < '2025-01-01'
GROUP BY c.city
HAVING COUNT(s.sale_id) > 300
ORDER BY oste DESC;

-- U2-6
-- Proovi viga: viga - keskmine_hind > 150 tuleb lahendada HAVING funktsiooniga, kuna WHERE puhul pole kategoriseerimist veel toimunud
SELECT category, AVG(retail_price) AS keskmine_hind
FROM products
WHERE AVG(retail_price) > 150
GROUP BY category;

-- U2-7
-- Kristi küsib, millistes linnades on keskmine ost üle 300 €: kõikides linnades ka. e-poes on keskmine ost alla 300 €
SELECT COALESCE(store_location, 'e-pood') as linn,
       SUM(total_price) as käive,
       ROUND(AVG(total_price), 2) as keskmine_ost,
       COUNT(*) as oste
FROM sales
GROUP BY store_location
HAVING AVG(total_price) > 300
ORDER BY store_location;

-- Lahendus materjalide järgi, kus loetakse ostu linnaks kliendi registreerimis linna (ebaloogiline)
SELECT c.city as linn,
       COUNT(*) as oste,
       SUM(s.total_price) as käive,
       ROUND(AVG(s.total_price), 2) as keskmine_ost
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.city
HAVING AVG(s.total_price) > 300
ORDER BY c.city;

-- U2-8
-- Kristi küsib, kes ostsid 2024. aastal vähemalt 40 korda
SELECT c.customer_id as kliendikonto,
       c.first_name || ' ' || c.last_name AS klient,
       COUNT(*) AS oste,
       SUM(s.total_price) as käive
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(*) >= 40
ORDER BY oste DESC;


-- U3-1
-- Leia 2024. aasta 3 parimat kuud
WITH kuu_myyk AS (
  SELECT TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
         SUM(total_price) AS kaive
  FROM sales
  WHERE sale_date BETWEEN '2024-01-01' AND '2024-12-31'
  GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
)
SELECT kuu, kaive
FROM kuu_myyk
ORDER BY kaive DESC, kuu
LIMIT 3;

-- U3-2
-- Arvuta sama vahesammu põhjal kuu keskmine
WITH kuu_myyk AS (
 SELECT TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
       SUM(total_price) AS kaive
 FROM sales
 WHERE sale_date >= '2024-01-01' AND sale_date < '2025-01-01'
 GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
)
SELECT COUNT(*) AS kuid,
       ROUND(AVG(kaive), 2) AS kuu_keskmine
FROM kuu_myyk;

-- U3-3
-- Jaga kliendid segmentidesse kahe vahesammuga
WITH kliendi_kokkuvote AS (
  SELECT c.customer_id,
         SUM(s.total_price) AS kogukaive
  FROM customers c
  INNER JOIN sales s ON c.customer_id = s.customer_id
  GROUP BY c.customer_id
),
segmendid AS (
  SELECT customer_id, kogukaive,
         CASE WHEN kogukaive > 1000 THEN 'Suurklient'
              WHEN kogukaive > 500 THEN 'Aktiivne'
              ELSE 'Tavaline'
         END AS segment
  FROM kliendi_kokkuvote
)
SELECT segment,
       COUNT(*) AS kliente,
       ROUND(AVG(kogukaive), 2) AS keskmine_kaive
FROM segmendid
GROUP BY segment
ORDER BY keskmine_kaive DESC;

-- U3-4
-- Proovi viga - vahesammude vahel peab olema koma
WITH kliendi_kokkuvote AS (
  SELECT c.customer_id,
         SUM(s.total_price) AS kogukaive
  FROM customers c
  INNER JOIN sales s ON c.customer_id = s.customer_id
  GROUP BY c.customer_id
)
segmendid AS (
  SELECT customer_id FROM kliendi_kokkuvote
)
SELECT COUNT(*) AS kliente
FROM segmendid;

-- U3-5
-- Kristi küsib, mitu kuud oli 2024. aastal käive üle kuu keskmise: 5
WITH kuu_myyk AS (
 SELECT TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
       SUM(total_price) AS kaive
 FROM sales
 WHERE sale_date >= '2024-01-01' AND sale_date < '2025-01-01'
 GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
)
SELECT COUNT(*) AS kuid,
       ROUND((SELECT AVG(kaive) FROM kuu_myyk), 2) AS aasta_keskmine_kuu_müük
FROM kuu_myyk
WHERE kaive > (SELECT AVG(kaive) FROM kuu_myyk);

-- U3-6
-- Kristi tahab teada, kui palju on suuri oste. Kirjuta päring, mis annab igale müügireale sildi ja loeb read sildi kaupa
-- Reeglid: üle 500 € on suur, üle 100 € on keskmine, muu on väike. Veerud on suurus ja ridu, sorteeri ridu DESC. 
WITH müügid AS (
 SELECT sale_id as müügi_id,
        total_price AS käive
 FROM sales
),
sildid AS (
  SELECT müügi_id, käive,
         CASE WHEN käive > 500 THEN 'suur'
              WHEN käive > 100 THEN 'keskmine'
              ELSE 'väike'
         END AS suurus
  FROM müügid
)
SELECT suurus,
       COUNT(*) AS ridu
FROM sildid
GROUP BY suurus
ORDER BY ridu DESC;


-- U4-1
-- Lisa igale kuule eelmise kuu käive. kas jaanuari eelmine_kuu on number või NULL?
WITH kuu_müük AS (
    SELECT
        DATE_TRUNC('MONTH', sale_date) AS kuu,
        SUM(total_price) AS käive
    FROM sales
    WHERE sale_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY DATE_TRUNC('MONTH', sale_date)
)
SELECT kuu, käive,
    LAG(käive) OVER (ORDER BY kuu) AS eelmine_kuu,
    käive - LAG(käive) OVER (ORDER BY kuu) AS käibe_muutus
FROM kuu_müük
ORDER BY kuu;

-- U4-2
-- Võrdle ROW_NUMBER-it ja RANK-i
WITH linna_myyk AS (
  SELECT c.city AS linn,
         COUNT(s.sale_id) AS oste
  FROM customers c
  INNER JOIN sales s ON c.customer_id = s.customer_id
  GROUP BY c.city
)
SELECT ROW_NUMBER() OVER (ORDER BY oste DESC, linn) AS rea_nr,
       RANK() OVER (ORDER BY oste DESC) AS koht,
       linn, oste
FROM linna_myyk
ORDER BY rea_nr, koht;

-- U4-3
-- Proovi viga
SELECT p.category, p.product_name,
       SUM(s.quantity) AS myydud
FROM products p
INNER JOIN sales s ON p.product_id = s.product_id
WHERE ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY SUM(s.quantity) DESC) <= 3
GROUP BY p.category, p.product_name;

-- U4-4
-- Leia iga kategooria 3 enimmüüdud toodet. Mitu rida jääb alles, kui igast kategooriast võtad 3 toodet?
WITH toote_myyk AS (
  SELECT p.category AS kategooria,
         p.product_name AS toode,
         SUM(s.quantity) AS myydud,
         ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY SUM(s.quantity) DESC, p.product_id) AS koht
  FROM products p
  INNER JOIN sales s ON p.product_id = s.product_id
  GROUP BY p.category, p.product_id, p.product_name
)
SELECT kategooria, toode, myydud, koht
FROM toote_myyk
WHERE koht <= 3
ORDER BY kategooria, koht;

-- U4-5
-- Kristi tahab tänada iga linna parimat klienti.Täida lüngad, et igast linnast jääks alles suurima kogukäibega klient.
WITH kliendi_myyk AS (
  SELECT c.city AS linn,
         c.first_name || ' ' || c.last_name AS nimi,
         SUM(s.total_price) AS kogukaive,
         ROW_NUMBER() OVER (PARTITION BY c.city ORDER BY SUM(s.total_price) DESC, c.customer_id) AS koht
  FROM customers c
  INNER JOIN sales s ON c.customer_id = s.customer_id
  GROUP BY c.city, c.customer_id, c.first_name, c.last_name
)
SELECT linn, nimi, kogukaive
FROM kliendi_myyk
WHERE koht = 1
ORDER BY kogukaive DESC, linn;

-- U4-6
-- Kristi küsib, mis kvartalis oli 2024. aastal suurim kasv eelmise kvartaliga võrreldes. Q2
-- Kirjuta päring ise, veerud on kvartal, kaive ja kasv.
-- Sorteeri: ORDER BY kasv DESC NULLS LAST, siis on suurim kasv esimesel real ja tühi kasv lõpus.
WITH kvartali_müük AS (
    SELECT
        TO_CHAR(sale_date, 'YYYY-"Q"Q') AS kvartal,
        SUM(total_price) AS käive
    FROM sales
    WHERE sale_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY TO_CHAR(sale_date, 'YYYY-"Q"Q')
)
SELECT kvartal, käive,
    -- LAG(käive) OVER (ORDER BY kvartal) AS eelmine_kvartal,
    käive - LAG(käive) OVER (ORDER BY kvartal) AS kasv
FROM kvartali_müük
ORDER BY kasv DESC NULLS LAST;
