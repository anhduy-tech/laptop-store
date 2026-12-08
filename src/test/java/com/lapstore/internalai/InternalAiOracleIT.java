package com.lapstore.internalai;

import static org.assertj.core.api.Assertions.*;
import com.lapstore.config.Portal;
import com.lapstore.config.PortalDbProperties;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.Properties;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DataAccessException;

/** Explicit local Oracle integration suite; no paid model calls and no business writes. */
class InternalAiOracleIT {
    static InternalAiDatabase database;
    static InternalAiQueries queries;
    static Properties credentials;
    @BeforeAll static void init() throws Exception {
        Properties env=new Properties();try(var reader=Files.newBufferedReader(Path.of(".env"))){env.load(reader);}
        credentials=env;
        var pools=new EnumMap<Portal,InternalAiProperties.Credentials>(Portal.class);
        for(var p:List.of(Portal.SALES,Portal.CONSULT,Portal.WAREHOUSE,Portal.ADMIN))
            pools.put(p,new InternalAiProperties.Credentials("LAP_AI_"+p,env.getProperty("AI_DB_PWD_"+p)));
        var db=new PortalDbProperties();db.setUrl("jdbc:oracle:thin:@//localhost:1521/LAPTOP");
        database=new InternalAiDatabase(new InternalAiProperties(true,"openai/gpt-oss-20b",pools),db);
        queries=new InternalAiQueries(database);
    }
    @AfterAll static void close(){if(database!=null)database.close();}
    static InternalAiPlanner.Request r(String action,String fields){return InternalAiPlannerTest.planner().decode("{\"action\":\""+action+"\""+(fields.isEmpty()?"":","+fields)+"}");}
    @Test void allPoolsUseSelectOnlyIdentitiesAndRejectDmlEvenAgainstUpdatableViews() {
        for(var portal:List.of(Portal.SALES,Portal.CONSULT,Portal.WAREHOUSE,Portal.ADMIN)){
            var access=InternalAiPlannerTest.access(portal);
            database.read(access,jdbc->{
                assertThat(jdbc.queryForObject("SELECT SYS_CONTEXT('USERENV','SESSION_USER') FROM dual",Map.of(),String.class)).isEqualTo("LAP_AI_"+portal);
                assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM session_privs WHERE privilege<>'CREATE SESSION'",Map.of(),Long.class)).isZero();
                assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM session_roles",Map.of(),Long.class)).isZero();
                assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM user_tab_privs WHERE grantee=USER AND privilege<>'SELECT'",Map.of(),Long.class)).isZero();
                assertThatThrownBy(()->jdbc.getJdbcTemplate().update("UPDATE lapstore.product SET name=name WHERE 1=0")).isInstanceOf(DataAccessException.class);
                assertThatThrownBy(()->jdbc.getJdbcTemplate().update("DELETE FROM lapstore.ai_campaigns WHERE 1=0")).isInstanceOf(DataAccessException.class);
                return null;
            });
        }
    }
    @Test void oracleItselfRejectsInsertUpdateDeleteOutsideReadOnlyTransaction() throws Exception {
        for(var portal:List.of(Portal.SALES,Portal.CONSULT,Portal.WAREHOUSE,Portal.ADMIN)){
            try(var connection=java.sql.DriverManager.getConnection("jdbc:oracle:thin:@//localhost:1521/LAPTOP","LAP_AI_"+portal,
                    credentials.getProperty("AI_DB_PWD_"+portal));var statement=connection.createStatement()){
                connection.setAutoCommit(false);
                try {
                    for(String sql:List.of("UPDATE lapstore.product SET name=name WHERE 1=0",
                            "DELETE FROM lapstore.product WHERE 1=0",
                            "INSERT INTO lapstore.product(name) SELECT 'not-written' FROM dual WHERE 1=0"))
                        assertThatThrownBy(()->statement.executeUpdate(sql)).isInstanceOfSatisfying(java.sql.SQLException.class,
                                e->assertThat(e.getErrorCode()).isIn(1031,942,41900));
                } finally {connection.rollback();}
            }
        }
    }
    @Test void catalogUsesPromotedPricesAndGlobalCountsNotPageCounts() {
        var access=InternalAiPlannerTest.access(Portal.ADMIN);
        var result=queries.execute(access,r("catalog","\"minPrice\":30000000,\"minExclusive\":true,\"sort\":\"price_desc\""),List.of());
        assertThat(result.result().rows()).isNotEmpty();
        assertThat(result.result().rows().getFirst().cells().get(0)).containsIgnoringCase("ProArt");
        assertThat(result.result().rows().getFirst().cells().get(8)).contains("60.990.000");
        var count=queries.execute(access,r("product_count",""),List.of());
        assertThat(count.result().total()).isGreaterThan(20);
        assertThat(count.result().rows()).hasSize(20);
        assertThat(count.result().summary()).contains("cấu hình", "mẫu sản phẩm");
    }
    @Test void branchResolutionTotalsAndFollowupUseRealSelection() {
        var access=InternalAiPlannerTest.access(Portal.WAREHOUSE);
        var catalog=queries.execute(access,r("catalog","\"query\":\"Dell\""),List.of());
        assertThat(catalog.selection()).isNotEmpty();
        var result=queries.execute(access,r("inventory","\"selectionIndex\":1,\"branch\":\"Ha Dong\""),catalog.selection());
        assertThat(result.result().columns()).contains("Tồn thực tế","Đang giữ","Có thể bán");
        assertThat(result.selection()).allSatisfy(s->assertThat(s.get("variant_id")).isEqualTo(catalog.selection().getFirst().get("variant_id")));
        assertThatThrownBy(()->queries.execute(access,r("inventory","\"branch\":\"chi nhanh khong ton tai\""),List.of())).isInstanceOf(InternalAiQueries.Clarification.class);
    }
    @Test void allToolGroupsExecuteAndAdminReportMatchesBusinessFormula() {
        var access=InternalAiPlannerTest.access(Portal.ADMIN);
        for(String action:List.of("offers","serials","receipts","transfers","orders","customers","warranty","returns","report","bestsellers","availability"))
            assertThatCode(()->queries.execute(access,r(action,SetDates(action)),List.of())).as(action).doesNotThrowAnyException();
        var result=queries.execute(access,r("orders",""),List.of());
        if(!result.selection().isEmpty()){
            var detail=queries.execute(access,r("order_details","\"selectionIndex\":1"),result.selection());
            assertThat(detail.result().summary()).contains(String.valueOf(result.selection().getFirst().get("order_code")));
            assertThat(detail.selection()).allSatisfy(s->assertThat(s).doesNotContainKeys("customer_phone","customer_name"));
        }
        var report=queries.execute(access,r("report", "\"from\":\"2020-01-01\",\"to\":\"2020-12-31\",\"compareFrom\":\"2019-01-01\",\"compareTo\":\"2019-12-31\""),List.of());
        assertThat(report.result().summary()).contains("Chênh lệch doanh thu", "0 đ");
    }
    static String SetDates(String action){return java.util.Set.of("report","bestsellers").contains(action)?"\"from\":\"2026-01-01\",\"to\":\"2026-12-31\"":"";}
    @Test void staffCannotReadForbiddenViewsOrInvokeForbiddenTools() {
        var consult=InternalAiPlannerTest.access(Portal.CONSULT);
        assertThatThrownBy(()->queries.execute(consult,r("orders",""),List.of())).isInstanceOf(org.springframework.security.access.AccessDeniedException.class);
        database.read(consult,jdbc->{
            for(String view:List.of("ai_orders","ai_inventory","ai_serials","ai_order_costs","customer_order"))
                assertThatThrownBy(()->jdbc.queryForList("SELECT * FROM "+view+" WHERE 1=0",Map.of())).isInstanceOf(DataAccessException.class);
            return null;
        });
        assertThatCode(()->queries.execute(consult,r("availability","\"query\":\"Dell\""),List.of())).doesNotThrowAnyException();
    }
    @Test void appliesPriceBoundsToStockAndReusesSelectedBranchAndCustomer() {
        var access=InternalAiPlannerTest.access(Portal.ADMIN);
        var stock=queries.execute(access,r("inventory","\"minPrice\":30000000,\"priceRelation\":\"gt\",\"sort\":\"price_desc\",\"branch\":\"Ha Dong\""),List.of());
        assertThat(stock.result().rows()).isNotEmpty();
        assertThat(stock.result().columns()).contains("Giá sau campaign");
        var follow=queries.execute(access,r("inventory","\"selectionIndex\":1,\"useSelectedBranch\":true"),stock.selection());
        assertThat(follow.selection()).hasSize(1);
        assertThat(follow.selection().getFirst().get("branch_id")).isEqualTo(stock.selection().getFirst().get("branch_id"));
        var customers=queries.execute(access,r("customers",""),List.of());
        if(!customers.selection().isEmpty()){
            var orders=queries.execute(access,r("orders","\"selectionIndex\":1"),customers.selection());
            assertThat(orders.selection()).isNotEmpty();
            assertThat(orders.selection()).allSatisfy(s->assertThat(s.get("customer_phone")).isEqualTo(customers.selection().getFirst().get("customer_phone")));
        }
    }
}
