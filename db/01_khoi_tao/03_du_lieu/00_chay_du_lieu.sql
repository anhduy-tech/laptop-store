-- Chạy bằng user LAPSTORE. Nạp dữ liệu mẫu theo đúng thứ tự phụ thuộc khóa ngoại (số thứ tự đầu tên file).
-- Mỗi bảng dữ liệu nằm trong thư mục của module; runner này chạy chúng xen kẽ theo số thứ tự.
-- Cách chạy: sqlplus /nolog @/tmp/laptop-db/01_khoi_tao/03_du_lieu/00_chay_du_lieu.sql
SET ECHO OFF
SET DEFINE OFF
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
@@/tmp/laptop-db/scripts/kiem_tra_bang_ma.sql

@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/001_nap_role.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/002_nap_permission.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/003_nap_role_permission.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/004_nap_shift_template.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/005_nap_system_setting.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/006_nap_branch.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/007_nap_supplier.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/008_nap_brand.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/009_nap_color.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/010_nap_category.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/011_nap_product.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/012_nap_product_variant.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/013_nap_app_user.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/014_capnhat_app_user.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/015_nap_user_role.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/016_nap_price_history.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/017_nap_goods_receipt.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/018_nap_goods_receipt_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/019_nap_serial_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/020_nap_customer.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/021_nap_customer_order.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/022_nap_order_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/023_gan_serial_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/024_nap_serial_status_history.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/025_nap_order_status_history.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/026_nap_payment.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/027_nap_delivery.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/028_nap_stock_hold.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/029_nap_inventory_balance.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/030_capnhat_inventory_balance.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/031_nap_campaign.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/032_nap_campaign_scope.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/033_nap_voucher.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/034_nap_voucher_redemption.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/035_nap_order_discount_line.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/036_nap_shift_assignment.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/F_chat_ai/037_nap_chat_session.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/F_chat_ai/038_capnhat_chat_session.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/F_chat_ai/039_nap_chat_message.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/F_chat_ai/040_nap_consultation_request.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/D_hau_mai/041_nap_return_request.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/042_nap_daily_sales_summary.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/043_nap_daily_variant_sales.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/044_nap_permission.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/045_nap_role_permission.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/046_nap_permission.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/047_nap_role_permission.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/048_nap_permission.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/049_nap_role_permission.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/050_nap_branch.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/051_nap_supplier.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/052_nap_color.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/053_nap_role.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/054_nap_shift_template.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/055_nap_attribute_group.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/056_nap_attribute_definition.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/057_capnhat_attribute_definition.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/058_nap_attribute_option.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/059_nap_product_attribute_value.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/060_nap_variant_attribute_value.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/061_nap_product_group.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/062_nap_product_group_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/A_danh_muc/063_nap_product_image.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/064_nap_cart.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/065_nap_cart_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/066_nap_customer_address.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/F_chat_ai/067_nap_chat_session.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/F_chat_ai/068_nap_consultation_request.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/F_chat_ai/069_nap_ai_tool_call_log.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/070_nap_campaign.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/071_nap_campaign_scope.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/072_nap_voucher.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/073_nap_voucher_customer.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/074_nap_voucher_redemption.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/075_nap_order_discount_line.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/076_nap_delivery.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/077_nap_goods_receipt.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/078_nap_goods_receipt_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/079_nap_invoice.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/D_hau_mai/080_nap_return_request.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/D_hau_mai/081_nap_return_request_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/C_ban_hang/082_nap_refund.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/D_hau_mai/083_nap_warranty_claim.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/084_nap_stock_transfer.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/085_nap_stock_transfer_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/086_nap_stocktake.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/B_kho/087_nap_stocktake_item.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/088_nap_attendance.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/089_nap_shift_handover.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/E_nhan_su_phan_quyen/090_nap_leave_request.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/091_nap_data_transfer_job.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/092_nap_data_transfer_job_row.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/093_nap_audit_log.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/094_nap_notification_log.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/095_nap_user_notification.sql
@@/tmp/laptop-db/01_khoi_tao/03_du_lieu/G_he_thong_bao_cao/096_nap_otp_verification.sql
COMMIT;
PROMPT Đã nạp xong dữ liệu mẫu.
