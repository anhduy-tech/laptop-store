-- Module E - Nhân sự và phân quyền | TRUY VAN JOIN (nhieu bang) | De thi muc 3
-- Chay bang LAPSTORE (hoac user co quyen doc). Moi cau co PAUSE de chuyen slide / chup anh.
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
COL name FORMAT A30
COL san_pham FORMAT A34
COL thuong_hieu FORMAT A14
COL chi_nhanh FORMAT A22
COL full_name FORMAT A22
COL customer_name FORMAT A22
COL description FORMAT A30
COL variant_name FORMAT A36
COL sku FORMAT A24
COL email FORMAT A28
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP

PROMPT
PROMPT === E.J1. Nhan vien va vai tro ===
SELECT u.username, u.full_name, r.code AS vai_tro
FROM app_user u
JOIN user_role ur ON ur.user_id = u.id
JOIN role r ON r.id = ur.role_id
ORDER BY u.username;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === E.J2. So quyen cua tung vai tro ===
SELECT r.code, COUNT(rp.permission_id) AS so_quyen
FROM role r
LEFT JOIN role_permission rp ON rp.role_id = r.id
GROUP BY r.code
ORDER BY so_quyen DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === E.J3. Phan ca: nhan vien, ca, chi nhanh ===
SELECT a.work_date, u.username, t.name AS ca, b.name AS chi_nhanh, a.status
FROM shift_assignment a
JOIN app_user u ON u.id = a.staff_id
JOIN shift_template t ON t.id = a.shift_template_id
JOIN branch b ON b.id = a.branch_id
ORDER BY a.work_date, u.username
FETCH FIRST 15 ROWS ONLY;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === E.J4. Cham cong: gio vao ra va so phut di muon ===
SELECT u.username, a.work_date, c.check_in, c.check_out, c.late_minutes
FROM attendance c
JOIN shift_assignment a ON a.id = c.assignment_id
JOIN app_user u ON u.id = a.staff_id
ORDER BY a.work_date, u.username;
PAUSE >> Enter de sang cau tiep theo <<

