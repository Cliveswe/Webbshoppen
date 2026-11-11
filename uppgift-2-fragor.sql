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
-- planen direkt, utan att köra frågan. Leta efter SubPlan: hur många gånger
-- körs den inre delen? Det finns två sätt att göra frågan snabbare: ett index,
-- eller att skriva om frågan.

EXPLAIN ANALYZE
SELECT k.kund_id,
       k.fornamn,
       (SELECT max(b.bestalld)
        FROM bestallning b
        WHERE b.kund_id = k.kund_id) AS senaste
FROM kund k
WHERE k.ort = 'Lund';


-- ----------------------------------------------------------------------------
-- Fråga 2 — Sålda exemplar av en produkt
-- ----------------------------------------------------------------------------
-- Inköparen tittar på hur många exemplar av en produkt som sålts sedan
-- 15 september. Körs för många produkter varje dag.

EXPLAIN ANALYZE
SELECT sum(r.antal) AS salda
FROM bestallningsrad r
JOIN bestallning b ON b.bestallning_id = r.bestallning_id
WHERE r.produkt_id = 42
  AND b.bestalld >= '2026-09-15';


-- ----------------------------------------------------------------------------
-- Fråga 3 — Kundtjänst söker på efternamn och ort
-- ----------------------------------------------------------------------------
-- Kundtjänst skriver efternamnet med små eller stora bokstäver.
-- Efternamnen är sparade med stor första bokstav, till exempel 'Lind'.

EXPLAIN ANALYZE
SELECT kund_id, fornamn, efternamn
FROM kund
WHERE lower(efternamn) = 'lind'
  AND ort = 'Malmö';
