package spring.shixunback.security; // 鉴权包

import org.springframework.security.core.Authentication;               // 认证信息对象
import org.springframework.security.core.context.SecurityContextHolder; // 当前线程的安全上下文

public class SecurityUtils { // final：工具类不允许被继承
    /** 拿到当前登录用户；未登录返回 null（/books 是公开页，必须判空） */
    public static LoginUser getLoginUser() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof LoginUser) {
            return (LoginUser) auth.getPrincipal();
        }
        return null;
    }
}
