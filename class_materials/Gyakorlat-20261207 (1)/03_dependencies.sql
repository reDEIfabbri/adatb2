/*
CREATE OR REPLACE PROCEDURE dummy_proc IS
BEGIN
  SELECT * FROM dual;

END;
*/

select * from all_views;
select * from user_views;

SELECT t.* FROM user_tables t;

SELECT t.* FROM user_objects t;

select * from user_dependencies t where t.name = 'PKG_DOG_OWNER';

select * from user_source t where t.name = 'DUMMY_PROC';

