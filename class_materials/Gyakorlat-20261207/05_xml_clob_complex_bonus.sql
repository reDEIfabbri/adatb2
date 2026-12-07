-------------------------------
--%xml kiiró
-------------------------------
DECLARE
  v_vacc_type_list ty_vacc_type_l;
BEGIN
  SELECT ty_vacc_type(vacc_type_id, vacc_name)
    BULK COLLECT
    INTO v_vacc_type_list
    FROM vacc_type;

  dbms_output.put_line(regexp_replace(srcstr     => xmltype(anydata.convertcollection(v_vacc_type_list)).extract('/*')
                                                    .getstringval(),
                                      pattern    => '([[:space:]]+)<([A-Z0-9_]+)>(.*)</\2>',
                                      replacestr => '\1\2 = \3'));
END;

-------------------------------
--%CLOB DBMS_LOB
-------------------------------
ALTER TABLE dog ADD (family_tree CLOB);

UPDATE dog SET family_tree = 'Apa: Nagy Morzsa' WHERE dog_ID = 3;

SELECT * FROM dog;
SELECT dbms_lob.substr(family_tree, 3000)
      ,dbms_lob.getlength(family_tree)
      ,dbms_lob.instr(family_tree, 'Nagy')
  FROM dog a;

-------------------------------
--%KOMPLEX PÉLDA
-------------------------------            
DECLARE
  v_vacc_type_id  vacc_type.vacc_type_id%TYPE;
  v_vacc_type_row vacc_type%ROWTYPE;
BEGIN
  SELECT MAX(vacc_type_id) INTO v_vacc_type_id FROM vacc_type;

  dbms_output.put_line(chr(9) || chr(9) || 'id: ' || v_vacc_type_id);

  SELECT *
    INTO v_vacc_type_row
    FROM vacc_type
   WHERE vacc_type_id = v_vacc_type_id;

  v_vacc_type_row.vacc_type_id := v_vacc_type_row.vacc_type_id || ' last';
  v_vacc_type_row.vacc_name    := v_vacc_type_row.vacc_name || ' last';

  dbms_output.put_line(chr(9) || chr(9) || 'id: ' ||
                       v_vacc_type_row.vacc_type_id);

  INSERT INTO vacc_type VALUES v_vacc_type_row;
END;

SELECT * FROM vacc_type; 
