PROMPT Creating user EPITESI_VALLALKOZAS...

DECLARE
  CURSOR cur IS
    SELECT 'ALTER SYSTEM KILL SESSION ''' || sid || ',' || serial# || '''' AS command
      FROM v$session
     WHERE username = 'EPITESI_VALLALKOZAS';
BEGIN
  FOR c IN cur LOOP
    EXECUTE IMMEDIATE c.command;
  END LOOP;
END;
/

DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username='EPITESI_VALLALKOZAS';
  IF v_count = 1 THEN 
    EXECUTE IMMEDIATE 'DROP USER EPITESI_VALLALKOZAS CASCADE';
  END IF;
END;
/

CREATE USER EPITESI_VALLALKOZAS IDENTIFIED BY "12345678" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE, CREATE TYPE TO EPITESI_VALLALKOZAS;

ALTER SESSION SET CURRENT_SCHEMA=EPITESI_VALLALKOZAS;

PROMPT Creating tables...

CREATE TABLE brigad (
  brigad_id   NUMBER        CONSTRAINT pk_brigad PRIMARY KEY,
  brigad_nev  VARCHAR2(200) NOT NULL,
  vezeto_nev  VARCHAR2(200) NOT NULL,
  meret       NUMBER        NOT NULL
);

CREATE TABLE megrendelo (
  megrendelo_id  NUMBER        CONSTRAINT pk_megrendelo PRIMARY KEY,
  megrendelo_nev VARCHAR2(200) NOT NULL,
  szamlazasi_cim VARCHAR2(300) NOT NULL,
  telefonszam    VARCHAR2(50)  NOT NULL,
  email          VARCHAR2(150) NOT NULL
);

CREATE TABLE projekt (
  projekt_id       NUMBER        CONSTRAINT pk_projekt PRIMARY KEY,
  megrendelo_id    NUMBER        NOT NULL,
  munkavegzes_cim  VARCHAR2(300) NOT NULL,
  statusz          VARCHAR2(50)  NOT NULL,
  koltseg          NUMBER        NOT NULL,
  CONSTRAINT fk_projekt_megrendelo FOREIGN KEY (megrendelo_id)
    REFERENCES megrendelo (megrendelo_id)
);

CREATE TABLE projekt_brigad (
  projekt_brigad_id     NUMBER CONSTRAINT pk_projekt_brigad PRIMARY KEY,
  projekt_id            NUMBER NOT NULL,
  brigad_id             NUMBER NOT NULL,
  tervezett_kezdodatum  DATE   NOT NULL,
  tervezett_vegdatum    DATE   NOT NULL,
  CONSTRAINT fk_pb_projekt FOREIGN KEY (projekt_id)
    REFERENCES projekt (projekt_id),
  CONSTRAINT fk_pb_brigad FOREIGN KEY (brigad_id)
    REFERENCES brigad (brigad_id)
);

PROMPT Done.