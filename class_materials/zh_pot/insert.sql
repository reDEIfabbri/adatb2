-- 1. Ingatlanok (várható azonosítók: 10100 .. 10103)
INSERT INTO ingatlan (helyrajzi_szam, telepules, energia_kod, alapterulet)
VALUES ('1452/3', 'Pécs', 'A', 84.50);

INSERT INTO ingatlan (helyrajzi_szam, telepules, energia_kod, alapterulet)
VALUES ('8820/12', 'Budapest', 'B', 52.00);

INSERT INTO ingatlan (helyrajzi_szam, telepules, energia_kod, alapterulet)
VALUES ('310/4', 'Győr', 'A', 135.75);

INSERT INTO ingatlan (helyrajzi_szam, telepules, energia_kod, alapterulet)
VALUES ('994/1', 'Szeged', 'C', 68.20);

-- 2. Ügynökök (várható azonosítók: 200 .. 203)
INSERT INTO ugynok (ugynok_nev, telefonszam, szakterulet, alapber)
VALUES ('Kovács Gergely', '+36301112233', 'Lakossági', 450000);

INSERT INTO ugynok (ugynok_nev, telefonszam, szakterulet, alapber)
VALUES ('Szabó Eszter', '+36204445566', 'Üzleti', 520000);

INSERT INTO ugynok (ugynok_nev, telefonszam, szakterulet, alapber)
VALUES ('Tóth Barnabás', '+36707778899', 'Lakossági', 420000);

INSERT INTO ugynok (ugynok_nev, telefonszam, szakterulet, alapber)
VALUES ('Horváth Lilla', '+36309998877', 'Ipari', 480000);

-- 3. Megbízások (várható azonosítók: 1 .. 5)
INSERT INTO megbizas (ingatlan_id, ugynok_id, leiras, statusz, iranyar, hatarido)
VALUES (10100, 200, 'Felújított családi ház kerttel', 'AKTIV', 78000000, DATE '2027-02-15');

INSERT INTO megbizas (ingatlan_id, ugynok_id, leiras, statusz, iranyar, hatarido)
VALUES (10101, 201, 'Belvárosi tégla lakás erkéllyel', 'ELADVA', 48000000, DATE '2026-11-20');

INSERT INTO megbizas (ingatlan_id, ugynok_id, leiras, statusz, iranyar, hatarido)
VALUES (10102, 200, 'Új építésű ikerház garázzsal', 'AKTIV', 92000000, DATE '2027-04-10');

INSERT INTO megbizas (ingatlan_id, ugynok_id, leiras, statusz, iranyar, hatarido)
VALUES (10103, 202, 'Csendes utcai földszinti lakás', 'FELFUGGESZTVE', 32000000, DATE '2027-01-30');

INSERT INTO megbizas (ingatlan_id, ugynok_id, leiras, statusz, iranyar, hatarido)
VALUES (10100, 201, NULL, 'TERVEZETT', 52000000, DATE '2027-05-01');
