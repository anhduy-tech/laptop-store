package com.lapstore.staff.service;

import java.time.Duration;
import java.time.Instant;

import org.springframework.context.event.EventListener;
import org.springframework.security.authentication.event.AuthenticationFailureBadCredentialsEvent;
import org.springframework.security.authentication.event.AuthenticationSuccessEvent;
import org.springframework.stereotype.Component;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionTemplate;
import com.lapstore.config.Portal;
import com.lapstore.config.PortalContext;

import com.lapstore.staff.repo.AppUserRepository;

@Component
class LoginAttemptListener {
    private static final int MAX_FAILURES = 5;
    private static final Duration LOCK_TIME = Duration.ofMinutes(15);

    private final AppUserRepository users;
    private final TransactionTemplate securityTransaction;

    LoginAttemptListener(AppUserRepository users, PlatformTransactionManager transactions) {
        this.users = users;
        this.securityTransaction = new TransactionTemplate(transactions);
        securityTransaction.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
    }

    @EventListener
    public void onBadCredentials(AuthenticationFailureBadCredentialsEvent e) {
        recordAttempt(() -> users.findByUsernameAndDeletedAtIsNull(e.getAuthentication().getName()).ifPresent(u -> {
            int n = (u.getFailedLoginCount() == null ? 0 : u.getFailedLoginCount()) + 1;
            if (n >= MAX_FAILURES) {
                u.setLockedUntil(Instant.now().plus(LOCK_TIME));
                n = 0;
            }
            u.setFailedLoginCount(n);
        }));
    }

    @EventListener
    public void onSuccess(AuthenticationSuccessEvent e) {
        recordAttempt(() -> users.findByUsernameAndDeletedAtIsNull(e.getAuthentication().getName()).ifPresent(u -> {
            u.setFailedLoginCount(0);
            u.setLockedUntil(null);
            u.setLastLoginAt(Instant.now());
        }));
    }

    /** Staff pools intentionally cannot update APP_USER. Select the security writer before opening the transaction. */
    private void recordAttempt(Runnable action) {
        Portal previous = PortalContext.get();
        PortalContext.set(Portal.ADMIN);
        try { securityTransaction.executeWithoutResult(status -> action.run()); }
        finally { if (previous == null) PortalContext.clear(); else PortalContext.set(previous); }
    }
}
