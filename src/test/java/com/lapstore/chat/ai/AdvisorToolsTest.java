package com.lapstore.chat.ai;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.Mockito.*;
import com.lapstore.chat.service.AdvisorCatalogService;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

class AdvisorToolsTest {
    private final AdvisorCatalogService catalog = mock(AdvisorCatalogService.class);
    private final AdvisorTools tools = new AdvisorTools(catalog);

    @Test void validatesStructuredFiltersAndOnlyCallsPublicCatalog() {
        when(catalog.search(any())).thenReturn(List.of());
        tools.execute("searchLaptops", "{\"maxPrice\":20000000,\"ramGb\":16}");
        var filter = ArgumentCaptor.forClass(AdvisorCatalogService.Filter.class);
        verify(catalog).search(filter.capture());
        assertThat(filter.getValue().maxPrice()).isEqualTo(20000000L);
        assertThat(filter.getValue().ramGb()).isEqualTo(16);
        assertThat(filter.getValue().inStock()).isFalse();
    }

    @Test void rejectsSqlUnknownFieldsBadTypesAndOversizedArguments() {
        for (String args : List.of("{\"sql\":\"select * from app_user\"}", "{\"maxPrice\":-1}",
                "{\"maxPrice\":20.5}", "{\"inStock\":\"true\"}", "{\"ramGb\":null}", "[]", "{bad}",
                "{\"query\":\"" + "x".repeat(81) + "\"}", "{\"minPrice\":10,\"maxPrice\":1}",
                "{\"sort\":\"price desc; drop table product\"}", "{\"limit\":0}", "{\"limit\":6}"))
            assertThatThrownBy(() -> tools.execute("searchLaptops", args)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> tools.execute("executeSql", "{}")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> tools.execute("getAvailability", "{\"variantId\":0}")).isInstanceOf(IllegalArgumentException.class);
        verifyNoInteractions(catalog);
    }

    @Test void descendingPriceAndResultLimitReachTheDatabaseFilter() {
        when(catalog.search(any())).thenReturn(List.of());
        tools.execute("searchLaptops", "{\"sort\":\"price_desc\",\"limit\":1,\"inStock\":false}");
        var filter = ArgumentCaptor.forClass(AdvisorCatalogService.Filter.class); verify(catalog).search(filter.capture());
        assertThat(filter.getValue().sort()).isEqualTo(AdvisorCatalogService.PriceSort.PRICE_DESC);
        assertThat(filter.getValue().limit()).isEqualTo(1); assertThat(filter.getValue().inStock()).isFalse();
    }

    @Test void detailsCanTargetExactlyTheConfigurationSelectedInConversation() {
        when(catalog.search(any())).thenReturn(List.of());
        tools.execute("getLaptopDetails", "{\"productId\":7,\"variantId\":12}");
        var filter = ArgumentCaptor.forClass(AdvisorCatalogService.Filter.class); verify(catalog).search(filter.capture());
        assertThat(filter.getValue().productId()).isEqualTo(7); assertThat(filter.getValue().variantId()).isEqualTo(12);
    }
}
