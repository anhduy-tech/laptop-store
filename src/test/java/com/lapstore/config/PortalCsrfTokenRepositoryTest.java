package com.lapstore.config;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.web.csrf.CsrfToken;

class PortalCsrfTokenRepositoryTest {
    private final PortalCsrfTokenRepository repository = new PortalCsrfTokenRepository();

    @Test
    void clearingOnePortDoesNotInvalidateAnotherPortCsrfToken() {
        MockHttpSession session = new MockHttpSession();
        MockHttpServletRequest shopRequest = request(8080, session);
        MockHttpServletRequest salesRequest = request(8081, session);
        MockHttpServletResponse response = new MockHttpServletResponse();
        CsrfToken shopToken = repository.generateToken(shopRequest);
        repository.saveToken(shopToken, shopRequest, response);

        repository.saveToken(repository.generateToken(salesRequest), salesRequest, response);
        repository.saveToken(null, salesRequest, response);

        assertThat(repository.loadToken(shopRequest).getToken()).isEqualTo(shopToken.getToken());
        assertThat(repository.loadToken(salesRequest)).isNull();
    }

    private MockHttpServletRequest request(int port, MockHttpSession session) {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setLocalPort(port);
        request.setSession(session);
        return request;
    }
}
