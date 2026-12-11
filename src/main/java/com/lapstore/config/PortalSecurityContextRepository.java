package com.lapstore.config;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import jakarta.servlet.http.HttpServletRequest;

import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.DeferredSecurityContext;
import org.springframework.security.web.context.HttpRequestResponseHolder;
import org.springframework.security.web.context.HttpSessionSecurityContextRepository;
import org.springframework.security.web.context.SecurityContextRepository;

/**
 * Keeps portal authentication independent while the portals share an HTTP session.
 */
final class PortalSecurityContextRepository implements SecurityContextRepository {
    private final Map<Integer, HttpSessionSecurityContextRepository> repositories = new ConcurrentHashMap<>();

    PortalSecurityContextRepository() {
        for (Portal portal : Portal.values()) {
            repositories.put(portal.port(), createRepository(portal.name()));
        }
    }

    @Override
    public SecurityContext loadContext(HttpRequestResponseHolder requestResponseHolder) {
        return repositoryFor(requestResponseHolder.getRequest()).loadContext(requestResponseHolder);
    }

    @Override
    public DeferredSecurityContext loadDeferredContext(HttpServletRequest request) {
        return repositoryFor(request).loadDeferredContext(request);
    }

    @Override
    public void saveContext(SecurityContext context, HttpServletRequest request,
            jakarta.servlet.http.HttpServletResponse response) {
        repositoryFor(request).saveContext(context, request, response);
    }

    @Override
    public boolean containsContext(HttpServletRequest request) {
        return repositoryFor(request).containsContext(request);
    }

    private HttpSessionSecurityContextRepository repositoryFor(HttpServletRequest request) {
        int port = request.getLocalPort();
        return repositories.computeIfAbsent(port, unknownPort -> createRepository("PORT_" + unknownPort));
    }

    private HttpSessionSecurityContextRepository createRepository(String keySuffix) {
        HttpSessionSecurityContextRepository repository = new HttpSessionSecurityContextRepository();
        repository.setSpringSecurityContextKey(
                HttpSessionSecurityContextRepository.SPRING_SECURITY_CONTEXT_KEY + "." + keySuffix);
        return repository;
    }
}
