Create table ingatlan(
  ing_id NUMBER,
  helyrajzi_szam VARCHAR2(19) NOT NULL,
  telepules VARCHAR2(20),
  energia_kod CHAR(1) NOT NULL,
  alapterulet NUMBER(6,2) NOT NULL
);

Alter TABLE ingatlan
      ADD CONSTRAINT ingatlan_pk PRIMARY KEY (ing_id);
Alter TABLE ingatlan
      ADD CONSTRAINT helyrjz_szm_uk UNIQUE (helyrajzi_szam);
Alter TABLE ingatlan
      ADD Constraint terulet_chk CHECK (alapterulet > 0);
      
Create table ugynok(
       ugy_id NUMBER,
       ugynok_nev VARCHAR2(40) NOT NULL,
       telefonszam VARCHAR2(13) NOT NULL,
       szakterulet VARCHAR2(20) NOT NULL,
       alapber NUMBER NOT NULL
);

Alter table ugynok
      add constraint ugynok_pk Primary Key (ugy_id);
Alter table ugynok
      add constraint telfnszm_uk UNIQUE (telefonszam);
Alter table ugynok
      add constraint ber_chk CHECK (alapber > 0);
Alter table ugynok
      add constraint nev_chk CHECK (length(ugynok_nev) > 8);
      
Create table megbizas(
       megb_id Number,
       ingatlan_id NUMBER Not Null,
       ugynok_id Number Not NUll,
       leiras Varchar2(300),
       statusz VARCHAR2(13) Not Null,
       iranyar Number Not Null,
       hatarido DATE DEFAULT SYSDATE NOT NULL
);

Alter table megbizas
      add constraint megbizas_pk Primary KEY (megb_id);
Alter table megbizas
      add constraint megbizas_ing_fk Foreign Key (ingatlan_id) REFERENCES ingatlan(ing_id);
Alter table megbizas
      add constraint megbizas_megb_fk Foreign Key (ugynok_id) REFERENCES ugynok(ugy_id);
Alter table megbizas
      add constraint ar_chk CHECK (iranyar > 0);
