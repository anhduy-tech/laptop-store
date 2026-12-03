package com.lapstore.config;

import java.nio.file.Path;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
class ProductImageResourceConfig implements WebMvcConfigurer {
    private final String location;

    ProductImageResourceConfig(@Value("${app.product-images.directory:uploads/products}") String directory) {
        this.location = Path.of(directory).toAbsolutePath().normalize().toUri().toString();
    }

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        registry.addResourceHandler("/uploads/products/**")
                .addResourceLocations(location.endsWith("/") ? location : location + "/");
    }
}
