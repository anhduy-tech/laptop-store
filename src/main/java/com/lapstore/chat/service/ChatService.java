package com.lapstore.chat.service;

import java.util.List;

import com.lapstore.chat.dto.ChatMessageView;
import com.lapstore.chat.dto.ChatSessionRow;
import com.lapstore.chat.dto.ChatSessionView;

/** Tư vấn trực tuyến (CO-01, CO-02). Tin mới được đẩy realtime qua WebSocket (chat.ws.ChatSocketHub). */
public interface ChatService {
    List<ChatSessionRow> sessions(String username);

    /** @throws com.lapstore.common.exception.NotFoundException */
    ChatSessionView session(long sessionId);

    List<ChatMessageView> messages(long sessionId);

    void staffReply(long sessionId, String content, String username);

    void close(long sessionId, String username);

    // ---- phía khách (không cần đăng nhập, định danh bằng token phiên) ----

    /** Mở phiên chat HUMAN mới, trả token (UUID) để khách dùng cho các lần gọi sau. */
    String startChat(String name, String phone);

    /** @throws com.lapstore.common.exception.NotFoundException token không tồn tại */
    long sessionIdOf(String token);

    List<ChatMessageView> history(String token);

    /** Khách gửi tin; trả về tin đã lưu. @throws com.lapstore.common.exception.BusinessException phiên đã đóng, tin rỗng/quá dài */
    ChatMessageView customerSend(String token, String content);
}
