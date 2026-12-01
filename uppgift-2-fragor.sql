-- ============================================================================
-- Inlämningsuppgift 2, Del A — tre långsamma frågor
-- Fördjupning i relationsdatabaser för utvecklare, HT-26
-- ============================================================================
-- Kör lektion-4-exempeldatabas.sql i en tom databas först. Kör den igen om
-- du vill börja om: den tar bort alla index du har lagt till.
--
-- För varje fråga:
--   1. Mät med EXPLAIN ANALYZE. Kör 2–3 gånger och använd den sista mätningen.
--   2. Gör frågan snabbare: ett index, eller skriv om frågan.
--   3. Mät igen, och kontrollera att svaret är detsamma.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Fråga 1 — När handlade kunderna i Lund senast?
-- ----------------------------------------------------------------------------
-- Marknadsavdelningen vill skicka ett erbjudande till kunderna i Lund, och
-- behöver veta när var och en senast handlade.
--
-- Tips: frågan tar några sekunder. Kör först EXPLAIN utan ANALYZE — den visar
-- planen direkt, utan att köra frågan. 
-- Leta efter SubPlan: hur många gånger körs den inre delen? it loops 998 times.
-- Det finns två sätt att göra frågan snabbare: ett index,
-- eller att skriva om frågan.


/*
 * Seq Scan on bestallning b
 * Execution Time 7887,138 ms
 * loops 998
 * rows 3,89
 * 
 * Index idx_kund_ort 
 * Execution time 7954,114
 * No improvement
 * 
 * index idx_bestallning_kund_id_bestalld
 * Execution time avg. 6,322
 * Big improvement
 * */
EXPLAIN ANALYZE
SELECT k.kund_id,
       k.fornamn,
       (SELECT max(b.bestalld)
        FROM bestallning b
        WHERE b.kund_id = k.kund_id) AS senaste
FROM kund k
WHERE k.ort = 'Lund';

/*
 * Seq Scan on kund k
 * Execution Time 21,198 ms
 * loops 1
 * rows 998
 * 
 * Index idx_kund_ort
 * Execution time 18,787
 * A small improvement
 * 
 * index idx_bestallning_kund_id_bestalld
 * Execution time 6,432
 * Another small improvement
 * */
EXPLAIN ANALYZE
select k.kund_id,
k.fornamn,
max(b.bestalld) as senaste
from kund k 
left join bestallning b on k.kund_id = b.kund_id
where k.ort ='Lund'
group by k.kund_id, k.fornamn;

-- Create an index on the where filter.
create index idx_kund_ort on kund(ort) ;
drop index idx_kund_ort;

-- Create a index on the kund_id and bestalld columns.
create index idx_bestallning_kund_id_bestalld on bestallning(kund_id, bestalld);
drop index idx_bestallning_kund_id_bestalld;

/*
 * Perhaps the best improvemnent is to re-write the sup-query to a join. No index overhead.
 * Adding an index improves both queries however both queries have similar execution times.
 * There is a big improvement on the sub-query execution time when using a index. There is an
 * improvement on the re-written join query but not a big an improvement when compairing the
 * sub-query with join query.
 */

-- ----------------------------------------------------------------------------
-- Fråga 2 — Sålda exemplar av en produkt
-- ----------------------------------------------------------------------------
-- Inköparen tittar på hur många exemplar av en produkt som sålts sedan
-- 15 september. Körs för många produkter varje dag.

/*
 * Index Scan on bestallning b
 * Execution Time 34,282 ms
 * loops 593
 * rows 0,02
 * 
 * The Parallel Seq	Scan filters 199 802 rows to locate 198 rows matching the filter produkt_id = 42
 * in the 200 000 rows total.
 * This is inefficient because of the large numbers of filtered rows.
 * The Index Scan filters 1 row per 593 loops (index scans).
 * 
 * Since bestallning(bestallning_id) is a primary key and thus indexed automatically and 
 * bestallningsrad(bestallning_id, produkt_id) is a composit key it since to index the filter 
 * bestallningsrad.produkt_id = 42.
 */
EXPLAIN ANALYZE
SELECT sum(r.antal) AS salda
FROM bestallningsrad r
JOIN bestallning b ON b.bestallning_id = r.bestallning_id
WHERE r.produkt_id = 42
  AND b.bestalld >= '2026-09-15';

/*
 * Bitmap Index Scan on idx_bestallnigsrad_produkt_id
 * Execution Time 2,191 ms
 * loops 1
 * rows 593
 * 
 * Since bestallningsrad(produkt_id) is now indexed it now locates all 593 rows containing the 
 * produkt_id = 42 in 1 loop.
 */
create index idx_bestallningrad_produkt_id on bestallningsrad (produkt_id);
drop index idx_bestallningrad_produkt_id;


-- ----------------------------------------------------------------------------
-- Fråga 3 — Kundtjänst söker på efternamn och ort
-- ----------------------------------------------------------------------------
-- Kundtjänst skriver efternamnet med små eller stora bokstäver.
-- Efternamnen är sparade med stor första bokstav, till exempel 'Lind'.

/*
 * Seq Scan on kund
 * Execution Time 3,614ms
 * loops 1
 * rows 250
 * However the query is filtering 49 750 rows and passing 250 rows for a total of 50 000 rows.
 * That meand 49 750 rows did not meet the filter on ort and lower(efternamn). Note kund has
 * 50 000 rows in the table. Thus the query is scanning the entire table.
 * 
 */
EXPLAIN ANALYZE
SELECT kund_id, fornamn, efternamn
FROM kund
WHERE lower(efternamn) = 'lind'
  AND ort = 'Malmö';

/*
 * Bitmap Index Scan on idx_kund_lower_efternamn
 * Execution Time 0,614 ms
 * loops 1
 * rows 2495
 *
 * However, this only performs matchs on kund(efternamn). It is effective by reduceing the 
 * result from 50 000 to 2 495 rows. 
 */
-- Create functional index on lower(efternamn)
create index idx_kund_lower_efternamn on kund(lower(efternamn));
drop index idx_kund_lower_efternamn;


/*
 * Bitmap Index Scan on idx_kund_lower_efternamn
 * Execution Time 0,184ms
 * loops 1
 * rows 250
 *
 * Adding this index the query is now scanning 250 rows in total. Thus the composite index
 * idx_kund_lower_efternamn_ort eliminating the need to scan for ort first as in the index above.
 * This is a single index scan to retrieve the exact matching rows (250 rows). 
 *  
 */
-- Create functional index on lower(efternamn)
create index idx_kund_lower_efternamn_ort on kund(lower(efternamn), ort);
drop index idx_kund_lower_efternamn_ort;



-- ============================================================================
-- Inlämningsuppgift 2, Del B — En säker beställning
-- Fördjupning i relationsdatabaser för utvecklare, HT-26
-- ============================================================================
rollback;
-- Transaction en säker beställning
-- Lägger en beställning med två produkter för en kund

begin;

-- ny rad i bestallning (make use of the default values)
with -- multiple Common Table Expressioins (CTE's)
new_order as (insert into bestallning (kund_id) values (5) returning bestallning_id),
products as (select produkt_id, pris as styckpris from produkt where produkt_id in (1, 2))

-- new_order has the bestallning_id from the newely created order row.
-- en rad per produkt i bestallningsrad 
insert into bestallningsrad (bestallning_id, produkt_id, antal, styckpris)
select no.bestallning_id, p.produkt_id, 1 as antal, p.styckpris
from new_order no
cross join products p;

-- minska lagersaldo i produkt 1 & 2
update produkt set lagersaldo = lagersaldo - 1 where produkt_id in (1, 2);

commit;

select * from produkt p where p.produkt_id in (1, 2);

select k.kund_id, b.status, br.antal, br.bestallning_id, br.styckpris, p.produkt_id, p.namn, p.pris, p.lagersaldo    
from kund k
join bestallning b on b.kund_id = k.kund_id 
join bestallningsrad br on b.bestallning_id = br.bestallning_id 
join produkt p on br.produkt_id = p.produkt_id 
where k.kund_id = 5 and br.bestallning_id > 170000;

-- Visa att inget sparas vid fel: sätt lagersaldo till 0 för en av produkterna och kör igen. 
-- Visa felet och att ingen ny beställning finns.
update produkt p set lagersaldo = 0 where p.produkt_id = 1;
rollback;


 SELECT b.bestallning_id AS "BestallningId", b.bestalld AS "BestallningDatum", b.status AS "Status", (
          SELECT COALESCE(sum(b0.antal::numeric(10,2) * b0.styckpris), 0.0)
          FROM bestallningsrad AS b0
          WHERE b.bestallning_id = b0.bestallning_id) AS "Summa"
      FROM bestallning AS b
      WHERE b.kund_id = 1
      ORDER BY b.bestalld desc;
 
 -- ============================================================================
-- Inlämningsuppgift 2, Del C — ORM
-- Fördjupning i relationsdatabaser för utvecklare, HT-26
-- ============================================================================

-- Inspect the database before and after running your transaction.
-- Check product stock before and after
 SELECT
    produkt_id,
    namn,
    pris,
    lagersaldo
FROM produkt
WHERE produkt_id IN (1, 2)
ORDER BY produkt_id;
-- Check the customer's orders
SELECT
    b.bestallning_id,
    b.kund_id,
    b.bestalld,
    b.status
FROM bestallning b
WHERE b.kund_id = 1
ORDER BY b.bestallning_id DESC;
-- Check order rows and order totals
SELECT
    b.bestallning_id,
    b.kund_id,
    b.bestalld,
    b.status,
    br.produkt_id,
    p.namn AS produktnamn,
    br.antal,
    br.styckpris,
    br.antal * br.styckpris AS rad_summa,
    SUM(br.antal * br.styckpris)
        OVER (PARTITION BY b.bestallning_id) AS order_summa
FROM bestallning b
JOIN bestallningsrad br
    ON b.bestallning_id = br.bestallning_id
JOIN produkt p
    ON br.produkt_id = p.produkt_id
WHERE b.kund_id = 1
ORDER BY b.bestallning_id DESC, br.produkt_id;
-- Check the latest order in detail
SELECT
    b.bestallning_id,
    b.kund_id,
    b.bestalld,
    b.status,
    br.produkt_id,
    br.antal,
    br.styckpris,
    br.antal * br.styckpris AS rad_summa
FROM bestallning b
LEFT JOIN bestallningsrad br
    ON b.bestallning_id = br.bestallning_id
ORDER BY b.bestallning_id DESC;



SELECT produkt_id, namn, lagersaldo
FROM produkt
WHERE produkt_id IN (1, 2)
ORDER BY produkt_id;


select version();
show server_version;
/* take a look at this later.
ALTER SYSTEM SET log_statement = 'all';
SELECT pg_reload_conf();*/


-- ============================================================================
-- Inlämningsuppgift 2, Del D — Säkerhet och administration
-- Fördjupning i relationsdatabaser för utvecklare, HT-26
-- ============================================================================

-- Create the application role.
create role webshop_app
with LOGIN
password 'your_secure_password';

-- Allow access to the public schema
grant usage on schema public to webshop_app;

-- Grant only the required table permissions
grant select on table
    kund,
    produkt,
    bestallning,
    bestallningsrad,
    kategori,
    produkt_kategori,
    recension
to webshop_app;

grant update on table produkt to webshop_app;

grant insert on table
    bestallning,
    bestallningsrad,
    produkt_kategori
to webshop_app;

-- Demonstrate that webshop_app does not have the permission to “delete from kund;”
-- Use a seperate connection in DBeaver to perform the following statements.
delete from kund where kund_id = 1;
select * from kund where kund_id = 1;

-- Server version
show server_version;

-- ============================================================================
-- Inlämningsuppgift 2, Del E — Automation och skalbarhet
-- Fördjupning i relationsdatabaser för utvecklare, HT-26
-- ============================================================================


-- Procedur that takes a kund_id and JSON-list of products.
CREATE OR REPLACE PROCEDURE lagga_bestallning(
    p_kund_id      INT,
    p_produkter    JSONB   -- Exempel: '[{"produkt_id":1,"antal":2},{"produkt_id":3,"antal":1}]'
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_bestallning_id INT; -- the bestallning_id from bestallning table.
    v_prod RECORD; -- produkt_id and antal from the p_produkter JSON as a record.
    v_pris NUMERIC(10, 2); -- produkt pris.
BEGIN
    -- Starta transaction (implicit i en procedur)
    INSERT INTO bestallning(kund_id, bestalld)
    VALUES (p_kund_id, CURRENT_TIMESTAMP)
    RETURNING bestallning_id INTO v_bestallning_id;
 
 	-- loop over the products (from the JSON).
    FOR v_prod IN SELECT * FROM jsonb_to_recordset(p_produkter) AS x(produkt_id INT, antal INT)	
    LOOP

    	SELECT pris INTO v_pris -- get the products price.
    	FROM produkt 
    	WHERE produkt_id  = v_prod.produkt_id;

  		-- Ensure the product exists
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Produkt med ID % hittades inte.', v_prod.produkt_id;
        END IF;
    	
    	-- Check if sufficient stock
        IF (SELECT lagersaldo FROM produkt WHERE produkt_id = v_prod.produkt_id) < v_prod.antal THEN
            RAISE EXCEPTION 'Otillräckligt lager för produkt %, önskat: %, tillgängligt: %',
                            v_prod.produkt_id, v_prod.antal,
                            (SELECT lagersaldo FROM produkt WHERE produkt_id = v_prod.produkt_id);
    	END IF;
    	-- Insert order into the list of orders.
        INSERT INTO bestallningsrad(bestallning_id, produkt_id, antal, styckpris)
        VALUES (v_bestallning_id, v_prod.produkt_id, v_prod.antal, v_pris);
 
 		-- Reduce inventory.
        UPDATE produkt
        SET lagersaldo = lagersaldo - v_prod.antal
        WHERE produkt_id = v_prod.produkt_id
          AND lagersaldo >= v_prod.antal;
          
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN -- catch all clause. Catch any error that may have occured in the begin block.
        -- Re-raise the original exception (throw in C#) informs the caller of the procedure that the procedure failed.
        RAISE; 
END;
$$;

-- Test the procedure.
-- Call the procedure with our sample data
CALL lagga_bestallning(1,
	'[{"produkt_id":1,"antal":2},
	{"produkt_id":2,"antal":3}]'
);
 
-- Verify the items
SELECT * FROM bestallningsrad
WHERE bestallning_id = (SELECT bestallning_id
                        FROM bestallning
                        ORDER BY bestalld DESC
                        LIMIT 1);