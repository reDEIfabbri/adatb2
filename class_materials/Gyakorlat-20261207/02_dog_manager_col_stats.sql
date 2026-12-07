DECLARE
  v_table_name   VARCHAR2(30) := 'DOG';
  v_sql          VARCHAR2(4000);
  v_cnt_not_null NUMBER;
  v_min_value    VARCHAR2(4000);
  v_max_value    VARCHAR2(4000);
BEGIN
  dbms_output.put_line(rpad('Column name', 30, ' ') || ';' ||
                       rpad('Cnt', 20, ' ') || ';' || rpad('Min', 20, ' ') || ';' ||
                       rpad('Max', 20, ' '));

  FOR cr_column IN (SELECT t.column_name
                      FROM user_tab_columns t
                     WHERE 1 = 1
                       AND t.table_name = v_table_name
                     ORDER BY t.column_id)
  LOOP
    BEGIN
      v_sql := 'select count(' || cr_column.column_name || '), min(' ||
               cr_column.column_name || '), max(' || cr_column.column_name ||
               ') from ' || v_table_name;
    
      -- TODO only debug
      --dbms_output.put_line(v_sql);
    
      EXECUTE IMMEDIATE v_sql
        INTO v_cnt_not_null, v_min_value, v_max_value;
    
      dbms_output.put_line(rpad(cr_column.column_name, 30, ' ') || ';' ||
                           rpad(lpad(v_cnt_not_null, 4, '0'), 20, ' ') || ';' ||
                           rpad(v_min_value, 20, ' ') || ';' ||
                           rpad(v_max_value, 20, ' '));
    EXCEPTION
      WHEN OTHERS THEN
        dbms_output.put_line('ERROR: <' || cr_column.column_name || '> ' ||
                             SQLERRM);
    END;
  END LOOP;
END;
