PROMPT Creating user DOG_MANAGER...

----------------------------------
-- 1. Create user, add grants   --
----------------------------------
declare
  cursor cur is
    select 'alter system kill session ''' || sid || ',' || serial# || '''' as command
      from v$session
     where username = 'DOG_MANAGER';
begin
  for c in cur loop
    EXECUTE IMMEDIATE c.command;
  end loop;
end;
/

DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username='DOG_MANAGER';
  IF v_count = 1 THEN 
    EXECUTE IMMEDIATE 'DROP USER dog_manager CASCADE';
  END IF;
END;
/
CREATE USER dog_manager 
  IDENTIFIED BY "12345678" 
  DEFAULT TABLESPACE users
  QUOTA UNLIMITED ON users
;

grant CREATE TRIGGER to dog_manager;
GRANT CREATE SESSION TO dog_manager;
GRANT CREATE TABLE TO dog_manager;
GRANT CREATE VIEW TO dog_manager;
GRANT CREATE SEQUENCE TO dog_manager;
GRANT CREATE PROCEDURE TO dog_manager;
grant create type to dog_manager;

ALTER SESSION SET CURRENT_SCHEMA=dog_manager;

PROMPT Done.

PROMPT Creating table person...

CREATE TABLE person(
  person_id         NUMBER         NOT NULL
 ,first_name        VARCHAR2(40)   NOT NULL
 ,last_name         VARCHAR2(40)   NOT NULL
 ,birth_date        DATE
 ,birth_place_city  VARCHAR2(100)
 ,loc_country_code  VARCHAR2(2)
 ,loc_city          VARCHAR2(100)
 ,loc_address       VARCHAR2(100)
 ,email             VARCHAR2(100)
 ,tel               VARCHAR2(20)
 ,last_modfiied     DATE           DEFAULT SYSDATE NOT NULL
 ,created           DATE           DEFAULT SYSDATE NOT NULL
) 
TABLESPACE users;


ALTER TABLE person
  ADD CONSTRAINT person_pk PRIMARY KEY (person_id);

PROMPT Done.

PROMPT Creating tables...

CREATE TABLE dog(
  dog_id                          NUMBER         NOT NULL
 ,breed_code                      CHAR(3)
 ,dog_name                        VARCHAR2(40)   NOT NULL
 ,father_id                       NUMBER
 ,mother_id                       NUMBER
 ,registration_number             VARCHAR2(40)
 ,birth_date                      DATE NOT NULL 
 ,birth_weight                    NUMBER(5,2)
 ,owner_id                        NUMBER
 ,last_modfiied                   DATE           DEFAULT SYSDATE NOT NULL
 ,created                         DATE           DEFAULT SYSDATE NOT NULL
) 
TABLESPACE users;

ALTER TABLE dog
  ADD CONSTRAINT dog_pk PRIMARY KEY (dog_id);

CREATE TABLE vacc(
  vacc_id                         NUMBER         NOT NULL
 ,dog_id                          NUMBER         NOT NULL
 ,doctor_id                       NUMBER         NOT NULL
 ,vacc_type_id                    VARCHAR2(40)   NOT NULL
 ,date_of_vacc                    DATE           DEFAULT SYSDATE NOT NULL
 ,location_of_vacc                VARCHAR2(100)
 ,created                         DATE           DEFAULT SYSDATE NOT NULL
) 
TABLESPACE users;

ALTER TABLE vacc
  ADD CONSTRAINT vacc_pk PRIMARY KEY (vacc_id);
  
-- 1, VACC.DOG_ID -> DOG
ALTER TABLE vacc
  ADD CONSTRAINT vacc_dog_fk FOREIGN KEY (dog_id) REFERENCES dog(dog_id);

-- 2, VACC.DOCTOR_ID -> person
ALTER TABLE vacc
  ADD CONSTRAINT vacc_doctor_fk FOREIGN KEY (doctor_id) REFERENCES person(person_id);

-- 3, DOG.OWNER_ID -> person
ALTER TABLE dog
  ADD CONSTRAINT dog_owner_fk FOREIGN KEY (owner_id) REFERENCES person(person_id);
  
ALTER TABLE dog
  ADD CONSTRAINT dog_reg_no_uk UNIQUE (registration_number);

-- 2,
ALTER TABLE dog
  ADD CONSTRAINT dog_reg_no_ck CHECK (LENGTH(registration_number) >= 5);
  
CREATE TABLE vacc_type
(
  vacc_type_id VARCHAR2(40) NOT NULL,
  vacc_name    VARCHAR2(200)
);

COMMENT ON TABLE vacc_type IS 'Oltások típusai';
COMMENT ON COLUMN vacc_type.vacc_type_id IS 'Oltás típuskódja';
COMMENT ON COLUMN vacc_type.vacc_name IS 'Oltás megnevezése';

ALTER TABLE vacc_type
  ADD CONSTRAINT vacc_type_pk PRIMARY KEY (vacc_type_id);
  
  
ALTER TABLE vacc
  ADD CONSTRAINT vacc_type_fk FOREIGN KEY (vacc_type_id) REFERENCES vacc_type(vacc_type_id);
  
create table error_log(
  err_id      number,
  err_time    timestamp default sysdate,
  err_message varchar2(4000),
  err_value   varchar2(4000),
  api         varchar2(100)
);


PROMPT Done.

PROMPT Loading tables...

PROMPT Loading tables...

INSERT INTO vacc_type
(
  vacc_type_id
)
select value
  from ((select 'A01' v1, 'B01' v2, 'C01' v3, 'D01' v4 from dual)
        unpivot(value for value_type in (v1, v2, v3, v4)));

UPDATE vacc_type t
SET    t.vacc_name = 'Veszettség elleni oltás'
WHERE  t.vacc_type_id = 'A01';

UPDATE vacc_type t
SET    t.vacc_name = 'Lyme-kór elleni oltás'
WHERE  t.vacc_type_id = 'B01';

UPDATE vacc_type t
SET    t.vacc_name = 'Kombinált oltás'
WHERE  t.vacc_type_id = 'C01';

UPDATE vacc_type t
SET    t.vacc_name = 'Parovírus elleni oltás'
WHERE  t.vacc_type_id = 'D01';

prompt Loading person...
insert into person (person_ID, FIRST_NAME, LAST_NAME, BIRTH_DATE, BIRTH_PLACE_CITY, LOC_COUNTRY_CODE, LOC_CITY, LOC_ADDRESS, EMAIL, TEL, LAST_MODFIIED, CREATED)
values (10, 'László', 'Tóth', to_date('23-10-1956', 'dd-mm-yyyy'), 'Karakószörcsök', 'HU', 'Veszprém', 'Vasút u. 21.', 'laszlo.toth@tot.hu', '0678123456', to_date('21-09-2016 15:03:53', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:03:53', 'dd-mm-yyyy hh24:mi:ss'));
insert into person (person_ID, FIRST_NAME, LAST_NAME, BIRTH_DATE, BIRTH_PLACE_CITY, LOC_COUNTRY_CODE, LOC_CITY, LOC_ADDRESS, EMAIL, TEL, LAST_MODFIIED, CREATED)
values (2, 'István', 'Kovács', to_date('19-12-1991', 'dd-mm-yyyy'), 'Budapest XXII.', 'HU', 'Pécs', 'Gül Baba tér 19.', 'istvan.kovacs91@ggmmaaiill.com', '06317654321', to_date('21-09-2016 15:09:45', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:09:45', 'dd-mm-yyyy hh24:mi:ss'));
insert into person (person_ID, FIRST_NAME, LAST_NAME, BIRTH_DATE, BIRTH_PLACE_CITY, LOC_COUNTRY_CODE, LOC_CITY, LOC_ADDRESS, EMAIL, TEL, LAST_MODFIIED, CREATED)
values (3, 'Nóra', 'Szabó-Eszterházy', to_date('10-01-2009', 'dd-mm-yyyy'), 'Pécs', 'EN', 'Brighton', null, 'norika2009@enternet.hu', '+4477987654321', to_date('21-09-2016 15:09:45', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:09:45', 'dd-mm-yyyy hh24:mi:ss'));
insert into person (person_ID, FIRST_NAME, LAST_NAME, BIRTH_DATE, BIRTH_PLACE_CITY, LOC_COUNTRY_CODE, LOC_CITY, LOC_ADDRESS, EMAIL, TEL, LAST_MODFIIED, CREATED)
values (5, 'John', 'Smith', to_date('07-07-1967', 'dd-mm-yyyy'), 'Mencseszter sziti', 'HU', 'Mohács', 'Béke tér 1.', 'johny@smith.eu', '06307777777', to_date('21-09-2016 15:11:39', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:11:39', 'dd-mm-yyyy hh24:mi:ss'));

prompt Loading DOG...
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (3, 'PUL', 'Kócos', null, 3, 'tehgb255gre5543', to_date('10-10-2010', 'dd-mm-yyyy'), 1, 2, to_date('21-09-2016 15:13:35', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:13:35', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (5, 'PUL', 'Bleky', null, 3, 'fdfvksf425kn543', to_date('25-01-2015', 'dd-mm-yyyy'), .99, 2, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (7, 'PUL', 'Jimmy', null, 3, 'fdfvksf425kn544', to_date('25-01-2015', 'dd-mm-yyyy'), 1.03, 2, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (9, 'PUL', 'Jane', null, 3, 'fdfvksf425kn545', to_date('25-01-2015', 'dd-mm-yyyy'), 1.11, 2, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (11, 'GRT', 'Harap', null, 11, 'asd1234ksf425', to_date('12-01-2012', 'dd-mm-yyyy'), 2.5, 10, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (13, 'GRT', 'Frici', null, 11, 'z123sksf425x', to_date('20-02-2161', 'dd-mm-yyyy'), 3.2, 3, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (14, 'GRT', 'Frakk', null, 11, 'ff123sksf425x', to_date('20-02-2161', 'dd-mm-yyyy'), 2.1, 3, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (15, 'GRT', 'Poci', null, 11, 'dasff123sksf425x', to_date('20-02-2161', 'dd-mm-yyyy'), 1.8, 3, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (17, 'GRT', 'Pici', null, 11, 'cyxcdasff123sksf425x', to_date('20-02-2161', 'dd-mm-yyyy'), null, 2, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));
insert into DOG (DOG_ID, BREED_CODE, DOG_NAME, FATHER_ID, MOTHER_ID, REGISTRATION_NUMBER, BIRTH_DATE, BIRTH_WEIGHT, OWNER_ID, LAST_MODFIIED, CREATED)
values (18, 'PUL', 'Janet', null, 3, 'fdfvksf425kn54ddwa5', to_date('25-01-2015', 'dd-mm-yyyy'), 1.11, 2, to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'), to_date('21-09-2016 15:19:36', 'dd-mm-yyyy hh24:mi:ss'));


prompt Loading VACC...
insert into VACC (VACC_ID, DOG_ID, DOCTOR_ID, VACC_TYPE_ID, DATE_OF_VACC, LOCATION_OF_VACC, CREATED)
values (1, 3, 5, 'A01', to_date('20-01-2016', 'dd-mm-yyyy'), 'Pécs', to_date('21-09-2016 15:22:49', 'dd-mm-yyyy hh24:mi:ss'));
insert into VACC (VACC_ID, DOG_ID, DOCTOR_ID, VACC_TYPE_ID, DATE_OF_VACC, LOCATION_OF_VACC, CREATED)
values (2, 3, 5, 'B01', to_date('20-08-2016', 'dd-mm-yyyy'), 'Pécs', to_date('21-09-2016 15:22:49', 'dd-mm-yyyy hh24:mi:ss'));
insert into VACC (VACC_ID, DOG_ID, DOCTOR_ID, VACC_TYPE_ID, DATE_OF_VACC, LOCATION_OF_VACC, CREATED)
values (3, 7, 10, 'A01', to_date('11-01-2010', 'dd-mm-yyyy'), 'Budapest', to_date('21-09-2016 15:22:49', 'dd-mm-yyyy hh24:mi:ss'));
insert into VACC (VACC_ID, DOG_ID, DOCTOR_ID, VACC_TYPE_ID, DATE_OF_VACC, LOCATION_OF_VACC, CREATED)
values (4, 11, 10, 'B01', to_date('09-09-2009', 'dd-mm-yyyy'), 'Veszprém', to_date('21-09-2016 15:22:49', 'dd-mm-yyyy hh24:mi:ss'));
insert into VACC (VACC_ID, DOG_ID, DOCTOR_ID, VACC_TYPE_ID, DATE_OF_VACC, LOCATION_OF_VACC, CREATED)
values (5, 13, 10, 'C01', to_date('29-02-2012', 'dd-mm-yyyy'), 'Mohács', to_date('21-09-2016 15:22:49', 'dd-mm-yyyy hh24:mi:ss'));
insert into VACC (VACC_ID, DOG_ID, DOCTOR_ID, VACC_TYPE_ID, DATE_OF_VACC, LOCATION_OF_VACC, CREATED)
values (6, 14, 10, 'C01', to_date('29-02-2012', 'dd-mm-yyyy'), 'Mohács', to_date('21-09-2016 15:28:14', 'dd-mm-yyyy hh24:mi:ss'));

prompt Done.





CREATE INDEX dog_ix_01 ON dog(dog_name, birth_date);
CREATE INDEX dog_ix_02 ON dog(birth_date);
CREATE INDEX dog_ix_03 ON dog(dog_name);


PROMPT Done.

create or replace function get_prev_date(p_days number default 1)
  return timestamp is
begin
  return trunc(sysdate - p_days);
end;
/


select get_prev_date from dual; 
select get_prev_date(2) from dual;

create or replace procedure add_vacc_type(p_vacc_type_id in varchar2, p_vacc_name in varchar2) is
begin
insert into vacc_type(vacc_type_id, vacc_name) values(p_vacc_type_id, p_vacc_name);
end;
/

declare 
    l_new_vacc_type_id varchar2(30) :=  'A02';
    l_new_vacc_name varchar2(200) := 'Kettes típusú veszettség';
begin
  add_vacc_type(p_vacc_type_id => l_new_vacc_type_id,
                p_vacc_name => l_new_vacc_name);
end;
/

create table dog_owner_hist(
       dog_id number not null,
       person_id number not null,
       tr_time timestamp not null
);

PROMPT Done dog_owner_hist.

create or replace procedure dog_change_owner(p_dog_id        in number,
                                             p_new_person_id in number) is
  l_act_owner number;
begin
  select d.owner_id into l_act_owner from dog d where d.dog_id = p_dog_id;
  update dog d set d.owner_id = p_new_person_id where d.dog_id = p_dog_id;
  insert into dog_owner_hist
    (dog_id, person_id, tr_time)
  values
    (p_dog_id, l_act_owner, sysdate);
end;
/

CREATE OR REPLACE PACKAGE my_package AS
  gv_increment NUMBER(12,0) := 1;
  FUNCTION next_number RETURN NUMBER;
END my_package;
/

CREATE OR REPLACE PACKAGE BODY my_package AS
  gv_number NUMBER(12,0); 
  FUNCTION next_number RETURN NUMBER IS
  BEGIN
    gv_number := gv_number + gv_increment;
    RETURN gv_number;
  END;
BEGIN 
  gv_number := 0; 
END my_package;
/

begin
DBMS_SESSION.RESET_PACKAGE;  
end;
/

SELECT my_package.next_number FROM dual;

SELECT my_package.next_number FROM dual;


DECLARE
  v_outer VARCHAR2(30);
  PROCEDURE show(p_arg1 IN VARCHAR2) IS
  BEGIN
     dbms_output.put_line(v_outer || p_arg1);
  END;
BEGIN
  v_outer := 'Hello';
  show('World');
END;
/

create or replace function get_prev_date_str(p_days in number default 1) return varchar2 is
l_date date;
begin
   l_date := get_prev_date(p_days => p_days);
   return TO_CHAR(l_date, 'YYYY.MM.DD');
end;
/

declare 
begin 
   dbms_output.put_line(get_prev_date_str(1));
   dbms_output.put_line(get_prev_date_str(2));
   dbms_output.put_line(get_prev_date_str(3));
end;
/

create or replace procedure calc_square(p_side     in number,
                                        p_perimeter out number,
                                        p_area     out number) is
begin
  p_perimeter := 4 * p_side;
  p_area := p_side * p_side;
end;
/

declare
  l_perimeter number;
  l_area number;
  l_side number := 5;
begin
  calc_square(p_side => l_side,
              p_perimeter => l_perimeter,
              p_area => l_area);
   dbms_output.put_line(l_perimeter);
   dbms_output.put_line(l_area);
end;
/
-------------------
--típus létrehozása
-------------------
----spec .spc
-------------------
CREATE OR REPLACE TYPE ty_vacc_type AS OBJECT
(
  vacc_type_id      VARCHAR2(40)
 ,vacc_name         VARCHAR2(200)
----------------------------------------------------------------------------------------------------
 ,CONSTRUCTOR FUNCTION ty_vacc_type RETURN SELF AS RESULT
----------------------------------------------------------------------------------------------------
);
/
-------------------
----body .bdy
-------------------
CREATE OR REPLACE TYPE BODY ty_vacc_type AS

  CONSTRUCTOR FUNCTION ty_vacc_type RETURN SELF AS RESULT IS
  BEGIN
    -- no member
    RETURN;
  END ty_vacc_type;

END;
/

------------------------------
--beágyazott tábla létrehozása
------------------------------
CREATE OR REPLACE TYPE ty_vacc_type_list AS TABLE OF ty_vacc_type;
/
----------------------------------------
----beágyazott tábla használata táblában
----------------------------------------


ALTER TABLE dog ADD (list_of_vacc ty_vacc_type_list)
NESTED TABLE list_of_vacc STORE AS list_of_vacc_table;
ALTER TABLE dog ADD (first_vacc ty_vacc_type);

SELECT * FROM dog;
      
      
DECLARE
       i INTEGER;
       v_vacc_type_list ty_vacc_type_list;
       v_vacc_type ty_vacc_type;
BEGIN
        
FOR rec IN (SELECT DISTINCT dog_id FROM vacc)
LOOP
  i:= rec.dog_id;
        
  SELECT ty_vacc_type(v.vacc_type_id, vt.vacc_name) BULK COLLECT INTO v_vacc_type_list
    FROM vacc v 
    JOIN vacc_type vt ON (v.vacc_type_id = vt.vacc_type_id)
   WHERE dog_id = i;
         
 v_vacc_type := ty_vacc_type();
 SELECT ty_vacc_type(vacc_type_id, vacc_name) into v_vacc_type 
   FROM (SELECT v.*, vt.vacc_name, min(date_of_vacc) OVER (PARTITION BY dog_id) min_date_of_vacc
           FROM vacc v 
           JOIN vacc_type vt ON (v.vacc_type_id = vt.vacc_type_id)
          WHERE dog_id = i
        ) a WHERE min_date_of_vacc = date_of_vacc AND dog_id = i;
       
 UPDATE dog SET list_of_vacc = v_vacc_type_list WHERE dog_ID = i;
 UPDATE dog SET first_vacc = v_vacc_type WHERE dog_ID = i;  
         
END LOOP;
END;
/
      
      
SELECT * FROM dog;
      
UPDATE dog SET first_vacc = ty_vacc_type('DS25', 'Bolhamentesítő oltás') WHERE list_of_vacc IS NULL;
UPDATE dog SET list_of_vacc = ty_vacc_type_list(ty_vacc_type('BC10', 'Kullancs elleni oltás'), ty_vacc_type('DS25', 'Bolhamentesítő oltás')) WHERE list_of_vacc IS NULL;


SELECT dlov.vacc_name FROM THE (SELECT list_of_vacc FROM dog WHERE dog_ID = 3) dlov WHERE dlov.vacc_type_id = 'B01';

INSERT INTO 
THE (SELECT list_of_vacc FROM dog WHERE dog_ID = 3)
VALUES (ty_vacc_type('BC10', 'Kullancs elleni oltás'));
/
-------------------------------
--BULK COLLECT INTO
-------------------------------
DECLARE
        
  v_vacc_type_list ty_vacc_type_list;
BEGIN
  SELECT ty_vacc_type(vacc_type_id, vacc_name)
    BULK COLLECT INTO v_vacc_type_list
    FROM vacc_type;
          
   -- SELECT * FROM 
                                            
    IF v_vacc_type_list.count <> 0 THEN
      FOR i IN v_vacc_type_list.first..v_vacc_type_list.last LOOP
          dbms_output.put_line(chr(9)||chr(9)||'id: '||v_vacc_type_list(i).vacc_type_id||', nev: '||v_vacc_type_list(i).vacc_name);
      END LOOP;
    END IF;
END;
/
-------------------------------
--BULK COLLECT INTO dinamikus sql
-------------------------------
DECLARE
        
  v_vacc_type_list ty_vacc_type_list;
  v_select VARCHAR2(1000);
BEGIN
     v_select :=   'SELECT ty_vacc_type(vacc_type_id, vacc_name) FROM vacc_type';
     v_vacc_type_list := ty_vacc_type_list();
                                            
     execute immediate v_select bulk collect into v_vacc_type_list; 
            
    IF v_vacc_type_list.count <> 0 THEN
      FOR i IN v_vacc_type_list.first..v_vacc_type_list.last LOOP
          dbms_output.put_line(chr(9)||chr(9)||'id: '||v_vacc_type_list(i).vacc_type_id||', nev: '||v_vacc_type_list(i).vacc_name);
      END LOOP;
    END IF;
END;
/

-------------------------------
--BULK COLLECT INTO dinamikus sql USING
-------------------------------
DECLARE
          
  v_vacc_type_list ty_vacc_type_list;
  v_select VARCHAR2(1000);
BEGIN
     dbms_output.put_line(chr(10)||'--------------------------BULK COLLECT INTO dinamikus sql USING');
     v_select :=   'SELECT ty_vacc_type(vacc_type_id, vacc_name) FROM vacc_type where vacc_type_id = :1';
     v_vacc_type_list := ty_vacc_type_list();
                                              
     execute immediate v_select bulk collect into v_vacc_type_list
     USING 'B01'; 
            
     dbms_output.put_line(chr(10)||'--------------------------id = B01');
          
    IF v_vacc_type_list.count <> 0 THEN
      FOR i IN v_vacc_type_list.first..v_vacc_type_list.last LOOP
          dbms_output.put_line(chr(9)||chr(9)||'id: '||v_vacc_type_list(i).vacc_type_id||', nev: '||v_vacc_type_list(i).vacc_name);
      END LOOP;
    END IF;
            
     execute immediate v_select bulk collect into v_vacc_type_list
     USING 'A01';
             
    dbms_output.put_line(chr(10)||'--------------------------id = A01');  
              
    IF v_vacc_type_list.count <> 0 THEN
      FOR i IN v_vacc_type_list.first..v_vacc_type_list.last LOOP
          dbms_output.put_line(chr(9)||chr(9)||'id: '||v_vacc_type_list(i).vacc_type_id||', nev: '||v_vacc_type_list(i).vacc_name);
      END LOOP;
    END IF;


            
END;
/
-------------------------------
--SELECT INTO
-------------------------------
DECLARE
        
  v_vacc_type ty_vacc_type;
BEGIN
     v_vacc_type := ty_vacc_type();
     SELECT ty_vacc_type(vacc_type_id, vacc_name) into v_vacc_type FROM vacc_type WHERE vacc_type_ID = 'A01';
            
         dbms_output.put_line(chr(9)||chr(9)||'id: '||v_vacc_type.vacc_type_id||', nev: '||v_vacc_type.vacc_name);
END;
/
-------------------------------
--asszociatí tömb
-------------------------------
DECLARE
        
  TYPE t_teszt_type IS TABLE OF VARCHAR2(200) INDEX BY VARCHAR2(40);
  v_teszt_variable t_teszt_type;
  v_idx VARCHAR2(100);
BEGIN
        
    FOR l_v IN (SELECT * FROM vacc_type)
    LOOP
      v_teszt_variable(l_v.vacc_type_id) := l_v.vacc_name;
    END LOOP;

    v_idx := v_teszt_variable.first;
       while (v_idx is not null)
       loop
           dbms_output.put_line(chr(9)||chr(9)||'id: '||v_idx||', nev: '||v_teszt_variable(v_idx));
           v_idx := v_teszt_variable.next(v_idx);
       end loop;
END;
/
-------------------------------
--dinamikus tömb
-------------------------------
DECLARE
        
  TYPE t_teszt_type IS TABLE OF VARCHAR2(200);
  v_teszt_variable t_teszt_type;
  v_idx NUMBER;
BEGIN
        
    v_teszt_variable := t_teszt_type();
    FOR l_v IN (SELECT a.*, row_number() OVER(ORDER BY vacc_type_id) rn FROM vacc_type a ORDER BY vacc_type_id)
    LOOP
      v_teszt_variable.extend();
      v_teszt_variable(l_v.rn) := l_v.vacc_name;
    END LOOP;

    v_idx := v_teszt_variable.first;
       while (v_idx is not null)
       loop
           dbms_output.put_line(chr(9)||chr(9)||'id: '||v_idx||', nev: '||v_teszt_variable(v_idx));
           v_idx := v_teszt_variable.next(v_idx);
       end loop;
END;
/

-------------------------------
--%rowtype
-------------------------------
DECLARE
        
    TYPE ty_type IS TABLE OF vacc_type%ROWTYPE;
    v_variable  ty_type;
BEGIN
        
   SELECT * BULK COLLECT INTO v_variable FROM vacc_type;

    IF v_variable.count <> 0 THEN
      FOR i IN v_variable.first..v_variable.last LOOP
          dbms_output.put_line(chr(9)||chr(9)||'id: '||v_variable(i).vacc_type_id||', nev: '||v_variable(i).vacc_name);
      END LOOP;
    END IF;
END;
/
-------------------------------
--%xml kiiró
-------------------------------
DECLARE
        
  v_vacc_type_list ty_vacc_type_list;
BEGIN
             SELECT ty_vacc_type(vacc_type_id, vacc_name)
               BULK COLLECT INTO v_vacc_type_list
               FROM vacc_type;

  dbms_output.put_line(regexp_replace(srcstr     => XMLTYPE(anydata.convertcollection(v_vacc_type_list)).extract('/*')
                                                    .getstringval(),
                                      pattern    => '([[:space:]]+)<([A-Z0-9_]+)>(.*)</\2>',
                                      replacestr => '\1\2 = \3'));  
END;
/


-------------------------------
--%CLOB DBMS_LOB
-------------------------------
ALTER TABLE dog ADD (family_tree CLOB);

UPDATE dog SET family_tree = 'Apa: Nagy Morzsa' WHERE dog_ID = 3;

     
        
-------------------------------
--%KOMPLEX PÉLDA
-------------------------------        
        
DECLARE
        
  v_vacc_type         ty_vacc_type;
  v_vacc_type_id      vacc_type.vacc_type_id%TYPE;   --<<--<<--ez itt új
  v_vacc_type_row     vacc_type%ROWTYPE;
       
BEGIN
     SELECT MAX(vacc_type_id) into v_vacc_type_id FROM vacc_type;
            
            dbms_output.put_line(chr(9)||chr(9)||'id: '||v_vacc_type_id);
               
     SELECT * INTO v_vacc_type_row FROM vacc_type WHERE vacc_type_id = v_vacc_type_id;
           
     v_vacc_type_row.vacc_type_id := v_vacc_type_row.vacc_type_id||' last';
     v_vacc_type_row.vacc_name := v_vacc_type_row.vacc_name||' last';
           
                          dbms_output.put_line(chr(9)||chr(9)||'id: '||v_vacc_type_row.vacc_type_id);
                                
     INSERT INTO vacc_type VALUES v_vacc_type_row;
           
           
END; 
/
    
      
-------------------------------
--Műveletek kollekciókon
-------------------------------
DECLARE
        
  v_vacc_type_list ty_vacc_type_list;
  v_select VARCHAR2(1000);
BEGIN
        
     v_select :=   'SELECT ty_vacc_type(vacc_type_id, vacc_name) FROM vacc_type';
     v_vacc_type_list := ty_vacc_type_list();
                                            
     execute immediate v_select bulk collect into v_vacc_type_list; 
            
    dbms_output.put_line('----count'); 
    dbms_output.put_line(chr(9)||chr(9)||'count: '||v_vacc_type_list.count); 
    dbms_output.put_line('----első elem');
    dbms_output.put_line(chr(9)||chr(9)||'first: '||v_vacc_type_list.first);
    dbms_output.put_line('----utolsó elem');
    dbms_output.put_line(chr(9)||chr(9)||'last: '||v_vacc_type_list.last);
    dbms_output.put_line('----első elem utáni elem');
    dbms_output.put_line(chr(9)||chr(9)||'next: '||v_vacc_type_list.next(v_vacc_type_list.first));
    dbms_output.put_line('----utolsó elem utáni elem');
    dbms_output.put_line(chr(9)||chr(9)||'next: '||v_vacc_type_list.next(v_vacc_type_list.last));
    dbms_output.put_line('----utolsó elem előtti elem');
    dbms_output.put_line(chr(9)||chr(9)||'prior: '||v_vacc_type_list.prior(v_vacc_type_list.last));
    dbms_output.put_line('----első elem előtti elem');
    dbms_output.put_line(chr(9)||chr(9)||'prior: '||v_vacc_type_list.prior(v_vacc_type_list.first));
    dbms_output.put_line('----létezik-e a 2. indexű elem');
    dbms_output.put_line(chr(9)||chr(9)||'exists: '||CASE when v_vacc_type_list.exists(2) THEN 'igen' ELSE 'nem' END);
    dbms_output.put_line('----létezik-e a 20. indexű elem');
    dbms_output.put_line(chr(9)||chr(9)||'exists: '||CASE when v_vacc_type_list.exists(20) THEN 'igen' ELSE 'nem' END);
    dbms_output.put_line('----töröljük a 2. indexő elemt delete(2)');
    v_vacc_type_list.delete(2);
    dbms_output.put_line('----létezik-e a 2. indexű elem');
    dbms_output.put_line(chr(9)||chr(9)||'exists: '||CASE when v_vacc_type_list.exists(2) THEN 'igen' ELSE 'nem' END);
    dbms_output.put_line('----első elem utáni elem');
    dbms_output.put_line(chr(9)||chr(9)||'next: '||v_vacc_type_list.next(v_vacc_type_list.first));
    dbms_output.put_line('----töröljük az utolsó elemet');
    v_vacc_type_list.trim;
    dbms_output.put_line('----count'); 
    dbms_output.put_line(chr(9)||chr(9)||'count: '||v_vacc_type_list.count);         
    dbms_output.put_line('----utolsó elem');
    dbms_output.put_line(chr(9)||chr(9)||'last: '||v_vacc_type_list.last||', értéke: '||v_vacc_type_list(v_vacc_type_list.last).vacc_type_id);
    dbms_output.put_line('----bővítünk extend');
    v_vacc_type_list.extend;
    dbms_output.put_line('----count'); 
    dbms_output.put_line(chr(9)||chr(9)||'count: '||v_vacc_type_list.count);         
    dbms_output.put_line('----utolsó elem');
    dbms_output.put_line(chr(9)||chr(9)||'last: '||v_vacc_type_list.last||', értéke: '||v_vacc_type_list(v_vacc_type_list.last).vacc_type_id);         
          
         

END;      
/

declare 
begin
  lock table dog IN SHARE MODE;
  dbms_lock.sleep(5);
end;
/

declare 
begin
  lock table dog IN SHARE MODE;
  dbms_lock.sleep(5);
end;
/

declare 
begin
  lock table dog IN exclusive MODE;
  dbms_lock.sleep(5);
end;
/

declare 
begin
  lock table dog IN exclusive MODE;
  dbms_lock.sleep(5);
end;
/

create table log_service(
       call_time timestamp default sysdate,
       function_name varchar2(50),
       params varchar2(4000),
       status varchar2(50)
)
/


create or replace package service_log_pck is

  procedure log(p_serive_name varchar2, p_params varchar2);

  procedure update_status_finish;

end service_log_pck;
/

create or replace package body service_log_pck is

  procedure lock_other_log is
  begin
    null;
  end;

  procedure log(p_serive_name varchar2, p_params varchar2) is
    procedure log_input_param(p_serive_name in varchar2, p_params in varchar2) is
      pragma autonomous_transaction;
    begin
      insert into log_service
        (FUNCTION_NAME, params)
      values
        (p_serive_name, p_params);
      commit;
    end;
  begin
    lock_other_log();
    log_input_param(p_serive_name, p_params);
  end;
  
  procedure update_status_finish is
  begin
    update log_service l
         set l.status = 'finish'
       where l.call_time = (select max(call_time) from log_service l);
  end;

end service_log_pck;
/

create sequence dog_seq start with 100
/

select dog_seq.nextval as next_val from dual;
/

create or replace trigger dog_seq_trg 
before insert on dog
for each row 
begin 
 if(:new.dog_id is null) then
    :new.dog_id := dog_seq.nextval;
 end if;
end;
/

alter table vacc_type add id number;
alter table vacc_type add mod_user varchar2(300);
alter table vacc_type add created_on timestamp;
alter table vacc_type add last_mod timestamp;
alter table vacc_type add DML_FLAG varchar2(1); -- I,U,D
alter table vacc_type add version number;

create sequence vacc_Type_seq start with 100
/

update vacc_type vt set vt.id = vacc_type_seq.nextval;
/

update vacc_type vt set vt.dml_flag = 'I', vt.version = 1
/

update vacc_type vt set vt.mod_user ='_init_script',
                        vt.created_on = sysdate,
                        vt.last_mod = sysdate
/

create or replace trigger vacc_type_trg
before insert or update on vacc_type
for each row 
begin 
    if(inserting) then
       if(:new.id is null) then
          :new.id := vacc_Type_seq.Nextval;
       end if;
       :new.created_on := sysdate;
       :new.last_mod := sysdate;
       :new.DML_FLAG := 'I';
       :new.version := 1;
       :new.mod_user := sys_context(namespace => 'USERENV', attribute => 'OS_USER');
    else
       :new.last_mod := sysdate;
       :new.DML_FLAG := 'U';
       :new.mod_user := sys_context(namespace => 'USERENV', attribute => 'OS_USER');
       :new.version := :old.version + 1;
    end if;
end;
/

create table VACC_TYPE_H
(
  vacc_type_id VARCHAR2(40),
  vacc_name    VARCHAR2(200),
  id           NUMBER,
  mod_user     VARCHAR2(300),
  created_on   TIMESTAMP(6),
  last_mod     TIMESTAMP(6),
  dml_flag     VARCHAR2(1),
  version      NUMBER
)
/

create or replace trigger vacc_type_htrg
after delete or update or insert on vacc_type
for each row
begin
    if deleting then
       insert into vacc_type_h
         (vacc_type_id, vacc_name, id, mod_user, created_on, last_mod, dml_flag, version)
       values
         (:old.vacc_type_id, :old.vacc_name, :old.id, sys_context('USERENV','OS_USER'), :old.created_on, sysdate, 'D', :old.version + 1);
    else
       insert into vacc_type_h
         (vacc_type_id, vacc_name, id, mod_user, created_on, last_mod, dml_flag, version)
       values
         (:new.vacc_type_id, :new.vacc_name, :new.id, :new.mod_user, :new.created_on, :new.last_mod, :new.dml_flag, :new.version);
    end if; 
end;
/


CREATE OR REPLACE PACKAGE pkg_dog_owner IS

  PROCEDURE dog_change_owner(p_dog_id       IN NUMBER
                            ,p_new_owner_id IN NUMBER);

  FUNCTION is_valid_change RETURN BOOLEAN;

END;
/
CREATE OR REPLACE PACKAGE BODY pkg_dog_owner IS

  gv_change_valid BOOLEAN;

  PROCEDURE dog_change_owner(p_dog_id       IN NUMBER
                            ,p_new_owner_id IN NUMBER) IS
    v_actual_owner_id NUMBER;
  BEGIN
    gv_change_valid := TRUE;
  
    SELECT d.owner_id
      INTO v_actual_owner_id
      FROM dog d
     WHERE d.dog_id = p_dog_id;
  
    --TODO HW dog owner history
  
    UPDATE dog d SET d.owner_id = p_new_owner_id WHERE d.dog_id = p_dog_id;
  
    gv_change_valid := FALSE;
  END dog_change_owner;

  FUNCTION is_valid_change RETURN BOOLEAN IS
  BEGIN
    RETURN gv_change_valid;
  END is_valid_change;

BEGIN
  gv_change_valid := FALSE;
END;
/


create or replace trigger dog_owner_ch_trg 
before update of owner_id on dog 
declare
   invalid_owner_mod exception;
begin
   if(not pkg_dog_owner.is_valid_change) then
       raise invalid_owner_mod;   
   end if;
end;
/




declare
begin
dbms_utility.compile_schema('DOG_MANAGER');
end;
/

create sequence error_log_seq start with 1
/

CREATE OR REPLACE PACKAGE pkg_err_log IS

  PROCEDURE err_log(p_err_message VARCHAR2
                   ,p_err_value   VARCHAR2
                   ,p_api         VARCHAR2);

END pkg_err_log;
/
CREATE OR REPLACE PACKAGE BODY pkg_err_log IS

  PROCEDURE err_log(p_err_message VARCHAR2
                   ,p_err_value   VARCHAR2
                   ,p_api         VARCHAR2) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO error_log
      (err_id
      ,err_message
      ,err_value
      ,api)
    VALUES
      (error_log_seq.nextval
      ,p_err_message
      ,p_err_value
      ,p_api);
  
    COMMIT;
  END err_log;

END pkg_err_log;
/
