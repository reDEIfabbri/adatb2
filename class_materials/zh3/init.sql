PROMPT Creating user AUTOSZERVIZ...

DECLARE
  CURSOR cur IS
    SELECT 'ALTER SYSTEM KILL SESSION ''' || sid || ',' || serial# || ''' IMMEDIATE' AS command
      FROM v$session
     WHERE username = 'AUTOSZERVIZ';
BEGIN
  FOR c IN cur LOOP
    EXECUTE IMMEDIATE c.command;
  END LOOP;
END;
/

DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'AUTOSZERVIZ';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER AUTOSZERVIZ CASCADE';
  END IF;
END;
/

CREATE USER AUTOSZERVIZ IDENTIFIED BY "12345678" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE, CREATE TYPE TO AUTOSZERVIZ;

ALTER SESSION SET CURRENT_SCHEMA = AUTOSZERVIZ;

PROMPT Creating tables...

CREATE TABLE ugyfel (
  ugyfel_id   NUMBER        CONSTRAINT pk_ugyfel PRIMARY KEY,
  nev         VARCHAR2(200) NOT NULL,
  telefonszam VARCHAR2(50)  NOT NULL,
  email       VARCHAR2(150) NOT NULL
);

CREATE TABLE jarmu (
  jarmu_id  NUMBER       CONSTRAINT pk_jarmu PRIMARY KEY,
  ugyfel_id NUMBER       NOT NULL,
  rendszam  VARCHAR2(20) NOT NULL,
  marka     VARCHAR2(100) NOT NULL,
  evjarat   NUMBER       NOT NULL,
  CONSTRAINT fk_jarmu_ugyfel FOREIGN KEY (ugyfel_id)
    REFERENCES ugyfel (ugyfel_id)
);

CREATE TABLE szerelo (
  szerelo_id  NUMBER        CONSTRAINT pk_szerelo PRIMARY KEY,
  szerelo_nev VARCHAR2(200) NOT NULL,
  szakterulet VARCHAR2(150) NOT NULL,
  oradij      NUMBER        NOT NULL
);

CREATE TABLE munkalap (
  munkalap_id NUMBER        CONSTRAINT pk_munkalap PRIMARY KEY,
  jarmu_id    NUMBER        NOT NULL,
  szerelo_id  NUMBER        NOT NULL,
  hiba_leiras VARCHAR2(500) NOT NULL,
  statusz     VARCHAR2(50)  NOT NULL,
  becsult_ar  NUMBER        NOT NULL,
  hatarido    DATE          NOT NULL,
  CONSTRAINT fk_munkalap_jarmu FOREIGN KEY (jarmu_id)
    REFERENCES jarmu (jarmu_id),
  CONSTRAINT fk_munkalap_szerelo FOREIGN KEY (szerelo_id)
    REFERENCES szerelo (szerelo_id)
);

COMMIT;
PROMPT Done.