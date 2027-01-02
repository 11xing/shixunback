package spring.shixunback.security; // 鉴权包

import lombok.Data; // 生成 getter / setter 等
import org.springframework.security.core.GrantedAuthority;            // 授权项接口
import org.springframework.security.core.authority.SimpleGrantedAuthority; // 授权项实现
import org.springframework.security.core.userdetails.UserDetails;     // Spring Security 登录用户接口
import spring.shixunback.entity.User;

import java.util.ArrayList;
import java.util.Collection; // 授权项集合
import java.util.List;       // 角色、权限码列表
import java.util.stream.Collectors; // 流收集工具

// LoginUser 类实现了 UserDetails 接口，用于存储用户登录信息
public class LoginUser implements UserDetails {
    // 用户信息
    private User user;
    // 角色列表
    private List<String> roles;
    // 权限列表
    private List<String> permissions;
    //逐行注释讲解
    // 构造函数，用于初始化用户信息、角色列表和权限列表
    public LoginUser(User user, List<String> roles, List<String> permissions) {
        this.user = user;
        this.roles=roles;
        this.permissions=permissions;
    }
    // 获取用户信息
    public User getUser() {
        return user;
    }
    public List<String> getRoles(){
        return roles;
    }
    public List<String> getPermissions(){
        return permissions;
    }
    // 获取用户授权项
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
       List<GrantedAuthority> authorities=new ArrayList<>();
       // hasAnyRole("LIBRARY_ADMIN") 实际校验的是 ROLE_LIBRARY_ADMIN，因此角色需加 ROLE_ 前缀
       if(roles!=null&&!roles.isEmpty()){
           for(String role:roles){
               authorities.add(new SimpleGrantedAuthority("ROLE_"+role));
           }
       }
       // 权限码原样放入，供 hasAuthority('BTN_ADMIN_BOOK_EDIT') 校验
       if(permissions!=null&&!permissions.isEmpty()){
           for(String permission:permissions){
               authorities.add(new SimpleGrantedAuthority(permission));
           }
       }
       return authorities;
    }
    // 获取用户密码
    @Override
    public String getPassword(){
        return user.getPasswordHash();
    }
    // 获取用户账号
    @Override
    public String getUsername() {
        return user.getStudentNo(); // 返回学号作为登录账号
    }
    // 账号是否过期
    // 账号是否过期
    @Override
    public boolean isAccountNonExpired() { return true; }

    // 账号是否锁定
    @Override
    public boolean isAccountNonLocked() { return true; }

    @Override
    public boolean isCredentialsNonExpired() { return true; }
    @Override
    public boolean isEnabled() { return true; }
}
