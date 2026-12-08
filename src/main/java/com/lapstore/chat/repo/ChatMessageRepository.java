package com.lapstore.chat.repo;

import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Pageable;

import org.springframework.data.jpa.repository.JpaRepository;

import com.lapstore.chat.domain.ChatMessage;

public interface ChatMessageRepository extends JpaRepository<ChatMessage, Long> {

    List<ChatMessage> findBySession_IdOrderBySentAtAscIdAsc(Long sessionId);

    Optional<ChatMessage> findFirstBySession_IdOrderBySentAtDescIdDesc(Long sessionId);

    List<ChatMessage> findBySession_IdOrderByIdDesc(Long sessionId, Pageable page);
    Optional<ChatMessage> findFirstBySession_IdAndSenderTypeOrderByIdDesc(Long sessionId, String senderType);
    long countBySession_IdAndSenderType(Long sessionId, String senderType);
}
