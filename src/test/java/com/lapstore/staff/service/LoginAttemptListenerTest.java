package com.lapstore.staff.service;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.Mockito.*;
import com.lapstore.config.Portal;
import com.lapstore.config.PortalContext;
import com.lapstore.staff.repo.AppUserRepository;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.authentication.event.AuthenticationSuccessEvent;
import org.springframework.transaction.PlatformTransactionManager;

class LoginAttemptListenerTest {
    @Test void opensSecurityTransactionOnAdminAndRestoresStaffContextOnFailure() {
        var users=mock(AppUserRepository.class);var transactions=mock(PlatformTransactionManager.class);
        when(users.findByUsernameAndDeletedAtIsNull("sales01")).thenAnswer(invocation->{
            assertThat(PortalContext.get()).isEqualTo(Portal.ADMIN);
            throw new IllegalStateException("test failure");
        });
        var listener=new LoginAttemptListener(users,transactions);
        PortalContext.set(Portal.SALES);
        try {
            assertThatThrownBy(()->listener.onSuccess(new AuthenticationSuccessEvent(new UsernamePasswordAuthenticationToken("sales01","test"))))
                    .isInstanceOf(IllegalStateException.class);
            assertThat(PortalContext.get()).isEqualTo(Portal.SALES);
        } finally {PortalContext.clear();}
    }
}
