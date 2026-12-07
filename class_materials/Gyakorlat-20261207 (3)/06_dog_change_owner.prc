CREATE OR REPLACE PROCEDURE dog_change_owner(p_dog_id        IN NUMBER
                                            ,p_new_person_id IN NUMBER) IS
  c_proc_name CONSTANT VARCHAR2(30) := 'dog_change_owner';

  v_old_owner_id NUMBER;
BEGIN
  LOCK TABLE log_mutex IN EXCLUSIVE MODE;

  SELECT d.owner_id INTO v_old_owner_id FROM dog d WHERE d.dog_id = p_dog_id;

  UPDATE dog d SET d.owner_id = p_new_person_id WHERE d.dog_id = p_dog_id;

  INSERT INTO dog_owner_hist
    (dog_id
    ,person_id
    ,tr_time)
  VALUES
    (p_dog_id
    ,v_old_owner_id
    ,SYSDATE);

  INSERT INTO log_service
    (function_name
    ,params
    ,status)
  VALUES
    (c_proc_name
    ,'p_dog_id = ' || p_dog_id || ', p_new_person_id = ' ||
     p_new_person_id
    ,'OK');
END dog_change_owner;
/
