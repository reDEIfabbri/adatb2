DECLARE
  v_birth_date DATE := DATE '2015-01-01';

  v_query    VARCHAR2(4000);
  v_cursor   INTEGER;
  v_dog_name dog.dog_name%TYPE;

  v_ret_val NUMBER;
BEGIN
  v_query := 'SELECT d.dog_name FROM dog d WHERE d.birth_date > :birth_date';

  v_cursor := dbms_sql.open_cursor;

  BEGIN
    dbms_sql.parse(v_cursor, v_query, dbms_sql.native);
    dbms_sql.bind_variable(v_cursor, 'birth_date', v_birth_date);
    dbms_sql.define_column(v_cursor, 1, v_dog_name, 40);
  
    v_ret_val := dbms_sql.execute(v_cursor);
  
    WHILE dbms_sql.fetch_rows(v_cursor) > 0
    LOOP
      dbms_sql.column_value(v_cursor, 1, v_dog_name);
    
      dbms_output.put_line(v_dog_name);
    END LOOP;
  
    dbms_sql.close_cursor(v_cursor);
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('error occured: ' || SQLERRM);
	  
	  dbms_sql.close_cursor(v_cursor);
    
      RAISE;
  END;
END;
