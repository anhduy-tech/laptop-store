package com.lapstore.chat.ai;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Configuration
@EnableConfigurationProperties(ChatAiProperties.class)
class ChatAiConfig {}
