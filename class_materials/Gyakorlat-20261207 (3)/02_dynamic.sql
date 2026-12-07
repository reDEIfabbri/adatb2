DECLARE
  TYPE ty_test_type IS TABLE OF VARCHAR2(4000);

  v_var ty_test_type;
BEGIN
  v_var := ty_test_type();

  FOR i IN (SELECT * FROM vacc_type)
  LOOP
    v_var.extend();
    v_var(v_var.count) := i.vacc_name;
  END LOOP;

  FOR i IN 1 .. v_var.count
  LOOP
    dbms_output.put_line(i || '. name = ' || v_var(i));
  END LOOP;
END;
/
