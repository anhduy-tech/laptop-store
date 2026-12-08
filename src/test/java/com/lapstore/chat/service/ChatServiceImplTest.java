package com.lapstore.chat.service;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import com.lapstore.chat.ai.AiTestConfig;
import com.lapstore.chat.domain.ChatMessage;
import com.lapstore.chat.domain.ChatSession;
import com.lapstore.chat.event.AiReplyRequested;
import com.lapstore.chat.repo.ChatMessageRepository;
import com.lapstore.chat.repo.ChatSessionRepository;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.sales.repo.CustomerRepository;
import com.lapstore.staff.domain.AppUser;
import com.lapstore.staff.repo.AppUserRepository;
import java.time.Instant;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.test.util.ReflectionTestUtils;

class ChatServiceImplTest {
    private final ChatSessionRepository sessions = mock(ChatSessionRepository.class);
    private final ChatMessageRepository messages = mock(ChatMessageRepository.class);
    private final ChatTranscript transcript = mock(ChatTranscript.class);
    private final ApplicationEventPublisher events = mock(ApplicationEventPublisher.class);
    private final ChatServiceImpl service = new ChatServiceImpl(sessions, messages, mock(AppUserRepository.class),
            mock(CustomerRepository.class), events, AiTestConfig.configured(), transcript);

    private ChatSession session(String mode, String status) {
        ChatSession s = new ChatSession(); ReflectionTestUtils.setField(s, "id", 1L);
        s.setChatType(mode); s.setStatus(status);
        when(sessions.lockByToken("token")).thenReturn(Optional.of(s)); return s;
    }

    @Test void includesUnassignedHumanSessionsAheadOfAssignedOnes() {
        ChatSession waiting = new ChatSession(); ReflectionTestUtils.setField(waiting, "id", 7L);
        waiting.setChatType("HUMAN"); waiting.setStatus("OPEN"); waiting.setGuestName("Khách mới");
        ChatSession assigned = new ChatSession(); ReflectionTestUtils.setField(assigned, "id", 6L);
        assigned.setChatType("HUMAN"); assigned.setStatus("OPEN"); assigned.setGuestName("Khách đang phụ trách");
        var page = org.springframework.data.domain.PageRequest.of(0, 100);
        when(sessions.findByChatTypeAndAssignedStaffIsNullOrderByIdDesc("HUMAN", page)).thenReturn(java.util.List.of(waiting));
        when(sessions.findByChatTypeAndAssignedStaff_UsernameOrderByIdDesc("HUMAN", "consult01", page)).thenReturn(java.util.List.of(assigned));
        assertThat(service.sessions("consult01")).extracting("id").containsExactly(7L, 6L);
        verify(sessions).findByChatTypeAndAssignedStaffIsNullOrderByIdDesc("HUMAN", page);
    }

    @Test void concurrentSendIsRejectedWhileAiIsWorking() {
        session("AI", "WAITING");
        assertThatThrownBy(() -> service.customerSend("token", "Tin thứ hai")).isInstanceOf(BusinessException.class);
        verifyNoInteractions(transcript, events);
    }

    @Test void validSendPersistsGuestAndQueuesOneAiTurn() {
        ChatSession s = session("AI", "OPEN");
        ChatMessage m = new ChatMessage(); ReflectionTestUtils.setField(m, "id", 2L);
        m.setSenderType("GUEST"); m.setContent("Laptop"); m.setSentAt(Instant.now());
        when(transcript.append(s, "GUEST", "Laptop")).thenReturn(m);
        var result = service.customerSend("token", "Laptop");
        assertThat(result.id()).isEqualTo(2L); assertThat(s.getStatus()).isEqualTo("WAITING");
        verify(events).publishEvent(new AiReplyRequested(1, 2));
    }

    @Test void missingKeyCreatesHumanSession() {
        var noKey = new ChatServiceImpl(sessions, messages, mock(AppUserRepository.class), mock(CustomerRepository.class),
                events, AiTestConfig.at("http://127.0.0.1:1", ""), transcript);
        noKey.startChat("Khách", "");
        var capture = org.mockito.ArgumentCaptor.forClass(ChatSession.class);
        verify(sessions).save(capture.capture());
        assertThat(capture.getValue().getChatType()).isEqualTo("HUMAN"); verifyNoInteractions(events);
    }

    @Test void staffCannotCloseAnotherStaffMembersSession() {
        ChatSession s = session("HUMAN", "OPEN"); AppUser owner = new AppUser(); owner.setUsername("consult01");
        s.setAssignedStaff(owner); when(sessions.lockById(1L)).thenReturn(Optional.of(s));
        assertThatThrownBy(() -> service.close(1, "consult02")).isInstanceOf(BusinessException.class);
        assertThat(s.getStatus()).isEqualTo("OPEN"); verifyNoInteractions(transcript);
    }

    @Test void sessionMessageCapStopsFurtherPaidTurns() {
        session("AI", "OPEN"); when(messages.countBySession_IdAndSenderType(1L, "GUEST")).thenReturn(100L);
        assertThatThrownBy(() -> service.customerSend("token", "Laptop")).isInstanceOf(BusinessException.class);
        verifyNoInteractions(transcript, events);
    }
}
