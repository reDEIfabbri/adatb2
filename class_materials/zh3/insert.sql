-- 1. Ügyfelek (várható azonosítók: 10100 .. 10102)
INSERT INTO ugyfel (nev, telefonszam, email)
VALUES ('Kovács Béla', '+36301112233', 'kovacs.bela@pelda.hu');

INSERT INTO ugyfel (nev, telefonszam, email)
VALUES ('Molnár Anna', '+36204445566', 'molnar.anna@pelda.hu');

INSERT INTO ugyfel (nev, telefonszam, email)
VALUES ('Pannon Futár Kft.', '+36707778899', 'flotta@pannonfutar.hu');

-- 2. Járművek (várható azonosítók: 50200 .. 50203)
INSERT INTO jarmu (ugyfel_id, rendszam, marka, evjarat)
VALUES (10100, 'ABC-123', 'Volkswagen Golf', 2018);

INSERT INTO jarmu (ugyfel_id, rendszam, marka, evjarat)
VALUES (10101, 'KLM-456', 'Toyota Corolla', 2021);

INSERT INTO jarmu (ugyfel_id, rendszam, marka, evjarat)
VALUES (10102, 'AA-BC-789', 'Ford Transit', 2023);

INSERT INTO jarmu (ugyfel_id, rendszam, marka, evjarat)
VALUES (10102, 'AA-DE-321', 'Renault Master', 2022);

-- 3. Szerelők (várható azonosítók: 200 .. 202)
INSERT INTO szerelo (szerelo_nev, szakterulet, oradij)
VALUES ('Varga István', 'Motor és váltó', 18000);

INSERT INTO szerelo (szerelo_nev, szakterulet, oradij)
VALUES ('Kiss Tamás', 'Futómű és fék', 15000);

INSERT INTO szerelo (szerelo_nev, szakterulet, oradij)
VALUES ('Németh Gergő', 'Autóvillamosság', 20000);

-- 4. Munkalapok (várható azonosítók: 1 .. 5)
INSERT INTO munkalap (jarmu_id, szerelo_id, hiba_leiras, statusz, becsult_ar, hatarido)
VALUES (50200, 200, 'Vezérléscsere és olajcsere', 'FOLYAMATBAN', 240000, DATE '2026-11-15');

INSERT INTO munkalap (jarmu_id, szerelo_id, hiba_leiras, statusz, becsult_ar, hatarido)
VALUES (50201, 201, 'Első fékbetét és tárcsa csere', 'LEZART', 95000, DATE '2026-10-20');

INSERT INTO munkalap (jarmu_id, szerelo_id, hiba_leiras, statusz, becsult_ar, hatarido)
VALUES (50202, 202, 'Generátor javítás és diagnosztika', 'FOLYAMATBAN', 135000, DATE '2027-01-20');

INSERT INTO munkalap (jarmu_id, szerelo_id, hiba_leiras, statusz, becsult_ar, hatarido)
VALUES (50203, 200, 'Turbófeltöltő felújítás', 'FOLYAMATBAN', 380000, DATE '2026-11-28');

INSERT INTO munkalap (jarmu_id, szerelo_id, hiba_leiras, statusz, becsult_ar, hatarido)
VALUES (50200, 201, 'Futómű állítás', 'FELVEVE', 35000, DATE '2027-02-05');

COMMIT;