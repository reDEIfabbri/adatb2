# Adatbázisok 2 – Összetett PótZH Gyorssegédlet ⚡

> **Cél: gyorsaság.** Nem kell érteni mindent elölről – meg kell találni a mintát 10 másodperc alatt, átírni a neveket, lefuttatni, továbblépni.
> A PótZH **mindhárom ZH anyagát** lefedi (ZH1: SQL alapok · ZH2: PL/SQL programok · ZH3: komplex – szekvencia, saját hibák, zárolás, dinamikus SQL, job). **40% = átmentél.**
>
> Mélyebb magyarázatok: [ZHjegyzet.md](ZHjegyzet.md) (SQL), [zh2/proba_zh_fogalmak.md](zh2/proba_zh_fogalmak.md) és [zh2/zh2_felkeszito.md](zh2/zh2_felkeszito.md) (PL/SQL).

---

## Tartalom

0. [Taktika – hogyan ne fogyj ki az időből](#taktika)
1. [**GYORSKERESŐ: feladat szövege → minta**](#gyorskereso)
2. [ZH környezet, PL/SQL Developer, futtatás](#kornyezet)
3. **A – SQL (ZH1 anyag)**
   [A1 Séma](#a1) · [A2 Tábla + megszorítás](#a2) · [A3 Beszúrás](#a3) · [A4 Másolat + MERGE](#a4) · [A5 Szétválogatás](#a5) · [A6 UPDATE/DELETE](#a6) · [A7 Lekérdezések](#a7) · [A8 Nézet](#a8) · [A9 ALTER](#a9) · [A10 Függvények](#a10)
4. **B – PL/SQL (ZH2 anyag)**
   [B1 Blokk, változók](#b1) · [B2 SELECT INTO + kivételek](#b2) · [B3 0/1/több elágazás](#b3) · [B4 Eljárás, függvény](#b4) · [B5 Kurzorok](#b5) · [B6 Objektumtípus + lista](#b6) · [B7 Lista feltöltése](#b7) · [B8 Asszociatív tömb](#b8) · [B9 Csomag](#b9) · [B10 CASE](#b10) · [B11 Kollekció metódusok](#b11)
5. **C – Komplex (ZH3 anyag)**
   [C1 Szekvencia + trigger](#c1) · [C2 Triggerek](#c2) · [C3 Saját hibák csomag](#c3) · [C4 Kivételkezelés teljesen](#c4) · [C5 Tranzakció, zárolás](#c5) · [C6 Dinamikus SQL](#c6) · [C7 JOB (DBMS_SCHEDULER)](#c7) · [C8 Nézetek, ideiglenes tábla](#c8) · [C9 Adatszótár](#c9)
6. **D – Kidolgozott ZH-k**
   [D1 ZH1](#d1) · [D2 ZH1 pót](#d2) · [D3 ZH2](#d3) · [D4 ZH2 pót](#d4) · [D5 ZH2 próba](#d5) · [D6 ZH3 próba](#d6) · [**D7 ZH3**](#d7) · [**D8 PótZH (2026-12-08)**](#d8) ([saját hibáid](#d8-hibak))
   **E – [Várható új feladattípusok](#e)** (órán volt, ZH-ban még nem)
   [E1 Autonóm napló](#e1) · [E2 History eljárás](#e2) · [E3 Oszlopstatisztika](#e3) · [E4 DDL generálás](#e4) · [E5 Dinamikus BULK COLLECT](#e5) · [E6 MULTISET](#e6) · [E7 Függvény SELECT-ben](#e7) · [E8 OUT paraméterek](#e8) · [E9 CASE elosztó](#e9) · [E10 %ROWTYPE másolás](#e10) · [E11 TOP-N nézet](#e11) · [E12 Utólagos megszorítás](#e12) · [E13 CLOB](#e13) · [E14 Zárolás, deadlock](#e14) · [E15 Újrafordítás](#e15) · [E16 Szabály trigger](#e16)
7. [Pánikgomb: hibaüzenet → megoldás](#panik)
8. [Elmélet villámkártyák](#elmelet)

---

<a id="taktika"></a>
## 0. Taktika – hogyan ne fogyj ki az időből

**ZH előtt (otthon):**
- [ ] Minden **D** részbeli megoldást egyszer **gépeld be és futtasd le** PL/SQL Developerben. A kéz megtanulja a szintaxist – a ZH-n nem lesz idő gondolkodni rajta.
- [ ] A repó maradjon **publikus**, és a ZH alatt **NE módosítsd / pusholj** (szabályzat!). Mindent a ZH előtt pusholj fel.
- [ ] Nyisd meg ezt a fájlt a GitHubon, és jegyezd meg a címét – a ZH-n csak a felügyeleti program Chrome-ja használható.

> **Legközelebbi minta: [D8 – az éles pótZH](#d8).** 8 feladat, a 7–8. együtt 20 pont, és mindkettő a [D7](#d7)-ből átírható. A múltkor a 4. feladatnál elfogyott az idő – ezért: **1 → 2 → 3 → 8 → 7 → 6 → 5 → 4**.

**ZH közben:**
1. **Első 3 perc:** olvasd végig az összes feladatot, és írd a lap szélére a pontszámokat. **A legtöbb pont / legkevesebb gépelés feladattal kezdj.**
2. **Beugró feladatot (séma, init.sql) azonnal** – nélküle semmi sem fut.
3. Feladatonként **külön `.sql` fájl** a `zh` mappában (`1.sql`, `2.sql`, …), **folyamatosan ments** (Ctrl+S).
4. **Minden objektum után azonnal teszt** (1-2 soros teszt blokk). Hibás / nem forduló kód = **0 pont** az adott feladatra – inkább legyen egyszerűbb, de forduljon.
5. Ha egy feladat 5 percnél tovább nem megy: **hagyd ott működő állapotban**, menj tovább, a végén visszajössz.
6. **Ne másolj be egyben kódblokkokat** (se innen, se netről) – a szabály szerint az 0 pont. A minták itt **vázak**: gépeld be, és közben írd át a neveket a feladat szerintire.
7. Utolsó 5 perc: minden fájl mentve? → ZIP a teljes `<név_neptun>_adatb2_...` mappáról (benne a `zh` mappa és mindaz, amit a felügyeleti program létrehozott).

**Tilos:** AI (ChatGPT, Claude, Copilot, a Google AI chatje), „írj egy kódot ami…” jellegű keresés, chat, Drive/Docs, saját másik böngésző, VM, privát repó megnyitása.

---

<a id="gyorskereso"></a>
## 1. GYORSKERESŐ: ha ezt olvasod a feladatban → ezt használd

| Feladat szövegében… | Megoldás kulcsszava | Ugrás |
|---|---|---|
| „hozz létre sémát / felhasználót”, „ha létezik, dobd el előtte” | `CREATE USER`, `DROP USER … CASCADE` dinamikusan | [A1](#a1) |
| „adj megfelelő jogot a sémának” (típushoz / triggerhez / jobhoz) | `GRANT CREATE TYPE / TRIGGER / JOB` | [A1](#a1) |
| „kötelezően töltendő” | `NOT NULL` | [A2](#a2) |
| „egyedi névvel, utaljon az objektumra, oszlopra és típusra” | `tabla_oszlop_pk/fk/uk/ck` | [A2](#a2) |
| „legalább 10 karakter”, „0-nál nagyobb” | `CHECK (LENGTH(x) >= 10)`, `CHECK (ar > 0)` | [A2](#a2) |
| „egyszerre / egyetlen utasítással töltsd fel (több táblát)” | `INSERT ALL … SELECT * FROM dual` | [A3](#a3) |
| „óra, perc, másodperc nélkül”, „jövőbeli dátum” | `TRUNC(SYSDATE)`, `TRUNC(SYSDATE) + 14` | [A3](#a3) |
| „szerkezete egyezzen meg, de ne tartalmazzon adatot”, „tilos CREATE TABLE oszlopfelsorolással” | `CREATE TABLE x AS SELECT * FROM y WHERE 1 = 0` | [A4](#a4) |
| „ha még nem létezik, szúrja be”, „bármennyiszer lefuttatható”, „tilos DELETE/TRUNCATE” | `MERGE … WHEN NOT MATCHED THEN INSERT` | [A4](#a4) |
| „válogasd szét … ha régebbi → A tábla, különben → B tábla” | `INSERT FIRST WHEN … ELSE …` | [A5](#a5) |
| „félévnél régebbi” | `datum < ADD_MONTHS(SYSDATE, -6)` | [A5](#a5) |
| „emeld meg X%-kal azokat, amelyek(et) már…” | `UPDATE … SET ar = ar * 1.2 WHERE EXISTS (…)` | [A6](#a6) |
| „minden sor mellett jelenjen meg a csoport összege / sorszáma” | `SUM() OVER (PARTITION BY …)`, `ROW_NUMBER() OVER (…)` | [A7](#a7) |
| „akkor is, ha nincs hozzá…”, „0 darab is jelenjen meg” | `LEFT JOIN` + `COUNT(gyerek.id)` | [A7](#a7) |
| „kis- és nagybetűtől függetlenül tartalmazza” | `UPPER(x) LIKE '%A%'` | [A7](#a7) |
| „csak azok, ahol a darabszám < 3” | `HAVING COUNT(…) < 3` | [A7](#a7) |
| „ABC sorrendben a legutolsó / az első N” | `MAX(nev)` al-lekérdezés vagy `FETCH FIRST n ROWS ONLY` | [A7](#a7) |
| „pipe (\|) / vessző / pontosvessző karakterrel elválasztva” | `LISTAGG(nev, '\|') WITHIN GROUP (ORDER BY nev)` | [A8](#a8) |
| „nézet”, „csak ahol legalább egy … tartozik” | `CREATE OR REPLACE VIEW` + `JOIN` (nem LEFT) | [A8](#a8) |
| „kérdezd le X-et a változóba” | `SELECT … INTO` | [B2](#b2) |
| „kezeld a nincs adat / túl sok sor kivételeket” | `NO_DATA_FOUND`, `TOO_MANY_ROWS` | [B2](#b2) |
| „ha 0 db → szöveg, ha 1 → az az egy, ha több → összefűzve” | **COUNT → IF / ELSIF / ELSE + LISTAGG** | [B3](#b3) |
| „OUT paramétere legyen”, „kimenő paraméter” | `p_x OUT VARCHAR2` | [B4](#b4) |
| „explicit kurzor, a kurzor kezelését az Oracle végezze” | `CURSOR c IS …` + `FOR r IN c LOOP` | [B5](#b5) |
| „implicit kurzorral járd be” | `FOR r IN (SELECT …) LOOP` | [B5](#b5) |
| „objektumtípus”, „attribútumai”, „konstruktor” | `CREATE TYPE … AS OBJECT` + `CONSTRUCTOR FUNCTION` | [B6](#b6) |
| „paraméter nélküli konstruktor” | `CONSTRUCTOR FUNCTION t RETURN SELF AS RESULT` | [B6](#b6) |
| „kétparaméteres konstruktor, a harmadik fixen X” | `SELF.attr := X; RETURN;` | [B6](#b6) |
| „típuslista, amely … objektumokat tárolja” | `CREATE TYPE t_list AS TABLE OF t` | [B6](#b6) |
| „a függvény visszatérési értéke a lista típus” | `SELECT t(…) BULK COLLECT INTO v_lista` | [B7](#b7) |
| „térjen vissza a listával, amiben pontosan 1 elem van” | `RETURN t_list(t('Nincs adat','Nincs adat'))` | [B7](#b7) |
| „asszociatív tömb”, „index legyen az azonosító szöveggé alakítva” | `INDEX BY VARCHAR2(40)`, `TO_CHAR(id)`, `FIRST/NEXT` | [B8](#b8) |
| „csomag (fejléc és törzs)”, „inicializációs blokk” | `PACKAGE` + `PACKAGE BODY … BEGIN … END;` | [B9](#b9) |
| „privát változó” | a **BODY**-ban deklarálva (nem a specben) | [B9](#b9) |
| „összetett CASE WHEN” | `v := CASE WHEN a AND b THEN … END;` | [B10](#b10) |
| „fixen 1 karakter hosszú szöveg – nem varchar2” | `CHAR(1)` | [D8](#d8) |
| „összesen 6 számjegy hosszan, ebből 2 tizedesjegy” | `NUMBER(6, 2)` | [D8](#d8) |
| „azonosító automatikusan, X értéktől induljon”, „az insertet ne módosítsd” | `SEQUENCE START WITH X` + `BEFORE INSERT` trigger | [C1](#c1) |
| „naplózási mezők: létrehozás ideje, módosítás ideje, OS felhasználó, I/U/D, verziószám” | `BEFORE INSERT OR UPDATE` trigger, `INSERTING`, `sys_context('USERENV', 'OS_USER')` | [D7](#d7) |
| „hibanapló saját táblával és csomaggal”, „1-től induló azonosító”, „hol történt a hiba” | tábla + szekvencia + autonóm `naploz` eljárás, `dbms_utility.format_error_backtrace` | [D7](#d7) |
| „naplózd / történeti tábla / ki és mikor módosította” | `AFTER INSERT OR UPDATE OR DELETE … FOR EACH ROW` | [C2](#c2) |
| „csomag a saját hibák kezelésére, -20100 hibakód” | `EXCEPTION` + `PRAGMA EXCEPTION_INIT` | [C3](#c3) |
| „dobd a … hibát”, „dobd tovább”, „általános alkalmazáshiba szöveges üzenettel” | `RAISE_APPLICATION_ERROR`, `RAISE;` | [C4](#c4) |
| „írasd ki a hibát, a paramétereket és az eljárás nevét” | `SQLERRM`, `c_eljaras CONSTANT` | [C4](#c4) |
| „más tranzakció ne tudja párhuzamosan módosítani a tranzakció végéig” | `SELECT … FOR UPDATE` | [C5](#c5) |
| „zárold a táblát” | `LOCK TABLE t IN EXCLUSIVE MODE` | [C5](#c5) |
| „naplózás akkor is maradjon meg, ha rollback van” | `PRAGMA AUTONOMOUS_TRANSACTION` | [C5](#c5) |
| „dinamikus SQL”, „paramétereket ne szövegösszefűzéssel égesd bele” | `EXECUTE IMMEDIATE … USING`, `OPEN c FOR … USING` | [C6](#c6) |
| „csak a ténylegesen megadott (nem null) feltételekre szűrjön” | `IF p IS NOT NULL THEN … AND x = :p ELSE … AND :p IS NULL` | [D7](#d7) 4. |
| „hiba esetén írd ki a konzolra …, és a módosítás ne történjen meg” | helyi kivétel + `v_uzenet`, `ROLLBACK` + `dbms_output` | [D8](#d8) 7. |
| „szöveges indexű asszociatív tömb … fűzd össze ' \| ' karakterrel” | `INDEX BY VARCHAR2(40)`, `FIRST` / `NEXT` | [D8](#d8) 6. |
| „többágú elágazással (ne IF szerkezettel)” | `CASE v_db WHEN 0 THEN … WHEN 1 THEN … ELSE … END CASE;` | [D8](#d8) 6. |
| „gondoskodj a nyitva maradt erőforrások lezárásáról” | `IF c%ISOPEN THEN CLOSE c; END IF;` az EXCEPTION-ben | [C6](#c6) |
| „ütemezett feladat”, „job”, „kézi elindítás” | `DBMS_SCHEDULER.CREATE_JOB` / `RUN_JOB` | [C7](#c7) |
| „nézeten keresztül csak olyat lehessen beszúrni…” | `WITH CHECK OPTION` | [C8](#c8) |
| „ideiglenes tábla (session / tranzakció végéig)” | `CREATE GLOBAL TEMPORARY TABLE … ON COMMIT …` | [C8](#c8) |
| „minden oszlopára / bármely táblára”, „az oszlopokat az adatszótárból” | `user_tab_columns` ciklus + `EXECUTE IMMEDIATE … INTO` | [E3](#e3) |
| „generáld le (és futtasd) a CREATE TABLE utasítást” | `LISTAGG` a `user_tab_columns`-ból + `EXECUTE IMMEDIATE` | [E4](#e4) |
| „egyetlen utasítással gyűjtsd ki dinamikusan” | `EXECUTE IMMEDIATE … BULK COLLECT INTO … USING` | [E5](#e5) |
| „két lista uniója / metszete / különbsége”, „benne van-e a listában” | `MULTISET UNION/INTERSECT/EXCEPT`, `MEMBER OF` | [E6](#e6) |
| „használd a függvényt lekérdezésben”, „alapértelmezett érték” | függvény a SELECT listában, `DEFAULT` | [E7](#e7) |
| „OUT paraméterekben a db / min / max / átlag” | egy `SELECT COUNT, MIN, MAX, AVG INTO p1, p2, …` | [E8](#e8) |
| „ne sorold fel az oszlopokat”, „másold le a sort” | `%ROWTYPE` + `INSERT INTO t VALUES v_sor` | [E10](#e10) |
| „csoportonként a legnagyobb / első” | `ROW_NUMBER() OVER (PARTITION BY …)` nézetben, kívül `= 1` | [E11](#e11) |
| „ha foglalt, ne várjon” | `FOR UPDATE NOWAIT` + `PRAGMA EXCEPTION_INIT(e, -54)` | [E14](#e14) |
| „érvénytelen objektumok újrafordítása”, „mitől függ” | `user_objects.status`, `user_dependencies`, `ALTER … COMPILE` | [E15](#e15) |
| „lezárt … ne legyen módosítható”, „nem lehet átfedés” | `BEFORE UPDATE … WHEN (OLD.x = …)`, utasításszintű trigger | [E16](#e16) |

---

<a id="kornyezet"></a>
## 2. ZH környezet, PL/SQL Developer, futtatás

```text
Belépés rendszergazdaként:   sys / <jelszó>   Connect as: SYSDBA
Saját sémába váltás:         ALTER SESSION SET CURRENT_SCHEMA = sema_neve;
Vagy új session:             File > New session… → user: SEMA_NEVE, jelszó (amit megadtál)
```

- **F8** = futtatás. SQL Window-ban ha **kijelölsz** egy utasítást, csak azt futtatja.
- **Több utasításos szkript** (pl. `init.sql`) → **Command Window** (File > New > Command Window), ott `@` nélkül is bemásolható/megnyitható és soronként fut, mint az SQL*Plus.
- **PL/SQL objektum** (`CREATE PROCEDURE/FUNCTION/PACKAGE/TYPE/TRIGGER`, névtelen blokk) után **mindig egy `/` külön sorban**, ha egy fájlban több utasítás van.
- **DBMS_OUTPUT**: SQL/Test Window-ban az **Output** fül; Command Window-ban előtte: `SET SERVEROUTPUT ON`.
- **Fordítási hiba megnézése:**
  ```sql
  SHOW ERRORS                                           -- Command Window-ban, közvetlenül a CREATE után
  SELECT * FROM user_errors WHERE name = 'OBJEKTUM_NEVE'; -- bárhol (NAGYBETŰVEL!)
  SELECT object_name, object_type, status FROM user_objects WHERE status = 'INVALID';
  ```
- **DML után `COMMIT;`** (SQL feladatoknál, hogy a többi session is lássa).
- Teszt objektumtípust visszaadó függvényre: `SELECT * FROM TABLE(fuggveny(1));`

---

# A – SQL (ZH1 anyag)

<a id="a1"></a>
## A1. Séma (felhasználó) létrehozása, eldobása, jogok

```sql
-- SYS-ként futtatandó!
-- 1) Ha létezik: futó sessionök kilövése + eldobás (idempotens)
DECLARE
  v_db NUMBER;
BEGIN
  FOR s IN (SELECT sid, serial# AS ser FROM v$session WHERE username = 'KONYVTAR') LOOP
    EXECUTE IMMEDIATE 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.ser || ''' IMMEDIATE';
  END LOOP;

  SELECT COUNT(*) INTO v_db FROM dba_users WHERE username = 'KONYVTAR';  -- NAGYBETŰ!
  IF v_db > 0 THEN
    EXECUTE IMMEDIATE 'DROP USER konyvtar CASCADE';
  END IF;
END;
/

-- 2) Létrehozás (jelszó idézőjelben → kis/nagybetű pontosan marad)
CREATE USER konyvtar IDENTIFIED BY "konyvtarJelszo"
  DEFAULT TABLESPACE users
  QUOTA UNLIMITED ON users;

-- 3) Jogok – inkább adj többet, mint kevesebbet:
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TYPE, CREATE TRIGGER, CREATE JOB,
      CREATE SYNONYM TO konyvtar;

-- 4) Használat
ALTER SESSION SET CURRENT_SCHEMA = konyvtar;
```

| Mihez kell jog? | GRANT |
|---|---|
| belépés | `CREATE SESSION` |
| tábla / nézet / szekvencia | `CREATE TABLE` / `CREATE VIEW` / `CREATE SEQUENCE` |
| eljárás, függvény, **csomag** | `CREATE PROCEDURE` |
| **objektumtípus, lista típus** | `CREATE TYPE` ← a ZH2 próba init.sql-je NEM adja meg! |
| **trigger** | `CREATE TRIGGER` ← a ZH3 próba init.sql-je NEM adja meg! |
| **ütemezett job** | `CREATE JOB` ← a ZH3 próba init.sql-je NEM adja meg! |
| más sémájának táblája | `GRANT SELECT, INSERT ON masik.tabla TO user;` |
| eljárás meghívása másnak | `GRANT EXECUTE ON eljaras TO user;` |
| továbbadható jog | `… WITH ADMIN OPTION` (rendszerjog) / `… WITH GRANT OPTION` (objektumjog) |
| visszavonás | `REVOKE CREATE TABLE FROM user;` |

---

<a id="a2"></a>
## A2. Tábla + megszorítások (beszédes nevekkel)

**Névkonvenció:** `<tabla>_<oszlop>_<tipus>` → `pk` elsődleges, `fk` külső, `uk` egyedi, `ck` check, `nn` not null.

```sql
-- Szülő tábla ELŐBB!
CREATE TABLE kategoria (
  id          NUMBER,
  megnevezes  VARCHAR2(100) CONSTRAINT kategoria_megnevezes_nn NOT NULL,
  leiras      VARCHAR2(500),
  CONSTRAINT kategoria_id_pk PRIMARY KEY (id)
);

CREATE TABLE termek (
  id            NUMBER,
  nev           VARCHAR2(100) CONSTRAINT termek_nev_nn NOT NULL,
  ar            NUMBER(10,2),
  reg_datum     DATE DEFAULT SYSDATE,
  kategoria_id  NUMBER,
  CONSTRAINT termek_id_pk           PRIMARY KEY (id),
  CONSTRAINT termek_nev_uk          UNIQUE (nev),
  CONSTRAINT termek_ar_ck           CHECK (ar > 0),
  CONSTRAINT termek_kategoria_id_fk FOREIGN KEY (kategoria_id) REFERENCES kategoria (id)
);
```

**Ugyanez utólag (az órai stílus – „out-of-line”):**
```sql
ALTER TABLE termek ADD CONSTRAINT termek_id_pk PRIMARY KEY (id);
ALTER TABLE termek ADD CONSTRAINT termek_nev_uk UNIQUE (nev);
ALTER TABLE termek ADD CONSTRAINT termek_ar_ck CHECK (ar > 0);
ALTER TABLE termek ADD CONSTRAINT termek_kategoria_id_fk
  FOREIGN KEY (kategoria_id) REFERENCES kategoria (id) [ON DELETE CASCADE];
ALTER TABLE termek MODIFY nev CONSTRAINT termek_nev_nn NOT NULL;   -- NOT NULL csak MODIFY-jal!
```

| CHECK minták | |
|---|---|
| legalább 10 karakter | `CHECK (LENGTH(olvaso_nev) >= 10)` |
| csak bizonyos értékek | `CHECK (statusz IN ('TERVEZETT','FOLYAMATBAN','LEZART'))` |
| két oszlop viszonya | `CHECK (lejarat_datum > kivetel_datum)` |
| tartomány | `CHECK (ar BETWEEN 1 AND 1000000)` |
| formátum | `CHECK (REGEXP_LIKE(email, '^[^@]+@[^@]+\.[a-z]+$'))` |

**Egyéb:**
```sql
COMMENT ON TABLE termek IS 'Termékek alapadatai';
COMMENT ON COLUMN termek.nev IS 'Termék neve';
CREATE INDEX termek_nev_ix ON termek (nev);              -- FK-ra az Oracle NEM tesz indexet!
CREATE UNIQUE INDEX termek_kod_uix ON termek (UPPER(kod));
```

| Típus | Mire |
|---|---|
| `NUMBER`, `NUMBER(10,2)` | szám (10 jegy, ebből 2 tizedes) |
| `VARCHAR2(200)` | szöveg (változó hossz) |
| `CHAR(3)` | fix hosszú (szóközzel tölti fel!) |
| `DATE` | dátum + idő (mp pontosság) |
| `TIMESTAMP` | dátum + idő tört mp-vel |
| `CLOB` / `BLOB` | nagy szöveg / bináris |

---

<a id="a3"></a>
## A3. Beszúrás (egy sor, több sor, több tábla egyszerre)

```sql
INSERT INTO kategoria (id, megnevezes, leiras) VALUES (1, 'Elektronika', 'Kütyük');

-- „Egyetlen utasítással, egyszerre mindkét táblába” → INSERT ALL
INSERT ALL
  INTO kategoria (id, megnevezes, leiras) VALUES (1, 'Elektronika', 'Kütyük')
  INTO kategoria (id, megnevezes, leiras) VALUES (2, 'Könyv',       'Olvasnivaló')
  INTO kategoria (id, megnevezes, leiras) VALUES (3, 'Sport',       NULL)
  INTO termek (id, nev, ar, reg_datum, kategoria_id) VALUES (101, 'Laptop',  250000, DATE '2024-01-15', 1)
  INTO termek (id, nev, ar, reg_datum, kategoria_id) VALUES (102, 'Regény',    4990, TRUNC(SYSDATE) - 30, 2)
  INTO termek (id, nev, ar, reg_datum, kategoria_id) VALUES (103, 'Labda',     8900, TRUNC(SYSDATE), 3)
SELECT * FROM dual;
COMMIT;

-- Lekérdezés eredményének beszúrása
INSERT INTO kategoria_masolat (id, megnevezes, leiras)
SELECT id, megnevezes, leiras FROM kategoria WHERE id > 1;
```

> ⚠️ `INSERT ALL`-ban a `szekvencia.NEXTVAL` **minden INTO ágban ugyanazt** az értéket adja (soronként egyszer értékelődik ki). Ott írj fix id-kat.
> ⚠️ A szülő sor (kategória) kerüljön előbb a listába – a FK ellenőrzés amúgy is a végén történik, de így biztos.

**Dátumok:**
```sql
TRUNC(SYSDATE)                         -- ma, 00:00:00 (óra/perc/mp nélkül)
TRUNC(SYSDATE) + 14                    -- 2 hét múlva
ADD_MONTHS(TRUNC(SYSDATE), 1)          -- 1 hónap múlva
DATE '2025-03-01'                      -- dátum literál (ISO)
TO_DATE('2025.03.01 14:30', 'YYYY.MM.DD HH24:MI')
```

---

<a id="a4"></a>
## A4. Üres másolat tábla (CTAS) + idempotens feltöltés (MERGE)

```sql
-- Szerkezet másolása adat nélkül (oszlopfelsorolás NÉLKÜL):
CREATE TABLE kategoria_masolat AS SELECT * FROM kategoria WHERE 1 = 0;
-- (A NOT NULL átjön, a PK / FK / UK / CHECK NEM!)

-- „Ha még nem létezik, szúrja be” – bármennyiszer futtatható, DELETE nélkül:
MERGE INTO kategoria_masolat c
USING kategoria f
   ON (c.id = f.id)
WHEN NOT MATCHED THEN
  INSERT (id, megnevezes, leiras)
  VALUES (f.id, f.megnevezes, f.leiras);
COMMIT;

-- Ha a létezőt frissíteni is kell:
MERGE INTO kategoria_masolat c
USING kategoria f
   ON (c.id = f.id)
WHEN MATCHED THEN
  UPDATE SET c.megnevezes = f.megnevezes, c.leiras = f.leiras   -- az ON oszlopa (id) NEM frissíthető!
WHEN NOT MATCHED THEN
  INSERT (id, megnevezes, leiras) VALUES (f.id, f.megnevezes, f.leiras);
```

---

<a id="a5"></a>
## A5. Szétválogatás több táblába feltétel szerint

```sql
CREATE TABLE regi_termek AS SELECT * FROM termek WHERE 1 = 0;
CREATE TABLE uj_termek   AS SELECT * FROM termek WHERE 1 = 0;

INSERT FIRST                                       -- az első igaz ág nyer
  WHEN reg_datum < ADD_MONTHS(SYSDATE, -6) THEN
    INTO regi_termek (id, nev, ar, reg_datum, kategoria_id)
    VALUES (id, nev, ar, reg_datum, kategoria_id)
  ELSE
    INTO uj_termek (id, nev, ar, reg_datum, kategoria_id)
    VALUES (id, nev, ar, reg_datum, kategoria_id)
SELECT id, nev, ar, reg_datum, kategoria_id FROM termek;
COMMIT;
```
`INSERT ALL WHEN …` = minden igaz ágba beszúr (egy sor több táblába is mehet).

---

<a id="a6"></a>
## A6. UPDATE / DELETE alkérdéssel

```sql
-- „Emeld meg 20%-kal azokat a könyveket, amelyeket már legalább egyszer kikölcsönöztek”
UPDATE konyv k
   SET k.ar = k.ar * 1.2
 WHERE EXISTS (SELECT 1 FROM kolcsonzes kl WHERE kl.konyv_id = k.id);

-- Alternatíva: WHERE k.id IN (SELECT kl.konyv_id FROM kolcsonzes kl)

-- Érték átvétele másik táblából (korrelált):
UPDATE termek t
   SET t.ar = (SELECT MAX(a.uj_ar) FROM arlista a WHERE a.termek_id = t.id)
 WHERE EXISTS (SELECT 1 FROM arlista a WHERE a.termek_id = t.id);

DELETE FROM kolcsonzes kl WHERE kl.lejarat_datum < TRUNC(SYSDATE);
COMMIT;
```

---

<a id="a7"></a>
## A7. Lekérdezések – a ZH-ban visszatérő minták

**Végrehajtási sorrend:** `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY` (ezért nem használhatod a SELECT aliast WHERE-ben).

```sql
-- 1) Darabszám 0-val is (LEFT JOIN + COUNT(gyerek oszlop)), szűrés betűre és darabszámra
SELECT k.cim, k.kategoria, COUNT(kl.id) AS kolcsonzes_db   -- COUNT(*) a 0-t 1-nek számolná!
  FROM konyv k
  LEFT JOIN kolcsonzes kl ON kl.konyv_id = k.id
 WHERE UPPER(k.cim) LIKE '%A%'                                -- kis- és nagybetű egyaránt
 GROUP BY k.id, k.cim, k.kategoria
HAVING COUNT(kl.id) < 3
 ORDER BY kolcsonzes_db DESC;

-- 2) Minden sor mellé csoport-összeg és csoporton belüli sorszám (NEM GROUP BY!)
SELECT cim, kategoria, ar,
       SUM(ar)      OVER (PARTITION BY kategoria)                 AS kat_osszeg,
       ROW_NUMBER() OVER (PARTITION BY kategoria ORDER BY ar DESC) AS sorszam
  FROM konyv
 ORDER BY kategoria, sorszam;

-- 3) „Az 'A' betűt tartalmazók közül ABC sorrendben a legutolsó” + hozzá tartozók (akkor is, ha nincs)
SELECT k.*, t.*
  FROM kategoria k
  LEFT JOIN termek t ON t.kategoria_id = k.id
 WHERE k.megnevezes = (SELECT MAX(k2.megnevezes)
                         FROM kategoria k2
                        WHERE UPPER(k2.megnevezes) LIKE '%A%');

-- 4) Top-N (12c+)
SELECT * FROM termek ORDER BY ar DESC FETCH FIRST 3 ROWS ONLY;
-- régi módszer: SELECT * FROM (SELECT * FROM termek ORDER BY ar DESC) WHERE ROWNUM <= 3;

-- 5) Csoportonként a legdrágább (analitikus + szűrés külső SELECT-ben)
SELECT * FROM (
  SELECT t.*, RANK() OVER (PARTITION BY kategoria_id ORDER BY ar DESC) AS rn
    FROM termek t
) WHERE rn = 1;

-- 6) Akinek nincs egyetlen gyereke sem
SELECT k.* FROM kategoria k
 WHERE NOT EXISTS (SELECT 1 FROM termek t WHERE t.kategoria_id = k.id);

-- 7) CTE (WITH)
WITH draga AS (SELECT * FROM termek WHERE ar > 10000)
SELECT kategoria_id, COUNT(*) FROM draga GROUP BY kategoria_id;
```

| JOIN | Mit ad |
|---|---|
| `JOIN` (INNER) | csak ahol mindkét oldalon van egyezés |
| `LEFT JOIN` | bal tábla összes sora + egyezők (különben NULL) |
| `RIGHT JOIN` / `FULL JOIN` | jobb összes / mindkettő összes |
| `CROSS JOIN` | minden mindenkivel (Descartes) |

> ⚠️ **LEFT JOIN + szűrés a jobb táblára:** a `WHERE t.ar > 100` kidobja a NULL sorokat (INNER lesz belőle). Tedd az `ON`-ba: `LEFT JOIN termek t ON t.kategoria_id = k.id AND t.ar > 100`.

| Analitikus | |
|---|---|
| `ROW_NUMBER()` | 1,2,3,4 (egyenlőnél is egyedi) |
| `RANK()` | 1,2,2,4 (lyukas) |
| `DENSE_RANK()` | 1,2,2,3 |
| `SUM/AVG/COUNT/MIN/MAX(x) OVER (PARTITION BY …)` | csoport-összesítő minden sor mellé |
| `LAG(x) / LEAD(x) OVER (ORDER BY …)` | előző / következő sor értéke |

Halmazműveletek: `UNION` (ismétlés nélkül) · `UNION ALL` (mindent) · `INTERSECT` (közös) · `MINUS` (első mínusz második). Oszlopszám és típus egyezzen.

---

<a id="a8"></a>
## A8. Nézet LISTAGG-gal

```sql
-- „kategória azonosító, megnevezés, termékek száma, termékek neve pipe-pal;
--  csak ahol legalább egy termék van” → INNER JOIN (a LEFT JOIN-os 0-s sorokat úgyis kiszűrné a HAVING)
CREATE OR REPLACE VIEW v_kategoria_termekek AS
SELECT k.id                                           AS kategoria_id,
       k.megnevezes,
       COUNT(t.id)                                    AS termek_db,
       LISTAGG(t.nev, '|') WITHIN GROUP (ORDER BY t.nev) AS termekek
  FROM kategoria k
  JOIN termek t ON t.kategoria_id = k.id
 GROUP BY k.id, k.megnevezes;

SELECT * FROM v_kategoria_termekek;
```
Ha LEFT JOIN-nal csinálod: `HAVING COUNT(t.id) >= 1`.

---

<a id="a9"></a>
## A9. ALTER TABLE gyorslista (ha elrontottad, ne kezdd újra)

```sql
ALTER TABLE termek ADD (keszlet NUMBER DEFAULT 0 NOT NULL);
ALTER TABLE termek MODIFY (nev VARCHAR2(300));
ALTER TABLE termek MODIFY (leiras NULL);                 -- NOT NULL levétele
ALTER TABLE termek RENAME COLUMN nev TO megnevezes;
ALTER TABLE termek DROP COLUMN keszlet;
ALTER TABLE termek DROP CONSTRAINT termek_ar_ck;
ALTER TABLE termek MODIFY CONSTRAINT termek_ar_ck DISABLE;   -- / ENABLE
ALTER TABLE termek RENAME TO aru;
TRUNCATE TABLE termek;                                    -- gyors ürítés, nincs ROLLBACK
DROP TABLE termek CASCADE CONSTRAINTS PURGE;              -- FK-k is mennek, lomtár nélkül
```

---

<a id="a10"></a>
## A10. Gyakori függvények

| Kategória | Függvény | Példa |
|---|---|---|
| NULL | `NVL(x, d)` / `NVL2(x, ha_nem_null, ha_null)` / `COALESCE(a, b, c)` | `NVL(ar, 0)` |
| Feltétel | `CASE WHEN … THEN … ELSE … END` / `DECODE(x, 1,'egy', 2,'kettő', 'más')` | |
| Szöveg | `UPPER LOWER INITCAP LENGTH SUBSTR(s, kezd, hossz) INSTR(s, 'x') REPLACE TRIM LPAD RPAD` | `SUBSTR(nev,1,3)` |
| Összefűzés | `a \|\| ' ' \|\| b`, `LISTAGG(x, ',') WITHIN GROUP (ORDER BY x)` | |
| Regex | `REGEXP_LIKE(s, minta)`, `REGEXP_REPLACE`, `REGEXP_SUBSTR` | |
| Szám | `ROUND(x, 2) TRUNC(x) MOD(a, b) CEIL FLOOR ABS` | |
| Dátum | `SYSDATE TRUNC(d) ADD_MONTHS(d, n) MONTHS_BETWEEN(d1, d2) LAST_DAY(d) NEXT_DAY(d, 'HÉTFŐ') EXTRACT(YEAR FROM d)` | |
| Konverzió | `TO_CHAR(d, 'YYYY.MM.DD HH24:MI') TO_DATE(s, fmt) TO_NUMBER(s) CAST(x AS VARCHAR2(10))` | |

---

# B – PL/SQL (ZH2 anyag)

<a id="b1"></a>
## B1. Blokk, változók, típusok

```sql
DECLARE
  v_szam      NUMBER := 0;
  v_szoveg    VARCHAR2(4000);
  v_datum     DATE := SYSDATE;
  v_ok        BOOLEAN := TRUE;                 -- SQL-ben NEM használható, csak PL/SQL-ben
  c_max       CONSTANT NUMBER := 100;
  v_nev       termek.nev%TYPE;                  -- oszlop típusa
  v_sor       termek%ROWTYPE;                   -- teljes sor
BEGIN
  SELECT * INTO v_sor FROM termek WHERE id = 101;
  dbms_output.put_line(v_sor.nev || ' - ' || v_sor.ar);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
END;
/
```
`:=` értékadás · `=` összehasonlítás · `||` összefűzés · `--` megjegyzés · `!=` vagy `<>` nem egyenlő · `NULL`-t csak `IS NULL`-lal vizsgálj.

**Vezérlés:**
```sql
IF v_db = 0 THEN
  …
ELSIF v_db = 1 THEN          -- ELSIF, nem ELSEIF / ELSE IF!
  …
ELSE
  …
END IF;

FOR i IN 1 .. 10 LOOP … END LOOP;
FOR i IN REVERSE 1 .. 10 LOOP … END LOOP;
WHILE v_i < 10 LOOP v_i := v_i + 1; END LOOP;
LOOP  v_i := v_i + 1;  EXIT WHEN v_i > 10;  END LOOP;
```

---

<a id="b2"></a>
## B2. SELECT … INTO + a két mumus

```sql
-- (részlet egy eljárás/függvény törzséből – v_nev és p_projekt_id ott van deklarálva)
BEGIN
  SELECT p.nev INTO v_nev FROM projekt p WHERE p.id = p_projekt_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN       -- 0 sor jött vissza
    dbms_output.put_line('Nincs ilyen projekt: ' || p_projekt_id);
  WHEN TOO_MANY_ROWS THEN       -- több mint 1 sor
    dbms_output.put_line('Túl sok sor: ' || p_projekt_id);
END;
```
- `SELECT COUNT(*)/MAX()/SUM() INTO` **soha nem** dob NO_DATA_FOUND-ot (0-t / NULL-t ad) → darabszám-ellenőrzéshez ez a jó.
- **Visszatérési értékes** változat függvényben: `WHEN NO_DATA_FOUND THEN RETURN -1; WHEN TOO_MANY_ROWS THEN RETURN -2;`

---

<a id="b3"></a>
## B3. ⭐ A „0 / 1 / több” minta (3 ZH-ban is szerepelt!)

„Számold meg… ha 0 → 'Nincs …!', ha pontosan 1 → kérdezd le azt az egyet, ha több → fűzd össze vesszővel név szerint rendezve.”

```sql
CREATE OR REPLACE FUNCTION get_termek_nevek_by_bolt(p_bolt_id IN NUMBER)
  RETURN VARCHAR2 IS
  v_db     NUMBER;
  v_eredm  VARCHAR2(4000);
BEGIN
  SELECT COUNT(*) INTO v_db
    FROM bolt_termek bt
   WHERE bt.bolt_id = p_bolt_id;

  IF v_db = 0 THEN
    v_eredm := 'Nincs termek!';
  ELSIF v_db = 1 THEN
    SELECT t.megnevezes INTO v_eredm
      FROM bolt_termek bt
      JOIN termek t ON t.id = bt.termek_id
     WHERE bt.bolt_id = p_bolt_id;
  ELSE
    SELECT LISTAGG(t.megnevezes, ',') WITHIN GROUP (ORDER BY t.megnevezes)
      INTO v_eredm
      FROM bolt_termek bt
      JOIN termek t ON t.id = bt.termek_id
     WHERE bt.bolt_id = p_bolt_id;
  END IF;

  RETURN v_eredm;                -- eljárásnál: dbms_output.put_line(v_eredm);
END get_termek_nevek_by_bolt;
/
SELECT get_termek_nevek_by_bolt(1) FROM dual;
```

---

<a id="b4"></a>
## B4. Tárolt eljárás és függvény (IN / OUT / IN OUT)

```sql
CREATE OR REPLACE PROCEDURE negyzet(p_oldal    IN  NUMBER,
                                    p_kerulet  OUT NUMBER,
                                    p_terulet  OUT NUMBER) IS
BEGIN
  p_kerulet := 4 * p_oldal;
  p_terulet := p_oldal * p_oldal;
END negyzet;
/

CREATE OR REPLACE FUNCTION get_ar(p_id IN termek.id%TYPE) RETURN NUMBER IS
  v_ar termek.ar%TYPE;
BEGIN
  SELECT ar INTO v_ar FROM termek WHERE id = p_id;
  RETURN v_ar;
EXCEPTION
  WHEN NO_DATA_FOUND THEN RETURN -1;
  WHEN TOO_MANY_ROWS THEN RETURN -2;
END get_ar;
/

-- Teszt
DECLARE
  v_k NUMBER;
  v_t NUMBER;
BEGIN
  negyzet(p_oldal => 5, p_kerulet => v_k, p_terulet => v_t);   -- nevesített paraméterátadás
  dbms_output.put_line(v_k || ' / ' || v_t);
  dbms_output.put_line(get_ar(101));
END;
/
SELECT get_ar(101) FROM dual;     -- függvény SQL-ből is (ha nincs OUT param és nem módosít adatot)
```

| Mód | Belül | Híváskor |
|---|---|---|
| `IN` (alapért.) | csak olvasható | érték / kifejezés is lehet |
| `OUT` | írható, **NULL-ról indul** | csak változó |
| `IN OUT` | olvas + ír | csak változó |

- Paraméter típusánál **NINCS méret**: `p_nev VARCHAR2` ✅, `p_nev VARCHAR2(50)` ❌
- Alapértelmezett: `p_napok IN NUMBER DEFAULT 1`
- Lokális (beágyazott) eljárás a DECLARE részben: `PROCEDURE kiir(p IN VARCHAR2) IS BEGIN … END;`

---

<a id="b5"></a>
## B5. Kurzorok – minden fajta

```sql
-- 1) „Explicit kurzor, a kezelését az Oracle végezze” → deklarált kurzor + kurzor FOR ciklus
DECLARE
  CURSOR c_dolgozok IS
    SELECT d.nev FROM reszvetel r JOIN dolgozo d ON d.id = r.dolgozo_id
     WHERE r.projekt_id = 10 ORDER BY d.nev;
BEGIN
  FOR r IN c_dolgozok LOOP              -- OPEN / FETCH / CLOSE automatikus
    dbms_output.put_line(r.nev);
  END LOOP;
END;
/

-- 2) „Implicit kurzorral járd be” → inline SELECT a FOR-ban
FOR r IN (SELECT b.napi_dij FROM berles b WHERE b.ugyfel_id = p_ugyfel_id) LOOP
  v_osszeg := v_osszeg + r.napi_dij;
END LOOP;

-- 3) Kézi OPEN / FETCH / CLOSE
DECLARE
  CURSOR c_t IS SELECT id, nev FROM termek;
  v_id  termek.id%TYPE;
  v_nev termek.nev%TYPE;
BEGIN
  OPEN c_t;
  LOOP
    FETCH c_t INTO v_id, v_nev;
    EXIT WHEN c_t%NOTFOUND;             -- FETCH UTÁN, közvetlenül!
    dbms_output.put_line(v_id || ' ' || v_nev);
  END LOOP;
  CLOSE c_t;
END;
/

-- 4) Paraméteres kurzor
DECLARE
  CURSOR c_bolt(p_termek_id NUMBER) IS
    SELECT b.nev FROM bolt_termek bt JOIN bolt b ON b.id = bt.bolt_id
     WHERE bt.termek_id = p_termek_id;
BEGIN
  FOR r IN c_bolt(5) LOOP dbms_output.put_line(r.nev); END LOOP;
END;
/

-- 5) Sorok zárolása + módosítás a kurzoron keresztül
DECLARE
  CURSOR c_upd IS SELECT id, ar FROM termek WHERE ar < 1000 FOR UPDATE;
BEGIN
  FOR r IN c_upd LOOP
    UPDATE termek SET ar = ar * 1.1 WHERE CURRENT OF c_upd;
  END LOOP;
  COMMIT;
END;
/
```

| Attribútum | Explicit kurzor (`c%…`) | Implicit, DML után (`SQL%…`) |
|---|---|---|
| `%FOUND` | utolsó FETCH hozott sort | érintett ≥ 1 sort |
| `%NOTFOUND` | utolsó FETCH nem hozott sort | 0 sort érintett |
| `%ROWCOUNT` | eddig kiolvasott sorok | érintett sorok száma |
| `%ISOPEN` | nyitva van-e | mindig FALSE |

```sql
UPDATE berles SET napi_dij = napi_dij + 1000 WHERE auto_id = p_auto_id;
dbms_output.put_line(SQL%ROWCOUNT || ' sor módosult');
```

---

<a id="b6"></a>
## B6. Objektumtípus + konstruktorok + lista típus

> Jog kell hozzá: `GRANT CREATE TYPE TO sema;` (SYS-ként). A típus **SQL szintű objektum** → `/` utána kötelező.

```sql
-- SPEC (.tps)
CREATE OR REPLACE TYPE ty_berles_type AS OBJECT (
  ugyfel_nev  VARCHAR2(200),
  rendszam    VARCHAR2(20),
  napi_dij    NUMBER,

  -- a) paraméter nélküli konstruktor
  CONSTRUCTOR FUNCTION ty_berles_type RETURN SELF AS RESULT,

  -- b) kétparaméteres konstruktor (a 3. attribútum fix érték)
  CONSTRUCTOR FUNCTION ty_berles_type(p_ugyfel_nev VARCHAR2,
                                      p_rendszam   VARCHAR2) RETURN SELF AS RESULT
);
/

-- BODY (.tpb)
CREATE OR REPLACE TYPE BODY ty_berles_type AS

  CONSTRUCTOR FUNCTION ty_berles_type RETURN SELF AS RESULT IS
  BEGIN
    SELF.ugyfel_nev := NULL;
    SELF.rendszam   := NULL;
    SELF.napi_dij   := NULL;
    RETURN;                          -- üres RETURN, nem RETURN SELF!
  END;

  CONSTRUCTOR FUNCTION ty_berles_type(p_ugyfel_nev VARCHAR2,
                                      p_rendszam   VARCHAR2) RETURN SELF AS RESULT IS
  BEGIN
    SELF.ugyfel_nev := p_ugyfel_nev;
    SELF.rendszam   := p_rendszam;
    SELF.napi_dij   := 0;            -- „automatikusan 0-ra állítja”
    RETURN;
  END;

END;
/

-- LISTA TÍPUS (beágyazott tábla)
CREATE OR REPLACE TYPE ty_berles_list AS TABLE OF ty_berles_type;
/

-- Teszt
DECLARE
  v1 ty_berles_type := ty_berles_type();                       -- paraméter nélküli
  v2 ty_berles_type := ty_berles_type('Kiss Anna', 'ABC-123');  -- saját 2 paraméteres
  v3 ty_berles_type := ty_berles_type('Nagy Béla', 'XYZ-999', 15000); -- beépített (összes attribútum)
BEGIN
  dbms_output.put_line(v2.ugyfel_nev || ' ' || v2.napi_dij);
END;
/
```
- A **beépített konstruktor** (összes attribútum sorrendben) **mindig megmarad** a sajátok mellett.
- Metódus (nem konstruktor): `MEMBER FUNCTION osszeg RETURN NUMBER` a specben, a body-ban `MEMBER FUNCTION osszeg RETURN NUMBER IS BEGIN RETURN SELF.napi_dij * 30; END;`
- Típus csak akkor írható felül `CREATE OR REPLACE`-szel, ha nem függ tőle semmi → előbb `DROP TYPE ty_berles_list;`, vagy `DROP TYPE ty_berles_type FORCE;`

---

<a id="b7"></a>
## B7. Függvény, ami listát ad vissza

```sql
CREATE OR REPLACE FUNCTION get_berlesek(p_auto_id IN NUMBER) RETURN ty_berles_list IS
  v_lista ty_berles_list := ty_berles_list();     -- inicializálás! (különben ORA-06531)
  v_id    NUMBER;
BEGIN
  -- „Először ellenőrizd, hogy létezik-e” → SELECT INTO dob NO_DATA_FOUND-ot ha nem
  SELECT a.id INTO v_id FROM auto a WHERE a.id = p_auto_id;

  -- Egy lépésben a listába (a beépített 3 paraméteres konstruktorral):
  SELECT ty_berles_type(u.nev, a.rendszam, b.napi_dij)
    BULK COLLECT INTO v_lista
    FROM berles b
    JOIN ugyfel u ON u.id = b.ugyfel_id
    JOIN auto   a ON a.id = b.auto_id
   WHERE b.auto_id = p_auto_id;

  RETURN v_lista;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    -- „pontosan 1 elemű lista a 2 paraméteres konstruktorral”
    RETURN ty_berles_list(ty_berles_type('Nincs adat', 'Nincs adat'));
END get_berlesek;
/

SELECT * FROM TABLE(get_berlesek(1));      -- teszt
SELECT * FROM TABLE(get_berlesek(-999));   -- 'Nincs adat' sor
```

**Kézi feltöltés ciklusban (ha nem megy a BULK COLLECT):**
```sql
v_lista := ty_berles_list();
FOR r IN (SELECT … ) LOOP
  v_lista.EXTEND;                                       -- hely a következő elemnek
  v_lista(v_lista.COUNT) := ty_berles_type(r.nev, r.rendszam, r.napi_dij);
END LOOP;
```

**Lista bejárása:**
```sql
FOR i IN 1 .. v_lista.COUNT LOOP          -- üres listánál nem fut le (FIRST..LAST-tal NULL hiba lenne)
  dbms_output.put_line(v_lista(i).ugyfel_nev || ' ' || v_lista(i).napi_dij);
END LOOP;
```

---

<a id="b8"></a>
## B8. Asszociatív tömb (INDEX BY)

„Asszociatív tömb rendszámokra, index = az autó azonosítója szöveggé alakítva; járd be, fűzd össze pipe-pal, add vissza OUT paraméterben.”

```sql
CREATE OR REPLACE PROCEDURE get_autok_lista(p_rendszamok OUT VARCHAR2) IS
  TYPE ty_rendszam_tomb IS TABLE OF VARCHAR2(20) INDEX BY VARCHAR2(40);
  v_tomb  ty_rendszam_tomb;
  v_kulcs VARCHAR2(40);
BEGIN
  -- feltöltés
  FOR r IN (SELECT a.id, a.rendszam FROM auto a) LOOP
    v_tomb(TO_CHAR(r.id)) := r.rendszam;       -- értékadás = elem létrehozása
  END LOOP;

  -- bejárás: FIRST / NEXT (szöveges kulcsnál ez az egyetlen jó módszer)
  v_kulcs := v_tomb.FIRST;
  WHILE v_kulcs IS NOT NULL LOOP
    IF p_rendszamok IS NULL THEN
      p_rendszamok := v_tomb(v_kulcs);
    ELSE
      p_rendszamok := p_rendszamok || '|' || v_tomb(v_kulcs);
    END IF;
    v_kulcs := v_tomb.NEXT(v_kulcs);
  END LOOP;
END get_autok_lista;
/

DECLARE
  v_eredm VARCHAR2(4000);
BEGIN
  get_autok_lista(v_eredm);
  dbms_output.put_line(v_eredm);
END;
/
```
- Szöveges kulcsnál a sorrend **szöveg szerinti** ('10' < '2').
- Számkulcs: `INDEX BY PLS_INTEGER`.
- Asszociatív tömb **nem** lehet tábla oszlop és SQL-ben (`TABLE()`) sem használható; csak PL/SQL-ben él.

---

<a id="b9"></a>
## B9. Csomag (spec + body + inicializációs blokk)

```sql
CREATE OR REPLACE PACKAGE pkg_projekt_kezelo IS
  gv_alap_oradij NUMBER;                                -- PUBLIKUS változó (specben)

  FUNCTION  get_oradij(p_reszvetel_id IN NUMBER) RETURN NUMBER;
  PROCEDURE oradij_korrekcio(p_reszvetel_id IN NUMBER);
END pkg_projekt_kezelo;
/

CREATE OR REPLACE PACKAGE BODY pkg_projekt_kezelo IS
  gv_privat NUMBER;                                     -- PRIVÁT változó (csak a body-ban)

  FUNCTION get_oradij(p_reszvetel_id IN NUMBER) RETURN NUMBER IS
    v_oradij NUMBER;
  BEGIN
    SELECT r.oradij INTO v_oradij FROM reszvetel r WHERE r.id = p_reszvetel_id;
    RETURN v_oradij;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN -1;
    WHEN TOO_MANY_ROWS THEN RETURN -2;
  END get_oradij;

  PROCEDURE oradij_korrekcio(p_reszvetel_id IN NUMBER) IS
  BEGIN
    NULL;  -- …
  END oradij_korrekcio;

BEGIN                                                   -- INICIALIZÁCIÓS BLOKK
  gv_alap_oradij := 8000;                               -- sessionönként az első híváskor fut le
END pkg_projekt_kezelo;
/

SELECT pkg_projekt_kezelo.get_oradij(1) FROM dual;
BEGIN pkg_projekt_kezelo.oradij_korrekcio(1); END;
/
```
- Ami a **specben** van: kívülről látszik (`csomag.nev`). Ami csak a **body-ban**: privát.
- A specben deklarált eljárás/függvény fejléce **betűre** egyezzen a body-belivel (paraméternevek, típusok).
- Body-ban lévő privát segédeljárást **használat előtt** deklaráld (feljebb legyen).
- `ORA-04068: existing state of packages has been discarded` → csak futtasd újra (újrafordítás miatt).
- Csomagállapot nullázása: `BEGIN dbms_session.reset_package; END;`

---

<a id="b10"></a>
## B10. CASE PL/SQL-ben

```sql
-- Kifejezésként (értékadás) – „összetett CASE WHEN szerkezettel határozd meg”
p_kategoria := CASE
                 WHEN v_db > 5 AND v_atlag > 20000 THEN 'VIP ügyfél'
                 WHEN v_db = 1 OR  v_atlag < 10000 THEN 'Alkalmi ügyfél'
                 ELSE 'Normál ügyfél'
               END;

-- Utasításként (END CASE; és pontosvesszők!)
CASE
  WHEN v_db = 0 THEN dbms_output.put_line('nincs');
  WHEN v_db = 1 THEN dbms_output.put_line('egy');
  ELSE dbms_output.put_line('sok');
END CASE;

-- Egyszerű CASE (egy változó értékei)
v_szoveg := CASE v_statusz WHEN 'L' THEN 'Lezárt' WHEN 'F' THEN 'Folyamatban' ELSE '?' END;
```

---

<a id="b11"></a>
## B11. Kollekciók összefoglaló

| | Asszociatív tömb | Beágyazott tábla (nested table) | VARRAY |
|---|---|---|---|
| Deklaráció | `TYPE t IS TABLE OF x INDEX BY PLS_INTEGER/VARCHAR2(n)` | `TYPE t IS TABLE OF x` / `CREATE TYPE t AS TABLE OF x` | `TYPE t IS VARRAY(10) OF x` |
| Inicializálás | nem kell | **kell**: `v := t();` | **kell**: `v := t();` |
| Bővítés | `v(kulcs) := …` | `v.EXTEND; v(v.COUNT) := …` | `EXTEND` (max méretig) |
| Tábla oszlop / SQL-ben | ❌ | ✅ (ha `CREATE TYPE`) | ✅ (ha `CREATE TYPE`) |
| Törlés középről | ✅ `DELETE(k)` | ✅ `DELETE(i)` | ❌ csak `TRIM` |

**Metódusok:** `COUNT`, `FIRST`, `LAST`, `NEXT(i)`, `PRIOR(i)`, `EXISTS(i)`, `DELETE`, `DELETE(i)`, `EXTEND`, `EXTEND(n)`, `TRIM`, `LIMIT` (VARRAY max).

```sql
-- BULK COLLECT %ROWTYPE listába
DECLARE
  TYPE ty_sorok IS TABLE OF termek%ROWTYPE;
  v_sorok ty_sorok;
BEGIN
  SELECT * BULK COLLECT INTO v_sorok FROM termek;
  FOR i IN 1 .. v_sorok.COUNT LOOP
    dbms_output.put_line(v_sorok(i).nev);
  END LOOP;
END;
/

-- Nagy adatnál LIMIT-tel
OPEN c; LOOP FETCH c BULK COLLECT INTO v_sorok LIMIT 100; EXIT WHEN v_sorok.COUNT = 0; … END LOOP; CLOSE c;

-- FORALL: tömeges DML egy kollekcióból
FORALL i IN 1 .. v_idk.COUNT
  UPDATE termek SET ar = ar * 1.1 WHERE id = v_idk(i);

-- SQL szintű lista SELECT-ben:
SELECT * FROM TABLE(v_lista);                 -- csak CREATE TYPE-os (vagy 12c+ csomagbeli) típusra
SELECT column_value FROM TABLE(ty_string_list('a','b'));   -- skalár listánál az oszlop neve COLUMN_VALUE
v_osszes := v_lista1 MULTISET UNION ALL v_lista2;
```

---

# C – Komplex (ZH3 anyag)

<a id="c1"></a>
## C1. ⭐ Automatikus azonosító: szekvencia + trigger

„A táblák azonosítója automatikusan kerüljön kitöltésre (az insertet ne módosítsd), X-től induljon.”

> Jog: `GRANT CREATE SEQUENCE, CREATE TRIGGER TO sema;` (a ZH3 próba init.sql-je a TRIGGER-t nem adja!)

```sql
CREATE SEQUENCE brigad_seq START WITH 13500 INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER brigad_bi_trg
  BEFORE INSERT ON brigad
  FOR EACH ROW
BEGIN
  IF :NEW.brigad_id IS NULL THEN
    :NEW.brigad_id := brigad_seq.NEXTVAL;
  END IF;
END;
/
```

**Alternatíva trigger nélkül (12c+):** oszlop default a szekvenciából
```sql
CREATE SEQUENCE brigad_seq START WITH 13500;
ALTER TABLE brigad MODIFY (brigad_id DEFAULT brigad_seq.NEXTVAL);
```

**Új táblánál:** identity oszlop (meglévő NUMBER oszlopot NEM lehet identity-vé alakítani!)
```sql
CREATE TABLE minta (
  id  NUMBER GENERATED BY DEFAULT AS IDENTITY (START WITH 100) CONSTRAINT minta_id_pk PRIMARY KEY,
  nev VARCHAR2(100)
);
```

**Szekvencia kezelés:**
```sql
SELECT brigad_seq.NEXTVAL FROM dual;   -- következő
SELECT brigad_seq.CURRVAL FROM dual;   -- aktuális (csak NEXTVAL után ebben a sessionben!)
ALTER SEQUENCE brigad_seq INCREMENT BY 10;
DROP SEQUENCE brigad_seq;              -- újraindítás = drop + create
SELECT sequence_name, last_number FROM user_sequences;
```
> ⚠️ Ha egy próbálkozás közben elhasználtál értékeket, a szekvencia **nem lép vissza** → `DROP SEQUENCE` + `CREATE` újra a jó `START WITH`-del, és töröld a próba sorokat.

---

<a id="c2"></a>
## C2. Triggerek

```sql
-- 1) Audit oszlopok kitöltése (INSERT és UPDATE egyben)
--    (feltételezett oszlopok: letrehozva, modositva, verzio, mod_user – előbb ALTER TABLE … ADD)
CREATE OR REPLACE TRIGGER projekt_audit_trg
  BEFORE INSERT OR UPDATE ON projekt
  FOR EACH ROW
BEGIN
  IF INSERTING THEN
    :NEW.letrehozva := SYSDATE;
    :NEW.verzio     := 1;
  ELSIF UPDATING THEN
    :NEW.modositva  := SYSDATE;
    :NEW.verzio     := :OLD.verzio + 1;
  END IF;
  :NEW.mod_user := sys_context('USERENV', 'OS_USER');
END;
/

-- 2) Történeti (history) tábla – AFTER, mert a végleges értékeket naplózzuk
CREATE OR REPLACE TRIGGER projekt_hist_trg
  AFTER INSERT OR UPDATE OR DELETE ON projekt
  FOR EACH ROW
BEGIN
  IF DELETING THEN
    INSERT INTO projekt_h (projekt_id, statusz, koltseg, muvelet, idopont)
    VALUES (:OLD.projekt_id, :OLD.statusz, :OLD.koltseg, 'D', SYSDATE);
  ELSE
    INSERT INTO projekt_h (projekt_id, statusz, koltseg, muvelet, idopont)
    VALUES (:NEW.projekt_id, :NEW.statusz, :NEW.koltseg,
            CASE WHEN INSERTING THEN 'I' ELSE 'U' END, SYSDATE);
  END IF;
END;
/

-- 3) Tiltás / ellenőrzés: csak bizonyos oszlop módosításakor, WHEN feltétellel
CREATE OR REPLACE TRIGGER projekt_koltseg_ck_trg
  BEFORE UPDATE OF koltseg ON projekt
  FOR EACH ROW
  WHEN (NEW.koltseg <= 0)                 -- a WHEN-ben NINCS kettőspont!
BEGIN
  raise_application_error(-20101, 'Érvénytelen költség: ' || :NEW.koltseg);
END;
/

-- 4) Nem módosítható nézetre: INSTEAD OF
CREATE OR REPLACE TRIGGER v_projekt_ins_trg
  INSTEAD OF INSERT ON v_projekt
  FOR EACH ROW
BEGIN
  INSERT INTO projekt (megrendelo_id, munkavegzes_cim, statusz, koltseg)
  VALUES (:NEW.megrendelo_id, :NEW.munkavegzes_cim, 'TERVEZETT', :NEW.koltseg);
END;
/

-- Ki/bekapcsolás
ALTER TRIGGER projekt_hist_trg DISABLE;    -- / ENABLE
ALTER TABLE projekt DISABLE ALL TRIGGERS;
```
| | |
|---|---|
| `BEFORE` | még módosíthatod a `:NEW`-t (pl. id kitöltés) |
| `AFTER` | naplózás, más táblák módosítása |
| `FOR EACH ROW` | soronként fut; `:NEW` / `:OLD` csak itt |
| nincs `FOR EACH ROW` | utasításonként egyszer (statement szintű) |
| INSERT-nél | `:OLD` mezői NULL |
| DELETE-nél | `:NEW` mezői NULL |

> ⚠️ **ORA-04091 mutating table:** sorszintű trigger nem olvashatja/módosíthatja a saját tábláját. Megoldás: statement szintű trigger, vagy compound trigger.

---

<a id="c3"></a>
## C3. ⭐ Saját hibák csomagja

„Csomag a saját hibákra: projekt nem található (-20100), érvénytelen költség (-20101), általános alkalmazáshiba (-20000).”

```sql
CREATE OR REPLACE PACKAGE pkg_hibak IS
  -- hibakódok (RAISE_APPLICATION_ERROR-hoz)
  c_projekt_nem_talalhato CONSTANT PLS_INTEGER := -20100;
  c_ervenytelen_koltseg   CONSTANT PLS_INTEGER := -20101;
  c_altalanos_hiba        CONSTANT PLS_INTEGER := -20000;

  -- nevesített kivételek (WHEN ágakhoz) – EXCEPTION_INIT-be csak SZÁM LITERÁL írható!
  e_projekt_nem_talalhato EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_projekt_nem_talalhato, -20100);

  e_ervenytelen_koltseg EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_ervenytelen_koltseg, -20101);

  e_altalanos_hiba EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_altalanos_hiba, -20000);
END pkg_hibak;
/
-- Body NEM kell, mert nincs benne eljárás/függvény.
```

Használat:
```sql
-- dobás üzenettel (ajánlott):
raise_application_error(pkg_hibak.c_ervenytelen_koltseg, 'Érvénytelen költség: ' || p_koltseg);
-- dobás üzenet nélkül:
RAISE pkg_hibak.e_ervenytelen_koltseg;
-- elkapás:
EXCEPTION
  WHEN pkg_hibak.e_ervenytelen_koltseg THEN …
```

---

<a id="c4"></a>
## C4. Kivételkezelés – minden, ami kellhet

```sql
CREATE OR REPLACE PROCEDURE minta_eljaras(p_id IN NUMBER, p_ertek IN NUMBER) IS
  c_eljaras CONSTANT VARCHAR2(30)   := 'MINTA_ELJARAS';
  v_params  VARCHAR2(4000)          := 'p_id=' || p_id || ', p_ertek=' || p_ertek;
  e_sajat   EXCEPTION;                                  -- lokális saját kivétel
BEGIN
  IF p_ertek < 0 THEN
    RAISE e_sajat;
  END IF;
  …
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    dbms_output.put_line(c_eljaras || ': nincs adat | ' || v_params);
    raise_application_error(-20100, 'Nem található: ' || p_id);     -- továbbdobás saját kóddal
  WHEN e_sajat THEN
    dbms_output.put_line('Saját hiba | ' || v_params);
    RAISE;                                                          -- ugyanazt dobja tovább
  WHEN OTHERS THEN                                                  -- MINDIG az utolsó!
    dbms_output.put_line(c_eljaras || ' hiba: ' || SQLERRM || ' | ' || v_params);
    dbms_output.put_line(dbms_utility.format_error_backtrace);       -- hol történt
    raise_application_error(-20000, 'Általános alkalmazáshiba: ' || SQLERRM);
END minta_eljaras;
/
```

| Előre definiált kivétel | ORA | Mikor |
|---|---|---|
| `NO_DATA_FOUND` | -01403 (SQLCODE = 100) | SELECT INTO 0 sor |
| `TOO_MANY_ROWS` | -01422 | SELECT INTO > 1 sor |
| `ZERO_DIVIDE` | -01476 | 0-val osztás |
| `VALUE_ERROR` | -06502 | túl kicsi változó / rossz konverzió |
| `INVALID_NUMBER` | -01722 | szöveg → szám hiba SQL-ben |
| `DUP_VAL_ON_INDEX` | -00001 | PK / UNIQUE sértés |
| `CURSOR_ALREADY_OPEN` / `INVALID_CURSOR` | -06511 / -01001 | kurzorhibák |
| `OTHERS` | bármi | mindig utolsónak |

- `SQLCODE` = hibakód (szám), `SQLERRM` = 'ORA-xxxxx: szöveg'. **SQL utasításba közvetlenül nem írható** → `v_hiba := SQLERRM;` és a változót szúrd be.
- `RAISE_APPLICATION_ERROR(kód, 'üzenet')` → kód csak **-20000 … -20999**.
- `RAISE;` (név nélkül) csak EXCEPTION ágban: az eredeti hibát dobja tovább.
- `DBMS_UTILITY.FORMAT_ERROR_BACKTRACE` (hol), `FORMAT_ERROR_STACK` (hívási lánc).
- **Folytatás hiba után:** belső blokk saját EXCEPTION-nel:
  ```sql
  FOR r IN (…) LOOP
    BEGIN
      …                                   -- ha itt hiba van,
    EXCEPTION
      WHEN OTHERS THEN dbms_output.put_line('Kihagyva: ' || SQLERRM);
    END;                                  -- a ciklus megy tovább
  END LOOP;
  ```
- DECLARE részben keletkező hibát (pl. `v NUMBER(2) := 1000;`) **nem** a saját blokk kapja el, hanem a hívó.

---

<a id="c5"></a>
## C5. Tranzakció, zárolás, autonóm tranzakció

```sql
COMMIT;                          -- véglegesítés (és zárak elengedése)
ROLLBACK;                        -- visszavonás az utolsó COMMIT-ig
SAVEPOINT sp1;  …  ROLLBACK TO sp1;
SET TRANSACTION READ ONLY;       -- tranzakció eleje, olvasási konzisztencia
-- DDL (CREATE/ALTER/DROP) automatikusan COMMIT-ol!
```

**⭐ Sor zárolása a tranzakció végéig** („más tranzakció ne tudja párhuzamosan módosítani”):
```sql
SELECT p.projekt_id
  INTO v_id
  FROM projekt p
 WHERE p.projekt_id = p_projekt_id
   FOR UPDATE;                    -- vár, ha más fogja
-- FOR UPDATE NOWAIT              → azonnal ORA-00054, ha foglalt
-- FOR UPDATE WAIT 5              → max 5 mp-et vár
-- A zár a COMMIT / ROLLBACK-ig él.
```

**Tábla zárolás:**
```sql
LOCK TABLE projekt IN EXCLUSIVE MODE [NOWAIT];
```
| Mód | Jelentés |
|---|---|
| `ROW SHARE` (RS) | később módosítani akarok, ne sajátítsa ki senki |
| `ROW EXCLUSIVE` (RX) | néhány sort módosítok (minden DML ezt kéri) |
| `SHARE` (S) | ne módosítsa senki, olvasni lehet |
| `SHARE ROW EXCLUSIVE` (SRX) | más ne módosítson, én igen |
| `EXCLUSIVE` (X) | csak én módosíthatok, más legfeljebb olvas |

**Autonóm tranzakció** – naplózás, ami a hívó ROLLBACK-je után is megmarad (órai `pkg_err_log`):
```sql
CREATE OR REPLACE PROCEDURE hiba_naplo(p_uzenet IN VARCHAR2, p_api IN VARCHAR2) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO error_log (err_id, err_message, api, idopont)
  VALUES (error_log_seq.NEXTVAL, p_uzenet, p_api, SYSDATE);
  COMMIT;                         -- KÖTELEZŐ az autonóm blokk végén (különben ORA-06519)
END;
/
```

**Deadlock** (ORA-00060): két tranzakció egymás zárolt sorára vár → az Oracle az egyiket hibával leállítja. Elkerülés: mindig ugyanabban a sorrendben zárolj, rövid tranzakciók, `NOWAIT`.

---

<a id="c6"></a>
## C6. Dinamikus SQL

```sql
-- 1) DDL PL/SQL-ből (csak így lehet!)
EXECUTE IMMEDIATE 'CREATE TABLE tmp_x (id NUMBER)';
EXECUTE IMMEDIATE 'DROP TABLE tmp_x';

-- 2) Egy sor beolvasása, kötött (bind) változóval
EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM projekt WHERE statusz = :st'
  INTO v_db
  USING p_statusz;

-- 3) DML + érintett sorok
EXECUTE IMMEDIATE 'UPDATE projekt SET koltseg = koltseg * :szorzo WHERE projekt_id = :id'
  USING 1.1, p_id;
dbms_output.put_line(SQL%ROWCOUNT);

-- 4) Több sor listába
EXECUTE IMMEDIATE 'SELECT nev FROM brigad WHERE meret > :1'
  BULK COLLECT INTO v_nevek          -- pl. ty_string_list
  USING p_min_meret;

-- 5) RETURNING
EXECUTE IMMEDIATE 'INSERT INTO brigad (brigad_nev, vezeto_nev, meret) VALUES (:1, :2, :3)
                   RETURNING brigad_id INTO :4'
  USING 'Új brigád', 'Kis Pál', 3 RETURNING INTO v_uj_id;
```

**⭐ Dinamikus lekérdezés több sorral, bind változókkal, erőforrás-lezárással** (ZH3 próba 4. feladat mintája):
```sql
CREATE OR REPLACE PROCEDURE projektek_listazasa(p_statusz     IN VARCHAR2,
                                                p_min_koltseg IN NUMBER) IS
  v_sql      VARCHAR2(4000);
  v_cur      SYS_REFCURSOR;
  v_id       projekt.projekt_id%TYPE;
  v_cim      projekt.munkavegzes_cim%TYPE;
  v_koltseg  projekt.koltseg%TYPE;
BEGIN
  v_sql := 'SELECT p.projekt_id, p.munkavegzes_cim, p.koltseg'
        || '  FROM projekt p'
        || ' WHERE p.statusz = :p_statusz'
        || '   AND p.koltseg > :p_min_koltseg'
        || ' ORDER BY p.projekt_id';                 -- NINCS pontosvessző a string végén!

  OPEN v_cur FOR v_sql USING p_statusz, p_min_koltseg;   -- sorrend = a :xy-ek sorrendje
  LOOP
    FETCH v_cur INTO v_id, v_cim, v_koltseg;
    EXIT WHEN v_cur%NOTFOUND;
    dbms_output.put_line(v_id || ' | ' || v_cim || ' | ' || v_koltseg);
  END LOOP;
  CLOSE v_cur;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba a lekérdezésben: ' || SQLERRM);
    IF v_cur%ISOPEN THEN
      CLOSE v_cur;                                   -- nyitva maradt erőforrás lezárása
    END IF;
    RAISE;
END projektek_listazasa;
/

BEGIN projektek_listazasa('FOLYAMATBAN', 20000000); END;
/
```

**DBMS_SQL változat** (órai `04_dog_manager_dbms_sql.sql`):
```sql
DECLARE
  v_cur  INTEGER;
  v_nev  VARCHAR2(200);
  v_ret  INTEGER;
BEGIN
  v_cur := dbms_sql.open_cursor;
  BEGIN
    dbms_sql.parse(v_cur, 'SELECT brigad_nev FROM brigad WHERE meret > :m', dbms_sql.native);
    dbms_sql.bind_variable(v_cur, 'm', 4);
    dbms_sql.define_column(v_cur, 1, v_nev, 200);
    v_ret := dbms_sql.execute(v_cur);
    WHILE dbms_sql.fetch_rows(v_cur) > 0 LOOP
      dbms_sql.column_value(v_cur, 1, v_nev);
      dbms_output.put_line(v_nev);
    END LOOP;
    dbms_sql.close_cursor(v_cur);
  EXCEPTION
    WHEN OTHERS THEN
      IF dbms_sql.is_open(v_cur) THEN dbms_sql.close_cursor(v_cur); END IF;
      RAISE;
  END;
END;
/
```

**Szabályok:**
- Bind változó (`:x`) csak **értéket** helyettesíthet, **tábla-/oszlopnevet nem** → azt összefűzni kell (`'SELECT * FROM ' || v_tabla`).
- `USING` **pozíció** szerint köt: ha ugyanaz a `:x` kétszer szerepel, kétszer kell átadni.
- Az SQL string végén **nincs `;`** (PL/SQL blokk stringnél viszont kell: `'BEGIN proc(:1); END;'`).
- Hibakereséshez: `dbms_output.put_line(v_sql);` futtatás előtt.

**„DROP ha létezik” idempotensen:**
```sql
BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE brigad_seq';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN RAISE; END IF;   -- -2289 sequence nem létezik, -942 tábla nem létezik, -4080 trigger
END;
/
```

---

<a id="c7"></a>
## C7. Ütemezett feladat (JOB) – DBMS_SCHEDULER

> Jog (SYS-ként): `GRANT CREATE JOB TO sema;` (+ órán: `GRANT EXECUTE ON dbms_scheduler TO sema;`)

**Ajánlott: a logika külön eljárásban (könnyű tesztelni, nincs idézőjel-duplázás)**
```sql
CREATE OR REPLACE PROCEDURE projekt_statusz_frissites IS
BEGIN
  UPDATE projekt p
     SET p.statusz = 'ELLENORZESRE_VAR'
   WHERE p.statusz = 'FOLYAMATBAN'
     AND EXISTS (SELECT 1
                   FROM projekt_brigad pb
                  WHERE pb.projekt_id = p.projekt_id
                    AND pb.tervezett_vegdatum < TRUNC(SYSDATE));
  dbms_output.put_line(SQL%ROWCOUNT || ' projekt átállítva.');
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Job hiba: ' || SQLERRM);
    ROLLBACK;
END projekt_statusz_frissites;
/

BEGIN
  dbms_scheduler.create_job(
    job_name        => 'PROJEKT_STATUSZ_JOB',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'PROJEKT_STATUSZ_FRISSITES',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY;BYHOUR=1;BYMINUTE=0',   -- minden nap 01:00
    enabled         => TRUE,
    auto_drop       => FALSE,
    comments        => 'Lejárt brigád-hozzárendelésű projektek ellenőrzésre');
END;
/

-- ⭐ Kézi indítás teszteléshez (a jelenlegi sessionben fut → a DBMS_OUTPUT látszik):
BEGIN
  dbms_scheduler.run_job(job_name => 'PROJEKT_STATUSZ_JOB');
END;
/
```

**PLSQL_BLOCK változat** (a stringben minden `'` → `''`):
```sql
BEGIN
  dbms_scheduler.create_job(
    job_name        => 'TESZT_JOB',
    job_type        => 'PLSQL_BLOCK',
    job_action      => 'BEGIN
                          UPDATE projekt SET statusz = ''ELLENORZESRE_VAR'' WHERE statusz = ''FOLYAMATBAN'';
                          COMMIT;
                        EXCEPTION
                          WHEN OTHERS THEN dbms_output.put_line(''Hiba: '' || SQLERRM);
                        END;',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=MINUTELY;INTERVAL=5',
    enabled         => TRUE);
END;
/
```

| `repeat_interval` | |
|---|---|
| `'FREQ=MINUTELY;INTERVAL=5'` | 5 percenként |
| `'FREQ=HOURLY'` | óránként |
| `'FREQ=DAILY;BYHOUR=2;BYMINUTE=0'` | naponta 02:00 |
| `'FREQ=DAILY;INTERVAL=2'` | minden 2. nap |
| `'FREQ=WEEKLY;BYDAY=MON'` | hétfőnként |
| `'FREQ=MONTHLY;BYMONTHDAY=1'` | hónap 1-jén |

```sql
BEGIN dbms_scheduler.disable('PROJEKT_STATUSZ_JOB'); END;   -- enable / stop_job ugyanígy
/
BEGIN dbms_scheduler.drop_job('PROJEKT_STATUSZ_JOB'); END;
/
BEGIN dbms_scheduler.set_attribute('PROJEKT_STATUSZ_JOB', 'logging_level', dbms_scheduler.logging_full); END;
/

SELECT job_name, enabled, state, next_run_date FROM user_scheduler_jobs;
SELECT * FROM user_scheduler_job_log         ORDER BY log_date DESC;
SELECT * FROM user_scheduler_job_run_details ORDER BY log_date DESC;  -- hibaüzenet is
```

---

<a id="c8"></a>
## C8. Nézetek, materializált nézet, ideiglenes és külső tábla

```sql
CREATE OR REPLACE VIEW v_aktiv_projekt AS
  SELECT projekt_id, munkavegzes_cim, statusz, koltseg
    FROM projekt
   WHERE statusz = 'FOLYAMATBAN'
  WITH CHECK OPTION;          -- csak olyan sort lehet beszúrni/módosítani, ami a nézetben is látszana
  -- WITH READ ONLY           -- csak olvasható

CREATE OR REPLACE FORCE VIEW v_x AS SELECT * FROM meg_nem_letezo;   -- létrejön INVALID-ként

-- jog: GRANT CREATE MATERIALIZED VIEW TO sema;
CREATE MATERIALIZED VIEW mv_projekt_osszeg
  BUILD IMMEDIATE
  REFRESH COMPLETE ON DEMAND
AS SELECT statusz, SUM(koltseg) AS osszeg FROM projekt GROUP BY statusz;
BEGIN dbms_mview.refresh('MV_PROJEKT_OSSZEG'); END;
/
```
**Nem módosítható a nézet, ha van benne:** `DISTINCT`, aggregáló függvény, `GROUP BY`, `UNION/MINUS/INTERSECT`, al-lekérdezés a SELECT-ben → INSTEAD OF trigger kell ([C2](#c2)).

```sql
-- Ideiglenes tábla: a definíció állandó, az ADAT sessionönként saját
CREATE GLOBAL TEMPORARY TABLE tmp_projekt (
  projekt_id NUMBER,
  koltseg    NUMBER
) ON COMMIT DELETE ROWS;       -- COMMIT-kor ürül (tranzakció szint)
-- ON COMMIT PRESERVE ROWS     -- session végéig marad

-- Külső tábla (CSV) – SYS-ként: CREATE DIRECTORY adat_dir AS 'C:\adat'; GRANT READ ON DIRECTORY adat_dir TO sema;
CREATE TABLE ext_brigad (
  nev    VARCHAR2(200),
  vezeto VARCHAR2(200),
  meret  VARCHAR2(10)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY adat_dir
  ACCESS PARAMETERS (FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"')
  LOCATION ('brigad.csv')
);

CREATE SYNONYM br FOR brigad;           -- privát szinonima (CREATE SYNONYM jog)
```

---

<a id="c9"></a>
## C9. Adatszótár (USER_ = saját, ALL_ = amit látok, DBA_ = minden)

```sql
SELECT * FROM user_tables;
SELECT * FROM user_tab_columns  WHERE table_name = 'PROJEKT' ORDER BY column_id;
SELECT * FROM user_constraints  WHERE table_name = 'PROJEKT';   -- constraint_type: P, R(=FK), U, C
SELECT * FROM user_cons_columns WHERE table_name = 'PROJEKT';
SELECT * FROM user_indexes;
SELECT * FROM user_sequences;
SELECT * FROM user_triggers;
SELECT * FROM user_views;
SELECT * FROM user_objects WHERE status = 'INVALID';
SELECT * FROM user_errors;                                       -- fordítási hibák
SELECT * FROM user_source WHERE name = 'PKG_HIBAK' ORDER BY line;  -- forráskód
SELECT * FROM user_dependencies WHERE name = 'PKG_HIBAK';
SELECT * FROM user_scheduler_jobs;
SELECT * FROM session_privs;                                     -- milyen jogaim vannak
SELECT * FROM v$session WHERE username = 'X';                    -- csak SYS
BEGIN dbms_utility.compile_schema(schema => 'EPITESI_VALLALKOZAS'); END;   -- mindent újrafordít
/
```

---

# D – Kidolgozott ZH-k

> A ZH2 és ZH2 pót feladatlapja **nem adja meg a sémát** – a tábla- és oszlopneveket feltételeztem (a feladat elején kommentben). **A ZH-n először nézd meg a valódi neveket** (`SELECT * FROM user_tab_columns;`), és azokra írd át.

<a id="d1"></a>
## D1. ZH1 – TERMEK / KATEGORIA

Teljes megoldás magyarázattal: [ZHjegyzet.md → 1. ZH Megoldókulcs](ZHjegyzet.md#1-zh-megoldókulcs-termek-és-kategoria-zh1pdf). Röviden:

| # | Feladat | Megoldás |
|---|---|---|
| 1 | TERMEK séma, jelszó simplePassword | [A1](#a1) (`IDENTIFIED BY "simplePassword"`) |
| 2-3 | táblák + nevesített constraintek | [A2](#a2) – pontosan a ott lévő kód |
| 4 | 5-5 rekord egyszerre | [A3](#a3) `INSERT ALL … SELECT * FROM dual` |
| 5 | üres másolat + idempotens feltöltés | [A4](#a4) CTAS `WHERE 1 = 0` + `MERGE … WHEN NOT MATCHED` |
| 6 | regi_termek / uj_termek szétválogatás | [A5](#a5) `INSERT FIRST … ADD_MONTHS(SYSDATE, -6)` |
| 7 | nézet: id, név, db, nevek pipe-pal, csak ha van termék | [A8](#a8) |
| 8 | 'A'-t tartalmazó kategóriák közül ABC szerint utolsó + termékei (akkor is, ha nincs) | [A7](#a7) 3. minta (`MAX` + `LEFT JOIN`) |

<a id="d2"></a>
## D2. ZH1 pót – KONYVTAR / KONYV / KOLCSONZES

Teljes megoldás: [ZHjegyzet.md → 2. ZH Pót Megoldókulcs](ZHjegyzet.md#2-zh-pót-megoldókulcs-konyvtar-konyv-és-kolcsonzes-zh1_potpdf) és [zh1_pot_felkeszito.md](zh1_pot_felkeszito.md).

| # | Feladat | Megoldás |
|---|---|---|
| 0 | KONYVTAR séma, ha létezik előbb dobd el, jogok | [A1](#a1) – a teljes blokk |
| 1-2 | KONYV, KOLCSONZES + constraintek (cím egyedi, olvasó név ≥ 10 kar.) | [A2](#a2) + `CHECK (LENGTH(olvaso_nev) >= 10)` |
| 3 | mindkét tábla egy utasítással, ≥ 3 sor, dátum óra nélkül | [A3](#a3) `INSERT ALL`, `TRUNC(SYSDATE)`, `TRUNC(SYSDATE) + 14` – **olvasó név min. 10 karakter!** |
| 4 | +20% a már kikölcsönzött könyvekre | [A6](#a6) `UPDATE … WHERE EXISTS` |
| 5 | minden könyv + kategória árösszeg + sorszám ár szerint csökkenő | [A7](#a7) 2. minta (`SUM OVER`, `ROW_NUMBER OVER`) |
| 6 | kölcsönzés db (0 is), 'a' a címben kis/nagy, db < 3 | [A7](#a7) 1. minta |

<a id="d3"></a>
## D3. ZH2 – projekt / dolgozó / részvétel

```sql
-- FELTÉTELEZETT SÉMA (ellenőrizd!):
--   dolgozo(id, nev) · projekt(id, nev) · reszvetel(id, dolgozo_id, projekt_id, leiras, oradij)

-- ===== 1. Objektumtípus + lista (1 pont) =====
CREATE OR REPLACE TYPE ty_proj_reszvet_type AS OBJECT (
  projekt_nev VARCHAR2(200),
  leiras      VARCHAR2(500),
  oradij      NUMBER,
  CONSTRUCTOR FUNCTION ty_proj_reszvet_type(p_projekt_nev VARCHAR2,
                                            p_leiras      VARCHAR2) RETURN SELF AS RESULT
);
/
CREATE OR REPLACE TYPE BODY ty_proj_reszvet_type AS
  CONSTRUCTOR FUNCTION ty_proj_reszvet_type(p_projekt_nev VARCHAR2,
                                            p_leiras      VARCHAR2) RETURN SELF AS RESULT IS
  BEGIN
    SELF.projekt_nev := p_projekt_nev;
    SELF.leiras      := p_leiras;
    SELF.oradij      := 5000;
    RETURN;
  END;
END;
/
CREATE OR REPLACE TYPE ty_proj_reszvet_list AS TABLE OF ty_proj_reszvet_type;
/

-- ===== 2. get_dolgozo_reszvetelei (2 pont) =====
CREATE OR REPLACE FUNCTION get_dolgozo_reszvetelei(p_dolgozo_id IN NUMBER)
  RETURN ty_proj_reszvet_list IS
  v_lista ty_proj_reszvet_list := ty_proj_reszvet_list();
BEGIN
  SELECT ty_proj_reszvet_type(p.nev, r.leiras, r.oradij)    -- beépített 3 param. konstruktor
    BULK COLLECT INTO v_lista
    FROM reszvetel r
    JOIN projekt p ON p.id = r.projekt_id
   WHERE r.dolgozo_id = p_dolgozo_id;
  RETURN v_lista;
END get_dolgozo_reszvetelei;
/
SELECT * FROM TABLE(get_dolgozo_reszvetelei(1));

-- ===== 3. print_projekt_dolgozok (2 pont) =====
CREATE OR REPLACE PROCEDURE print_projekt_dolgozok(p_projekt_id IN NUMBER) IS
  v_projekt_nev projekt.nev%TYPE;
  CURSOR c_dolgozok IS
    SELECT d.nev
      FROM reszvetel r
      JOIN dolgozo d ON d.id = r.dolgozo_id
     WHERE r.projekt_id = p_projekt_id
     ORDER BY d.nev;
BEGIN
  SELECT p.nev INTO v_projekt_nev FROM projekt p WHERE p.id = p_projekt_id;
  dbms_output.put_line('Projekt: ' || v_projekt_nev);

  FOR r IN c_dolgozok LOOP                     -- „a kurzor kezelését az Oracle végezze”
    dbms_output.put_line('  - ' || r.nev);
  END LOOP;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    dbms_output.put_line('Hiba: nem található projekt ezzel az azonosítóval: ' || p_projekt_id);
  WHEN TOO_MANY_ROWS THEN
    dbms_output.put_line('Hiba: több projekt is tartozik az azonosítóhoz: ' || p_projekt_id);
END print_projekt_dolgozok;
/
BEGIN print_projekt_dolgozok(1); END;
/

-- ===== 4. pkg_projekt_kezelo (5 pont) =====
CREATE OR REPLACE PACKAGE pkg_projekt_kezelo IS
  gv_alap_oradij NUMBER;
  FUNCTION  get_oradij(p_reszvetel_id IN NUMBER) RETURN NUMBER;
  PROCEDURE oradij_korrekcio(p_reszvetel_id IN NUMBER);
  PROCEDURE print_dolgozo_projektek(p_dolgozo_id IN NUMBER);
END pkg_projekt_kezelo;
/
CREATE OR REPLACE PACKAGE BODY pkg_projekt_kezelo IS

  FUNCTION get_oradij(p_reszvetel_id IN NUMBER) RETURN NUMBER IS
    v_oradij reszvetel.oradij%TYPE;
  BEGIN
    SELECT r.oradij INTO v_oradij FROM reszvetel r WHERE r.id = p_reszvetel_id;
    RETURN v_oradij;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN -1;
    WHEN TOO_MANY_ROWS THEN RETURN -2;
  END get_oradij;

  PROCEDURE oradij_korrekcio(p_reszvetel_id IN NUMBER) IS
    v_oradij reszvetel.oradij%TYPE;
  BEGIN
    SELECT r.oradij INTO v_oradij FROM reszvetel r WHERE r.id = p_reszvetel_id;
    IF v_oradij < gv_alap_oradij THEN
      UPDATE reszvetel r SET r.oradij = r.oradij * 1.2 WHERE r.id = p_reszvetel_id;
      dbms_output.put_line('Óradíj megemelve 20%-kal.');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      dbms_output.put_line('Hiba: nincs ilyen részvétel: ' || p_reszvetel_id);
    WHEN TOO_MANY_ROWS THEN
      dbms_output.put_line('Hiba: túl sok részvétel: ' || p_reszvetel_id);
  END oradij_korrekcio;

  PROCEDURE print_dolgozo_projektek(p_dolgozo_id IN NUMBER) IS
    v_db     NUMBER;
    v_eredm  VARCHAR2(4000);
  BEGIN
    SELECT COUNT(*) INTO v_db FROM reszvetel r WHERE r.dolgozo_id = p_dolgozo_id;

    IF v_db = 0 THEN
      v_eredm := 'Nincs projekt!';
    ELSIF v_db = 1 THEN
      SELECT p.nev INTO v_eredm
        FROM reszvetel r JOIN projekt p ON p.id = r.projekt_id
       WHERE r.dolgozo_id = p_dolgozo_id;
    ELSE
      SELECT LISTAGG(p.nev, ', ') WITHIN GROUP (ORDER BY p.nev) INTO v_eredm
        FROM reszvetel r JOIN projekt p ON p.id = r.projekt_id
       WHERE r.dolgozo_id = p_dolgozo_id;
    END IF;

    dbms_output.put_line(v_eredm);
  END print_dolgozo_projektek;

BEGIN
  gv_alap_oradij := 8000;
END pkg_projekt_kezelo;
/

SELECT pkg_projekt_kezelo.get_oradij(1) FROM dual;
BEGIN
  pkg_projekt_kezelo.oradij_korrekcio(1);
  pkg_projekt_kezelo.print_dolgozo_projektek(1);
END;
/
```

<a id="d4"></a>
## D4. ZH2 pót – autó / ügyfél / bérlés

```sql
-- FELTÉTELEZETT SÉMA (ellenőrizd!):
--   auto(id, rendszam) · ugyfel(id, nev) · berles(id, auto_id, ugyfel_id, napi_dij)

-- ===== 1. ty_berles_type + ty_berles_list (1 pont) =====
CREATE OR REPLACE TYPE ty_berles_type AS OBJECT (
  ugyfel_nev VARCHAR2(200),
  rendszam   VARCHAR2(20),
  napi_dij   NUMBER,
  CONSTRUCTOR FUNCTION ty_berles_type(p_ugyfel_nev VARCHAR2,
                                      p_rendszam   VARCHAR2) RETURN SELF AS RESULT
);
/
CREATE OR REPLACE TYPE BODY ty_berles_type AS
  CONSTRUCTOR FUNCTION ty_berles_type(p_ugyfel_nev VARCHAR2,
                                      p_rendszam   VARCHAR2) RETURN SELF AS RESULT IS
  BEGIN
    SELF.ugyfel_nev := p_ugyfel_nev;
    SELF.rendszam   := p_rendszam;
    SELF.napi_dij   := 0;
    RETURN;
  END;
END;
/
CREATE OR REPLACE TYPE ty_berles_list AS TABLE OF ty_berles_type;
/

-- ===== 2. get_berlesek (2 pont) =====
CREATE OR REPLACE FUNCTION get_berlesek(p_auto_id IN NUMBER) RETURN ty_berles_list IS
  v_lista ty_berles_list := ty_berles_list();
  v_id    auto.id%TYPE;
BEGIN
  SELECT a.id INTO v_id FROM auto a WHERE a.id = p_auto_id;      -- létezik-e?

  SELECT ty_berles_type(u.nev, a.rendszam, b.napi_dij)
    BULK COLLECT INTO v_lista
    FROM berles b
    JOIN ugyfel u ON u.id = b.ugyfel_id
    JOIN auto   a ON a.id = b.auto_id
   WHERE b.auto_id = p_auto_id;

  RETURN v_lista;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    v_lista := ty_berles_list();
    v_lista.EXTEND;
    v_lista(1) := ty_berles_type('Nincs adat', 'Nincs adat');    -- 2 paraméteres konstruktor
    RETURN v_lista;
END get_berlesek;
/
SELECT * FROM TABLE(get_berlesek(1));
SELECT * FROM TABLE(get_berlesek(-1));

-- ===== 3. get_autok_lista (2 pont) =====
CREATE OR REPLACE PROCEDURE get_autok_lista(p_rendszamok OUT VARCHAR2) IS
  TYPE ty_rendszam_tomb IS TABLE OF auto.rendszam%TYPE INDEX BY VARCHAR2(40);
  v_tomb  ty_rendszam_tomb;
  v_kulcs VARCHAR2(40);
BEGIN
  FOR r IN (SELECT a.id, a.rendszam FROM auto a) LOOP
    v_tomb(TO_CHAR(r.id)) := r.rendszam;
  END LOOP;

  v_kulcs := v_tomb.FIRST;
  WHILE v_kulcs IS NOT NULL LOOP
    IF p_rendszamok IS NULL THEN
      p_rendszamok := v_tomb(v_kulcs);
    ELSE
      p_rendszamok := p_rendszamok || '|' || v_tomb(v_kulcs);
    END IF;
    v_kulcs := v_tomb.NEXT(v_kulcs);
  END LOOP;
END get_autok_lista;
/
DECLARE
  v VARCHAR2(4000);
BEGIN
  get_autok_lista(v);
  dbms_output.put_line(v);
END;
/

-- ===== 4. pkg_berles_kezelo (5 pont) =====
CREATE OR REPLACE PACKAGE pkg_berles_kezelo IS
  FUNCTION  calc_ugyfel_koltseg(p_ugyfel_id IN NUMBER) RETURN NUMBER;
  PROCEDURE ugyfel_kategorizalas(p_ugyfel_id    IN  NUMBER,
                                 p_kategoria    OUT VARCHAR2,
                                 p_berelt_autok OUT VARCHAR2);
  PROCEDURE dij_emelese(p_auto_id IN NUMBER, p_uzenet OUT VARCHAR2);
END pkg_berles_kezelo;
/
CREATE OR REPLACE PACKAGE BODY pkg_berles_kezelo IS

  gv_extra_biztositas NUMBER;                       -- PRIVÁT (csak a body-ban)

  FUNCTION calc_ugyfel_koltseg(p_ugyfel_id IN NUMBER) RETURN NUMBER IS
    v_osszeg NUMBER := 0;
  BEGIN
    FOR r IN (SELECT b.napi_dij FROM berles b WHERE b.ugyfel_id = p_ugyfel_id) LOOP   -- implicit kurzor
      v_osszeg := v_osszeg + NVL(r.napi_dij, 0) + gv_extra_biztositas;
    END LOOP;
    RETURN v_osszeg;
  END calc_ugyfel_koltseg;

  PROCEDURE ugyfel_kategorizalas(p_ugyfel_id    IN  NUMBER,
                                 p_kategoria    OUT VARCHAR2,
                                 p_berelt_autok OUT VARCHAR2) IS
    v_db    NUMBER;
    v_atlag NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_db FROM berles b WHERE b.ugyfel_id = p_ugyfel_id;

    IF v_db = 0 THEN
      p_kategoria    := 'Nincs bérlés';
      p_berelt_autok := '-';
    ELSE
      SELECT AVG(b.napi_dij) INTO v_atlag FROM berles b WHERE b.ugyfel_id = p_ugyfel_id;

      SELECT LISTAGG(a.rendszam, ';') WITHIN GROUP (ORDER BY a.rendszam)
        INTO p_berelt_autok
        FROM berles b
        JOIN auto a ON a.id = b.auto_id
       WHERE b.ugyfel_id = p_ugyfel_id;

      p_kategoria := CASE
                       WHEN v_db > 5 AND v_atlag > 20000 THEN 'VIP ügyfél'
                       WHEN v_db = 1 OR  v_atlag < 10000 THEN 'Alkalmi ügyfél'
                       ELSE 'Normál ügyfél'
                     END;
    END IF;
  END ugyfel_kategorizalas;

  PROCEDURE dij_emelese(p_auto_id IN NUMBER, p_uzenet OUT VARCHAR2) IS
    v_db NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_db FROM berles b WHERE b.auto_id = p_auto_id;

    IF v_db = 0 THEN
      p_uzenet := 'Nem volt bérlés';
    ELSE
      UPDATE berles b SET b.napi_dij = b.napi_dij + 1000 WHERE b.auto_id = p_auto_id;
      p_uzenet := 'Sikeres emelés';
    END IF;
  END dij_emelese;

BEGIN
  gv_extra_biztositas := 2000;
END pkg_berles_kezelo;
/

DECLARE
  v_kat   VARCHAR2(100);
  v_autok VARCHAR2(4000);
  v_uzi   VARCHAR2(100);
BEGIN
  dbms_output.put_line(pkg_berles_kezelo.calc_ugyfel_koltseg(1));
  pkg_berles_kezelo.ugyfel_kategorizalas(1, v_kat, v_autok);
  dbms_output.put_line(v_kat || ' / ' || v_autok);
  pkg_berles_kezelo.dij_emelese(1, v_uzi);
  dbms_output.put_line(v_uzi);
END;
/
```

<a id="d5"></a>
## D5. ZH2 próba – TERMEK_NYILVANTARTO (bolt / termek / bolt_termek)

Teljes, futtatható megoldás: [zh2/megoldas.sql](zh2/megoldas.sql). Ami a ZH-n számít:

```sql
-- 0. A sémának NINCS CREATE TYPE joga az init.sql után → SYS-ként:
GRANT CREATE TYPE TO termek_nyilvantarto;

-- 1. típus paraméter nélküli konstruktorral → B6 (a) változat
-- 2. get_termek_adatok: SELECT id, megnevezes INTO …; RETURN ty_termek_type(v_id, v_nev);
--    NO_DATA_FOUND → RETURN ty_termek_type();     TOO_MANY_ROWS → RETURN NULL;
-- 3. get_termek_nevek_by_bolt → B3 (szó szerint az a minta)
-- 4. pkg_raktar:
--    gv_alap_keszlet a specben, init blokkban := 100
--    get_keszlet_ertek: SELECT keszlet, egysegar INTO …; RETURN keszlet * egysegar; -1 / -2
--    ar_kalkulacio: ha keszlet < gv_alap_keszlet → UPDATE … SET egysegar = egysegar * 1.1
--    print_termek_boltok: név SELECT INTO + kiírás, majd kurzor FOR ciklus a boltokra, NDF/TMR kiírással
```

<a id="d6"></a>
## D6. ⭐ ZH3 próba – EPITESI_VALLALKOZAS (teljes megoldás)

Séma: `megrendelo(megrendelo_id, …) → projekt(projekt_id, megrendelo_id, munkavegzes_cim, statusz, koltseg) → projekt_brigad(projekt_brigad_id, projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum) ← brigad(brigad_id, brigad_nev, vezeto_nev, meret)`

```sql
-- ===== 0. SYS-ként, az init.sql után: hiányzó jogok =====
GRANT CREATE TRIGGER, CREATE JOB TO epitesi_vallalkozas;
-- Utána: új session EPITESI_VALLALKOZAS / 12345678 néven
-- (vagy SYS-ként: ALTER SESSION SET CURRENT_SCHEMA = epitesi_vallalkozas;)
```

```sql
-- ===== 1. Automatikus azonosítók (szekvencia + trigger) =====
CREATE SEQUENCE brigad_seq         START WITH 13500  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE megrendelo_seq     START WITH 34600  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE projekt_seq        START WITH 150000 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE projekt_brigad_seq START WITH 1      INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER brigad_bi_trg
  BEFORE INSERT ON brigad
  FOR EACH ROW
BEGIN
  IF :NEW.brigad_id IS NULL THEN
    :NEW.brigad_id := brigad_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER megrendelo_bi_trg
  BEFORE INSERT ON megrendelo
  FOR EACH ROW
BEGIN
  IF :NEW.megrendelo_id IS NULL THEN
    :NEW.megrendelo_id := megrendelo_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER projekt_bi_trg
  BEFORE INSERT ON projekt
  FOR EACH ROW
BEGIN
  IF :NEW.projekt_id IS NULL THEN
    :NEW.projekt_id := projekt_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER projekt_brigad_bi_trg
  BEFORE INSERT ON projekt_brigad
  FOR EACH ROW
BEGIN
  IF :NEW.projekt_brigad_id IS NULL THEN
    :NEW.projekt_brigad_id := projekt_brigad_seq.NEXTVAL;
  END IF;
END;
/
-- Most futtasd az insert.sql-t, majd ellenőrizd:
-- SELECT brigad_id FROM brigad;            → 13500..13503
-- SELECT projekt_brigad_id FROM projekt_brigad;  → 1..6
-- COMMIT;
```

```sql
-- ===== 2. Saját hibák csomagja =====
CREATE OR REPLACE PACKAGE pkg_hibak IS
  c_projekt_nem_talalhato CONSTANT PLS_INTEGER := -20100;
  c_ervenytelen_koltseg   CONSTANT PLS_INTEGER := -20101;
  c_altalanos_hiba        CONSTANT PLS_INTEGER := -20000;

  e_projekt_nem_talalhato EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_projekt_nem_talalhato, -20100);

  e_ervenytelen_koltseg EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_ervenytelen_koltseg, -20101);

  e_altalanos_hiba EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_altalanos_hiba, -20000);
END pkg_hibak;
/
```

```sql
-- ===== 3. Projekt költség + státusz módosítása =====
CREATE OR REPLACE PROCEDURE projekt_modositas(p_projekt_id IN projekt.projekt_id%TYPE,
                                              p_koltseg    IN projekt.koltseg%TYPE,
                                              p_statusz    IN projekt.statusz%TYPE) IS
  c_eljaras CONSTANT VARCHAR2(30) := 'PROJEKT_MODOSITAS';
  v_params  VARCHAR2(4000) := 'p_projekt_id=' || p_projekt_id ||
                              ', p_koltseg='  || p_koltseg ||
                              ', p_statusz='  || p_statusz;
  v_id      projekt.projekt_id%TYPE;
BEGIN
  -- a rekord zárolása a tranzakció végéig (más nem módosíthatja párhuzamosan)
  SELECT p.projekt_id
    INTO v_id
    FROM projekt p
   WHERE p.projekt_id = p_projekt_id
     FOR UPDATE;

  IF p_koltseg IS NULL OR p_koltseg <= 0 THEN
    raise_application_error(pkg_hibak.c_ervenytelen_koltseg,
                            'Érvénytelen projektköltség: ' || p_koltseg);
  END IF;

  UPDATE projekt p
     SET p.koltseg = p_koltseg,
         p.statusz = p_statusz
   WHERE p.projekt_id = p_projekt_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    dbms_output.put_line(c_eljaras || ' - A projekt nem található! | ' || v_params);
    raise_application_error(pkg_hibak.c_projekt_nem_talalhato,
                            'A projekt nem található: ' || p_projekt_id);
  WHEN pkg_hibak.e_ervenytelen_koltseg THEN
    RAISE;                                       -- változatlanul továbbmegy (-20101)
  WHEN OTHERS THEN
    dbms_output.put_line(c_eljaras || ' - Hiba: ' || SQLERRM || ' | ' || v_params);
    raise_application_error(pkg_hibak.c_altalanos_hiba,
                            'Általános alkalmazáshiba: ' || SQLERRM);
END projekt_modositas;
/

-- Teszt
BEGIN projekt_modositas(150001, 19000000, 'TERVEZETT'); COMMIT; END;
/
BEGIN projekt_modositas(999999, 100, 'LEZART'); END;      -- ORA-20100
/
BEGIN projekt_modositas(150001, -5, 'LEZART'); END;       -- ORA-20101
/
```

```sql
-- ===== 4. Projektek lekérdezése dinamikus SQL-lel, bind változókkal =====
CREATE OR REPLACE PROCEDURE projektek_lekerdezese(p_statusz     IN projekt.statusz%TYPE,
                                                  p_min_koltseg IN projekt.koltseg%TYPE) IS
  v_sql     VARCHAR2(4000);
  v_cur     SYS_REFCURSOR;
  v_id      projekt.projekt_id%TYPE;
  v_cim     projekt.munkavegzes_cim%TYPE;
  v_koltseg projekt.koltseg%TYPE;
BEGIN
  v_sql := 'SELECT p.projekt_id, p.munkavegzes_cim, p.koltseg'
        || '  FROM projekt p'
        || ' WHERE p.statusz = :p_statusz'
        || '   AND p.koltseg > :p_min_koltseg'
        || ' ORDER BY p.projekt_id';

  OPEN v_cur FOR v_sql USING p_statusz, p_min_koltseg;
  LOOP
    FETCH v_cur INTO v_id, v_cim, v_koltseg;
    EXIT WHEN v_cur%NOTFOUND;
    dbms_output.put_line(v_id || ' | ' || v_cim || ' | ' || v_koltseg);
  END LOOP;
  CLOSE v_cur;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('PROJEKTEK_LEKERDEZESE - Hiba: ' || SQLERRM);
    IF v_cur%ISOPEN THEN
      CLOSE v_cur;
    END IF;
    RAISE;
END projektek_lekerdezese;
/
BEGIN projektek_lekerdezese('FOLYAMATBAN', 20000000); END;
/
```

```sql
-- ===== 5. Ütemezett feladat + kézi indítás =====
CREATE OR REPLACE PROCEDURE projekt_ellenorzes IS
BEGIN
  UPDATE projekt p
     SET p.statusz = 'ELLENORZESRE_VAR'
   WHERE p.statusz = 'FOLYAMATBAN'
     AND EXISTS (SELECT 1
                   FROM projekt_brigad pb
                  WHERE pb.projekt_id = p.projekt_id
                    AND pb.tervezett_vegdatum < TRUNC(SYSDATE));
  dbms_output.put_line(SQL%ROWCOUNT || ' projekt ellenőrzésre vár.');
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('PROJEKT_ELLENORZES - Váratlan hiba: ' || SQLERRM);
    ROLLBACK;
END projekt_ellenorzes;
/

BEGIN
  dbms_scheduler.create_job(
    job_name        => 'PROJEKT_ELLENORZES_JOB',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'PROJEKT_ELLENORZES',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY;BYHOUR=1;BYMINUTE=0',
    enabled         => TRUE,
    auto_drop       => FALSE);
END;
/

-- Kézi indítás teszteléshez:
BEGIN
  dbms_scheduler.run_job(job_name => 'PROJEKT_ELLENORZES_JOB');
END;
/
SELECT projekt_id, statusz FROM projekt;       -- 150000 és 150004 → ELLENORZESRE_VAR (2026-12 környékén)
SELECT * FROM user_scheduler_job_run_details ORDER BY log_date DESC;
```

---

<a id="d7"></a>
## D7. ⭐ ZH3 (éles) – AUTOSZERVIZ (teljes, lefuttatva tesztelt megoldás)

Séma (`class_materials/zh3/init.sql`): `ugyfel(ugyfel_id, nev, telefonszam, email) → jarmu(jarmu_id, ugyfel_id, rendszam, marka, evjarat) → munkalap(munkalap_id, jarmu_id, szerelo_id, hiba_leiras, statusz, becsult_ar, hatarido) ← szerelo(szerelo_id, szerelo_nev, szakterulet, oradij)`

> **Ugyanaz a váz, mint a [D6](#d6)**, három új elemmel: **naplózási mezők** triggerrel (1.), **hibanapló tábla + autonóm csomag** (2.), és **„csak a megadott feltételekre szűrjön”** dinamikus SQL (4.).
> Teszt eredmény (2026-12-14): azonosítók 10100/50200/200/1-től ✔, hibák ORA-20500/20501/20502 ✔, a hibanapló ROLLBACK után is megmarad ✔, a job az 1. és 4. munkalapot `KESESBEN`-re állítja ✔.

```sql
-- ===== 0. SYS-ként, az init.sql után: hiányzó jogok (az init nem ad TRIGGER/JOB jogot!) =====
GRANT CREATE TRIGGER, CREATE JOB TO autoszerviz;
-- Utána új session: AUTOSZERVIZ / 12345678
```

**1. feladat – 4 pont.** A `munkalap` szekvenciája és a naplózó mezők **egy triggerben** vannak (egy táblán egy `BEFORE INSERT OR UPDATE` trigger elég). Az `I/U/D` oszlopba `D` nem kerülhet, mert a törölt sor már nincs meg – a CHECK ettől még engedi, ahogy a feladat kéri.
```sql
-- ===== 1. Automatikus azonosítók + naplózási mezők =====
CREATE SEQUENCE ugyfel_seq   START WITH 10100 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE jarmu_seq    START WITH 50200 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE szerelo_seq  START WITH 200   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE munkalap_seq START WITH 1     INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER ugyfel_bi_trg
  BEFORE INSERT ON ugyfel
  FOR EACH ROW
BEGIN
  IF :NEW.ugyfel_id IS NULL THEN
    :NEW.ugyfel_id := ugyfel_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER jarmu_bi_trg
  BEFORE INSERT ON jarmu
  FOR EACH ROW
BEGIN
  IF :NEW.jarmu_id IS NULL THEN
    :NEW.jarmu_id := jarmu_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER szerelo_bi_trg
  BEFORE INSERT ON szerelo
  FOR EACH ROW
BEGIN
  IF :NEW.szerelo_id IS NULL THEN
    :NEW.szerelo_id := szerelo_seq.NEXTVAL;
  END IF;
END;
/

ALTER TABLE munkalap ADD (
  letrehozas_ideje DATE,
  modositas_ideje  DATE,
  modosito_user    VARCHAR2(100),
  muvelet          CHAR(1),
  verzio           NUMBER,
  CONSTRAINT munkalap_muvelet_ck CHECK (muvelet IN ('I', 'U', 'D'))
);

CREATE OR REPLACE TRIGGER munkalap_biu_trg
  BEFORE INSERT OR UPDATE ON munkalap
  FOR EACH ROW
BEGIN
  IF INSERTING THEN
    IF :NEW.munkalap_id IS NULL THEN
      :NEW.munkalap_id := munkalap_seq.NEXTVAL;
    END IF;
    :NEW.letrehozas_ideje := SYSDATE;
    :NEW.verzio           := 1;
    :NEW.muvelet          := 'I';
  ELSE
    :NEW.letrehozas_ideje := :OLD.letrehozas_ideje;
    :NEW.verzio           := NVL(:OLD.verzio, 0) + 1;
    :NEW.muvelet          := 'U';
  END IF;
  :NEW.modositas_ideje := SYSDATE;
  :NEW.modosito_user   := sys_context('USERENV', 'OS_USER');
END;
/
-- Most futtasd az insert.sql-t (változtatás nélkül!), majd: COMMIT;
-- SELECT munkalap_id, muvelet, verzio, modosito_user FROM munkalap;   → 1..5, 'I', 1, <OS user>
```

**2. feladat – 3 pont.** Kulcsszó: *„akkor is maradjon meg, ha … visszagörgetésre kerül”* → `PRAGMA AUTONOMOUS_TRANSACTION` + `COMMIT` a naplózó eljárásban ([C5](#c5)). Az 1-től induló azonosító megint szekvencia + trigger (11g-ben nincs `IDENTITY`).
```sql
-- ===== 2. Hibanapló + saját hibák =====
CREATE SEQUENCE hiba_naplo_seq START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE TABLE hiba_naplo (
  id           NUMBER         CONSTRAINT hiba_naplo_id_pk PRIMARY KEY,
  naplo_ido    DATE           DEFAULT SYSDATE NOT NULL,
  hibauzenet   VARCHAR2(4000),
  ertekek      VARCHAR2(4000),
  hely         VARCHAR2(4000)
);

CREATE OR REPLACE TRIGGER hiba_naplo_bi_trg
  BEFORE INSERT ON hiba_naplo
  FOR EACH ROW
BEGIN
  IF :NEW.id IS NULL THEN
    :NEW.id := hiba_naplo_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE PACKAGE pkg_hibanaplo IS
  PROCEDURE naploz(p_hely       IN VARCHAR2,
                   p_hibauzenet IN VARCHAR2,
                   p_ertekek    IN VARCHAR2);
END pkg_hibanaplo;
/
CREATE OR REPLACE PACKAGE BODY pkg_hibanaplo IS
  PROCEDURE naploz(p_hely       IN VARCHAR2,
                   p_hibauzenet IN VARCHAR2,
                   p_ertekek    IN VARCHAR2) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO hiba_naplo (hibauzenet, ertekek, hely)
    VALUES (p_hibauzenet, p_ertekek, p_hely);
    COMMIT;
  END naploz;
END pkg_hibanaplo;
/

CREATE OR REPLACE PACKAGE pkg_exception IS
  c_munkalap_nem_talalhato CONSTANT PLS_INTEGER := -20500;
  c_szerelo_nem_talalhato  CONSTANT PLS_INTEGER := -20501;
  c_ervenytelen_ar         CONSTANT PLS_INTEGER := -20502;
  c_altalanos_hiba         CONSTANT PLS_INTEGER := -20000;

  e_munkalap_nem_talalhato EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_munkalap_nem_talalhato, -20500);
  e_szerelo_nem_talalhato EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_szerelo_nem_talalhato, -20501);
  e_ervenytelen_ar EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_ervenytelen_ar, -20502);
  e_altalanos_hiba EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_altalanos_hiba, -20000);
END pkg_exception;
/
```

**3. feladat – 8 pont.** Ellenőrzés `COUNT(*)`-tal (nincs `NO_DATA_FOUND` mumus). Saját hiba esetén **előbb naplózz, aztán dobj**; a saját hibákat a `WHEN OTHERS` előtt engedd tovább (`RAISE;`), különben -20000 lenne belőlük. „Pontos előfordulási hely” = `csomag.eljárás` + melyik ellenőrzés, váratlan hibánál `dbms_utility.format_error_backtrace` (sorszám).
```sql
-- ===== 3. Munkalap módosító csomag =====
CREATE TABLE hivas_naplo (
  hivas_ido   DATE           DEFAULT SYSDATE NOT NULL,
  eljaras_nev VARCHAR2(100)  NOT NULL,
  parameterek VARCHAR2(4000) NOT NULL,
  statusz     VARCHAR2(20)   NOT NULL
);

CREATE TABLE zarolo_tabla (
  id NUMBER
);

CREATE OR REPLACE PACKAGE pkg_munkalap_kezelo IS
  PROCEDURE prc_munkalap_modosit(p_munkalap_id IN munkalap.munkalap_id%TYPE,
                                 p_szerelo_id  IN munkalap.szerelo_id%TYPE,
                                 p_becsult_ar  IN munkalap.becsult_ar%TYPE);
END pkg_munkalap_kezelo;
/
CREATE OR REPLACE PACKAGE BODY pkg_munkalap_kezelo IS

  PROCEDURE prc_munkalap_modosit(p_munkalap_id IN munkalap.munkalap_id%TYPE,
                                 p_szerelo_id  IN munkalap.szerelo_id%TYPE,
                                 p_becsult_ar  IN munkalap.becsult_ar%TYPE) IS
    c_eljaras CONSTANT VARCHAR2(60) := 'pkg_munkalap_kezelo.prc_munkalap_modosit';
    v_params  VARCHAR2(4000) := 'p_munkalap_id=' || p_munkalap_id ||
                                ', p_szerelo_id=' || p_szerelo_id ||
                                ', p_becsult_ar=' || p_becsult_ar;
    v_db      NUMBER;
  BEGIN
    LOCK TABLE zarolo_tabla IN EXCLUSIVE MODE;

    SELECT COUNT(*) INTO v_db FROM munkalap m WHERE m.munkalap_id = p_munkalap_id;
    IF v_db = 0 THEN
      pkg_hibanaplo.naploz(c_eljaras || ' - munkalap ellenőrzés',
                           'A munkalap nem található', v_params);
      raise_application_error(pkg_exception.c_munkalap_nem_talalhato,
                              'A munkalap nem található: ' || p_munkalap_id);
    END IF;

    SELECT COUNT(*) INTO v_db FROM szerelo s WHERE s.szerelo_id = p_szerelo_id;
    IF v_db = 0 THEN
      pkg_hibanaplo.naploz(c_eljaras || ' - szerelő ellenőrzés',
                           'A szerelő nem található', v_params);
      raise_application_error(pkg_exception.c_szerelo_nem_talalhato,
                              'A szerelő nem található: ' || p_szerelo_id);
    END IF;

    IF p_becsult_ar IS NULL OR p_becsult_ar <= 0 THEN
      pkg_hibanaplo.naploz(c_eljaras || ' - ár ellenőrzés',
                           'Érvénytelen becsült ár', v_params);
      raise_application_error(pkg_exception.c_ervenytelen_ar,
                              'Érvénytelen becsült ár: ' || p_becsult_ar);
    END IF;

    UPDATE munkalap m
       SET m.szerelo_id = p_szerelo_id,
           m.becsult_ar = p_becsult_ar
     WHERE m.munkalap_id = p_munkalap_id;

    INSERT INTO hivas_naplo (eljaras_nev, parameterek, statusz)
    VALUES (c_eljaras, v_params, 'OK');
  EXCEPTION
    WHEN pkg_exception.e_munkalap_nem_talalhato
      OR pkg_exception.e_szerelo_nem_talalhato
      OR pkg_exception.e_ervenytelen_ar THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_hibanaplo.naploz(c_eljaras || ' ' || dbms_utility.format_error_backtrace,
                           SQLERRM, v_params);
      raise_application_error(pkg_exception.c_altalanos_hiba,
                              'Általános alkalmazáshiba: ' || SQLERRM);
  END prc_munkalap_modosit;

END pkg_munkalap_kezelo;
/

-- Teszt
BEGIN pkg_munkalap_kezelo.prc_munkalap_modosit(2, 202, 99000); COMMIT; END;  -- OK, verzio = 2, muvelet = 'U'
/
BEGIN pkg_munkalap_kezelo.prc_munkalap_modosit(99, 202, 99000); END;         -- ORA-20500
/
BEGIN pkg_munkalap_kezelo.prc_munkalap_modosit(2, 999, 99000); END;          -- ORA-20501
/
BEGIN pkg_munkalap_kezelo.prc_munkalap_modosit(2, 202, -1); END;             -- ORA-20502
/
SELECT * FROM hiba_naplo;    -- 3 sor, ROLLBACK után is
SELECT * FROM hivas_naplo;   -- 1 OK sor
```

**4. feladat – 7 pont.** ⭐ **„Csak a ténylegesen megadott feltételekre szűrjön”** trükk: minden paraméterhez **mindig** kerül egy `:név` a szövegbe – ha meg van adva, valódi feltétel, ha NULL, akkor `:név IS NULL` (ez mindig igaz, tehát nem szűr). Így a `USING` mindig ugyanaz a 2 változó, nem kell 4 ágat írni.
```sql
-- ===== 4. Kereső függvény, saját típuslista, dinamikus SQL =====
CREATE OR REPLACE TYPE ty_munkalap_talalat AS OBJECT (
  munkalap_id NUMBER,
  rendszam    VARCHAR2(20),
  statusz     VARCHAR2(50),
  becsult_ar  NUMBER
);
/
CREATE OR REPLACE TYPE ty_munkalap_talalat_list AS TABLE OF ty_munkalap_talalat;
/

CREATE OR REPLACE FUNCTION fnc_munkalap_kereso(p_statusz IN VARCHAR2,
                                               p_min_ar  IN NUMBER)
  RETURN ty_munkalap_talalat_list IS
  v_sql   VARCHAR2(4000);
  v_lista ty_munkalap_talalat_list;
BEGIN
  v_sql := 'SELECT ty_munkalap_talalat(m.munkalap_id, j.rendszam, m.statusz, m.becsult_ar)'
        || '  FROM munkalap m'
        || '  JOIN jarmu j ON j.jarmu_id = m.jarmu_id'
        || ' WHERE 1 = 1';

  IF p_statusz IS NOT NULL THEN
    v_sql := v_sql || ' AND m.statusz = :p_statusz';
  ELSE
    v_sql := v_sql || ' AND :p_statusz IS NULL';
  END IF;

  IF p_min_ar IS NOT NULL THEN
    v_sql := v_sql || ' AND m.becsult_ar > :p_min_ar';
  ELSE
    v_sql := v_sql || ' AND :p_min_ar IS NULL';
  END IF;

  v_sql := v_sql || ' ORDER BY m.munkalap_id';

  EXECUTE IMMEDIATE v_sql
    BULK COLLECT INTO v_lista
    USING p_statusz, p_min_ar;

  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    pkg_hibanaplo.naploz('fnc_munkalap_kereso ' || dbms_utility.format_error_backtrace,
                         SQLERRM,
                         'p_statusz=' || p_statusz || ', p_min_ar=' || p_min_ar);
    RAISE;
END fnc_munkalap_kereso;
/

-- Teszt
SELECT * FROM TABLE(fnc_munkalap_kereso('FOLYAMATBAN', 200000));  -- 1, 4
SELECT * FROM TABLE(fnc_munkalap_kereso(NULL, 100000));           -- 1, 3, 4
SELECT * FROM TABLE(fnc_munkalap_kereso('FOLYAMATBAN', NULL));    -- 1, 3, 4
SELECT * FROM TABLE(fnc_munkalap_kereso(NULL, NULL));             -- mind az 5
```

**5. feladat – 3 pont.** Mint a [D6](#d6) 5., csak a hibát a 2. feladat csomagjával naplózza.
```sql
-- ===== 5. Job: lejárt FOLYAMATBAN → KESESBEN =====
CREATE OR REPLACE PROCEDURE prc_kesesben_allitas IS
BEGIN
  UPDATE munkalap m
     SET m.statusz = 'KESESBEN'
   WHERE m.statusz = 'FOLYAMATBAN'
     AND m.hatarido < TRUNC(SYSDATE);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    pkg_hibanaplo.naploz('prc_kesesben_allitas ' || dbms_utility.format_error_backtrace,
                         SQLERRM, NULL);
    RAISE;
END prc_kesesben_allitas;
/

BEGIN
  dbms_scheduler.create_job(
    job_name        => 'KESESBEN_ALLITAS_JOB',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'PRC_KESESBEN_ALLITAS',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY;BYHOUR=0;BYMINUTE=5',
    enabled         => TRUE,
    auto_drop       => FALSE);
END;
/

-- Kézi indítás teszteléshez:
BEGIN
  dbms_scheduler.run_job(job_name => 'KESESBEN_ALLITAS_JOB');
END;
/
SELECT munkalap_id, statusz, hatarido FROM munkalap;   -- 1 és 4 → KESESBEN (2026-12 környékén)
```

---

<a id="d8"></a>
## D8. ⭐⭐ PótZH (éles, 2026-12-08) – INGATLANIRODA (teljes, lefuttatva tesztelt megoldás)

> **Ez a legjobb minta az összetett pótZH-hoz:** 8 feladat, mindhárom ZH anyaga egyben. Pontok: 1. beugró · 2. táblák 5 · 3. szekvencia 4 · 4. nézet 4 · 5. MERGE 4 · 6. kurzor + asszociatív tömb 8 · **7. csomag 10 · 8. dinamikus kereső 10**.
> **Taktika:** 1 → 2 → 3 (ezek nélkül nincs adat), aztán **rögtön 8 és 7** (20 pont, és szinte szóról szóra megegyeznek a [D7](#d7) 3–4. feladatával), utána 6, 5, 4.
> Teszt eredmény (2026-12-14): a sémaszkript kétszer egymás után is hibátlan ✔, azonosítók 10100/200/1-től ✔, nézet 6 sor (Horváth Lilla: 'Nincs ingatlan', 0) ✔, MERGE kétszer futtatva is 5 sor ✔, minden teszt az elvárt eredményt adja ✔.

<a id="d8-hibak"></a>
### ⚠️ A saját pótZH-d hibái (a saját pótZH mappád `zh/` almappája) – ezeket ne ismételd meg

| Hol | Amit írtál | Helyesen | Miért |
|---|---|---|---|
| 2. | `ing_id`, `ugy_id`, `megb_id` | **`id`** | „Mindhárom táblában az **id** az elsődleges kulcs” – a feladat megmondja a nevet |
| 2. | `telepules VARCHAR2(20)` | `… NOT NULL` | „település (**kötelező**)” – minden „kötelező” szó = `NOT NULL` |
| 2. | `CHECK (length(ugynok_nev) > 8)` | **`>= 8`** | „**legalább** 8 karakter” = `>=` |
| 2. | `helyrjz_szm_uk`, `ber_chk`, `megbizas_megb_fk` | `ingatlan_helyrajzi_szam_uk`, `ugynok_alapber_ck`, `megbizas_ugynok_id_fk` | „utaljon az **objektumra, az oszlopra és a típusra**” → `tabla_oszlop_tipus` (max. 30 karakter!) |
| 2. | `hatarido DATE DEFAULT SYSDATE` | `hatarido DATE NOT NULL` | Nem hiba, de nem kérték – ne írj fölösleges dolgot, időbe kerül |
| 4. | `LISTAGG(…)` + `GROUP BY` | `SUM() OVER (PARTITION BY …)`, `ROW_NUMBER() OVER (…)` | „**minden sor mellett** jelenjen meg az összeg / sorszám” = **analitikus függvény**, nem csoportosítás ([A7](#a7)) |
| – | 4.-nél elfogyott az idő | 7–8. előre | A 7. + 8. = **20 pont** a 45-ből, és mindkettő kész minta ([D7](#d7)). A 40% ≈ 18 pont. |

**1. feladat – beugró** (SYS-ként; kétszer egymás után is hiba nélkül fut):
```sql
-- ===== 1. Séma (SYS / SYSTEM-ként) =====
DECLARE
  CURSOR cur IS
    SELECT 'ALTER SYSTEM KILL SESSION ''' || sid || ',' || serial# || ''' IMMEDIATE' AS command
      FROM v$session
     WHERE username = 'INGATLANIRODA';
BEGIN
  FOR c IN cur LOOP
    EXECUTE IMMEDIATE c.command;
  END LOOP;
END;
/
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'INGATLANIRODA';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER INGATLANIRODA CASCADE';
  END IF;
END;
/
CREATE USER ingatlaniroda IDENTIFIED BY "ingatlanJelszo"
  DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;

GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TYPE, CREATE TRIGGER TO ingatlaniroda;
```

Utána új session: `INGATLANIRODA` / `ingatlanJelszo`.

**2. feladat – 5 pont.** `CHAR(1)` = „fixen 1 karakter, nem varchar2”; `NUMBER(6, 2)` = „összesen 6 számjegy, ebből 2 tizedes”. A megszorítások **utólag**, `ALTER TABLE`-lel (a `NOT NULL` maradhat a `CREATE`-ben).
```sql
-- ===== 2. Táblák =====
CREATE TABLE ingatlan (
  id             NUMBER,
  helyrajzi_szam VARCHAR2(20)  NOT NULL,
  telepules      VARCHAR2(100) NOT NULL,
  energia_kod    CHAR(1)       NOT NULL,
  alapterulet    NUMBER(6, 2)  NOT NULL
);

CREATE TABLE ugynok (
  id          NUMBER,
  ugynok_nev  VARCHAR2(100) NOT NULL,
  telefonszam VARCHAR2(20)  NOT NULL,
  szakterulet VARCHAR2(50)  NOT NULL,
  alapber     NUMBER        NOT NULL
);

CREATE TABLE megbizas (
  id          NUMBER,
  ingatlan_id NUMBER        NOT NULL,
  ugynok_id   NUMBER        NOT NULL,
  leiras      VARCHAR2(500),
  statusz     VARCHAR2(30)  NOT NULL,
  iranyar     NUMBER        NOT NULL,
  hatarido    DATE          NOT NULL
);

ALTER TABLE ingatlan ADD CONSTRAINT ingatlan_id_pk             PRIMARY KEY (id);
ALTER TABLE ingatlan ADD CONSTRAINT ingatlan_helyrajzi_szam_uk UNIQUE (helyrajzi_szam);
ALTER TABLE ingatlan ADD CONSTRAINT ingatlan_alapterulet_ck    CHECK (alapterulet > 0);

ALTER TABLE ugynok ADD CONSTRAINT ugynok_id_pk          PRIMARY KEY (id);
ALTER TABLE ugynok ADD CONSTRAINT ugynok_telefonszam_uk UNIQUE (telefonszam);
ALTER TABLE ugynok ADD CONSTRAINT ugynok_alapber_ck     CHECK (alapber > 0);
ALTER TABLE ugynok ADD CONSTRAINT ugynok_ugynok_nev_ck  CHECK (LENGTH(ugynok_nev) >= 8);

ALTER TABLE megbizas ADD CONSTRAINT megbizas_id_pk          PRIMARY KEY (id);
ALTER TABLE megbizas ADD CONSTRAINT megbizas_ingatlan_id_fk FOREIGN KEY (ingatlan_id) REFERENCES ingatlan (id);
ALTER TABLE megbizas ADD CONSTRAINT megbizas_ugynok_id_fk   FOREIGN KEY (ugynok_id)   REFERENCES ugynok (id);
ALTER TABLE megbizas ADD CONSTRAINT megbizas_iranyar_ck     CHECK (iranyar > 0);
```

**3. feladat – 4 pont.** Az `insert.sql` végén **nincs `COMMIT`** – írd be utána te.
```sql
-- ===== 3. Szekvenciák + triggerek, majd insert.sql =====
CREATE SEQUENCE ingatlan_seq START WITH 10100 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE ugynok_seq   START WITH 200   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE megbizas_seq START WITH 1     INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER ingatlan_bi_trg
  BEFORE INSERT ON ingatlan
  FOR EACH ROW
BEGIN
  IF :NEW.id IS NULL THEN
    :NEW.id := ingatlan_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER ugynok_bi_trg
  BEFORE INSERT ON ugynok
  FOR EACH ROW
BEGIN
  IF :NEW.id IS NULL THEN
    :NEW.id := ugynok_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER megbizas_bi_trg
  BEFORE INSERT ON megbizas
  FOR EACH ROW
BEGIN
  IF :NEW.id IS NULL THEN
    :NEW.id := megbizas_seq.NEXTVAL;
  END IF;
END;
/
-- Most futtasd az insert.sql-t, majd: COMMIT;
```

**4. feladat – 4 pont.** „Az összes ügynököt, azokat is, akikhez nem tartozik megbízás” = `ugynok` **balról**, `LEFT JOIN` minden más; a hiányzó értékekre `NVL`.
```sql
-- ===== 4. Nézet =====
CREATE OR REPLACE VIEW vw_ugynok_statisztika AS
SELECT u.ugynok_nev,
       u.szakterulet,
       NVL(i.helyrajzi_szam, 'Nincs ingatlan')                      AS helyrajzi_szam,
       NVL(m.iranyar, 0)                                            AS megbizas_erteke,
       SUM(NVL(m.iranyar, 0)) OVER (PARTITION BY u.szakterulet)     AS szakterulet_osszeg,
       ROW_NUMBER() OVER (PARTITION BY u.id ORDER BY m.iranyar DESC) AS sorszam
  FROM ugynok u
  LEFT JOIN megbizas m ON m.ugynok_id = u.id
  LEFT JOIN ingatlan i ON i.id = m.ingatlan_id;

SELECT * FROM vw_ugynok_statisztika;   -- 6 sor; Horváth Lilla: 'Nincs ingatlan', 0, 0, 1
```

**5. feladat – 4 pont.** Ugyanaz, mint ZH1 [A4](#a4): `MERGE … WHEN NOT MATCHED`.
```sql
-- ===== 5. Archív tábla + MERGE eljárás =====
CREATE TABLE megbizas_archivum (
  id          NUMBER CONSTRAINT megbizas_archivum_id_pk PRIMARY KEY,
  ingatlan_id NUMBER,
  ugynok_id   NUMBER,
  statusz     VARCHAR2(30),
  iranyar     NUMBER
);

CREATE OR REPLACE PROCEDURE prc_megbizas_szinkron IS
BEGIN
  MERGE INTO megbizas_archivum a
  USING megbizas m
     ON (a.id = m.id)
   WHEN NOT MATCHED THEN
     INSERT (id, ingatlan_id, ugynok_id, statusz, iranyar)
     VALUES (m.id, m.ingatlan_id, m.ugynok_id, m.statusz, m.iranyar);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('prc_megbizas_szinkron - Hiba: ' || SQLERRM);
END prc_megbizas_szinkron;
/

BEGIN prc_megbizas_szinkron; END;   -- kétszer egymás után is: 5 sor az archívumban
/
```

**6. feladat – 8 pont.** Explicit kurzor ([B5](#b5)) → szöveges indexű asszociatív tömb ([B8](#b8)) → bejárás `FIRST`/`NEXT`-tel → `CASE` utasítás ([B10](#b10)) – **nem IF**. A darabszám = `v_tomb.COUNT`, nem kell külön `COUNT(*)`.
```sql
-- ===== 6. Ügynök értékelése: explicit kurzor + asszociatív tömb + CASE =====
CREATE OR REPLACE PROCEDURE prc_ugynok_ertekel(p_ugynok_id  IN  ugynok.id%TYPE,
                                               p_ingatlanok OUT VARCHAR2,
                                               p_minosites  OUT VARCHAR2) IS
  CURSOR c_megbizasok IS
    SELECT m.id, i.helyrajzi_szam
      FROM megbizas m
      JOIN ingatlan i ON i.id = m.ingatlan_id
     WHERE m.ugynok_id = p_ugynok_id;

  TYPE t_hrsz_tomb IS TABLE OF ingatlan.helyrajzi_szam%TYPE INDEX BY VARCHAR2(40);
  v_tomb  t_hrsz_tomb;
  v_kulcs VARCHAR2(40);
BEGIN
  FOR r IN c_megbizasok LOOP
    v_tomb(TO_CHAR(r.id)) := r.helyrajzi_szam;
  END LOOP;

  v_kulcs := v_tomb.FIRST;
  WHILE v_kulcs IS NOT NULL LOOP
    IF p_ingatlanok IS NULL THEN
      p_ingatlanok := v_tomb(v_kulcs);
    ELSE
      p_ingatlanok := p_ingatlanok || ' | ' || v_tomb(v_kulcs);
    END IF;
    v_kulcs := v_tomb.NEXT(v_kulcs);
  END LOOP;

  IF p_ingatlanok IS NULL THEN
    p_ingatlanok := '-';
  END IF;

  CASE v_tomb.COUNT
    WHEN 0 THEN p_minosites := 'Nincs megbízás';
    WHEN 1 THEN p_minosites := 'Kezdő';
    ELSE        p_minosites := 'Tapasztalt';
  END CASE;
END prc_ugynok_ertekel;
/

-- Teszt
DECLARE
  v_lista VARCHAR2(4000);
  v_min   VARCHAR2(100);
BEGIN
  prc_ugynok_ertekel(200, v_lista, v_min);
  dbms_output.put_line(v_lista || ' / ' || v_min);   -- 1452/3 | 310/4 / Tapasztalt
  prc_ugynok_ertekel(203, v_lista, v_min);
  dbms_output.put_line(v_lista || ' / ' || v_min);   -- - / Nincs megbízás
END;
/
```

**7. feladat – 10 pont.** A [D7](#d7) 3. feladata, de **hibanapló és saját hibakódok nélkül**: itt csak a konzolra kell írni, és „a módosítás ne történjen meg”. Ehhez egy helyi `e_ellenorzes` kivétel + `v_uzenet` változó: minden ellenőrzés csak beállítja az üzenetet és dob, a kiírás **egy helyen** van. A `ROLLBACK` feloldja a zárat és biztosan visszavon mindent.
```sql
-- ===== 7. Módosító csomag, konzolra író hibakezeléssel =====
CREATE TABLE hivas_naplo (
  hivas_ido   DATE           DEFAULT SYSDATE NOT NULL,
  eljaras_nev VARCHAR2(100)  NOT NULL,
  parameterek VARCHAR2(4000) NOT NULL,
  statusz     VARCHAR2(20)   NOT NULL
);

CREATE TABLE zarolo_tabla (
  id NUMBER
);

CREATE OR REPLACE PACKAGE pkg_megbizas_kezelo IS
  PROCEDURE prc_megbizas_modosit(p_megbizas_id IN megbizas.id%TYPE,
                                 p_ugynok_id   IN megbizas.ugynok_id%TYPE,
                                 p_iranyar     IN megbizas.iranyar%TYPE);
END pkg_megbizas_kezelo;
/
CREATE OR REPLACE PACKAGE BODY pkg_megbizas_kezelo IS

  PROCEDURE prc_megbizas_modosit(p_megbizas_id IN megbizas.id%TYPE,
                                 p_ugynok_id   IN megbizas.ugynok_id%TYPE,
                                 p_iranyar     IN megbizas.iranyar%TYPE) IS
    c_eljaras CONSTANT VARCHAR2(60) := 'pkg_megbizas_kezelo.prc_megbizas_modosit';
    v_params  VARCHAR2(4000) := 'p_megbizas_id=' || p_megbizas_id ||
                                ', p_ugynok_id=' || p_ugynok_id ||
                                ', p_iranyar='   || p_iranyar;
    v_db      NUMBER;
    v_uzenet  VARCHAR2(200);
    e_ellenorzes EXCEPTION;
  BEGIN
    LOCK TABLE zarolo_tabla IN EXCLUSIVE MODE;

    SELECT COUNT(*) INTO v_db FROM megbizas m WHERE m.id = p_megbizas_id;
    IF v_db = 0 THEN
      v_uzenet := 'A megbízás nem található';
      RAISE e_ellenorzes;
    END IF;

    SELECT COUNT(*) INTO v_db FROM ugynok u WHERE u.id = p_ugynok_id;
    IF v_db = 0 THEN
      v_uzenet := 'Az ügynök nem található';
      RAISE e_ellenorzes;
    END IF;

    IF p_iranyar IS NULL OR p_iranyar <= 0 THEN
      v_uzenet := 'Az irányárnak pozitívnak kell lennie';
      RAISE e_ellenorzes;
    END IF;

    UPDATE megbizas m
       SET m.ugynok_id = p_ugynok_id,
           m.iranyar   = p_iranyar
     WHERE m.id = p_megbizas_id;

    INSERT INTO hivas_naplo (eljaras_nev, parameterek, statusz)
    VALUES (c_eljaras, v_params, 'OK');
  EXCEPTION
    WHEN e_ellenorzes THEN
      ROLLBACK;
      dbms_output.put_line(c_eljaras || ' - ' || v_uzenet || ' | ' || v_params);
    WHEN OTHERS THEN
      ROLLBACK;
      dbms_output.put_line(c_eljaras || ' - Váratlan hiba: ' || SQLERRM || ' | ' || v_params);
  END prc_megbizas_modosit;

END pkg_megbizas_kezelo;
/

-- Teszt
BEGIN pkg_megbizas_kezelo.prc_megbizas_modosit(5, 203, 55000000); COMMIT; END;  -- OK
/
BEGIN pkg_megbizas_kezelo.prc_megbizas_modosit(99, 203, 55000000); END;  -- „A megbízás nem található | …”
/
BEGIN pkg_megbizas_kezelo.prc_megbizas_modosit(5, 203, 0); END;          -- „Az irányárnak pozitívnak …”
/
```

**8. feladat – 10 pont.** Szóról szóra a [D7](#d7) 4. feladata, csak a hibát a konzolra írja (nincs hibanapló).
```sql
-- ===== 8. Kereső függvény =====
CREATE OR REPLACE TYPE ty_megbizas_talalat_type AS OBJECT (
  id             NUMBER,
  helyrajzi_szam VARCHAR2(20),
  statusz        VARCHAR2(30),
  iranyar        NUMBER
);
/
CREATE OR REPLACE TYPE ty_megbizas_talalat_list AS TABLE OF ty_megbizas_talalat_type;
/

CREATE OR REPLACE FUNCTION fnc_megbizas_kereso(p_statusz     IN VARCHAR2,
                                               p_min_iranyar IN NUMBER)
  RETURN ty_megbizas_talalat_list IS
  v_sql   VARCHAR2(4000);
  v_lista ty_megbizas_talalat_list;
BEGIN
  v_sql := 'SELECT ty_megbizas_talalat_type(m.id, i.helyrajzi_szam, m.statusz, m.iranyar)'
        || '  FROM megbizas m'
        || '  JOIN ingatlan i ON i.id = m.ingatlan_id'
        || ' WHERE 1 = 1';

  IF p_statusz IS NOT NULL THEN
    v_sql := v_sql || ' AND m.statusz = :p_statusz';
  ELSE
    v_sql := v_sql || ' AND :p_statusz IS NULL';
  END IF;

  IF p_min_iranyar IS NOT NULL THEN
    v_sql := v_sql || ' AND m.iranyar > :p_min_iranyar';
  ELSE
    v_sql := v_sql || ' AND :p_min_iranyar IS NULL';
  END IF;

  EXECUTE IMMEDIATE v_sql
    BULK COLLECT INTO v_lista
    USING p_statusz, p_min_iranyar;

  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('fnc_megbizas_kereso - Hiba: ' || SQLERRM ||
                         ' | p_statusz=' || p_statusz || ', p_min_iranyar=' || p_min_iranyar);
    RAISE;
END fnc_megbizas_kereso;
/

-- Teszt
SELECT * FROM TABLE(fnc_megbizas_kereso('AKTIV', 80000000));   -- 3
SELECT * FROM TABLE(fnc_megbizas_kereso(NULL, 50000000));      -- 1, 3, 5
SELECT * FROM TABLE(fnc_megbizas_kereso('AKTIV', NULL));       -- 1, 3
SELECT * FROM TABLE(fnc_megbizas_kereso(NULL, NULL));          -- mind az 5
```

---

<a id="e"></a>
## E. Várható új feladattípusok (órán volt, ZH-ban még nem)

> Ezek a `class_materials/Gyakorlat-*` órai szkriptekből jönnek, de egyik eddigi ZH-ban sem kérdezték őket. Egy összetett pótZH-ban könnyen előkerülhetnek.
> **Minden feladat az EPITESI_VALLALKOZAS sémán fut** (ZH3 próba). **Előfeltétel:** a [D6](#d6) 0–2. lépése (jogok, szekvenciák, triggerek, `pkg_hibak`) és az `insert.sql` lefuttatva.
> Gyakorlásnál **olvasd el a feladat szövegét, takard le a megoldást, és írd meg magad, stopperrel.**

| # | Téma | Órai forrás |
|---|---|---|
| [E1](#e1) | Naplózó tábla + autonóm naplózó eljárás | `Gyakorlat (3)/05_table.sql`, `06_dog_change_owner.prc` |
| [E2](#e2) | Módosítás + történeti tábla eljárásból | `Gyakorlat (5)/04_dog_owner_hist.sql`, `05_change_owner.prc` |
| [E3](#e3) | Oszlopstatisztika bármely táblára (dinamikus SQL + adatszótár) | `Gyakorlat/02_dog_manager_col_stats.sql` |
| [E4](#e4) | DDL generálása az adatszótárból (history tábla) | `Gyakorlat/01_dependencies.sql` („beadandóhoz ötletadó”) |
| [E5](#e5) | `EXECUTE IMMEDIATE … BULK COLLECT` + `TABLE()` | `Gyakorlat (2)/05_dog_manager_execute_immediate.sql` |
| [E6](#e6) | Kollekcióműveletek: `MULTISET`, `MEMBER OF`, `SET` | `Gyakorlat (4)/10_concat.sql` |
| [E7](#e7) | Saját függvény SELECT-ben, `DEFAULT` paraméter | `Gyakorlat (6)/02_get_prev_date.fnc` |
| [E8](#e8) | Több OUT paraméter, IN / OUT / IN OUT viselkedés | `Gyakorlat (5)/08_all_dog_details.prc`, `Gyakorlat/06_reference_vs_value.sql` |
| [E9](#e9) | CASE-es „elosztó” függvény | `Gyakorlat (4)/01–02_get_last_modification.fnc` |
| [E10](#e10) | `%ROWTYPE`: sor másolása `INSERT … VALUES rekord` | `Gyakorlat/05_xml_clob_complex_bonus.sql` (komplex példa) |
| [E11](#e11) | Analitikus nézet, csoportonkénti TOP-N | `Gyakorlat (7)/04_select_view.sql` |
| [E12](#e12) | Megszorítás / index / komment utólag | `Gyakorlat (7)/02_view.sql` |
| [E13](#e13) | CLOB oszlop + `DBMS_LOB` | `Gyakorlat/05_xml_clob_complex_bonus.sql` |
| [E14](#e14) | Zárolás két sessionnel, `NOWAIT`, deadlock, mutex | `Gyakorlat (3)/01_sys_deadlock_grant.sql`, `04_dog_manager_deadlock.pdc` |
| [E15](#e15) | Függőségek, érvénytelen objektumok újrafordítása | `Gyakorlat/01_dependencies.sql`, `Gyakorlat (1)/03_dependencies.sql` |
| [E16](#e16) | Üzleti szabály triggerrel (mutating table nélkül) | 12–13. előadás |

---

<a id="e1"></a>
### E1. Naplózó tábla + autonóm naplózó eljárás

> **Feladat:** Hozz létre `log_service` táblát (hívás ideje alapértelmezetten az aktuális idő, eljárás neve, paraméterek, státusz). Írj `naplo_ir` eljárást, amely beszúr egy sort a táblába, és **a napló akkor is maradjon meg, ha a hívó tranzakció ROLLBACK-kel végződik**.

```sql
CREATE TABLE log_service (
  hivas_ideje  TIMESTAMP      DEFAULT SYSTIMESTAMP NOT NULL,
  eljaras_nev  VARCHAR2(30)   NOT NULL,
  parameterek  VARCHAR2(4000),
  statusz      VARCHAR2(200)
);

CREATE OR REPLACE PROCEDURE naplo_ir(p_eljaras IN VARCHAR2,
                                     p_params  IN VARCHAR2,
                                     p_statusz IN VARCHAR2) IS
  PRAGMA AUTONOMOUS_TRANSACTION;          -- saját, független tranzakció
BEGIN
  INSERT INTO log_service (eljaras_nev, parameterek, statusz)
  VALUES (p_eljaras, p_params, SUBSTR(p_statusz, 1, 200));
  COMMIT;                                 -- KÖTELEZŐ, különben ORA-06519
END naplo_ir;
/

-- Teszt: a napló megmarad, a módosítás nem
BEGIN
  UPDATE brigad SET meret = meret + 1 WHERE brigad_id = 13500;
  naplo_ir('TESZT', 'brigad_id=13500', 'OK');
  ROLLBACK;
END;
/
SELECT * FROM log_service;               -- 1 sor
SELECT meret FROM brigad WHERE brigad_id = 13500;   -- változatlan (8)
```

⚠️ Az autonóm eljárás **nem látja** a hívó még nem commitolt módosításait, és nem is zárolhat olyan sort, amit a hívó már zárolt (ilyenkor a session önmagára várna, deadlock).

---

<a id="e2"></a>
### E2. Módosítás + történeti tábla eljárásból

> **Feladat:** Hozz létre `brigad_vezeto_hist` táblát (brigád azonosító, régi vezető neve, a változás ideje). Írj `brigad_vezeto_csere(p_brigad_id, p_uj_vezeto)` eljárást, amely:
> - a tranzakció végéig zárolja a brigádot,
> - elmenti a régi vezetőt a történeti táblába, majd átírja az újra,
> - minden hívást naplóz (E1), sikereset és sikertelent is,
> - nem létező brigádnál általános alkalmazáshibát (-20000) dob érthető üzenettel.

```sql
CREATE TABLE brigad_vezeto_hist (
  brigad_id        NUMBER        NOT NULL,
  regi_vezeto_nev  VARCHAR2(200) NOT NULL,
  valtozas_ideje   TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT brigad_vezeto_hist_brigad_fk FOREIGN KEY (brigad_id)
    REFERENCES brigad (brigad_id)
);

CREATE OR REPLACE PROCEDURE brigad_vezeto_csere(p_brigad_id IN brigad.brigad_id%TYPE,
                                                p_uj_vezeto IN brigad.vezeto_nev%TYPE) IS
  c_eljaras CONSTANT VARCHAR2(30) := 'BRIGAD_VEZETO_CSERE';
  v_params  VARCHAR2(4000) := 'p_brigad_id=' || p_brigad_id ||
                              ', p_uj_vezeto=' || p_uj_vezeto;
  v_regi    brigad.vezeto_nev%TYPE;
BEGIN
  SELECT b.vezeto_nev
    INTO v_regi
    FROM brigad b
   WHERE b.brigad_id = p_brigad_id
     FOR UPDATE;                                   -- zárolás

  INSERT INTO brigad_vezeto_hist (brigad_id, regi_vezeto_nev)
  VALUES (p_brigad_id, v_regi);

  UPDATE brigad b
     SET b.vezeto_nev = p_uj_vezeto
   WHERE b.brigad_id = p_brigad_id;

  naplo_ir(c_eljaras, v_params, 'OK');
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    naplo_ir(c_eljaras, v_params, 'NINCS ILYEN BRIGAD');
    raise_application_error(pkg_hibak.c_altalanos_hiba,
                            'Nincs ilyen brigád: ' || p_brigad_id);
  WHEN OTHERS THEN
    naplo_ir(c_eljaras, v_params, 'HIBA: ' || SQLERRM);
    RAISE;
END brigad_vezeto_csere;
/

BEGIN brigad_vezeto_csere(13501, 'Kiss Anna'); COMMIT; END;
/
BEGIN brigad_vezeto_csere(99999, 'Senki'); END;      -- ORA-20000, de a napló megvan
/
SELECT * FROM brigad_vezeto_hist;
SELECT * FROM log_service ORDER BY hivas_ideje;
```

💡 Ugyanez **triggerrel** is megoldható ([C2](#c2), 2. minta). Ha a feladat azt mondja, hogy „bármilyen módosításnál”, akkor trigger kell. Ha azt, hogy „az eljárás végezze”, akkor eljárás.
⚠️ Az `SQLERRM` SQL utasításban (pl. `INSERT … VALUES (SQLERRM)`) **nem** használható közvetlenül. Paraméterként átadni vagy változóba tenni viszont lehet.

---

<a id="e3"></a>
### E3. Oszlopstatisztika bármely táblára

> **Feladat:** Írj `oszlop_statisztika(p_tabla)` eljárást, amely a megadott tábla **minden oszlopára** kiírja a nem NULL értékek számát, a minimumot és a maximumot. Az oszlopokat az adatszótárból kérdezd le. Ha egy oszlopnál hiba van, írd ki, és folytasd a következővel. Nem létező táblánál írj ki üzenetet.

```sql
CREATE OR REPLACE PROCEDURE oszlop_statisztika(p_tabla IN VARCHAR2) IS
  v_tabla VARCHAR2(128) := UPPER(dbms_assert.simple_sql_name(p_tabla)); -- SQL injection ellen
  v_sql   VARCHAR2(4000);
  v_db    NUMBER;
  v_min   VARCHAR2(4000);
  v_max   VARCHAR2(4000);
  v_oszlopok_szama NUMBER := 0;
BEGIN
  dbms_output.put_line(RPAD('OSZLOP', 25) || RPAD('DB', 6) || RPAD('MIN', 35) || 'MAX');

  FOR r IN (SELECT c.column_name
              FROM user_tab_columns c
             WHERE c.table_name = v_tabla
             ORDER BY c.column_id) LOOP
    v_oszlopok_szama := v_oszlopok_szama + 1;
    BEGIN                                            -- belső blokk: egy oszlop hibája ne állítsa le
      v_sql := 'SELECT COUNT(' || r.column_name || '), MIN(' || r.column_name ||
               '), MAX(' || r.column_name || ') FROM ' || v_tabla;
      EXECUTE IMMEDIATE v_sql INTO v_db, v_min, v_max;
      dbms_output.put_line(RPAD(r.column_name, 25) || RPAD(v_db, 6) ||
                           RPAD(NVL(v_min, '-'), 35) || v_max);
    EXCEPTION
      WHEN OTHERS THEN                               -- pl. CLOB oszlopra nincs MIN/MAX
        dbms_output.put_line(RPAD(r.column_name, 25) || 'HIBA: ' || SQLERRM);
    END;
  END LOOP;

  IF v_oszlopok_szama = 0 THEN
    dbms_output.put_line('Nincs ilyen tábla: ' || v_tabla);
  END IF;
END oszlop_statisztika;
/
BEGIN oszlop_statisztika('projekt'); END;
/
```

⚠️ **Tábla- és oszlopnév nem lehet bind változó** (`:tabla` → ORA-00903). Ezeket csak összefűzéssel lehet beírni, ezért kell a `dbms_assert`. **Értéket** viszont mindig `USING`-gal adj át.

---

<a id="e4"></a>
### E4. DDL generálása az adatszótárból

> **Feladat:** Az adatszótár alapján **generáld le és futtasd** a `PROJEKT_H` történeti tábla létrehozó utasítását. Legyen benne a `PROJEKT` tábla összes oszlopa ugyanazzal a típussal, és két plusz oszlop: `MUVELET VARCHAR2(10)` és `VALTOZAS_IDEJE TIMESTAMP`. Írj hozzá triggert, amely minden UPDATE és DELETE előtt elmenti a régi sort.

```sql
DECLARE
  v_ddl VARCHAR2(4000);
BEGIN
  SELECT 'CREATE TABLE ' || c.table_name || '_H (' ||
         LISTAGG(c.column_name || ' ' || c.data_type ||
                 CASE WHEN c.data_type LIKE '%CHAR%'
                      THEN '(' || c.char_length || ')' END,
                 ', ') WITHIN GROUP (ORDER BY c.column_id) ||
         ', MUVELET VARCHAR2(10), VALTOZAS_IDEJE TIMESTAMP DEFAULT SYSTIMESTAMP)'
    INTO v_ddl
    FROM user_tab_columns c
   WHERE c.table_name = 'PROJEKT'
   GROUP BY c.table_name;

  dbms_output.put_line(v_ddl);    -- először nézd meg, mit generált!
  EXECUTE IMMEDIATE v_ddl;        -- DDL PL/SQL-ből csak dinamikusan
END;
/
DESC projekt_h

CREATE OR REPLACE TRIGGER projekt_h_trg
  BEFORE UPDATE OR DELETE ON projekt
  FOR EACH ROW
DECLARE
  v_muvelet VARCHAR2(10);
BEGIN
  IF UPDATING THEN v_muvelet := 'UPDATE'; ELSE v_muvelet := 'DELETE'; END IF;

  INSERT INTO projekt_h (projekt_id, megrendelo_id, munkavegzes_cim, statusz, koltseg, muvelet)
  VALUES (:OLD.projekt_id, :OLD.megrendelo_id, :OLD.munkavegzes_cim,
          :OLD.statusz, :OLD.koltseg, v_muvelet);
END;
/
UPDATE projekt SET koltseg = koltseg * 1.1 WHERE projekt_id = 150004;
SELECT * FROM projekt_h;
ROLLBACK;
```

⚠️ Az `UPDATING` / `DELETING` / `INSERTING` csak **PL/SQL-ben** működik, SQL utasításon belül nem (`VALUES (CASE WHEN UPDATING …)` hibát ad), ezért kell a `v_muvelet` változó.
⚠️ A generált DDL a `NUMBER(10,2)` pontosságot elhagyja, mert csak a `CHAR` típusoknál írja ki a hosszt. Ha kell, a `data_precision` és `data_scale` oszlopokból ugyanígy hozzáfűzhető.
⚠️ Ha később oszlopot adsz a `projekt`-hez (pl. [E13](#e13) `megjegyzes`), a trigger ettől nem romlik el, mert név szerint sorolja fel az oszlopokat.

---

<a id="e5"></a>
### E5. `EXECUTE IMMEDIATE … BULK COLLECT` + `TABLE()`

> **Feladat:** Hozz létre `ty_szoveg_lista` SQL szintű listatípust. Dinamikus SQL-lel, bind változóval gyűjtsd ki egyetlen utasítással a legalább N fős brigádok nevét. Írd ki a listát, majd **kérdezd le SQL-ből is** (`TABLE()`) ABC szerint csökkenő sorrendben.

```sql
CREATE OR REPLACE TYPE ty_szoveg_lista IS TABLE OF VARCHAR2(4000);
/
DECLARE
  v_nevek ty_szoveg_lista;
  v_min   NUMBER := 5;
BEGIN
  EXECUTE IMMEDIATE 'SELECT b.brigad_nev FROM brigad b WHERE b.meret >= :min_meret'
    BULK COLLECT INTO v_nevek
    USING v_min;

  dbms_output.put_line('Darab: ' || v_nevek.COUNT);
  FOR i IN 1 .. v_nevek.COUNT LOOP
    dbms_output.put_line(i || '. ' || v_nevek(i));
  END LOOP;

  FOR r IN (SELECT t.column_value AS nev
              FROM TABLE(v_nevek) t
             ORDER BY t.column_value DESC) LOOP
    dbms_output.put_line('  ' || r.nev);
  END LOOP;
END;
/
```

💡 Skalár elemű listánál az oszlop neve `COLUMN_VALUE`. Objektum elemű listánál az attribútumnevek lesznek az oszlopok.

---

<a id="e6"></a>
### E6. Kollekcióműveletek: `MULTISET`, `MEMBER OF`, `SET`

> **Feladat:** Gyűjtsd ki két listába (a) a legalább 6 fős brigádok nevét, (b) azoknak a brigádoknak a nevét, amelyeknek van ma vagy később véget érő hozzárendelése. Írd ki a két lista unióját ismétléssel és ismétlés nélkül, a metszetüket és a különbségüket, és döntsd el, hogy az „Alfa Kőműves Brigád” benne van-e az (a) listában.

```sql
DECLARE
  v_nagy  ty_szoveg_lista;
  v_aktiv ty_szoveg_lista;

  PROCEDURE kiir(p_cim IN VARCHAR2, p_lista IN ty_szoveg_lista) IS
  BEGIN
    dbms_output.put_line(p_cim || ' (' || p_lista.COUNT || ' db)');
    FOR i IN 1 .. p_lista.COUNT LOOP
      dbms_output.put_line('   ' || p_lista(i));
    END LOOP;
  END kiir;
BEGIN
  SELECT b.brigad_nev BULK COLLECT INTO v_nagy
    FROM brigad b
   WHERE b.meret >= 6;

  SELECT b.brigad_nev BULK COLLECT INTO v_aktiv
    FROM brigad b
    JOIN projekt_brigad pb ON pb.brigad_id = b.brigad_id
   WHERE pb.tervezett_vegdatum >= TRUNC(SYSDATE);       -- lehet benne ismétlődés!

  kiir('UNION ALL',      v_nagy MULTISET UNION ALL v_aktiv);
  kiir('UNION DISTINCT', v_nagy MULTISET UNION DISTINCT v_aktiv);
  kiir('INTERSECT',      v_nagy MULTISET INTERSECT v_aktiv);
  kiir('EXCEPT',         v_nagy MULTISET EXCEPT v_aktiv);   -- nagy, de nem aktív
  kiir('SET(aktiv)',     SET(v_aktiv));                     -- duplikátumok nélkül

  IF 'Alfa Kőműves Brigád' MEMBER OF v_nagy THEN
    dbms_output.put_line('Alfa benne van a nagyok között.');
  END IF;
  IF v_aktiv IS A SET THEN
    dbms_output.put_line('Az aktív lista ismétlés nélküli.');
  ELSE
    dbms_output.put_line('Az aktív listában van ismétlés.');
  END IF;
END;
/
```

⚠️ **Objektum** elemű listán (pl. `ty_brigad_lista`) a `MULTISET UNION ALL` mindig működik ([B11](#b11)). A `DISTINCT`, `INTERSECT`, `EXCEPT` és `MEMBER OF` viszont össze kell hogy hasonlítsa az elemeket. Ha ORA-22950-et kapsz, tegyél `MAP MEMBER FUNCTION`-t a típusba, vagy dolgozz skalár (pl. azonosító) listával.

---

<a id="e7"></a>
### E7. Saját függvény SELECT-ben, `DEFAULT` paraméter

> **Feladat:** Írj `projekt_brigadjai(p_projekt_id, p_elvalaszto)` függvényt, amely visszaadja a projekten dolgozó brigádok nevét ABC sorrendben, összefűzve. Az elválasztó alapértéke `', '` legyen. Ha nincs brigád, a visszatérési érték `'Nincs brigád'`. Használd a függvényt egy lekérdezésben, amely minden projekt mellé kiírja a brigádjait.

```sql
CREATE OR REPLACE FUNCTION projekt_brigadjai(p_projekt_id IN projekt.projekt_id%TYPE,
                                             p_elvalaszto IN VARCHAR2 DEFAULT ', ')
  RETURN VARCHAR2 IS
  v_nevek VARCHAR2(4000);
BEGIN
  SELECT LISTAGG(b.brigad_nev, p_elvalaszto) WITHIN GROUP (ORDER BY b.brigad_nev)
    INTO v_nevek
    FROM projekt_brigad pb
    JOIN brigad b ON b.brigad_id = pb.brigad_id
   WHERE pb.projekt_id = p_projekt_id;

  RETURN NVL(v_nevek, 'Nincs brigád');
END projekt_brigadjai;
/

SELECT p.projekt_id,
       p.munkavegzes_cim,
       projekt_brigadjai(p.projekt_id)                         AS brigadok,
       projekt_brigadjai(p.projekt_id, p_elvalaszto => ' | ')  AS brigadok_pipe
  FROM projekt p
 ORDER BY p.projekt_id;
```

💡 **Csoportfüggvény GROUP BY nélkül mindig 1 sort ad** (üres halmazra NULL-t), ezért itt **nincs** `NO_DATA_FOUND`. Ezért kell az `NVL`.
⚠️ SELECT-ből hívott függvény **nem végezhet DML-t**, különben ORA-14551 a hiba (kivéve autonóm tranzakcióban).
⚠️ A `DEFAULT` értékű paraméter a hívásból elhagyható. Ha egy **középső** paramétert hagysz el, a továbbiakat nevesítve add meg (`=>`).

---

<a id="e8"></a>
### E8. Több OUT paraméter, IN / OUT / IN OUT viselkedés

> **Feladat:** Írj `koltseg_statisztika` eljárást, amely egy státuszhoz OUT paraméterekben visszaadja a projektek számát, minimális, maximális és átlagos (2 tizedesre kerekített) költségét. Hívd meg nevesített paraméterátadással, és írd ki az eredményt.

```sql
CREATE OR REPLACE PROCEDURE koltseg_statisztika(p_statusz IN  projekt.statusz%TYPE,
                                                p_db      OUT NUMBER,
                                                p_min     OUT NUMBER,
                                                p_max     OUT NUMBER,
                                                p_atlag   OUT NUMBER) IS
BEGIN
  SELECT COUNT(*), MIN(p.koltseg), MAX(p.koltseg), ROUND(AVG(p.koltseg), 2)
    INTO p_db, p_min, p_max, p_atlag            -- egy SELECT, több INTO cél
    FROM projekt p
   WHERE p.statusz = p_statusz;
END koltseg_statisztika;
/

DECLARE
  v_db NUMBER; v_min NUMBER; v_max NUMBER; v_atlag NUMBER;
BEGIN
  koltseg_statisztika(p_statusz => 'FOLYAMATBAN',
                      p_db      => v_db,
                      p_min     => v_min,
                      p_max     => v_max,
                      p_atlag   => v_atlag);
  dbms_output.put_line('db: ' || v_db || chr(10) ||
                       'min: ' || v_min || chr(10) ||
                       'max: ' || v_max || chr(10) ||
                       'átlag: ' || v_atlag);
END;
/
```

**Paraméter módok, amit kérdezhetnek elméletben vagy hibakeresésnél** (`06_reference_vs_value.sql`):

| Mód | Belül olvasható? | Belül írható? | Kezdőérték belül | Hívásnál lehet literál? |
|---|---|---|---|---|
| `IN` | igen | **nem** (PLS-00363) | a hívó értéke | igen |
| `OUT` | igen, de **NULL-lal indul** | igen | **NULL** | **nem**, változó kell |
| `IN OUT` | igen | igen | a hívó értéke | **nem**, változó kell |

- Az `IN` paraméter **referencia szerint** adódik át, az `OUT` és az `IN OUT` alapértelmezetten **érték szerint** (másolat, ami a végén visszamásolódik). Ha az eljárás hibával lép ki, az OUT változó **nem** kapja meg az új értéket.
- `p_x IN OUT NOCOPY t_lista` referencia szerint adja át (nagy kollekciónál gyorsabb), de hiba esetén félig módosult érték maradhat.

---

<a id="e9"></a>
### E9. CASE-es „elosztó” függvény

> **Feladat:** Írj `sorok_szama(p_kod)` függvényt: 1 → brigádok száma, 2 → megrendelők száma, 3 → projektek száma, negatív kód → a hozzárendelések száma. Minden más kódra dobj általános alkalmazáshibát.

```sql
CREATE OR REPLACE FUNCTION sorok_szama(p_kod IN NUMBER) RETURN NUMBER IS
  v_db NUMBER;
BEGIN
  CASE                                         -- „keresett” CASE: tetszőleges feltétel
    WHEN p_kod = 1 THEN SELECT COUNT(*) INTO v_db FROM brigad;
    WHEN p_kod = 2 THEN SELECT COUNT(*) INTO v_db FROM megrendelo;
    WHEN p_kod = 3 THEN SELECT COUNT(*) INTO v_db FROM projekt;
    WHEN p_kod < 0 THEN SELECT COUNT(*) INTO v_db FROM projekt_brigad;
    ELSE
      raise_application_error(pkg_hibak.c_altalanos_hiba, 'Ismeretlen kód: ' || p_kod);
  END CASE;
  RETURN v_db;
END sorok_szama;
/
SELECT sorok_szama(1), sorok_szama(3), sorok_szama(-1) FROM dual;
```

⚠️ A CASE **utasítás** (`END CASE;`) ELSE ág nélkül, ha egyik ág sem illeszkedik, **CASE_NOT_FOUND** (ORA-06592) hibát dob. A CASE **kifejezés** (`v := CASE … END;`) ilyenkor csak NULL-t ad. Az egyszerű CASE (`CASE p_kod WHEN 1 THEN …`) csak egyenlőséget vizsgál, ezért a `< 0` feltételhez a keresett forma kell.

---

<a id="e10"></a>
### E10. `%ROWTYPE`: sor másolása

> **Feladat:** Írj `projekt_masolas(p_projekt_id, p_uj_id OUT)` eljárást, amely a projektet új azonosítóval és `TERVEZETT` státusszal lemásolja, a brigád-hozzárendeléseivel együtt (azonos dátumokkal), és visszaadja az új azonosítót. Nem létező projektre -20100 hibát dobjon. **Ne sorold fel a projekt oszlopait.**

```sql
CREATE OR REPLACE PROCEDURE projekt_masolas(p_projekt_id IN  projekt.projekt_id%TYPE,
                                            p_uj_id      OUT projekt.projekt_id%TYPE) IS
  v_sor projekt%ROWTYPE;                     -- az egész sor egy változóban
BEGIN
  SELECT * INTO v_sor FROM projekt WHERE projekt_id = p_projekt_id;

  v_sor.projekt_id := projekt_seq.NEXTVAL;   -- a trigger csak NULL-t írna felül
  v_sor.statusz    := 'TERVEZETT';

  INSERT INTO projekt VALUES v_sor;          -- rekord beszúrása, zárójel nélkül!
  p_uj_id := v_sor.projekt_id;

  INSERT INTO projekt_brigad (projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum)
  SELECT p_uj_id, pb.brigad_id, pb.tervezett_kezdodatum, pb.tervezett_vegdatum
    FROM projekt_brigad pb
   WHERE pb.projekt_id = p_projekt_id;       -- projekt_brigad_id-t a trigger adja
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    raise_application_error(pkg_hibak.c_projekt_nem_talalhato,
                            'A projekt nem található: ' || p_projekt_id);
END projekt_masolas;
/

DECLARE
  v_uj projekt.projekt_id%TYPE;
BEGIN
  projekt_masolas(150000, v_uj);
  dbms_output.put_line('Új projekt: ' || v_uj);
  ROLLBACK;                                  -- gyakorlásnál ne maradjon benne
END;
/
```

💡 Párja: `UPDATE projekt SET ROW = v_sor WHERE projekt_id = v_sor.projekt_id;` (egész sor felülírása rekordból).
⚠️ A `%ROWTYPE` rekord oszlopai a tábla **aktuális** oszlopai. Ha a táblához új oszlop kerül, a rekord is bővül, és a `VALUES v_sor` továbbra is jó.

---

<a id="e11"></a>
### E11. Analitikus nézet, csoportonkénti TOP-N

> **Feladat:** Készíts nézetet, amely minden megrendelő minden projektjét listázza, és minden sor mellett megjelenik: a megrendelő projektjeinek száma, összköltsége, a projekt helyezése a megrendelőn belül költség szerint csökkenő sorrendben, valamint a költség szerinti előző projekt költsége. A nézetből kérdezd le megrendelőnként a legdrágább projektet.

```sql
CREATE OR REPLACE VIEW v_megrendelo_projektek AS
SELECT m.megrendelo_id,
       m.megrendelo_nev,
       p.projekt_id,
       p.koltseg,
       COUNT(*)       OVER (PARTITION BY m.megrendelo_id)                        AS projekt_db,
       SUM(p.koltseg) OVER (PARTITION BY m.megrendelo_id)                        AS ossz_koltseg,
       ROW_NUMBER()   OVER (PARTITION BY m.megrendelo_id ORDER BY p.koltseg DESC) AS helyezes,
       LAG(p.koltseg) OVER (PARTITION BY m.megrendelo_id ORDER BY p.koltseg DESC) AS elozo_koltseg
  FROM megrendelo m
  JOIN projekt p ON p.megrendelo_id = m.megrendelo_id;

SELECT megrendelo_nev, projekt_id, koltseg
  FROM v_megrendelo_projektek
 WHERE helyezes = 1;
```

⚠️ Az analitikus függvény **nem állhat WHERE-ben** (ORA-30483), ezért kell a nézet vagy al-lekérdezés.
💡 Holtversenynél: `RANK()` (1,1,3) vagy `DENSE_RANK()` (1,1,2). Göngyölített (futó) összeg: `SUM(x) OVER (PARTITION BY … ORDER BY …)`.

---

<a id="e12"></a>
### E12. Megszorítás, index, komment utólag

> **Feladat:** Az e-mail cím legyen egyedi és tartalmazzon `@`-ot. A státusz csak a megengedett értékek egyike lehessen. Egy hozzárendelés vége nem lehet a kezdete előtt. Gyorsítsd a státusz szerinti keresést, és írj megjegyzést a `koltseg` oszlophoz. A megszorításokat beszédes névvel hozd létre.

```sql
ALTER TABLE megrendelo
  ADD CONSTRAINT megrendelo_email_uk UNIQUE (email);
ALTER TABLE megrendelo
  ADD CONSTRAINT megrendelo_email_ck CHECK (email LIKE '%@%');
ALTER TABLE projekt
  ADD CONSTRAINT projekt_statusz_ck
  CHECK (statusz IN ('TERVEZETT', 'FOLYAMATBAN', 'LEZART', 'ELLENORZESRE_VAR'));
ALTER TABLE projekt_brigad
  ADD CONSTRAINT projekt_brigad_datum_ck CHECK (tervezett_vegdatum >= tervezett_kezdodatum);

CREATE INDEX projekt_statusz_ix ON projekt (statusz);
COMMENT ON COLUMN projekt.koltseg IS 'A projekt költsége forintban';

-- Ellenőrzés az adatszótárból
SELECT constraint_name, constraint_type, search_condition, status
  FROM user_constraints WHERE table_name IN ('MEGRENDELO', 'PROJEKT', 'PROJEKT_BRIGAD');
SELECT index_name, column_name FROM user_ind_columns WHERE table_name = 'PROJEKT';

-- Ki/bekapcsolás, átnevezés
ALTER TABLE projekt MODIFY CONSTRAINT projekt_statusz_ck DISABLE;
ALTER TABLE projekt MODIFY CONSTRAINT projekt_statusz_ck ENABLE;   -- ENABLE NOVALIDATE: a régi sorokat nem nézi
ALTER TABLE projekt RENAME CONSTRAINT projekt_statusz_ck TO projekt_statusz_ertek_ck;
```

⚠️ Ha a már bent lévő adat sérti a szabályt: **ORA-02293** (CHECK) vagy **ORA-02299** (UNIQUE). Ilyenkor először javítsd az adatot, vagy használd az `ENABLE NOVALIDATE`-et.
⚠️ A státuszlistából ne hagyd ki a D6 jobja által beírt `ELLENORZESRE_VAR` értéket, különben a job hibára fut.
💡 A PRIMARY KEY és a UNIQUE megszorítás **automatikusan indexet kap** ugyanazzal a névvel. Összetett index (`(a, b)`) az `a`-ra szűrő lekérdezéseket is gyorsítja, ezért külön `a`-index nem kell (`02_view.sql` #19).

---

<a id="e13"></a>
### E13. CLOB oszlop + `DBMS_LOB`

> **Feladat:** Adj a projekthez `megjegyzes` nevű, nagy szöveg tárolására alkalmas oszlopot. Tölts ki egyet, majd kérdezd le a megjegyzés hosszát, az első 50 karakterét, és hogy hányadik karakteren kezdődik benne a „brigád” szó.

```sql
ALTER TABLE projekt ADD (megjegyzes CLOB);

UPDATE projekt
   SET megjegyzes = 'Tetőcsere. A bontást a brigád végzi, a sittszállítás a megrendelőé.'
 WHERE projekt_id = 150000;
COMMIT;

SELECT projekt_id,
       dbms_lob.getlength(megjegyzes)       AS hossz,
       dbms_lob.substr(megjegyzes, 50, 1)   AS eleje,      -- (lob, HOSSZ, KEZDET): fordított sorrend!
       dbms_lob.instr(megjegyzes, 'brigád') AS pozicio
  FROM projekt
 WHERE megjegyzes IS NOT NULL;
```

⚠️ CLOB-ra **nem** működik az `=`, a `GROUP BY`, a `DISTINCT`, az `ORDER BY` és a `UNION`. Helyette: `dbms_lob.substr(…)`, `dbms_lob.compare(a, b) = 0` vagy `LIKE`. A [D6](#d6) `projektek_lekerdezese` nem érintett, mert név szerint választ oszlopot.

---

<a id="e14"></a>
### E14. Zárolás két sessionnel, `NOWAIT`, deadlock, mutex

> **Feladat (gyakorlati bemutatás, két SQL ablakban):** Mutasd be, hogy a `FOR UPDATE` zárolás miatt a második session vár. Írj olyan változatot, amely nem vár, hanem azonnal saját hibát dob, ha a sor foglalt. Idézz elő deadlockot.

```sql
-- 1) VÁRAKOZÁS ------------------------------------------------------
-- Session A:
SELECT * FROM projekt WHERE projekt_id = 150000 FOR UPDATE;
-- Session B:
UPDATE projekt SET koltseg = koltseg WHERE projekt_id = 150000;   -- „lefagy”, vár
-- Session A:
ROLLBACK;                                                          -- B azonnal továbbmegy

-- 2) NE VÁRJON: NOWAIT + saját hiba -----------------------------------
CREATE OR REPLACE PROCEDURE projekt_zarolas(p_projekt_id IN projekt.projekt_id%TYPE) IS
  e_foglalt EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_foglalt, -54);     -- ORA-00054: resource busy … NOWAIT
  v_id projekt.projekt_id%TYPE;
BEGIN
  SELECT projekt_id INTO v_id FROM projekt
   WHERE projekt_id = p_projekt_id
     FOR UPDATE NOWAIT;                      -- vagy: FOR UPDATE WAIT 5 → ORA-30006
  dbms_output.put_line('Zárolva: ' || v_id);
EXCEPTION
  WHEN e_foglalt THEN
    raise_application_error(pkg_hibak.c_altalanos_hiba,
                            'A projektet más éppen módosítja: ' || p_projekt_id);
  WHEN NO_DATA_FOUND THEN
    raise_application_error(pkg_hibak.c_projekt_nem_talalhato,
                            'A projekt nem található: ' || p_projekt_id);
END projekt_zarolas;
/

-- 3) DEADLOCK (ORA-00060) -------------------------------------------
-- A: UPDATE projekt SET koltseg = koltseg WHERE projekt_id = 150000;
-- B: UPDATE projekt SET koltseg = koltseg WHERE projekt_id = 150001;
-- A: UPDATE projekt SET koltseg = koltseg WHERE projekt_id = 150001;   -- vár B-re
-- B: UPDATE projekt SET koltseg = koltseg WHERE projekt_id = 150000;   -- vár A-ra → pár mp múlva az egyik ORA-00060
-- Utána mindkettő: ROLLBACK;

-- 4) MUTEX: egyszerre csak egy példány fusson az eljárásból (órai log_mutex) ---
CREATE TABLE log_mutex (id NUMBER);
-- az eljárás elején:
--   LOCK TABLE log_mutex IN EXCLUSIVE MODE;   -- a második hívó COMMIT/ROLLBACK-ig vár
```

💡 Lassítás a bemutatáshoz: `dbms_session.sleep(5);` (18c+, nem kell jog). A régi `dbms_lock.sleep(5)`-höz SYS-ként `GRANT EXECUTE ON dbms_lock TO epitesi_vallalkozas;` kell.
⚠️ Ha a második ablak nem vár, valószínűleg ugyanabban a sessionben vagy. PL/SQL Developerben: *Preferences → Oracle → Connection → Session mode: Multi session*, vagy nyiss második kapcsolatot.

---

<a id="e15"></a>
### E15. Függőségek, érvénytelen objektumok újrafordítása

> **Feladat:** Kérdezd le, mely objektumok függenek a `PKG_HIBAK` csomagtól és a `PROJEKT` táblától. Listázd az érvénytelen (INVALID) objektumokat, és fordítsd újra őket **egyenként, dinamikus SQL-lel**. Írd ki, melyik sikerült és melyik nem.

```sql
SELECT name, type, referenced_name, referenced_type
  FROM user_dependencies
 WHERE referenced_name IN ('PKG_HIBAK', 'PROJEKT')
 ORDER BY referenced_name, name;

SELECT object_name, object_type, status FROM user_objects WHERE status = 'INVALID';

BEGIN
  FOR r IN (SELECT object_name, object_type
              FROM user_objects
             WHERE status = 'INVALID'
               AND object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE',
                                   'PACKAGE BODY', 'TRIGGER', 'VIEW')) LOOP
    BEGIN
      EXECUTE IMMEDIATE
        CASE r.object_type
          WHEN 'PACKAGE BODY' THEN 'ALTER PACKAGE ' || r.object_name || ' COMPILE BODY'
          ELSE 'ALTER ' || r.object_type || ' ' || r.object_name || ' COMPILE'
        END;
      dbms_output.put_line('OK:   ' || r.object_type || ' ' || r.object_name);
    EXCEPTION
      WHEN OTHERS THEN            -- ORA-24344: success with compilation error
        dbms_output.put_line('HIBA: ' || r.object_type || ' ' || r.object_name || ' – ' || SQLERRM);
    END;
  END LOOP;
END;
/

-- Mi a fordítási hiba?
SELECT name, type, line, position, text FROM user_errors ORDER BY name, sequence;
-- Egy objektum forráskódja:
SELECT text FROM user_source WHERE name = 'PROJEKT_MODOSITAS' ORDER BY line;
```

💡 Érvénytelenné tehető pl. így: `CREATE OR REPLACE PACKAGE pkg_hibak …` újrafuttatása, vagy egy használt oszlop törlése vagy átnevezése. (Új oszlop hozzáadása 11g óta általában **nem** tesz érvénytelenné semmit.) Az érvénytelen objektumot az Oracle a következő híváskor magától is megpróbálja lefordítani.
💡 Egylépéses megoldás: `BEGIN dbms_utility.compile_schema(schema => USER, compile_all => FALSE); END;`

---

<a id="e16"></a>
### E16. Üzleti szabály triggerrel (mutating table nélkül)

> **Feladat:** (a) Lezárt projekt költsége és státusza már ne legyen módosítható. (b) Egy brigád nem dolgozhat egyszerre két, időben átfedő hozzárendelésen. Szabálysértésnél általános alkalmazáshibát dobj érthető üzenettel.

```sql
-- (a) Sorszintű: csak :OLD / :NEW kell, a táblát nem olvassa → nincs mutating
CREATE OR REPLACE TRIGGER projekt_lezart_trg
  BEFORE UPDATE OF koltseg, statusz ON projekt
  FOR EACH ROW
  WHEN (OLD.statusz = 'LEZART')                -- WHEN-ben kettőspont NÉLKÜL!
BEGIN
  raise_application_error(pkg_hibak.c_altalanos_hiba,
                          'Lezárt projekt nem módosítható: ' || :OLD.projekt_id);
END;
/
UPDATE projekt SET koltseg = 1 WHERE projekt_id = 150003;     -- ORA-20000

-- (b) A saját táblát kell olvasni → sorszinten ORA-04091 lenne.
--     Megoldás: UTASÍTÁS szintű trigger (nincs FOR EACH ROW), a végén ellenőriz.
CREATE OR REPLACE TRIGGER projekt_brigad_atfedes_trg
  AFTER INSERT OR UPDATE ON projekt_brigad
DECLARE
  v_db NUMBER;
BEGIN
  SELECT COUNT(*)
    INTO v_db
    FROM projekt_brigad a
    JOIN projekt_brigad b
      ON a.brigad_id = b.brigad_id
     AND a.projekt_brigad_id < b.projekt_brigad_id          -- minden párt egyszer
   WHERE a.tervezett_kezdodatum <= b.tervezett_vegdatum
     AND b.tervezett_kezdodatum <= a.tervezett_vegdatum;   -- intervallum-átfedés

  IF v_db > 0 THEN
    raise_application_error(pkg_hibak.c_altalanos_hiba,
                            'Egy brigád nem dolgozhat egyszerre két projekten!');
  END IF;
END;
/
-- Teszt: a 13500-as brigád 2025-09-01 és 2025-12-15 között már foglalt
INSERT INTO projekt_brigad (projekt_id, brigad_id, tervezett_kezdodatum, tervezett_vegdatum)
VALUES (150004, 13500, DATE '2025-10-01', DATE '2025-10-31');   -- ORA-20000, a beszúrás visszavonódik
```

⚠️ A trigger hibája **az egész kiváltó utasítást** visszavonja, de a tranzakció korábbi utasításait nem.
⚠️ Ha a [D6](#d6) `projekt_modositas` lezárt projektre fut, a trigger -20000-es hibáját a `WHEN OTHERS` ág fogja meg, és -20000-ként dobja tovább. Ez így helyes.
⚠️ A (b) trigger után az [E10](#e10) `projekt_masolas` **hibát dob**, mert a másolat ugyanazokat a brigádokat ugyanarra az időszakra foglalja. Gyakorlásnál előbb az E10-et csináld, vagy `ALTER TRIGGER projekt_brigad_atfedes_trg DISABLE;`.

---

<a id="panik"></a>
## 7. Pánikgomb: hibaüzenet → megoldás

| Hiba | Ok | Megoldás |
|---|---|---|
| `PLS-00103: Encountered the symbol …` | szintaxis: hiányzó `;`, `END IF;`, `END LOOP;`, `THEN` | nézd a jelzett sort **és az előtte lévőt** |
| `ORA-24344: success with compilation error` / „created with compilation errors” | fordítási hiba | `SHOW ERRORS` / `SELECT * FROM user_errors` |
| `ORA-01031: insufficient privileges` | hiányzó jog | SYS-ként `GRANT CREATE TYPE / TRIGGER / JOB / … TO sema;` |
| `ORA-00942: table or view does not exist` | rossz séma / elírás / nincs jog | `ALTER SESSION SET CURRENT_SCHEMA = …` |
| `ORA-00955: name is already used` | már létezik | `CREATE OR REPLACE` vagy előbb `DROP` |
| `ORA-02303: cannot drop or replace a type with dependents` | listatípus függ tőle | `DROP TYPE lista;` majd újra, vagy `DROP TYPE t FORCE;` |
| `ORA-01403: no data found` | SELECT INTO 0 sor | `EXCEPTION WHEN NO_DATA_FOUND` vagy előbb `COUNT(*)` |
| `ORA-01422: exact fetch returns more than requested` | SELECT INTO > 1 sor | szűkítsd a WHERE-t / `TOO_MANY_ROWS` |
| `ORA-06502: numeric or value error` | kicsi a változó (`VARCHAR2(10)`) | `VARCHAR2(4000)` / `%TYPE` |
| `ORA-06531: reference to uninitialized collection` | lista nincs inicializálva | `v_lista := ty_lista();` |
| `ORA-06533: subscript beyond count` | EXTEND hiányzik | `v_lista.EXTEND;` értékadás előtt |
| `PLS-00642` / `ORA-22905` | lokális (DECLARE-beli) típus SQL-ben | `CREATE TYPE …` SQL szintű típust használj |
| `ORA-04091: table is mutating` | sorszintű trigger a saját tábláját olvassa | statement szintű trigger / más logika |
| `ORA-04098: trigger is invalid` | hibás trigger blokkol minden INSERT-et | javítsd vagy `ALTER TRIGGER x DISABLE;` |
| `ORA-04068: existing state of packages discarded` | csomag újrafordult | futtasd újra |
| `ORA-00001: unique constraint violated` | duplikált PK/UK | más id / MERGE |
| `ORA-02291: parent key not found` | FK-hoz nincs szülő sor | előbb a szülőt szúrd be |
| `ORA-02292: child record found` | szülő törlése gyerekkel | előbb a gyereket töröld / `ON DELETE CASCADE` |
| `ORA-02449: unique/primary keys referenced by foreign keys` | DROP TABLE szülőre | `DROP TABLE x CASCADE CONSTRAINTS;` |
| `ORA-01400: cannot insert NULL` | NOT NULL oszlop kimaradt | add meg / trigger / DEFAULT |
| `ORA-01940: cannot drop a user that is currently connected` | élő session | kill session ([A1](#a1)) |
| `ORA-00054: resource busy … NOWAIT` | más zárolja | várj / a másik session COMMIT/ROLLBACK |
| `ORA-00060: deadlock detected` | körbevárakozás | ROLLBACK, azonos zárolási sorrend |
| `ORA-06519: active autonomous transaction detected and rolled back` | autonóm blokkból hiányzik a COMMIT | `COMMIT;` a végére |
| `ORA-20xxx` | saját `RAISE_APPLICATION_ERROR` | szándékos – ez a jó működés! |
| `ORA-27486: insufficient privileges` (job) | nincs CREATE JOB | `GRANT CREATE JOB TO sema;` |
| `ORA-01008: not all variables bound` | kevesebb érték a USING-ban, mint `:x` | minden `:x`-hez egy érték (ismétlődőhöz is!) |
| `ORA-00933/00911` dinamikus SQL-ben | `;` a string végén | töröld a pontosvesszőt |

---

<a id="elmelet"></a>
## 8. Elmélet villámkártyák

- **DDL** (CREATE, ALTER, DROP, TRUNCATE – auto COMMIT) · **DML** (INSERT, UPDATE, DELETE, MERGE) · **DCL** (GRANT, REVOKE) · **TCL** (COMMIT, ROLLBACK, SAVEPOINT) · **QL** (SELECT).
- **ACID:** Atomicitás (mindent vagy semmit) · Konzisztencia (konzisztensből konzisztensbe) · Izoláció (mintha egyedül dolgozna) · Tartósság (COMMIT után megmarad).
- **Tranzakciós anomáliák:** piszkos olvasás (nem commitolt adat), elveszett módosítás (második felülírja), → megoldás: zárolás, sorosítható history.
- **Deadlock felismerés:** timeout vagy Wait-For gráf (körút = deadlock).
- **Séma** = egy felhasználó objektumai (1-1 kapcsolat a userrel). **Táblatér** → szegmens → extent → adatblokk. Fizikai fájlok: data file, redo log, control file.
- **Instance** = memória (SGA közös, PGA folyamatonként) + háttérfolyamatok (SMON, PMON, DBWn, LGWR, ARCn).
- **Index**: B*-fa, PK/UK-ra automatikusan létrejön, FK-ra **nem**. Gyakran szűrt/kapcsolt oszlopra érdemes.
- **Nézet**: tárolt lekérdezés, nem tárol adatot (kivéve **materializált nézet**). `SELECT *`-os nézet nem követi az új oszlopokat.
- **GTT**: definíció közös, adat sessionönként; `ON COMMIT DELETE | PRESERVE ROWS`.
- **Paraméterátadás:** IN (érték, csak olvas), OUT (eredmény), IN OUT (mindkettő; sikeres lefutáskor íródik vissza).
- **Csomag** előnyei: névtér, egységbe zárás (spec = API, body = implementáció), sessionönkénti állapot, init blokk az első használatkor.
- **Objektumtípus:** attribútumok + metódusok; alapból `FINAL`, `INSTANTIABLE`; öröklés: `UNDER`, absztrakt: `NOT INSTANTIABLE`, felüldefiniálás: `OVERRIDING`, osztályszintű: `STATIC`.
- **Trigger** fajtái: időzítés (BEFORE, AFTER, INSTEAD OF) × esemény (INSERT, UPDATE, DELETE, DDL) × szint (FOR EACH ROW vagy statement).
- **Dinamikus SQL** kell: DDL PL/SQL-ből, futásidőben ismert tábla/oszlop/feltétel. Eszközei: `EXECUTE IMMEDIATE`, `OPEN … FOR`, `DBMS_SQL` (külön parse és execute, változó számú paraméter).
- **Adatszótár nézetek:** `USER_` (saját), `ALL_` (látható), `DBA_` (minden); dinamikus teljesítmény nézetek: `V$…`, `GV$…` (SYSDBA).
- **NoSQL:** kulcs-érték, dokumentum (MongoDB – JSON), gráf, oszlop alapú; CAP-tétel (konzisztencia, rendelkezésre állás, partíciótűrés – egyszerre csak kettő). Oracle XML DB: `XMLTYPE`, `XMLQuery`, `XMLTable`, XPath.
