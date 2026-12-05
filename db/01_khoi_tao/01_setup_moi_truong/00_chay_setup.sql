-- Chay toan bo buoc setup moi truong (khong gom xoa PDB).
-- Dung: sqlplus /nolog @/tmp/laptop-db/01_khoi_tao/01_setup_moi_truong/00_chay_setup.sql
WHENEVER SQLERROR EXIT SQL.SQLCODE
@@/tmp/laptop-db/01_khoi_tao/01_setup_moi_truong/01_tao_pdb_laptop.sql
@@/tmp/laptop-db/01_khoi_tao/01_setup_moi_truong/02_tao_tablespace.sql
@@/tmp/laptop-db/01_khoi_tao/01_setup_moi_truong/03_tao_user_chu_so_huu.sql
PROMPT === XONG SETUP MOI TRUONG ===
