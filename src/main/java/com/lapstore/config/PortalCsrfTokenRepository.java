package com.lapstore.config;

import java.util.EnumMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.security.web.csrf.CsrfTokenRepository;
import org.springframework.security.web.csrf.HttpSessionCsrfTokenRepository;

/**
 * Keeps each portal's CSRF token independent while the portals share an HTTP session.
 */
final class PortalCsrfTokenRepository implements CsrfTokenRepository {
    private final Map<Portal, HttpSessionCsrfTokenRepository> repositories = new EnumMap<>(Portal.class);

    PortalCsrfTokenRepository() {
        for (Portal portal : Portal.values()) {
            HttpSessionCsrfTokenRepository repository = new HttpSessionCsrfTokenRepository();
            repository.setSessionAttributeName(HttpSessionCsrfTokenRepository.class.getName() + "."
                    + portal.name() + ".CSRF_TOKEN");
            repositories.put(portal, repository);
        }
    }

    @Override
    public CsrfToken generateToken(HttpServletRequest request) {
        return repositoryFor(request).generateToken(request);
    }

    @Override
    public void saveToken(CsrfToken token, HttpServletRequest request, HttpServletResponse response) {
        repositoryFor(request).saveToken(token, request, response);
    }

    @Override
    public CsrfToken loadToken(HttpServletRequest request) {
        return repositoryFor(request).loadToken(request);
    }

    private HttpSessionCsrfTokenRepository repositoryFor(HttpServletRequest request) {
        Portal portal = Portal.byPort(request.getLocalPort()).orElse(Portal.ADMIN);
        return repositories.get(portal);
    }
}
