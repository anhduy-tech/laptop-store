-- Chỉ mục (index) của các bảng module G (Hệ thống và báo cáo).
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE INDEX ix_daily_sales_summary_branch_id ON daily_sales_summary (branch_id);
CREATE INDEX ix_daily_variant_sales_variant_id ON daily_variant_sales (variant_id);
CREATE INDEX ix_daily_variant_sales_branch_id ON daily_variant_sales (branch_id);
CREATE INDEX ix_audit_log_user_id ON audit_log (user_id);
CREATE INDEX ix_system_setting_updated_by ON system_setting (updated_by);
CREATE INDEX ix_user_notification_user_id ON user_notification (user_id);
CREATE INDEX ix_data_transfer_job_branch_id ON data_transfer_job (branch_id);
CREATE INDEX ix_data_transfer_job_created_by ON data_transfer_job (created_by);
CREATE INDEX ix_data_transfer_job_row_job_id ON data_transfer_job_row (job_id);
