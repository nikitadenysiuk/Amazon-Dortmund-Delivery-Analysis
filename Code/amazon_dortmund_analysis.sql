-- ============================================================
-- PORTFOLIO-PROJEKT: Amazon Last Mile Delivery Analyse
-- Standort: Dortmund, Nordrhein-Westfalen
-- Autor: Nikita Denysiuk
-- Datum: April 2026
-- Beschreibung: Analyse der Lieferoptimierung fuer Amazon
--               auf Basis öffentlicher Daten der Stadt Dortmund
-- Datenquellen: open-data.dortmund.de
-- Tools: PostgreSQL, Python (pandas, psycopg2), Power BI
-- ============================================================


-- ============================================================
-- SCHRITT 1: TABELLEN LOESCHEN 
-- ============================================================

DROP TABLE IF EXISTS stadtbezirke CASCADE;
DROP TABLE IF EXISTS strassen CASCADE;
DROP TABLE IF EXISTS baustellen CASCADE;
DROP TABLE IF EXISTS bevolkerung CASCADE;


-- ============================================================
-- SCHRITT 2: TABELLEN ERSTELLEN
-- Alle Spalten als TEXT, da die Rohdaten noch bereinigt werden
-- ============================================================

-- Tabelle: Stadtbezirke (18 Bezirke in Dortmund)
CREATE TABLE stadtbezirke (
    geografische_koordinaten TEXT,  -- Koordinaten des Bezirksmittelpunkts
    geografische_polygone    TEXT,  -- GeoJSON-Polygone der Bezirksgrenzen
    stadtbezirk_nr           TEXT,  -- Bezirksnummer
    stadtbezirk              TEXT,  -- Name des Bezirks
    erstelldatum             TEXT,  -- Erstellungsdatum des Datensatzes
    fortfuehrung             TEXT,  -- Datum der letzten Aktualisierung
    rowid                    TEXT,  -- Interne ID
    upload_am                TEXT,  -- Upload-Datum
    kommune                  TEXT   -- Stadtname (Dortmund)
);

-- Tabelle: Strassennetz (4120 Strassen in Dortmund)
CREATE TABLE strassen (
    strassenname       TEXT,  -- Name der Strasse
    strassenschluessel TEXT,  -- Eindeutiger Strassenschluessel
    kommune            TEXT   -- Stadtname (Dortmund)
);

-- Tabelle: Geplante Baustellen (28 aktive Baustellen)
CREATE TABLE baustellen (
    geografische_polygone TEXT,  -- GeoJSON-Polygon der Baustellenflaeche
    art_der_baumassnahme  TEXT,  -- Art der Baumassnahme (z.B. Strassenbau)
    auftraggeber          TEXT,  -- Auftraggeber der Baustelle
    einschraenkung        TEXT,  -- Art der Verkehrseinschraenkung
    zeitraum              TEXT,  -- Beschreibung des Zeitraums
    von                   TEXT,  -- Startdatum der Baustelle
    bis                   TEXT,  -- Enddatum der Baustelle
    ostwert               TEXT,  -- Koordinate Ost (wird zu NUMERIC konvertiert)
    hochwert              TEXT,  -- Koordinate Nord (wird zu NUMERIC konvertiert)
    status                TEXT,  -- Aktueller Status der Baustelle
    stadtbezirk           TEXT,  -- Bezirk der Baustelle
    kommune               TEXT,  -- Stadtname (Dortmund)
    geo_point_2d          TEXT   -- Geografischer Mittelpunkt
);

-- Tabelle: Hauptwohnbevoelkerung nach Haushaltstypen (Stand 2023)
CREATE TABLE bevolkerung (
    stadtbezirk_nr                         TEXT,  -- Bezirksnummer
    stadtbezirk                            TEXT,  -- Name des Bezirks
    personen_in__einpersonenhaushalten     TEXT,  -- Anzahl Personen in Einpersonenhaushalten
    personen_in_haushalten_ehepaare_ohne_kinder TEXT, -- Paare ohne Kinder
    personen_in_haushalten_ehepaare_mit_kindern TEXT, -- Paare mit Kindern
    personen_in_alleinerziehende_haushalte TEXT,  -- Alleinerziehende Haushalte
    personen_in_sonstigen_mehrpersonenhaushalten TEXT, -- Sonstige Mehrpersonenhaushalte
    personen_in_haushalten_insgesamt       TEXT,  -- Gesamtbevoelkerung im Bezirk
    personen_in_gemeinschaftsunterkuenften TEXT,  -- Personen in Gemeinschaftsunterkuenften
    kommune                                TEXT   -- Stadtname (Dortmund)
);


-- ============================================================
-- SCHRITT 3: DATEN LADEN
-- Hinweis: Daten werden per Python-Skript geladen (siehe unten)
-- Die CSV-Dateien verwenden Tab als Trennzeichen und UTF-8-BOM
-- Kodierung, was direkt mit COPY nicht verarbeitet werden kann.
--
-- Python-Skript (load_data.py):
--
-- import pandas as pd
-- import psycopg2
--
-- conn = psycopg2.connect(
--     host="localhost", port="5432",
--     database="postgres", user="postgres", password="DEIN_PASSWORT"
-- )
--
-- files = {
--     "stadtbezirke": r"PFAD\fb62-stadtbezirke.csv",
--     "strassen":     r"PFAD\fb62-strassen.csv",
--     "baustellen":   r"PFAD\fb66-baustellen-geplant-flachen.csv",
--     "bevolkerung":  r"PFAD\hauptwohnbevolkerung-nach-haushaltstypen-2023-5errundung.csv",
-- }
--
-- cur = conn.cursor()
-- for table, filepath in files.items():
--     df = pd.read_csv(filepath, sep=None, engine='python',
--                      dtype=str, encoding='utf-8-sig')
--     df.columns = [c.lower().strip()
--                   .replace(' ', '_').replace('ü','ue')
--                   .replace('ä','ae').replace('ö','oe')
--                   .replace('ß','ss').replace('(','')
--                   .replace(')','').replace('-','')
--                   .replace('.','') for c in df.columns]
--     cur.execute(f"DROP TABLE IF EXISTS {table}")
--     columns = ", ".join([f'"{col}" TEXT' for col in df.columns])
--     cur.execute(f"CREATE TABLE {table} ({columns})")
--     for _, row in df.iterrows():
--         values = [None if pd.isna(v) else v for v in row]
--         placeholders = ", ".join(["%s"] * len(values))
--         cur.execute(f"INSERT INTO {table} VALUES ({placeholders})", values)
--     conn.commit()
-- cur.close()
-- conn.close()
-- ============================================================


-- ============================================================
-- SCHRITT 4: DATENBEREINIGUN
-- ============================================================

-- 4.1 Gesamtzeile entfernen (nicht ein Bezirk, sondern Stadtsumme)
-- Diese Zeile wuerde statistische Berechnungen verfaelschen
DELETE FROM bevolkerung
WHERE stadtbezirk_nr = 'Gesamt';

-- 4.2 Datentypen konvertieren: Bevoelkerungszahlen TEXT -> INTEGER
ALTER TABLE bevolkerung
    ALTER COLUMN stadtbezirk_nr
        TYPE INT USING stadtbezirk_nr::INT,
    ALTER COLUMN personen_in__einpersonenhaushalten
        TYPE INT USING personen_in__einpersonenhaushalten::INT,
    ALTER COLUMN personen_in_haushalten_ehepaare_ohne_kinder
        TYPE INT USING personen_in_haushalten_ehepaare_ohne_kinder::INT,
    ALTER COLUMN personen_in_haushalten_ehepaare_mit_kindern
        TYPE INT USING personen_in_haushalten_ehepaare_mit_kindern::INT,
    ALTER COLUMN personen_in_alleinerziehende_haushalte
        TYPE INT USING personen_in_alleinerziehende_haushalte::INT,
    ALTER COLUMN personen_in_sonstigen_mehrpersonenhaushalten
        TYPE INT USING personen_in_sonstigen_mehrpersonenhaushalten::INT,
    ALTER COLUMN personen_in_haushalten_insgesamt
        TYPE INT USING personen_in_haushalten_insgesamt::INT,
    ALTER COLUMN personen_in_gemeinschaftsunterkuenften
        TYPE INT USING personen_in_gemeinschaftsunterkuenften::INT;

-- 4.3 Datentypen konvertieren: Baudaten TEXT -> DATE und NUMERIC
ALTER TABLE baustellen
    ALTER COLUMN von
        TYPE DATE USING TO_DATE(von, 'MM-DD-YY'),
    ALTER COLUMN bis
        TYPE DATE USING TO_DATE(bis, 'MM-DD-YY'),
    ALTER COLUMN ostwert
        TYPE NUMERIC USING ostwert::NUMERIC,
    ALTER COLUMN hochwert
        TYPE NUMERIC USING hochwert::NUMERIC;


-- ============================================================
-- SCHRITT 5: QUALITAETSKONTROLLE
-- ============================================================

-- 5.1 Anzahl Datensaetze pruefen
SELECT COUNT(*) AS anzahl FROM stadtbezirke;  -- Erwartet: 12
SELECT COUNT(*) AS anzahl FROM strassen;       -- Erwartet: 4120
SELECT COUNT(*) AS anzahl FROM baustellen;     -- Erwartet: 28
SELECT COUNT(*) AS anzahl FROM bevolkerung;    -- Erwartet: 12

-- 5.2 NULL-Werte pruefen
SELECT
    COUNT(*)                           AS datensaetze_gesamt,
    COUNT(stadtbezirk)                 AS mit_bezirksname,
    COUNT(personen_in_haushalten_insgesamt) AS mit_bevoelkerung
FROM bevolkerung;

-- 5.3 Duplikate pruefen
SELECT stadtbezirk, COUNT(*)
FROM bevolkerung
GROUP BY stadtbezirk
HAVING COUNT(*) > 1;

-- 5.4 Gesamtbevoelkerung Dortmund berechnen (Kontrolle)
SELECT SUM(personen_in_haushalten_insgesamt) AS gesamtbevoelkerung_dortmund
FROM bevolkerung;


-- ============================================================
-- SCHRITT 6: ANALYSE - Last Mile Delivery fuer Amazon
-- ============================================================

-- 6.1 Bevoelkerung pro Bezirk (Lieferpotenzial)
SELECT
    stadtbezirk_nr,
    stadtbezirk,
    personen_in_haushalten_insgesamt                          AS bevoelkerung_gesamt,
    personen_in__einpersonenhaushalten                        AS einpersonenhaushalte,
    ROUND(personen_in__einpersonenhaushalten * 100.0
          / personen_in_haushalten_insgesamt, 1)              AS anteil_single_pct
FROM bevolkerung
ORDER BY bevoelkerung_gesamt DESC;

-- 6.2 Baustellen pro Bezirk (Lieferrisiko)
SELECT
    stadtbezirk,
    COUNT(*)    AS anzahl_baustellen,
    MIN(von)    AS frueheste_baustelle,
    MAX(bis)    AS spaeteste_baustelle
FROM baustellen
GROUP BY stadtbezirk
ORDER BY anzahl_baustellen DESC;

-- 6.3 Hauptanalyse: Lieferpotenzial vs. Lieferrisiko pro Bezirk
-- Hohe Bevoelkerung + wenige Baustellen = optimaler Bezirk fuer Amazon
SELECT
    b.stadtbezirk_nr,
    b.stadtbezirk,
    b.personen_in_haushalten_insgesamt AS bevoelkerung_gesamt,
    b.personen_in__einpersonenhaushalten AS einpersonenhaushalte,
    COUNT(ba.stadtbezirk) AS anzahl_baustellen,
    -- Risk Score: je mehr Baustellen, desto hoeher das Lieferrisiko
    CASE
        WHEN COUNT(ba.stadtbezirk) = 0 THEN 'Niedrig'
        WHEN COUNT(ba.stadtbezirk) BETWEEN 1 AND 3 THEN 'Mittel'
        ELSE 'Hoch'
    END AS lieferrisiko,
    -- Prioritaet fuer Amazon: hohe Bevoelkerung + niedriges Risiko
    CASE
        WHEN COUNT(ba.stadtbezirk) = 0
             AND b.personen_in_haushalten_insgesamt > 45000 THEN 'Hoch'
        WHEN COUNT(ba.stadtbezirk) <= 2
             AND b.personen_in_haushalten_insgesamt > 35000 THEN 'Mittel'
        ELSE 'Niedrig'
    END AS lieferprioritat
FROM bevolkerung b
LEFT JOIN baustellen ba ON b.stadtbezirk = ba.stadtbezirk
GROUP BY
    b.stadtbezirk_nr,
    b.stadtbezirk,
    b.personen_in_haushalten_insgesamt,
    b.personen_in__einpersonenhaushalten
ORDER BY b.stadtbezirk_nr;

-- 6.4 Top 3 Bezirke fuer Amazon Lieferung (beste Kombination)
SELECT
    b.stadtbezirk,
    b.personen_in_haushalten_insgesamt AS bevoelkerung,
    COUNT(ba.stadtbezirk)             AS baustellen,
    -- Einfacher Score: Bevoelkerung geteilt durch (Baustellen + 1)
    ROUND(b.personen_in_haushalten_insgesamt::NUMERIC
          / (COUNT(ba.stadtbezirk) + 1), 0)  AS lieferscore
FROM bevolkerung b
LEFT JOIN baustellen ba ON b.stadtbezirk = ba.stadtbezirk
GROUP BY
    b.stadtbezirk,
    b.personen_in_haushalten_insgesamt
ORDER BY lieferscore DESC
LIMIT 3;

-- 6.5 Aktive Baustellen die noch laufen (Stand heute)
SELECT
    art_der_baumassnahme,
    auftraggeber,
    einschraenkung,
    von,
    bis,
    stadtbezirk,
    bis - CURRENT_DATE AS verbleibende_tage
FROM baustellen
WHERE bis >= CURRENT_DATE
ORDER BY bis ASC;


-- ============================================================
-- SCHRITT 7: VIEW ERSTELLEN FUER POWER BI
-- Dieser View wird direkt in Power BI importiert
-- ============================================================

CREATE OR REPLACE VIEW delivery_analysis AS
SELECT
    b.stadtbezirk_nr,
    b.stadtbezirk,
    b.personen_in_haushalten_insgesamt AS bevoelkerung_gesamt,
    b.personen_in__einpersonenhaushalten AS einpersonenhaushalte,
    COUNT(ba.stadtbezirk) AS anzahl_baustellen,
    CASE
        WHEN COUNT(ba.stadtbezirk) = 0 THEN 'Niedrig'
        WHEN COUNT(ba.stadtbezirk) BETWEEN 1 AND 3 THEN 'Mittel'
        ELSE 'Hoch'
    END                                                       AS lieferrisiko,
    CASE
        WHEN COUNT(ba.stadtbezirk) = 0
             AND b.personen_in_haushalten_insgesamt > 45000 THEN 'Hoch'
        WHEN COUNT(ba.stadtbezirk) <= 2
             AND b.personen_in_haushalten_insgesamt > 35000 THEN 'Mittel'
        ELSE 'Niedrig'
    END                                                       AS lieferprioritat,
    ROUND(b.personen_in_haushalten_insgesamt::NUMERIC
          / (COUNT(ba.stadtbezirk) + 1), 0)                  AS lieferscore
FROM bevolkerung b
LEFT JOIN baustellen ba ON b.stadtbezirk = ba.stadtbezirk
GROUP BY
    b.stadtbezirk_nr,
    b.stadtbezirk,
    b.personen_in_haushalten_insgesamt,
    b.personen_in__einpersonenhaushalten
ORDER BY b.stadtbezirk_nr;

-- View pruefen
SELECT * FROM delivery_analysis
ORDER BY lieferscore DESC;


