-- Chạy bằng user LAPSTORE. Tạo toàn bộ bảng theo module, sau đó khóa ngoại và chỉ mục.
-- Cách chạy (trong container): sqlplus /nolog @/tmp/laptop-db/01_khoi_tao/02_tao_bang/00_chay_tao_bang.sql
SET ECHO ON
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP

PROMPT === Module A ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/brand.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/color.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/category.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/product.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/product_variant.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/product_image.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/attribute_group.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/attribute_definition.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/attribute_option.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/product_attribute_value.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/variant_attribute_value.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/price_history.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/product_group.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/A_danh_muc/product_group_item.sql
PROMPT === Module B ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/branch.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/supplier.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/goods_receipt.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/goods_receipt_item.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/serial_item.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/serial_status_history.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/inventory_balance.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/stock_hold.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/stock_transfer.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/stock_transfer_item.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/stocktake.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/B_kho/stocktake_item.sql
PROMPT === Module C ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/customer.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/customer_address.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/cart.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/cart_item.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/customer_order.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/order_item.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/order_status_history.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/campaign.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/campaign_scope.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/voucher.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/voucher_customer.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/voucher_redemption.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/order_discount_line.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/payment.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/refund.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/delivery.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/C_ban_hang/invoice.sql
PROMPT === Module D ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/D_hau_mai/return_request.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/D_hau_mai/return_request_item.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/D_hau_mai/warranty_claim.sql
PROMPT === Module E ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/app_user.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/role.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/permission.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/role_permission.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/user_role.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/shift_template.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/shift_assignment.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/attendance.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/leave_request.sql
PROMPT === Module F ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/F_chat_ai/chat_session.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/F_chat_ai/chat_message.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/F_chat_ai/consultation_request.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/F_chat_ai/ai_tool_call_log.sql
PROMPT === Module G ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/daily_sales_summary.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/daily_variant_sales.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/audit_log.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/notification_log.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/system_setting.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/otp_verification.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/user_notification.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/data_transfer_job.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/G_he_thong_bao_cao/data_transfer_job_row.sql
PROMPT === Module E ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/E_nhan_su_phan_quyen/shift_handover.sql
PROMPT === Khóa ngoại ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/90_khoa_ngoai/A_danh_muc.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/90_khoa_ngoai/B_kho.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/90_khoa_ngoai/C_ban_hang.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/90_khoa_ngoai/D_hau_mai.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/90_khoa_ngoai/E_nhan_su_phan_quyen.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/90_khoa_ngoai/F_chat_ai.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/90_khoa_ngoai/G_he_thong_bao_cao.sql
PROMPT === Chỉ mục ===
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/91_chi_muc/A_danh_muc.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/91_chi_muc/B_kho.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/91_chi_muc/C_ban_hang.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/91_chi_muc/D_hau_mai.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/91_chi_muc/E_nhan_su_phan_quyen.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/91_chi_muc/F_chat_ai.sql
@@/tmp/laptop-db/01_khoi_tao/02_tao_bang/91_chi_muc/G_he_thong_bao_cao.sql
PROMPT Đã tạo xong cấu trúc.
SELECT COUNT(*) AS so_bang FROM user_tables;
