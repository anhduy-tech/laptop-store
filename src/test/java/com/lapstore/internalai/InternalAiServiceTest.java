package com.lapstore.internalai;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import com.lapstore.chat.ai.ChatAiProperties;
import com.lapstore.config.Portal;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

class InternalAiServiceTest {
    final InternalAiPlanner planner=mock(InternalAiPlanner.class);
    final InternalAiQueries queries=mock(InternalAiQueries.class);
    final InternalAiDatabase database=mock(InternalAiDatabase.class);
    final InternalAiAccess admin=InternalAiPlannerTest.access(Portal.ADMIN);
    final InternalAiService service=new InternalAiService(planner,queries,new InternalAiProperties(true,"model",Map.of()),
            new ChatAiProperties(true,"test-key","model","http://localhost",25,90,1800,16,2,16,100,2),database);
    @AfterEach void close(){service.close();}
    @Test void isolatesSessionsUsersAndPortalsAndDiscardsOnLogout() {
        var snapshot=service.start("login-a",admin);
        assertThatThrownBy(()->service.state("login-b",admin,snapshot.id())).isInstanceOf(org.springframework.security.access.AccessDeniedException.class);
        assertThatThrownBy(()->service.state("login-a",InternalAiPlannerTest.access(Portal.CONSULT),snapshot.id())).isInstanceOf(org.springframework.security.access.AccessDeniedException.class);
        service.discardSession("login-a");
        assertThatThrownBy(()->service.state("login-a",admin,snapshot.id())).isInstanceOf(org.springframework.web.server.ResponseStatusException.class);
    }
    @Test void expiresIdleConversationsWithoutPersistingAnything() {
        var c=service.start("login-a",admin);
        @SuppressWarnings("unchecked") var memory=(Map<String,Object>)org.springframework.test.util.ReflectionTestUtils.getField(service,"conversations");
        org.springframework.test.util.ReflectionTestUtils.setField(memory.get(c.id()),"touched",0L);
        service.sweep();
        assertThatThrownBy(()->service.state("login-a",admin,c.id())).isInstanceOf(org.springframework.web.server.ResponseStatusException.class);
        verifyNoInteractions(queries,database);
    }
    @Test void deduplicatesRetriesAndPreventsConcurrentSends() throws Exception {
        when(database.configured(any())).thenReturn(true);
        var entered=new CountDownLatch(1);var release=new CountDownLatch(1);
        when(planner.resolve(any(),anyList(),any(),anyList(),anyLong())).thenAnswer(invocation->{
            entered.countDown();release.await(3,TimeUnit.SECONDS);
            return InternalAiPlannerTest.planner().decode("{\"action\":\"advice\",\"message\":\"Tồn có thể bán bằng tồn thực tế trừ lượng giữ chỗ.\"}");
        });
        var c=service.start("login-a",admin);
        service.send("login-a",admin,c.id(),"request-0001","Tồn có thể bán là gì?");
        assertThat(entered.await(2,TimeUnit.SECONDS)).isTrue();
        assertThat(service.send("login-a",admin,c.id(),"request-0001","Tồn có thể bán là gì?").messages()).hasSize(1);
        assertThatThrownBy(()->service.send("login-a",admin,c.id(),"request-0002","Câu hỏi khác")).isInstanceOf(org.springframework.web.server.ResponseStatusException.class);
        release.countDown();waitForReply(c.id());
        assertThat(service.state("login-a",admin,c.id()).messages()).hasSize(2);
        verifyNoInteractions(queries);
    }
    @Test void deniedPlanNeverReachesDatabaseTool() throws Exception {
        when(database.configured(any())).thenReturn(true);
        when(planner.resolve(any(),anyList(),any(),anyList(),anyLong())).thenReturn(InternalAiOracleRequest.report());
        var consult=InternalAiPlannerTest.access(Portal.CONSULT);
        var c=service.start("login-c",consult);
        service.send("login-c",consult,c.id(),"request-0001","Xem doanh thu");
        long end=System.nanoTime()+Duration.ofSeconds(3).toNanos();
        while(service.state("login-c",consult,c.id()).status().equals("WAITING")&&System.nanoTime()<end)Thread.sleep(10);
        assertThat(service.state("login-c",consult,c.id()).messages().getLast().content()).contains("không có quyền");
        verifyNoInteractions(queries);
    }
    @Test void closingPendingConversationSuppressesLateResult() throws Exception {
        when(database.configured(any())).thenReturn(true);
        var entered=new CountDownLatch(1);var release=new CountDownLatch(1);
        when(planner.resolve(any(),anyList(),any(),anyList(),anyLong())).thenAnswer(invocation->{entered.countDown();release.await(2,TimeUnit.SECONDS);return InternalAiOracleRequest.report();});
        var c=service.start("login-a",admin);
        service.send("login-a",admin,c.id(),"request-0001","Doanh thu hôm nay");
        assertThat(entered.await(2,TimeUnit.SECONDS)).isTrue();service.end("login-a",admin,c.id());release.countDown();
        service.close();
        verifyNoInteractions(queries);
        assertThatThrownBy(()->service.state("login-a",admin,c.id())).isInstanceOf(org.springframework.web.server.ResponseStatusException.class);
    }
    private void waitForReply(String id) throws Exception {
        long end=System.nanoTime()+Duration.ofSeconds(3).toNanos();
        while(service.state("login-a",admin,id).status().equals("WAITING")&&System.nanoTime()<end)Thread.sleep(10);
        assertThat(service.state("login-a",admin,id).status()).isEqualTo("OPEN");
    }
    private static final class InternalAiOracleRequest {
        static InternalAiPlanner.Request report(){return InternalAiPlannerTest.planner().decode("{\"action\":\"report\"}");}
    }
}
