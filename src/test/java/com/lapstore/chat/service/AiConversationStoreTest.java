package com.lapstore.chat.service;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.Mockito.*;
import com.lapstore.chat.ai.AiTestConfig;
import com.lapstore.chat.domain.ChatMessage;
import com.lapstore.chat.domain.ChatSession;
import com.lapstore.chat.repo.AiToolCallLogRepository;
import com.lapstore.chat.repo.ChatMessageRepository;
import com.lapstore.chat.repo.ChatSessionRepository;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

class AiConversationStoreTest {
    private final ChatSessionRepository sessions = mock(ChatSessionRepository.class);
    private final ChatMessageRepository messages = mock(ChatMessageRepository.class);
    private final ChatTranscript transcript = mock(ChatTranscript.class);
    private final AiConversationStore store = new AiConversationStore(sessions, messages,
            mock(AiToolCallLogRepository.class), transcript, AiTestConfig.configured());

    @Test void lateReplyCannotWriteAfterHandoffOrClosure() {
        ChatSession s = new ChatSession(); s.setChatType("HUMAN"); s.setStatus("OPEN");
        when(sessions.lockById(1L)).thenReturn(Optional.of(s));
        assertThat(store.complete(1, 2, "late answer")).isFalse();
        s.setChatType("AI"); s.setStatus("CLOSED");
        assertThat(store.complete(1, 2, "late answer")).isFalse();
        verifyNoInteractions(transcript);
    }

    @Test void onlyCurrentGuestTurnCanComplete() {
        ChatSession s = new ChatSession(); ReflectionTestUtils.setField(s, "id", 1L);
        s.setChatType("AI"); s.setStatus("WAITING");
        ChatMessage m = new ChatMessage(); ReflectionTestUtils.setField(m, "id", 3L);
        when(sessions.lockById(1L)).thenReturn(Optional.of(s));
        when(messages.findFirstBySession_IdAndSenderTypeOrderByIdDesc(1L, "GUEST")).thenReturn(Optional.of(m));
        assertThat(store.complete(1, 2, "stale")).isFalse();
        assertThat(store.complete(1, 3, "current")).isTrue();
        assertThat(s.getStatus()).isEqualTo("OPEN");
        verify(transcript).append(s, "AI", "current"); verify(transcript).state(s);
    }

    @Test void redactsContactInformationButPreservesBudgetsAndSpecs() {
        String text = AiConversationStore.redact("Email a@example.com, SĐT 0912345678. Giá 20000000, RAM 16GB, SSD 512GB.");
        assertThat(text).doesNotContain("a@example.com", "0912345678").contains("20000000", "16GB", "512GB");
    }
}
