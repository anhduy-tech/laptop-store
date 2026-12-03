package com.lapstore.web.shop;

import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.lapstore.chat.dto.ChatMessageView;
import com.lapstore.chat.service.ChatService;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.common.exception.NotFoundException;

/** Chat tư vấn phía khách (SH widget). Khách định danh bằng token UUID của phiên; nhận tin realtime qua /ws/chat. */
@RestController
@RequestMapping("/shop/chat")
class ChatController {
    private final ChatService chat;

    ChatController(ChatService chat) { this.chat = chat; }

    @PostMapping("/start")
    ResponseEntity<Map<String, String>> start(@RequestParam String name, @RequestParam(defaultValue = "") String phone) {
        try {
            return ResponseEntity.ok(Map.of("token", chat.startChat(name, phone)));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @GetMapping("/history")
    ResponseEntity<List<ChatMessageView>> history(@RequestParam String token) {
        try {
            return ResponseEntity.ok(chat.history(token));
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @PostMapping("/send")
    ResponseEntity<Map<String, String>> send(@RequestParam String token, @RequestParam String content) {
        try {
            ChatMessageView v = chat.customerSend(token, content);
            return ResponseEntity.ok(Map.of("time", v.time()));
        } catch (NotFoundException e) {
            return ResponseEntity.status(404).body(Map.of("message", "Phiên chat không còn tồn tại."));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }
}
