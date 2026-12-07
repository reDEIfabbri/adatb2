-------------------------------
--Műveletek kollekciókon
-------------------------------
DECLARE    
    v_vacc_type_list ty_vacc_type_l;
    v_select VARCHAR2(1000);
BEGIN
    v_select :=   'SELECT ty_vacc_type(vacc_type_id, vacc_name) FROM vacc_type';
    v_vacc_type_list := ty_vacc_type_l();
                                                
    EXECUTE IMMEDIATE v_select BULK COLLECT INTO v_vacc_type_list; 
                
    dbms_output.put_line('----count'); 
    dbms_output.put_line(chr(9)||chr(9)||'count: '||v_vacc_type_list.count); 
    dbms_output.put_line('----első elem');
    dbms_output.put_line(chr(9)||chr(9)||'first: '||v_vacc_type_list.first);
    dbms_output.put_line('----utolsó elem');
    dbms_output.put_line(chr(9)||chr(9)||'last: '||v_vacc_type_list.last);
    dbms_output.put_line('----első elem utáni elem');
    dbms_output.put_line(chr(9)||chr(9)||'next: '||v_vacc_type_list.next(v_vacc_type_list.first));
    dbms_output.put_line('----utolsó elem utáni elem');
    dbms_output.put_line(chr(9)||chr(9)||'next: '||v_vacc_type_list.next(v_vacc_type_list.last));
    dbms_output.put_line('----utolsó elem előtti elem');
    dbms_output.put_line(chr(9)||chr(9)||'prior: '||v_vacc_type_list.prior(v_vacc_type_list.last));
    dbms_output.put_line('----első elem előtti elem');
    dbms_output.put_line(chr(9)||chr(9)||'prior: '||v_vacc_type_list.prior(v_vacc_type_list.first));
    dbms_output.put_line('----létezik-e a 2. indexű elem');
    dbms_output.put_line(chr(9)||chr(9)||'exists: '||CASE when v_vacc_type_list.exists(2) THEN 'igen' ELSE 'nem' END);
    dbms_output.put_line('----létezik-e a 20. indexű elem');
    dbms_output.put_line(chr(9)||chr(9)||'exists: '||CASE when v_vacc_type_list.exists(20) THEN 'igen' ELSE 'nem' END);
    dbms_output.put_line('----töröljük a 2. indexő elemt delete(2)');
    v_vacc_type_list.delete(2);
    dbms_output.put_line('----létezik-e a 2. indexű elem');
    dbms_output.put_line(chr(9)||chr(9)||'exists: '||CASE when v_vacc_type_list.exists(2) THEN 'igen' ELSE 'nem' END);
    dbms_output.put_line('----első elem utáni elem');
    dbms_output.put_line(chr(9)||chr(9)||'next: '||v_vacc_type_list.next(v_vacc_type_list.first));
    dbms_output.put_line('----töröljük az utolsó elemet');
    v_vacc_type_list.trim;
    dbms_output.put_line('----count'); 
    dbms_output.put_line(chr(9)||chr(9)||'count: '||v_vacc_type_list.count);         
    dbms_output.put_line('----utolsó elem');
    dbms_output.put_line(chr(9)||chr(9)||'last: '||v_vacc_type_list.last||', értéke: '||v_vacc_type_list(v_vacc_type_list.last).vacc_type_id);
    dbms_output.put_line('----bővítünk extend');
    v_vacc_type_list.extend;
    dbms_output.put_line('----count'); 
    dbms_output.put_line(chr(9)||chr(9)||'count: '||v_vacc_type_list.count);         
    dbms_output.put_line('----utolsó elem');
    dbms_output.put_line(chr(9)||chr(9)||'last: '||v_vacc_type_list.last||', értéke: '||v_vacc_type_list(v_vacc_type_list.last).vacc_type_id);         
END;
