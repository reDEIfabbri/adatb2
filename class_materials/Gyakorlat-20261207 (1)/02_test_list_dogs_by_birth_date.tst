PL/SQL Developer Test script 3.0
9
DECLARE
  v_result ty_dog_l;
BEGIN
  v_result := list_dogs_by_birth_date(p_birth_date    => :p_birth_date,
                                      p_dog_name_like => :p_dog_name_like);

  OPEN :cur FOR
    SELECT * FROM TABLE(v_result);
END;
3
p_birth_date
1
2021.12.07.
12
p_dog_name_like
1
c
5
cur
1
<Cursor>
116
0
