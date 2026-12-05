package com.lapstore.chat.repo;

import java.util.List;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import com.lapstore.chat.domain.ChatSession;

public interface ChatSessionRepository extends JpaRepository<ChatSession, Long> {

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
