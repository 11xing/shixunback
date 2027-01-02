package spring.shixunback.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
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
                // 公开访问：登录、注册、静态资源、图书列表、说明页
                .antMatchers("/login", "/register", "/doLogin", "/css/**", "/js/**", "/images/**").permitAll()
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
                    // 登录失败处理：返回 JSON 或重定向。这里返回 JSON 方便前端提示
                    response.setContentType("application/json;charset=utf-8");
                    response.getWriter().write("{\"code\":401, \"msg\":\"学号或密码错误\"}");
                })
                .permitAll() // 登录相关页面允许匿名访问
                .and()

                // 4. 配置退出登录
                .logout()
                .logoutUrl("/logout")
                .logoutSuccessUrl("/login?logout=true")
                .permitAll()
                .and()

                // 5. 配置异常处理 (401 未登录 / 403 无权限)
                .exceptionHandling()
                .authenticationEntryPoint((request, response, authException) -> {
                    // 未登录访问受保护资源 (401)
                    // 如果是 Ajax 请求返回 JSON，如果是页面请求重定向到登录页
                    if ("XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
                        response.setContentType("application/json;charset=utf-8");
                        response.getWriter().write("{\"code\":401, \"msg\":\"请先登录\"}");
                    } else {
                        response.sendRedirect("/login");
                    }
                })
                .accessDeniedHandler((request, response, accessDeniedException) -> {
                    // 已登录但权限不足 (403)
                    response.setContentType("application/json;charset=utf-8");
                    response.getWriter().write("{\"code\":403, \"msg\":\"权限不足，拒绝访问\"}");
                });

        return http.build();
    }
}
