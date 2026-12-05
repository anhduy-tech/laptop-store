-- Chay SAU KHI da tao bang va nap du lieu.
-- Dung: sqlplus /nolog @/tmp/laptop-db/01_khoi_tao/04_bao_mat_ung_dung/00_chay_bao_mat.sql
WHENEVER SQLERROR EXIT SQL.SQLCODE
@@/tmp/laptop-db/01_khoi_tao/04_bao_mat_ung_dung/01_tao_profile_role_user.sql
@@/tmp/laptop-db/01_khoi_tao/04_bao_mat_ung_dung/02_cap_quyen_theo_vai_tro.sql
PROMPT === XONG BAO MAT UNG DUNG ===
