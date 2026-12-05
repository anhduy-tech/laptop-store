-- Khóa ngoại của các bảng module F (Chat và AI). Chạy SAU KHI đã tạo đủ bảng.
SET DEFINE OFF
SET SQLBLANKLINES ON
ALTER TABLE chat_session ADD CONSTRAINT fk_chat_session_customer_id FOREIGN KEY (customer_id) REFERENCES customer (id);

ALTER TABLE chat_session ADD CONSTRAINT fk_chat_session_assigned_staff_id FOREIGN KEY (assigned_staff_id) REFERENCES app_user (id);

ALTER TABLE chat_message ADD CONSTRAINT fk_chat_message_session_id FOREIGN KEY (session_id) REFERENCES chat_session (id);

ALTER TABLE chat_message ADD CONSTRAINT fk_chat_message_sender_id FOREIGN KEY (sender_id) REFERENCES app_user (id);

ALTER TABLE consultation_request ADD CONSTRAINT fk_consultation_request_product_id FOREIGN KEY (product_id) REFERENCES product (id);

ALTER TABLE consultation_request ADD CONSTRAINT fk_consultation_request_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE consultation_request ADD CONSTRAINT fk_consultation_request_assigned_to FOREIGN KEY (assigned_to) REFERENCES app_user (id);

ALTER TABLE consultation_request ADD CONSTRAINT fk_consultation_request_chat_session_id FOREIGN KEY (chat_session_id) REFERENCES chat_session (id);

ALTER TABLE ai_tool_call_log ADD CONSTRAINT fk_ai_tool_call_log_chat_session_id FOREIGN KEY (chat_session_id) REFERENCES chat_session (id);

ALTER TABLE ai_tool_call_log ADD CONSTRAINT fk_ai_tool_call_log_message_id FOREIGN KEY (message_id) REFERENCES chat_message (id);
