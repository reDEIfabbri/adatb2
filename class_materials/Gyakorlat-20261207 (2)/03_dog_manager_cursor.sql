DECLARE
  v_birth_date DATE := DATE '2015-01-01';

  v_query    VARCHAR2(4000);
  v_cursor   SYS_REFCURSOR;
  v_dog_name dog.dog_name%TYPE;
BEGIN
  v_query := 'SELECT d.dog_name FROM dog d WHERE d.birth_date > :birth_date';
  
  -- itt dinamikusan építenénk föl az sql-t...

  BEGIN
    OPEN v_cursor FOR v_query
      USING v_birth_date;
  
    LOOP
      FETCH v_cursor
        INTO v_dog_name;
    
      EXIT WHEN v_cursor%NOTFOUND;
    
      dbms_output.put_line(v_dog_name);
    END LOOP;
  
    CLOSE v_cursor;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('error occured: ' || SQLERRM);
	  
	  IF v_cursor%ISOPEN
      THEN
        CLOSE v_cursor;
      END IF;
    
      RAISE;
  END;
END;
