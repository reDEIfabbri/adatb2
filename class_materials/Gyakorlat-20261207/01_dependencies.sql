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


---Beadandóhoz ötletadó select
SELECT 'CREATE TABLE ' || table_name || '_h(' ||
   listagg(column_name || ' ' || 
		   data_type || 
		   CASE WHEN data_type LIKE '%CHAR%' 
				THEN '(' || char_length || ')' 
				ELSE '' 
		   END,
		   chr(10) || ',') WITHIN GROUP(ORDER BY column_id) || ')'
FROM user_tab_cols
WHERE table_name = 'VACC_TYPE'
GROUP BY table_name;
 
BEGIN
  dbms_utility.compile_schema(SCHEMA => 'DOG_MANAGER');
END;
