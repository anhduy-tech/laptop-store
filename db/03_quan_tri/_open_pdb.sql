-- Tro giup: mo PDB LAPTOP neu dang MOUNTED (goi bang @@../_open_pdb.sql)
BEGIN
  FOR p IN (SELECT name FROM v$pdbs WHERE name = 'LAPTOP' AND open_mode = 'MOUNTED') LOOP
    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE laptop OPEN';
  END LOOP;
END;
/
SELECT name, open_mode, restricted FROM v$pdbs;
HOST sleep 5
