-- Chỉ mục (index) của các bảng module F (Chat và AI).
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE INDEX ix_chat_session_customer_id ON chat_session (customer_id);
CREATE INDEX ix_chat_session_assigned_staff_id ON chat_session (assigned_staff_id);
CREATE INDEX ix_chat_message_session_id_sent_at ON chat_message (session_id, sent_at);
CREATE INDEX ix_chat_message_sender_id ON chat_message (sender_id);
CREATE INDEX ix_consultation_request_product_id ON consultation_request (product_id);
CREATE INDEX ix_consultation_request_variant_id ON consultation_request (variant_id);
CREATE INDEX ix_consultation_request_assigned_to ON consultation_request (assigned_to);
CREATE INDEX ix_consultation_request_chat_session_id ON consultation_request (chat_session_id);
CREATE INDEX ix_ai_tool_call_log_chat_session_id ON ai_tool_call_log (chat_session_id);
CREATE INDEX ix_ai_tool_call_log_message_id ON ai_tool_call_log (message_id);
