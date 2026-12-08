package com.lapstore.internalai;

import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;
import org.springframework.stereotype.Component;

@Component
public class InternalAiSessionListener implements HttpSessionListener {
    private final InternalAiService conversations;
    public InternalAiSessionListener(InternalAiService conversations){this.conversations=conversations;}
    @Override public void sessionDestroyed(HttpSessionEvent event){conversations.discardSession(event.getSession().getId());}
}
