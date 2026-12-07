DECLARE
  v_num NUMBER;

  PROCEDURE test_proc(p_num IN NUMBER) IS
  BEGIN
    dbms_output.put_line('p_num: '|| p_num);
    v_num := 99;
    dbms_output.put_line('p_num after: '|| p_num);
  END test_proc;

BEGIN
  v_num := 10;
  test_proc(v_num);
END;
/

DECLARE
  v_num NUMBER;

  PROCEDURE test_proc2(p_num OUT NUMBER) IS
  BEGIN
    p_num := 20;
    dbms_output.put_line('v_num in proc: ' || v_num);
  END test_proc2;
BEGIN
  dbms_output.put_line('v_num: ' || v_num);
  test_proc2(v_num);
  dbms_output.put_line('v_num: ' || v_num);

END;
/

DECLARE
  v_num NUMBER;

  PROCEDURE test_proc3(p_num IN OUT NUMBER) IS
  BEGIN
    p_num := p_num + 1;
    dbms_output.put_line('v_num in proc: ' || v_num);
  END test_proc3;
BEGIN
  v_num := 10;
  dbms_output.put_line('v_num: ' || v_num);
  test_proc3(v_num);
  dbms_output.put_line('v_num: ' || v_num);

END;
