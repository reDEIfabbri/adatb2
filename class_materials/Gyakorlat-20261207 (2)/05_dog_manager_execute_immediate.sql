CREATE OR REPLACE TYPE ty_string_list IS TABLE OF VARCHAR2(4000);

DECLARE
  v_birth_date DATE := DATE '2015-01-01';

  v_query     VARCHAR2(4000);
  v_dog_names ty_string_list;
  v_cnt       NUMBER;
BEGIN
  v_query := 'SELECT d.dog_name FROM dog d WHERE d.birth_date > :1';

  BEGIN
    EXECUTE IMMEDIATE v_query BULK COLLECT
      INTO v_dog_names
      USING v_birth_date;
  
    FOR i IN 1 .. v_dog_names.count
    LOOP
      dbms_output.put_line(v_dog_names(i));
    END LOOP;
  
    --Érdekesség, v_dog_names.count már megadja az elemszámot!
    SELECT COUNT(*) INTO v_cnt FROM TABLE(v_dog_names);
    dbms_output.put_line('v_cnt = ' || v_cnt);
  
    FOR i IN (SELECT * FROM TABLE(v_dog_names))
    LOOP
      dbms_output.put_line(i.column_value);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('error occured: ' || SQLERRM);
    
      RAISE;
  END;
END;
