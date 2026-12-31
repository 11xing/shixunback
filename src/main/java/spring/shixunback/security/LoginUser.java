package spring.shixunback.security; // 鉴权包

import lombok.Data; // 生成 getter / setter 等
import org.springframework.security.core.GrantedAuthority;            // 授权项接口
import org.springframework.security.core.authority.SimpleGrantedAuthority; // 授权项实现
import org.springframework.security.core.userdetails.UserDetails;     // Spring Security 登录用户接口
import java.util.Collection; // 授权项集合
import java.util.List;       // 角色、权限码列表
import java.util.stream.Collectors; // 流收集工具

@Data // @Data 生成的 getUsername()、getPassword() 正好实现 UserDetails 的两个抽象方法
public class LoginUser implements UserDetails { // 交给 Spring Security 管理的登录用户对象
    private Long userId;       // 数据库 user.id，业务写入 user_id 时都从这里取
    private String username;   // 登录标识：学号 student_no
    private String password;   // BCrypt 摘要 password_hash，登录时由框架自动比对
    private String readerType; // 读者类型，借书校验规则时直接读，省一次查库
    private Integer creditScore; // 信用分，低于 60 禁止新增借阅与预约

    private List<String> roles;       // 系统角色：READER / LIBRARY_ADMIN / SUPER_ADMIN
    private List<String> permissions; // 权限码，来自 role_permission 关联查询
    private String scopeType;         // 管理员数据范围类型，来自 admin_scope
    private String scopeValue;        // 管理员数据范围值（具体书库/院系/楼层）

    // UserDetails 要求实现：把权限码包装成授权项，@PreAuthorize 与 JSP sec:authorize 才能识别
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return permissions.stream()
                .map(SimpleGrantedAuthority::new)
                .collect(Collectors.toList());
    }

    // 以下四项为账号状态开关，本项目未做锁定/过期业务，全部返回 true 表示正常
    @Override public boolean isAccountNonExpired() { return true; }     // 账号未过期
    @Override public boolean isAccountNonLocked() { return true; }      // 账号未锁定
    @Override public boolean isCredentialsNonExpired() { return true; } // 凭据未过期
    @Override public boolean isEnabled() { return true; }               // 账号已启用
}
