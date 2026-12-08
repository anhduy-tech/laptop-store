package com.lapstore.chat.repo;

import com.lapstore.chat.domain.AiToolCallLog;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AiToolCallLogRepository extends JpaRepository<AiToolCallLog, Long> {
    java.util.Optional<AiToolCallLog> findFirstByChatSession_IdAndToolNameOrderByIdDesc(Long sessionId, String toolName);
}
