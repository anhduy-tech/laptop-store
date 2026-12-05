package com.lapstore.web.shop;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpSession;

class CartSessionTest {

    @Test
    void startsFreshCartAfterCheckout() {
        MockHttpSession session = new MockHttpSession();
        String orderedCartToken = CartSession.token(session);
        CartSession.rememberCheckoutSubtotal(session, 1000L);

        String nextCartToken = CartSession.newCart(session);

        assertThat(nextCartToken).isNotEqualTo(orderedCartToken);
        assertThat(CartSession.token(session)).isEqualTo(nextCartToken);
        assertThat(CartSession.checkoutSubtotal(session)).isNull();
    }
}
