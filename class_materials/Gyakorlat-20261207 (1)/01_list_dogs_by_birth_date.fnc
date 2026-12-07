--CREATE OR REPLACE TYPE ty_dog IS OBJECT(
--  id number,
--  dog_name varchar2(250)
--);
--
--CREATE OR REPLACE TYPE ty_dog_l IS TABLE OF ty_dog;

CREATE OR REPLACE FUNCTION list_dogs_by_birth_date(p_birth_date    IN DATE
                                                  ,p_dog_name_like IN VARCHAR2)
  RETURN ty_dog_l IS

  v_sql  VARCHAR2(4000);
  v_dogs ty_dog_l;
BEGIN
  v_sql := 'SELECT ty_dog(d.dog_id, d.dog_name) FROM dog d' ||
           ' CROSS JOIN ' ||
           '(SELECT :1 AS birth_date, :2 AS dog_name FROM dual) b WHERE 1 = 1';

  IF p_birth_date IS NOT NULL
  THEN
    v_sql := v_sql || ' AND d.birth_date > b.birth_date';
  END IF;

  IF p_dog_name_like IS NOT NULL
  THEN
    v_sql := v_sql || ' AND UPPER(d.dog_name) LIKE ''%'' || UPPER(b.dog_name) || ''%''';
  END IF;

  EXECUTE IMMEDIATE v_sql BULK COLLECT
    INTO v_dogs
    USING p_birth_date, p_dog_name_like;

  RETURN v_dogs;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('error occured: ' || SQLERRM);
  
    RAISE;
END;
/
