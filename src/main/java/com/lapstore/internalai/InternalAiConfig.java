package com.lapstore.internalai;

import com.lapstore.config.PortalDbProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;

@Configuration
@EnableScheduling
@EnableConfigurationProperties({InternalAiProperties.class, PortalDbProperties.class})
public class InternalAiConfig {}
