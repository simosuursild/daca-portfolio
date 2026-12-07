-- Roll: Müügi koondandmed (Sales Aggregation)
-- Ülesanne: Koosta Kristile müügistatistika raport: kuu- ja kategooriapõhised koondnumbrid, kuised trendid. Kasuta GROUP BY, HAVING ja CTE-d.


-- Ülesanne 1
-- Müük kuude kaupa. Kirjuta päring, mis näitab 2024. aasta iga kuu kohta: tellimuste arv, kogukäive, keskmine tellimusväärtus. 
-- Kasuta DATE_TRUNC('month', sale_date) grupeerimiseks.
SELECT DATE_TRUNC('month', sale_date) AS kuu,
       COUNT(*) AS tellimusi,
       SUM(total_price) AS kogukäive,
       ROUND(AVG(total_price), 2) AS keskmine_tellimus       
FROM sales
WHERE sale_date BETWEEN '2024-01-01' AND '2024-12-31' -- 2024 aasta tellimused
GROUP BY DATE_TRUNC('month', sale_date) -- grupeerin kuudesse
ORDER BY kogukäive DESC;
-- Järeldus: Detsember ja Juuli on suurima käibega kuud 2024 aastal


-- Ülesanne 2
-- Müük kategooriate kaupa — kirjuta ise, kasutades ülaltoodud mustrit
-- Ühenda sales ja products    
-- Grupeeri kategooria kaupa - GROUP BY category    
-- Lisa: toodete arv, kogumüük, keskmine hind    
-- HAVING: ainult kategooriad, kus kogumüük > vali ise piir
SELECT p.category AS kategooria,
       COUNT(DISTINCT p.product_id) AS tooteid_kategoorias,
       SUM(s.total_price) AS kogumüük,
       ROUND(AVG(p.retail_price), 2) AS keskmine_hind,
       SUM(s.quantity) AS müüdud_ühikuid
FROM products p
INNER JOIN sales s ON p.product_id = s.product_id -- sidumine
GROUP BY p.category
HAVING SUM(s.total_price) > 400000 -- kategooriad, mille kogumüük on üle 400000 €
ORDER BY kogumüük DESC; -- käibe alusel sorteerimine
-- Järeldus: Kõige popimad kategooriad on jalanõud, meeste - ja naiste riided, vastavalt selles järjekorras


-- Ülesanne 3
-- Kuised trendid CTE-ga. Kasuta CTE-d, et leida kuust-kuusse muutus:
WITH kuu_müük AS (
    SELECT
        TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
        SUM(total_price) AS kogumüük
    FROM sales
    WHERE sale_date < '2025-03-01' -- 2025 veebruariga lõppevad tellimused
    GROUP BY TO_CHAR(sale_date, 'YYYY-MM') -- grupeerin müügid kuudesse
)
SELECT kuu, 
       kogumüük,
       LAG(kogumüük) OVER (ORDER BY kuu) AS eelmine_kuu,
       kogumüük - LAG(kogumüük) OVER (ORDER BY kuu) AS muutus,
       ROUND((kogumüük - LAG(kogumüük) OVER (ORDER BY kuu)) / NULLIF(LAG(kogumüük) OVER (ORDER BY kuu), 0) * 100, 2) AS muutus_protsent
FROM kuu_müük
ORDER BY kuu; -- järjestan ajaskaalal alates esimesest müügi kuust
-- Järeldus: Müügikäive on ajas kõvasti kahanenud



/* Kokkuvõte: 
   Milline on müügitrend? Müügikäive on ajas kõvasti kahanenud.
   Milline kuu oli parim? 2024 detsember, müügi käive: 170623.28€
   Halvim? 2026 mai, müügikäive: 77.6€
   Mida Kristi peaks juhatusele ütlema? Äril ei lähe hästi, müük on alates 2025 aasta detsembrist absoluutses madalseisus. */



-- Edasijõudnute ülesanne (juba tehtud ülesanne 3.)
WITH kuu_müük AS (
    SELECT
        TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
        SUM(total_price) AS kogumüük
    FROM sales
    GROUP BY TO_CHAR(sale_date, 'YYYY-MM') -- grupeerin müügid kuudesse
)
SELECT kuu, 
       kogumüük,
       LAG(kogumüük) OVER (ORDER BY kuu) AS eelmine_kuu,
       kogumüük - LAG(kogumüük) OVER (ORDER BY kuu) AS muutus,
       ROUND((kogumüük - LAG(kogumüük) OVER (ORDER BY kuu)) / NULLIF(LAG(kogumüük) OVER (ORDER BY kuu), 0) * 100, 2) AS muutus_protsent
FROM kuu_müük
ORDER BY kuu; -- järjestan ajaskaalal alates esimesest müügi kuust
-- Järeldus: Müügikäive on ajas kõvasti kahanenud
