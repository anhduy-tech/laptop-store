package com.lapstore.web.internalai;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import com.lapstore.internalai.InternalAiAccess;
import com.lapstore.internalai.InternalAiService;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class InternalAiControllerTest {
    private final InternalAiService conversations=mock(InternalAiService.class);
    private final org.springframework.test.web.servlet.MockMvc mvc=MockMvcBuilders.standaloneSetup(new InternalAiController(conversations)).build();
    @Test void requiresCorrectPortalAndAuthorityBeforeCallingService() throws Exception {
        var sales=new UsernamePasswordAuthenticationToken("sales01","",List.of(new SimpleGrantedAuthority("PORTAL_SALES")));
        mvc.perform(post("/admin/ai/conversations").principal(sales).with(req->{req.setLocalPort(8084);return req;}))
                .andExpect(status().isForbidden());
        mvc.perform(post("/staff/sales/ai/conversations").principal(sales).with(req->{req.setLocalPort(8082);return req;}))
                .andExpect(status().isForbidden());
        verifyNoInteractions(conversations);
    }
    @Test void passesOnlyAuthenticatedAccessAndSessionToService() throws Exception {
        when(conversations.start(anyString(),any())).thenReturn(new InternalAiService.Snapshot("fake-id","OPEN",List.of(),"temporary"));
        var auth=new UsernamePasswordAuthenticationToken("consult01","",List.of(new SimpleGrantedAuthority("PORTAL_CONSULT")));
        mvc.perform(post("/staff/consult/ai/conversations").principal(auth).with(req->{req.setLocalPort(8082);return req;}))
                .andExpect(status().isOk()).andExpect(jsonPath("$.id").value("fake-id"));
        verify(conversations).start(anyString(),argThat(a->a.username().equals("consult01")&&!a.sales()&&!a.admin()));
    }
}
