package com.lapstore.chat.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.Test;
import org.springframework.data.domain.PageRequest;
import org.springframework.test.util.ReflectionTestUtils;

import com.lapstore.chat.domain.ChatSession;
import com.lapstore.chat.repo.ChatMessageRepository;
import com.lapstore.chat.repo.ChatSessionRepository;
import com.lapstore.sales.repo.CustomerRepository;
import com.lapstore.staff.repo.AppUserRepository;

class ChatServiceImplTest {
    private final ChatSessionRepository sessions = mock(ChatSessionRepository.class);
    private final ChatMessageRepository messages = mock(ChatMessageRepository.class);
    private final ChatServiceImpl service = new ChatServiceImpl(sessions, messages, mock(AppUserRepository.class),
            mock(CustomerRepository.class), mock(org.springframework.context.ApplicationEventPublisher.class));

    @Test
    void includesUnassignedHumanSessionsAheadOfAssignedOnes() {
        ChatSession waiting = new ChatSession();
        ReflectionTestUtils.setField(waiting, "id", 7L);
        waiting.setChatType("HUMAN");
        waiting.setStatus("OPEN");
        waiting.setGuestName("Khách mới");
        ChatSession assigned = new ChatSession();
        ReflectionTestUtils.setField(assigned, "id", 6L);
        assigned.setChatType("HUMAN");
        assigned.setStatus("OPEN");
        assigned.setGuestName("Khách đang phụ trách");

        when(sessions.findByChatTypeAndAssignedStaffIsNullOrderByIdDesc("HUMAN", PageRequest.of(0, 100)))
                .thenReturn(List.of(waiting));
        when(sessions.findByChatTypeAndAssignedStaff_UsernameOrderByIdDesc(
                "HUMAN", "consult01", PageRequest.of(0, 100))).thenReturn(List.of(assigned));
        when(messages.findFirstBySession_IdOrderBySentAtDescIdDesc(7L)).thenReturn(Optional.empty());
        when(messages.findFirstBySession_IdOrderBySentAtDescIdDesc(6L)).thenReturn(Optional.empty());

        var result = service.sessions("consult01");

        assertThat(result).extracting("id").containsExactly(7L, 6L);
        verify(sessions).findByChatTypeAndAssignedStaffIsNullOrderByIdDesc("HUMAN", PageRequest.of(0, 100));
    }
}
