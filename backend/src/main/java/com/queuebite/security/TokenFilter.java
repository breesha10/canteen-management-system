package com.queuebite.security;

import com.queuebite.entity.User;
import com.queuebite.service.AuthService;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;

public class TokenFilter extends OncePerRequestFilter {

    private final AuthService authService;

    public TokenFilter(AuthService authService) {
        this.authService = authService;
    }

    @Override
    protected void doFilterInternal(
        HttpServletRequest request,
        HttpServletResponse response,
        FilterChain chain
    ) throws ServletException, IOException {

        String header = request.getHeader("Authorization");

        if (header != null && header.startsWith("Bearer ")) {

            User user = authService.authenticate(
                header.substring(7)
            );

            if (user != null) {

                var authentication =
                    new UsernamePasswordAuthenticationToken(
                        user.id,
                        null,
                        List.of(new SimpleGrantedAuthority(
                            "ROLE_" + user.role.name()
                        ))
                    );

                SecurityContextHolder.getContext()
                    .setAuthentication(authentication);
            }
        }

        chain.doFilter(request, response);
    }
}
