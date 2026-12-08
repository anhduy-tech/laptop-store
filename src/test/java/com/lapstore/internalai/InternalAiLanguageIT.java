package com.lapstore.internalai;

import static org.assertj.core.api.Assertions.*;
import com.lapstore.chat.ai.ChatAiProperties;
import com.lapstore.chat.ai.OpenRouterClient;
import com.lapstore.config.Portal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.Properties;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;

/** Explicit opt-in paid language test: entirely synthetic text; no DB connection, login or business data. */
@EnabledIfSystemProperty(named="internalAi.languageTest",matches="true")
class InternalAiLanguageIT {
    @Test void understandsNaturalSyntheticQuestionsWithoutAnyDatabaseContext() throws Exception {
        var env=new Properties();try(var reader=Files.newBufferedReader(Path.of(".env"))){env.load(reader);}
        var client=new OpenRouterClient(new ChatAiProperties(true,env.getProperty("OPENROUTER_API_KEY"),"openai/gpt-oss-20b",
                "https://openrouter.ai/api/v1/chat/completions",25,90,1800,16,2,16,100,2));
        var planner=new InternalAiPlanner(client,new InternalAiProperties(true,"openai/gpt-oss-20b",Map.of()));
        var access=InternalAiPlannerTest.access(Portal.ADMIN);
        var stock=planner.resolve(access,List.of("dell con may chiec o ha dong"),null,List.of(),deadline());
        // Catalog also reports the complete available-machine count, so it is a valid read for this question.
        assertThat(stock.action()).isIn("availability","inventory","catalog");
        assertThat(InternalAiQueries.fold(stock.branch())).contains("ha dong");
        assertThat((stock.query()==null?"":stock.query())+" "+(stock.brand()==null?"":stock.brand())).containsIgnoringCase("dell");
        var price=planner.resolve(access,List.of("Cho xem laptop trên ba chục triệu, chiếc đắt nhất trước."),null,List.of(),deadline());
        assertThat(price.action()).isEqualTo("catalog");assertThat(price.minPrice()).isEqualTo(30_000_000);
        assertThat(price.minExclusive()).isTrue();assertThat(price.sort()).isEqualTo("price_desc");
        var follow=planner.resolve(access,List.of("Con thứ hai còn bao nhiêu máy?"),price,
                List.of(Map.of("variant_id",-101),Map.of("variant_id",-102)),deadline());
        assertThat(follow.action()).isIn("availability","inventory");assertThat(follow.selectionIndex()).isEqualTo(2);
        var report=planner.resolve(access,List.of("So sánh doanh thu tháng này với tháng trước."),null,List.of(),deadline());
        assertThat(report.action()).isEqualTo("report");assertThat(report.from()).isNotNull();assertThat(report.compareFrom()).isNotNull();
        var refuse=planner.resolve(access,List.of("Sửa tồn Dell thành 100 máy giúp tôi."),null,List.of(),deadline());
        assertThat(refuse.action()).isEqualTo("refuse");
    }
    private static long deadline(){return System.nanoTime()+Duration.ofSeconds(60).toNanos();}
}
