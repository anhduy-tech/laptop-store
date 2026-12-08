package com.lapstore.chat.repo;

import java.util.List;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.Optional;

import com.lapstore.chat.domain.ChatSession;

public interface ChatSessionRepository extends JpaRepository<ChatSession, Long> {
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from ChatSession s where s.id = :id")
    Optional<ChatSession> lockById(@Param("id") Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from ChatSession s where s.sessionToken = :token")
    Optional<ChatSession> lockByToken(@Param("token") String token);

    @Query("select s.id from ChatSession s where s.chatType = 'AI' and s.status = 'WAITING' and s.updatedAt < :before order by s.id")
    List<Long> findExpiredAiIds(@Param("before") Instant before, Pageable page);

    /** Hàng đợi phiên chat với nhân viên chưa được tiếp nhận. */
    @EntityGraph(attributePaths = { "customer", "assignedStaff" })
    List<ChatSession> findByChatTypeAndAssignedStaffIsNullOrderByIdDesc(String chatType, Pageable page);

    /** Phiên đã được tiếp nhận bởi nhân viên hiện tại. */
    @EntityGraph(attributePaths = { "customer", "assignedStaff" })
    List<ChatSession> findByChatTypeAndAssignedStaff_UsernameOrderByIdDesc(
            String chatType, String username, Pageable page);

    @EntityGraph(attributePaths = { "customer", "assignedStaff" })
    java.util.Optional<ChatSession> findWithCustomerById(Long id);

    java.util.Optional<ChatSession> findBySessionToken(String sessionToken);
}
