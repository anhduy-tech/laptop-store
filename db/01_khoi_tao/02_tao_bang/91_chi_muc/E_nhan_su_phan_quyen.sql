-- Chỉ mục (index) của các bảng module E (Nhân sự và phân quyền).
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE INDEX ix_app_user_branch_id ON app_user (branch_id);
CREATE INDEX ix_role_permission_permission_id ON role_permission (permission_id);
CREATE INDEX ix_user_role_role_id ON user_role (role_id);
CREATE INDEX ix_user_role_branch_id ON user_role (branch_id);
CREATE INDEX ix_user_role_granted_by ON user_role (granted_by);
CREATE INDEX ix_shift_template_branch_id ON shift_template (branch_id);
CREATE INDEX ix_shift_assignment_shift_template_id ON shift_assignment (shift_template_id);
CREATE INDEX ix_shift_assignment_branch_id ON shift_assignment (branch_id);
CREATE INDEX ix_shift_assignment_assigned_by ON shift_assignment (assigned_by);
CREATE INDEX ix_attendance_adjusted_by ON attendance (adjusted_by);
CREATE INDEX ix_leave_request_staff_id ON leave_request (staff_id);
CREATE INDEX ix_leave_request_shift_assignment_id ON leave_request (shift_assignment_id);
CREATE INDEX ix_leave_request_approved_by ON leave_request (approved_by);
CREATE INDEX ix_shift_handover_receiver ON shift_handover (receiver_id, status);
