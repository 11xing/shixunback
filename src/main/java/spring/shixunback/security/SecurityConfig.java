package spring.shixunback.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.method.configuration.EnableGlobalMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
@EnableGlobalMethodSecurity(prePostEnabled = true)
public class SecurityConfig {
    @Bean
    public PasswordEncoder passwordEncoder(){
        return new BCryptPasswordEncoder();
    }

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration auth) throws Exception {
        return auth.getAuthenticationManager();
    }
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
                // 1. 关闭 CSRF 防护 (因为我们是传统 JSP 表单提交，如果不带 CSRF token 会被拦截)
                .csrf().disable()

                // 2. 配置 URL 拦截规则 (按顺序匹配，先匹配的生效)
                .authorizeRequests()

                .antMatchers("/login", "/register", "/doLogin", "/css/**", "/js/**", "/images/**", "/covers/**").permitAll()
                // 借书是写操作：必须登录（未登录 POST 会跳到登录页，而不是被 /books/** 放行后报 403）
                .antMatchers(HttpMethod.POST, "/books/*/borrow").authenticated()
                .antMatchers("/books/**", "/guide").permitAll()
                // 管理端：必须是图书管理员或超级管理员
                .antMatchers("/admin/**").hasAnyRole("LIBRARY_ADMIN", "SUPER_ADMIN")
                // 个人中心：只要登录即可
                .antMatchers("/my/**").authenticated()
                // 其他所有请求：默认需要登录
                .anyRequest().authenticated()
                .and()

                // 3. 配置表单登录
                .formLogin()
                .loginPage("/login")             // 自定义登录页 URL
                .loginProcessingUrl("/doLogin")  // 表单提交的 action 路径
                .defaultSuccessUrl("/books")     // 登录成功后跳转到图书列表
                .failureHandler((request, response, exception) -> {
                    if ("XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
                        response.setStatus(401);   // ← 补真实状态码
                        response.setContentType("application/json;charset=utf-8");
                        response.getWriter().write("{\"code\":401, \"msg\":\"学号或密码错误\"}");
                    } else {
                        response.sendRedirect("/login?error=true");
                    }
                })

                .permitAll() // 登录相关页面允许匿名访问
                .and()

                // 4. 配置退出登录
                .logout()
                .logoutUrl("/logout")
                .logoutSuccessUrl("/login?logout=true")
                .permitAll()
                .and()

                // 4.5 记住登录：登录页勾选后写入 7 天有效的记住我 Cookie，关掉浏览器再打开仍保持登录
                .rememberMe()
                .rememberMeParameter("remember-me")
                .tokenValiditySeconds(7 * 24 * 3600)
                .key("shuzhou-remember-me")
                .and()

                // 5. 配置异常处理 (401 未登录 / 403 无权限)
                .exceptionHandling()
                .authenticationEntryPoint((request, response, authException) -> {
                    if ("XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
                        response.setStatus(401);
                        response.setContentType("application/json;charset=utf-8");
                        response.getWriter().write("{\"code\":401, \"msg\":\"请先登录\"}");
                    } else {
                        response.sendRedirect("/login");
                    }
                })
                .accessDeniedHandler((request, response, accessDeniedException) -> {
                    response.setStatus(403);
                    response.setContentType("application/json;charset=utf-8");
                    response.getWriter().write("{\"code\":403, \"msg\":\"权限不足，拒绝访问\"}");
                });


        return http.build();
    }
}
