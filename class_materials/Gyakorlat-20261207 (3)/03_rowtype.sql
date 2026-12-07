DECLARE
  TYPE ty_vacc_type_list IS TABLE OF vacc_type%ROWTYPE;

  v_var ty_vacc_type_list;
BEGIN
  SELECT t.* BULK COLLECT INTO v_var FROM vacc_type t WHERE 1 = 2;

  -- Nem javasolt így, mert null lehet, ezért kellhet az if.
  -- FOR i v_var.first .. v_var.last
  
  -- Inkább 1 .. v_var.count
  FOR i IN 1 .. v_var.count
    LOOP
	  dbms_output.put_line('id: ' || v_var(i).vacc_type_id || ', name = ' || v_var(i)
						   .vacc_name);
  END LOOP;
END;
