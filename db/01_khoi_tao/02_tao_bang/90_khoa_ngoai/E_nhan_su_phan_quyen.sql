-- Khóa ngoại của các bảng module E (Nhân sự và phân quyền). Chạy SAU KHI đã tạo đủ bảng.
SET DEFINE OFF
SET SQLBLANKLINES ON
ALTER TABLE app_user ADD CONSTRAINT fk_app_user_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE role_permission ADD CONSTRAINT fk_role_permission_role_id FOREIGN KEY (role_id) REFERENCES role (id);

ALTER TABLE role_permission ADD CONSTRAINT fk_role_permission_permission_id FOREIGN KEY (permission_id) REFERENCES permission (id);

ALTER TABLE user_role ADD CONSTRAINT fk_user_role_user_id FOREIGN KEY (user_id) REFERENCES app_user (id);

ALTER TABLE user_role ADD CONSTRAINT fk_user_role_role_id FOREIGN KEY (role_id) REFERENCES role (id);

ALTER TABLE user_role ADD CONSTRAINT fk_user_role_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE user_role ADD CONSTRAINT fk_user_role_granted_by FOREIGN KEY (granted_by) REFERENCES app_user (id);

ALTER TABLE shift_template ADD CONSTRAINT fk_shift_template_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE shift_assignment ADD CONSTRAINT fk_shift_assignment_staff_id FOREIGN KEY (staff_id) REFERENCES app_user (id);

ALTER TABLE shift_assignment ADD CONSTRAINT fk_shift_assignment_shift_template_id FOREIGN KEY (shift_template_id) REFERENCES shift_template (id);

ALTER TABLE shift_assignment ADD CONSTRAINT fk_shift_assignment_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE shift_assignment ADD CONSTRAINT fk_shift_assignment_assigned_by FOREIGN KEY (assigned_by) REFERENCES app_user (id);

ALTER TABLE attendance ADD CONSTRAINT fk_attendance_assignment_id FOREIGN KEY (assignment_id) REFERENCES shift_assignment (id);

ALTER TABLE attendance ADD CONSTRAINT fk_attendance_adjusted_by FOREIGN KEY (adjusted_by) REFERENCES app_user (id);

ALTER TABLE leave_request ADD CONSTRAINT fk_leave_request_staff_id FOREIGN KEY (staff_id) REFERENCES app_user (id);

ALTER TABLE leave_request ADD CONSTRAINT fk_leave_request_shift_assignment_id FOREIGN KEY (shift_assignment_id) REFERENCES shift_assignment (id);

ALTER TABLE leave_request ADD CONSTRAINT fk_leave_request_approved_by FOREIGN KEY (approved_by) REFERENCES app_user (id);

ALTER TABLE shift_handover ADD CONSTRAINT fk_shift_handover_assignment
  FOREIGN KEY (assignment_id) REFERENCES shift_assignment (id);

ALTER TABLE shift_handover ADD CONSTRAINT fk_shift_handover_receiver
  FOREIGN KEY (receiver_id) REFERENCES app_user (id);

ALTER TABLE shift_handover ADD CONSTRAINT fk_shift_handover_confirmed_by
  FOREIGN KEY (confirmed_by) REFERENCES app_user (id);
