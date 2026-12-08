package com.lapstore.internalai;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import com.lapstore.chat.ai.AdvisorModel;
import com.lapstore.config.Portal;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.junit.jupiter.api.Test;

class InternalAiPlannerTest {
    static InternalAiPlanner planner() {return new InternalAiPlanner(mock(AdvisorModel.class),new InternalAiProperties(true,"openai/gpt-oss-20b",Map.of()));}
    static InternalAiPlanner.Request request(String fields) {return planner().decode("{\"action\":\"catalog\","+fields+"}");}
    static InternalAiAccess access(Portal p) {
        return new InternalAiAccess("tester",p,Set.of("PORTAL_SALES","PORTAL_CONSULT","PORTAL_WAREHOUSE","ORDER_FULFILL","ADMIN_ACCESS"));
    }
    @Test void validatesTypedBoundsAndPeriods() {
        assertThatThrownBy(()->request("\"minPrice\":\"30000000\"" )).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(()->request("\"minPrice\":40000000,\"maxPrice\":30000000")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(()->request("\"from\":\"2026-12-01\",\"to\":\"2026-11-01\"")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(()->request("\"from\":\"2020-01-01\",\"to\":\"2026-12-01\"")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(()->request("\"selectionIndex\":0")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(()->request("\"inStock\":\"true\"")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(()->planner().decode("{\"action\":\"executeSql\"}")).isInstanceOf(IllegalArgumentException.class);
    }
    @Test void supportsExclusivePriceAndConfiguration() {
        var r=request("\"minPrice\":30000000,\"minExclusive\":true,\"ramGb\":32,\"storageGb\":1024");
        assertThat(InternalAiQueries.matchesPrice(30_000_000L,r)).isFalse();
        assertThat(InternalAiQueries.matchesPrice(30_000_001L,r)).isTrue();
        assertThat(InternalAiQueries.matchesPrice(null,r)).isFalse();
        assertThat(r.ramGb()).isEqualTo(32);
    }
    @Test void usesSeparateModelForcedToolAndLatestQuestionLast() {
        AdvisorModel model=mock(AdvisorModel.class);
        when(model.plan(anyList(),anyMap(),any(Duration.class),eq("openai/gpt-oss-20b")))
                .thenReturn(new AdvisorModel.Reply("",List.of(new AdvisorModel.ToolCall("1","resolveInternalRequest","{\"action\":\"availability\",\"branch\":\"Ha Dong\"}")),0,0));
        var planner=new InternalAiPlanner(model,new InternalAiProperties(true,"openai/gpt-oss-20b",Map.of()));
        var r=planner.resolve(access(Portal.CONSULT),List.of("Dell", "con thu hai con o Ha Dong khong"),null,
                List.of(Map.of("variant_id",123,"sku","PRIVATE_DB_SKU","customer_name","PRIVATE_CUSTOMER")),System.nanoTime()+Duration.ofSeconds(30).toNanos());
        assertThat(r.action()).isEqualTo("availability");
        verify(model).plan(argThat(messages->messages.getLast().get("content").equals("con thu hai con o Ha Dong khong")
                        && !messages.toString().contains("PRIVATE_DB_SKU") && !messages.toString().contains("PRIVATE_CUSTOMER")
                        && messages.toString().contains("position")),
                argThat(tool->((Map<?,?>)tool.get("function")).get("name").equals("resolveInternalRequest")),any(),eq("openai/gpt-oss-20b"));
    }
    @Test void permissionsAreBoundToCurrentPortal() {
        var consult=access(Portal.CONSULT);
        assertThatThrownBy(()->consult.require("report")).isInstanceOf(org.springframework.security.access.AccessDeniedException.class);
        assertThatThrownBy(()->consult.require("orders")).isInstanceOf(org.springframework.security.access.AccessDeniedException.class);
        assertThatThrownBy(()->access(Portal.SALES).require("inventory")).isInstanceOf(org.springframework.security.access.AccessDeniedException.class);
        assertThatCode(()->access(Portal.ADMIN).require("report")).doesNotThrowAnyException();
        assertThatCode(()->consult.require("availability")).doesNotThrowAnyException();
    }
}
