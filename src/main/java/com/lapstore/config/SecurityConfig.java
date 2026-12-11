package com.lapstore.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;
import org.springframework.security.web.context.SecurityContextRepository;

@Configuration
@EnableWebSecurity
public class SecurityConfig {
        @Bean
        SecurityContextRepository portalSecurityContextRepository() {
                return new PortalSecurityContextRepository();
        }

        @Bean
        @Order(1)
        SecurityFilterChain adminChain(HttpSecurity http, SecurityContextRepository securityContextRepository)
                        throws Exception {
                http.securityMatcher("/admin/**")
                                .securityContext(context -> context.securityContextRepository(securityContextRepository))
                                .csrf(csrf -> csrf.csrfTokenRepository(new PortalCsrfTokenRepository()))
                                .authorizeHttpRequests(a -> a
                                                .requestMatchers("/admin/login").permitAll()
                                                .anyRequest().hasAuthority("ADMIN_ACCESS"))
                                .formLogin(f -> f.loginPage("/admin/login")
                                                .loginProcessingUrl("/admin/login")
                                                .failureUrl("/admin/login?error")
                                                .defaultSuccessUrl("/admin", true))
                                .logout(l -> l.logoutUrl("/admin/logout")
                                                .invalidateHttpSession(false)
                                                .addLogoutHandler(portalLogoutHandler(securityContextRepository))
                                                .logoutSuccessUrl("/admin/login?logout"))
                                // trang chạy trong tab (iframe) của workspace cần cùng origin
                                .headers(h -> h.frameOptions(fo -> fo.sameOrigin()));
                return http.build();
        }

        @Bean
        @Order(2)
        SecurityFilterChain staffChain(HttpSecurity http, SecurityContextRepository securityContextRepository)
                        throws Exception {
                http.securityMatcher("/staff/**")
                                .securityContext(context -> context.securityContextRepository(securityContextRepository))
                                .csrf(csrf -> csrf.csrfTokenRepository(new PortalCsrfTokenRepository()))
                                .authorizeHttpRequests(a -> a
                                                .requestMatchers("/staff/login").permitAll()
                                                .requestMatchers("/staff/attendance", "/staff/attendance/**")
                                                .hasAnyAuthority("PORTAL_SALES", "PORTAL_CONSULT", "PORTAL_WAREHOUSE")
                                                .requestMatchers("/staff/sales/**").hasAuthority("PORTAL_SALES")
                                                .requestMatchers("/staff/consult/**").hasAuthority("PORTAL_CONSULT")
                                                .requestMatchers("/staff/warehouse/**").hasAuthority("PORTAL_WAREHOUSE")
                                                .anyRequest().denyAll())
                                .formLogin(f -> f.loginPage("/staff/login")
                                                .loginProcessingUrl("/staff/login")
                                                .failureUrl("/staff/login?error")
                                                .successHandler((req, res, auth) -> res.sendRedirect(
                                                                Portal.byPort(req.getLocalPort()).map(Portal::prefix)
                                                                                .orElse("/shop"))))
                                .logout(l -> l.logoutUrl("/staff/logout")
                                                .invalidateHttpSession(false)
                                                .addLogoutHandler(portalLogoutHandler(securityContextRepository))
                                                .logoutSuccessUrl("/staff/login?logout"))
                                .headers(h -> h.frameOptions(fo -> fo.sameOrigin()));
                return http.build();
        }

        @Bean
        @Order(3)
        SecurityFilterChain shopChain(HttpSecurity http, SecurityContextRepository securityContextRepository)
                        throws Exception {
                http.securityContext(context -> context.securityContextRepository(securityContextRepository))
                                .csrf(csrf -> csrf.csrfTokenRepository(new PortalCsrfTokenRepository()))
                                .authorizeHttpRequests(a -> a.anyRequest().permitAll());
                return http.build();
        }

        private SecurityContextLogoutHandler portalLogoutHandler(SecurityContextRepository repository) {
                SecurityContextLogoutHandler handler = new SecurityContextLogoutHandler();
                handler.setInvalidateHttpSession(false);
                handler.setSecurityContextRepository(repository);
                return handler;
        }

        @Bean
        PasswordEncoder passwordEncoder() {
                return new BCryptPasswordEncoder();
        }
}
