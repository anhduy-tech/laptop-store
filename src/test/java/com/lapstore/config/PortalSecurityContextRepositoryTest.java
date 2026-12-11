package com.lapstore.config;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;

class PortalSecurityContextRepositoryTest {
    private final PortalSecurityContextRepository repository = new PortalSecurityContextRepository();

    @Test
    void portalsKeepSeparateAuthenticationInTheSameSession() {
        MockHttpSession session = new MockHttpSession();
        MockHttpServletRequest shopRequest = request(8080, session);
        MockHttpServletRequest salesRequest = request(8081, session);
        MockHttpServletRequest consultRequest = request(8082, session);
        MockHttpServletResponse response = new MockHttpServletResponse();
        SecurityContext shopContext = context("guest");
        SecurityContext salesContext = context("sales01");

        repository.saveContext(shopContext, shopRequest, response);
        repository.saveContext(salesContext, salesRequest, response);

        assertThat(repository.loadDeferredContext(shopRequest).get().getAuthentication().getName()).isEqualTo("guest");
        assertThat(repository.loadDeferredContext(salesRequest).get().getAuthentication().getName())
                .isEqualTo("sales01");
        assertThat(repository.containsContext(consultRequest)).isFalse();
    }

    @Test
    void loggingOutFromOnePortalDoesNotClearAnotherPortalAuthentication() {
        MockHttpSession session = new MockHttpSession();
        MockHttpServletRequest shopRequest = request(8080, session);
        MockHttpServletRequest adminRequest = request(8084, session);
        MockHttpServletResponse response = new MockHttpServletResponse();
        repository.saveContext(context("shop-user"), shopRequest, response);
        repository.saveContext(context("admin"), adminRequest, response);

        repository.saveContext(SecurityContextHolder.createEmptyContext(), adminRequest, response);

        assertThat(repository.loadDeferredContext(shopRequest).get().getAuthentication().getName())
                .isEqualTo("shop-user");
        assertThat(repository.containsContext(adminRequest)).isFalse();
    }

    private MockHttpServletRequest request(int port, MockHttpSession session) {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setLocalPort(port);
        request.setSession(session);
        return request;
    }

    private SecurityContext context(String username) {
        SecurityContext context = SecurityContextHolder.createEmptyContext();
        context.setAuthentication(UsernamePasswordAuthenticationToken.authenticated(username, "password", null));
        return context;
    }
}
