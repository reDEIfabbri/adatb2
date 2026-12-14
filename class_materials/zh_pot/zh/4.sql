Create or Replace View vw_ugynok_statisztika AS
SELECT u.ugynok_nev as nev, u.szakterulet as szakterulet, LISTAGG(i.helyrajziszam, '|') as ingatlanok, m.iranyar
