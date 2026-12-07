-- 1. Brigádok (várható azonosítók: 13500 .. 13503)
INSERT INTO brigad (brigad_nev, vezeto_nev, meret)
VALUES ('Alfa Kőműves Brigád', 'Kovács János', 8);

INSERT INTO brigad (brigad_nev, vezeto_nev, meret)
VALUES ('Béta Villanyszerelők', 'Nagy Péter', 5);

INSERT INTO brigad (brigad_nev, vezeto_nev, meret)
VALUES ('Gamma Tetőfedők', 'Szabó László', 6);

INSERT INTO brigad (brigad_nev, vezeto_nev, meret)
VALUES ('Delta Burkoló Csapat', 'Tóth Gábor', 4);

-- 2. Megrendelők (várható azonosítók: 34600 .. 34602)
INSERT INTO megrendelo (megrendelo_nev, szamlazasi_cim, telefonszam, email)
VALUES ('Napfény Lakópark Kft.', '1117 Budapest, Budafoki út 56.', '+36301234567', 'info@napfenylakopark.hu');

INSERT INTO megrendelo (megrendelo_nev, szamlazasi_cim, telefonszam, email)
VALUES ('Tisza Logisztika Zrt.', '6728 Szeged, Dorozsmai út 14.', '+36209876543', 'iroda@tiszalogisztika.hu');

INSERT INTO megrendelo (megrendelo_nev, szamlazasi_cim, telefonszam, email)
VALUES ('Horváth Éva', '9024 Győr, Baross Gábor út 22.', '+36705551234', 'horvath.eva@pelda.hu');

-- 3. Projektek (várható azonosítók: 150000 .. 150004)
INSERT INTO projekt (megrendelo_id, munkavegzes_cim, statusz, koltseg)
VALUES (34600, '1117 Budapest, Kondorosi út 12.', 'FOLYAMATBAN', 45000000);

INSERT INTO projekt (megrendelo_id, munkavegzes_cim, statusz, koltseg)
VALUES (34600, '1119 Budapest, Fehérvári út 88.', 'TERVEZETT', 18500000);

INSERT INTO projekt (megrendelo_id, munkavegzes_cim, statusz, koltseg)
VALUES (34601, '6728 Szeged, Ipari park 4.', 'FOLYAMATBAN', 92000000);

INSERT INTO projekt (megrendelo_id, munkavegzes_cim, statusz, koltseg)
VALUES (34602, '9024 Győr, Kisfaludy utca 9.', 'LEZART', 6800000);

INSERT INTO projekt (megrendelo_id, munkavegzes_cim, statusz, koltseg)
VALUES (34601, '6725 Szeged, Kálvária sgt. 31.', 'FOLYAMATBAN', 12400000);

-- 4. Projekt-brigád hozzárendelések (várható azonosítók: 1 .. 6)
INSERT INTO projekt_brigad (projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum)
VALUES (150000, 13500, DATE '2025-09-01', DATE '2025-12-15');

INSERT INTO projekt_brigad (projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum)
VALUES (150000, 13501, DATE '2025-10-01', DATE '2026-01-20');

INSERT INTO projekt_brigad (projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum)
VALUES (150001, 13502, DATE '2027-03-01', DATE '2027-08-31');

INSERT INTO projekt_brigad (projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum)
VALUES (150002, 13500, DATE '2026-09-01', DATE '2027-05-30');

INSERT INTO projekt_brigad (projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum)
VALUES (150003, 13503, DATE '2025-03-01', DATE '2025-05-15');

INSERT INTO projekt_brigad (projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum)
VALUES (150004, 13503, DATE '2025-11-01', DATE '2026-02-28');

COMMIT;