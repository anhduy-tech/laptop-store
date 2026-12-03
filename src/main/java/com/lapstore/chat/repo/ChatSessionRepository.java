package com.lapstore.chat.repo;

import java.util.List;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.lapstore.chat.domain.ChatSession;

public interface ChatSessionRepository extends JpaRepository<ChatSession, Long> {

    /** Phiên của tôi hoặc chưa ai nhận (chỉ phiên chat với nhân viên), mới nhất trước. */
    @EntityGraph(attributePaths = { "customer", "assignedStaff" })
    @Query("""
            select s from ChatSession s
            where s.chatType = 'HUMAN'
              and (s.assignedStaff is null or s.assignedStaff.username = :username)
            order by s.id desc
            """)
    List<ChatSession> visibleTo(@Param("username") String username, Pageable page);

    @EntityGraph(attributePaths = { "customer", "assignedStaff" })
    java.util.Optional<ChatSession> findWithCustomerById(Long id);

    java.util.Optional<ChatSession> findBySessionToken(String sessionToken);
}
