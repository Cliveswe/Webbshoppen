-- ============================================================================
-- Kursens exempeldatabas: webbshop med volym — lektion 4
-- Fördjupning i relationsdatabaser för utvecklare, HT-26
-- ============================================================================
-- Ersätter lektion-2-exempeldatabas.sql. Samma tabeller, samma kolumner och
-- samma första rader (Anna, Bengt, Laptop 14" ...), men med så mycket data
-- att det spelar roll hur PostgreSQL kör en fråga:
--
--   50 000 kunder · 1 000 produkter · 200 000 beställningar
--   cirka 600 000 beställningsrader · 25 001 recensioner
--
-- Datan är påhittad men likadan varje gång skriptet körs (setseed).
-- Används i lektion 4–5.
--
-- Körs i DBeaver: öppna filen, anslut till kursdb och kör hela skriptet
-- (Alt+X / "Execute SQL Script"). Det tar ungefär en halv minut.
-- Skriptet kan köras om — det rensar först.
--
-- Eller från terminalen:
--   docker exec -i kurs-pg psql -U postgres -d kursdb < lektion-4-exempeldatabas.sql
--
-- Testat mot PostgreSQL 18.6.
-- ============================================================================

DROP TABLE IF EXISTS recension;
DROP TABLE IF EXISTS produkt_kategori;
DROP TABLE IF EXISTS kategori;
DROP TABLE IF EXISTS bestallningsrad;
DROP TABLE IF EXISTS bestallning;
DROP TABLE IF EXISTS bestallningsstatus;  -- finns om du gjort fördjupning 6 i lektion 2:s övningar
DROP TABLE IF EXISTS produkt;
DROP TABLE IF EXISTS kund;

-- ----------------------------------------------------------------------------
-- Tabeller — samma som i lektion 2
-- ----------------------------------------------------------------------------
-- Observera: PostgreSQL skapar index för PRIMARY KEY och UNIQUE, men inte för
-- främmande nycklar. Det kommer vi att märka.

CREATE TABLE kund (
    kund_id     integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fornamn     varchar(50)  NOT NULL,
    efternamn   varchar(50)  NOT NULL,
    epost       varchar(255) NOT NULL UNIQUE,
    ort         varchar(50),
    skapad      timestamptz  NOT NULL DEFAULT now()
);

CREATE TABLE produkt (
    produkt_id  integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    namn        varchar(100)  NOT NULL,
    pris        numeric(10,2) NOT NULL CHECK (pris > 0),
    lagersaldo  integer       NOT NULL DEFAULT 0 CHECK (lagersaldo >= 0)
);

CREATE TABLE bestallning (
    bestallning_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    kund_id        integer     NOT NULL REFERENCES kund (kund_id) ON DELETE RESTRICT,
    bestalld       timestamptz NOT NULL DEFAULT now(),
    status         varchar(20) NOT NULL DEFAULT 'ny'
                   CHECK (status IN ('ny', 'betald', 'skickad', 'avbruten'))
);

CREATE TABLE bestallningsrad (
    bestallning_id integer       NOT NULL REFERENCES bestallning (bestallning_id) ON DELETE CASCADE,
    produkt_id     integer       NOT NULL REFERENCES produkt (produkt_id),
    antal          integer       NOT NULL CHECK (antal > 0),
    styckpris      numeric(10,2) NOT NULL CHECK (styckpris > 0),
    PRIMARY KEY (bestallning_id, produkt_id)
);

CREATE TABLE kategori (
    kategori_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    namn        varchar(50) NOT NULL UNIQUE
);

CREATE TABLE produkt_kategori (
    produkt_id  integer NOT NULL REFERENCES produkt (produkt_id) ON DELETE CASCADE,
    kategori_id integer NOT NULL REFERENCES kategori (kategori_id) ON DELETE RESTRICT,
    PRIMARY KEY (produkt_id, kategori_id)
);

CREATE TABLE recension (
    recension_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    produkt_id   integer     NOT NULL REFERENCES produkt (produkt_id) ON DELETE CASCADE,
    kund_id      integer     NOT NULL REFERENCES kund (kund_id) ON DELETE CASCADE,
    betyg        smallint    NOT NULL,
    kommentar    text,
    skapad       timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT recension_betyg_1_till_5 CHECK (betyg BETWEEN 1 AND 5),
    CONSTRAINT recension_en_per_kund_och_produkt UNIQUE (kund_id, produkt_id)
);

-- ----------------------------------------------------------------------------
-- De första raderna — samma som i lektion 1–3
-- ----------------------------------------------------------------------------

INSERT INTO kund (fornamn, efternamn, epost, ort, skapad) VALUES
    ('Anna',    'Andersson', 'anna.andersson@example.com',   'Stockholm', '2026-08-15 12:00+02'),
    ('Bengt',   'Berg',      'bengt.berg@example.com',       'Göteborg',  '2026-08-15 12:00+02'),
    ('Cecilia', 'Carlsson',  'cecilia.carlsson@example.com', 'Malmö',     '2026-08-15 12:00+02'),
    ('David',   'Dahl',      'david.dahl@example.com',       'Stockholm', '2026-08-15 12:00+02'),
    ('Eva',     'Ek',        'eva.ek@example.com',           NULL,        '2026-08-15 12:00+02');

INSERT INTO produkt (namn, pris, lagersaldo) VALUES
    ('Laptop 14"',      8999.00, 15),
    ('Trådlös mus',      299.50, 143),
    ('Tangentbord',      799.00, 40),
    ('USB-C-docka',     1499.00, 0),
    ('Skärm 27"',       3290.00, 8);

INSERT INTO bestallning (kund_id, bestalld, status) VALUES
    (1, '2026-09-01 10:15+02', 'skickad'),
    (1, '2026-09-20 14:02+02', 'betald'),
    (2, '2026-09-22 09:30+02', 'ny'),
    (4, '2026-09-25 18:45+02', 'avbruten');

INSERT INTO bestallningsrad (bestallning_id, produkt_id, antal, styckpris) VALUES
    (1, 1, 1, 8999.00),
    (1, 2, 1,  299.50),
    (2, 3, 1,  799.00),
    (2, 5, 2, 3290.00),
    (3, 2, 3,  299.50),
    (4, 4, 1, 1499.00);

INSERT INTO kategori (namn) VALUES
    ('Datorer'), ('Tillbehör'), ('Skärmar'), ('Kampanj'),
    ('Ljud'), ('Nätverk'), ('Lagring'), ('Kablar');

INSERT INTO produkt_kategori (produkt_id, kategori_id) VALUES
    (1, 1), (2, 2), (2, 4), (3, 2), (4, 2), (5, 3), (5, 4);

INSERT INTO recension (produkt_id, kund_id, betyg, kommentar, skapad) VALUES
    (1, 1, 5, 'Snabb och tyst.',             '2026-09-10 08:00+02'),
    (2, 1, 4, NULL,                          '2026-09-10 08:05+02'),
    (2, 2, 3, 'Scrollhjulet tar slut fort.', '2026-09-28 19:40+02');

-- ----------------------------------------------------------------------------
-- Volym — påhittad, men likadan varje gång
-- ----------------------------------------------------------------------------

SELECT setseed(0.42);

-- 49 995 kunder till. Var tredje bor i Stockholm, några har ingen ort.
INSERT INTO kund (fornamn, efternamn, epost, ort, skapad)
SELECT
    (ARRAY['Ali','Bodil','Carl','Dana','Elias','Fatima','Gustav','Hanna','Ivan','Jonna',
           'Karim','Lisa','Mats','Nora','Olle','Petra','Rasmus','Sara','Tove','Yusuf'])[1 + (i % 20)],
    (ARRAY['Lind','Nilsson','Holm','Ahmed','Sund','Berg','Ström','Karlsson','Öberg','Nyström',
           'Ek','Hassan','Lund','Wik','Falk','Persson','Strand','Moberg','Sjö','Kaya'])[1 + ((i / 20) % 20)],
    'kund' || i || '@example.com',
    CASE
        WHEN r < 0.33 THEN 'Stockholm'
        WHEN r < 0.48 THEN 'Göteborg'
        WHEN r < 0.58 THEN 'Malmö'
        WHEN r < 0.98 THEN (ARRAY['Uppsala','Västerås','Örebro','Linköping','Helsingborg',
                                  'Jönköping','Norrköping','Lund','Umeå','Gävle','Borås',
                                  'Södertälje','Eskilstuna','Karlstad','Täby','Växjö',
                                  'Halmstad','Sundsvall','Luleå','Trollhättan'])[1 + (i % 20)]
        ELSE NULL
    END,
    timestamptz '2023-01-01 00:00+01' + (i / 50000.0) * interval '1350 days'
FROM (SELECT i, random() AS r FROM generate_series(6, 50000) AS i) AS t;

-- 995 produkter till.
INSERT INTO produkt (namn, pris, lagersaldo)
SELECT
    (ARRAY['Laptop','Mus','Tangentbord','Docka','Skärm','Hörlurar','Router','SSD',
           'Kabel','Webbkamera'])[1 + (i % 10)] || ' modell ' || i,
    round((49 + random() * 9950)::numeric, 2),
    floor(random() * 200)::integer
FROM generate_series(6, 1000) AS i;

-- Produkt 1–1000 får en kategori efter typ (Laptop → Datorer osv.),
-- och var femte produkt ligger också i Kampanj.
INSERT INTO produkt_kategori (produkt_id, kategori_id)
SELECT produkt_id,
       (ARRAY[1, 2, 2, 2, 3, 5, 6, 7, 8, 2])[1 + (produkt_id % 10)]
FROM produkt
WHERE produkt_id > 5
UNION
SELECT produkt_id, 4
FROM produkt
WHERE produkt_id > 5 AND produkt_id % 5 = 0;

-- 199 996 beställningar till, från 2023-01-01 fram till 2026-10-15.
-- Det mesta är skickat. Bara de senaste två veckorna är 'ny' eller 'betald'.
INSERT INTO bestallning (kund_id, bestalld, status)
SELECT
    1 + floor(random() * 50000)::integer,
    tid,
    CASE
        WHEN tid >= '2026-10-01' THEN (ARRAY['ny','betald'])[1 + floor(random() * 2)::integer]
        WHEN random() < 0.05     THEN 'avbruten'
        ELSE 'skickad'
    END
FROM (
    SELECT timestamptz '2023-01-01 00:00+01'
           + (i / 200000.0) * interval '1383 days'
           + random() * interval '6 hours' AS tid
    FROM generate_series(5, 200000) AS i
) AS t;

-- 1–5 rader per beställning, olika produkter inom samma beställning.
INSERT INTO bestallningsrad (bestallning_id, produkt_id, antal, styckpris)
SELECT b.bestallning_id, p.produkt_id, 1 + floor(random() * 3)::integer, p.pris
FROM (SELECT bestallning_id,
             1 + floor(random() * 5)::integer   AS antal_rader,
             1 + floor(random() * 1000)::integer AS forsta
      FROM bestallning
      WHERE bestallning_id > 4) AS b
CROSS JOIN LATERAL generate_series(0, b.antal_rader - 1) AS k
JOIN produkt p ON p.produkt_id = 1 + ((b.forsta + k * 137) % 1000);

-- 24 998 recensioner till: varannan kund recenserar en produkt, betyg mest 4–5.
INSERT INTO recension (produkt_id, kund_id, betyg, kommentar, skapad)
SELECT
    1 + floor(random() * 1000)::integer,
    k,
    (ARRAY[1, 2, 3, 3, 4, 4, 4, 5, 5, 5])[1 + floor(random() * 10)::integer],
    NULL,
    timestamptz '2023-02-01 00:00+01' + random() * interval '1350 days'
FROM generate_series(6, 50000, 2) AS k;

-- ----------------------------------------------------------------------------
-- Uppdatera statistiken och synlighetskartan
-- ----------------------------------------------------------------------------
-- ANALYZE samlar statistiken som planeraren gissar med. VACUUM gör det möjligt
-- för PostgreSQL att läsa vissa frågor direkt ur ett index (Index Only Scan).

VACUUM ANALYZE;

-- ----------------------------------------------------------------------------
-- Kontroll
-- ----------------------------------------------------------------------------

SELECT 'kund' AS tabell, count(*) FROM kund
UNION ALL SELECT 'produkt', count(*) FROM produkt
UNION ALL SELECT 'bestallning', count(*) FROM bestallning
UNION ALL SELECT 'bestallningsrad', count(*) FROM bestallningsrad
UNION ALL SELECT 'kategori', count(*) FROM kategori
UNION ALL SELECT 'produkt_kategori', count(*) FROM produkt_kategori
UNION ALL SELECT 'recension', count(*) FROM recension;

SHOW data_directory;
