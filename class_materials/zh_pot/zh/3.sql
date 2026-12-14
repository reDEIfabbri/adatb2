Create sequence ingatlan_seq START WITH 10100 Increment BY 1 Nocache;

Create OR Replace Trigger ingatlan_seq
  Before insert ON ingatlan
  For Each Row
BEGIN
  IF :NEW.ing_id IS NULL THEN
    :NEW.ing_id := ingatlan_seq.NEXTVAL;
  END IF;
END;
/

create sequence ugynok_seq START WITH 200 increment by 1 nocache;

create or replace trigger ugynok_seq
       before insert on ugynok
       for each row
BEGIN
  if :NEW.ugy_id is null then
    :NEW.ugy_id := ugynok_seq.NEXTVAL;
  END IF;
END;
/

create sequence megb_seq start with 1 increment by 1 nocache;

create or replace trigger megb_seq
       before insert on megbizas for each row
Begin
  IF :NEW.megb_id is null then
    :NEW.megb_id := megb_seq.NEXTVAL;
  END IF;
end;
/
