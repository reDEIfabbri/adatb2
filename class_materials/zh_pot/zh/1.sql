declare
  cursor cur IS
         select 'alter system kill session ''' || sid || ',' || serial# || '''' as command
           FROM v$session
          where username = 'INGATLANIRODA';
begin
  for c in cur loop
    EXECUTE IMMEDIATE c.command;
   end loop;
end;
/

Declare
  v_count NUMBER;
  BEGIN
    Select COUNT(*) INTO v_count FROM dba_users t WHERE t.username='INGATLANIRODA';
    IF v_count = 1 THEN
      EXECUTE IMMEDIATE 'DROP USER INGATLANIRODA CASCADE';
    end if;
end;
/

Create USER INGATLANIRODA
 Identified by "ingatlanJelszo"
 default tablespace users
 quota unlimited on users
;

Grant create session to 
INGATLANIRODA;
GRANT CREATE TABLE TO 
INGATLANIRODA;
GRANT CREATE VIEW TO 
INGATLANIRODA;
GRANT CREATE SEQUENCE TO 
INGATLANIRODA;
GRANT CREATE PROCEDURE TO 
INGATLANIRODA;
GRANT CREATE TYPE TO 
INGATLANIRODA;
GRANT CREATE Trigger to
INGATLANIRODA;
