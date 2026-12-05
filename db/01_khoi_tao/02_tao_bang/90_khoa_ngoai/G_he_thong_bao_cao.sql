-- Khóa ngoại của các bảng module G (Hệ thống và báo cáo). Chạy SAU KHI đã tạo đủ bảng.
SET DEFINE OFF
SET SQLBLANKLINES ON
ALTER TABLE daily_sales_summary ADD CONSTRAINT fk_daily_sales_summary_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE daily_variant_sales ADD CONSTRAINT fk_daily_variant_sales_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE daily_variant_sales ADD CONSTRAINT fk_daily_variant_sales_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE audit_log ADD CONSTRAINT fk_audit_log_user_id FOREIGN KEY (user_id) REFERENCES app_user (id);

ALTER TABLE system_setting ADD CONSTRAINT fk_system_setting_updated_by FOREIGN KEY (updated_by) REFERENCES app_user (id);

ALTER TABLE user_notification ADD CONSTRAINT fk_user_notification_user_id FOREIGN KEY (user_id) REFERENCES app_user (id);

ALTER TABLE data_transfer_job ADD CONSTRAINT fk_data_transfer_job_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE data_transfer_job ADD CONSTRAINT fk_data_transfer_job_created_by FOREIGN KEY (created_by) REFERENCES app_user (id);

ALTER TABLE data_transfer_job_row ADD CONSTRAINT fk_data_transfer_job_row_job_id FOREIGN KEY (job_id) REFERENCES data_transfer_job (id);
