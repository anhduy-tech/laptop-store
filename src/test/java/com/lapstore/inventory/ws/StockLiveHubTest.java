package com.lapstore.inventory.ws;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class StockLiveHubTest {
    @Test
    void jsonCarriesBranchAndTotalFigures() {
        var level = new StockLevelReader.Level(7, 2, 10, 3, 25, 4);
        assertThat(StockLiveHub.json(level)).isEqualTo(
                "{\"type\":\"stock\",\"variantId\":7,\"branchId\":2,\"onHand\":10,\"held\":3,\"available\":7,"
                        + "\"totalOnHand\":25,\"totalHeld\":4}");
    }
}
