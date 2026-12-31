package spring.shixunback.security; // 鉴权包

import org.springframework.security.core.Authentication;               // 认证信息对象
import org.springframework.security.core.context.SecurityContextHolder; // 当前线程的安全上下文

public final class SecurityUtils { // final：工具类不允许被继承
    private SecurityUtils() {}     // 私有构造：不允许实例化

    // 获取当前登录用户；未登录或匿名访问时返回 null
    public static LoginUser current() {
        // SecurityContextHolder 底层是 ThreadLocal，存放本次 HTTP 请求的登录信息
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        // 判空 + 类型判断：匿名访问时 principal 是字符串 "anonymousUser"，直接强转会报错
        if (auth == null || !(auth.getPrincipal() instanceof LoginUser)) return null;
        return (LoginUser) auth.getPrincipal(); // 确认为 LoginUser 后强转返回
    }

    // 便捷方法：取当前登录用户 id；Service 保存 user_id、校验记录归属都靠它
    public static Long currentUserId() {
        LoginUser u = current();
        return u == null ? null : u.getUserId(); // 未登录返回 null，避免空指针
    }

    // 是否超级管理员：超管不受 admin_scope 数据范围限制，因此按角色判断而非权限码
    public static boolean isSuperAdmin() {
        LoginUser u = current();
        return u != null && u.getRoles() != null && u.getRoles().contains("SUPER_ADMIN");
    }
}
