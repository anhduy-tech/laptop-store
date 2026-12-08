-- ============================================================
-- Khoi tao TOAN BO tu dau (may moi hoac muon lam lai): xoa PDB cu -> setup -> bang -> du lieu -> bao mat ung dung -> kiem tra.
-- Copy toan bo thu muc db vao /tmp/laptop-db, roi chay:
-- sqlplus /nolog @/tmp/laptop-db/00_CHAY_KHOI_TAO_TOAN_BO.sql
-- (Dung ung dung Spring Boot truoc)
-- ============================================================
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
CONNECT / AS SYSDBA
WHENEVER SQLERROR EXIT SQL.SQLCODE
@@/tmp/laptop-db/scripts/kiem_tra_bang_ma.sql
PROMPT === XOA PDB LAPTOP CU ===
@@/tmp/laptop-db/01_khoi_tao/01_setup_moi_truong/00_xoa_pdb_laptop.sql
PROMPT === TAO MOI PDB VA MOI TRUONG ===
@@/tmp/laptop-db/01_khoi_tao/01_setup_moi_truong/00_chay_setup.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/00_chay_tao_bang.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/00_chay_du_lieu.sql
@@/tmp/laptop-db/01_khoi_tao/04_bao_mat_ung_dung/00_chay_bao_mat.sql
@@/tmp/laptop-db/01_khoi_tao/05_kiem_tra_sau_khoi_tao.sql
PROMPT === DA CHAY XONG TOAN BO KHOI TAO ===
