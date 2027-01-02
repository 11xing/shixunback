package spring.shixunback.security;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import spring.shixunback.entity.User;
import spring.shixunback.mapper.PermissionMapper;
import spring.shixunback.mapper.UserMapper;
import spring.shixunback.mapper.UserRoleMapper;

import java.util.List;

@Service
public class UserDetailServiceIml implements UserDetailsService {
    @Autowired
    private UserMapper userMapper;
    @Autowired
    private UserRoleMapper userRoleMapper;
    @Autowired
    private PermissionMapper permissionMapper;
    //给注释
    @Override
    //根据用户名加载用户信息
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException{
        User user=userMapper.selectByStudentNo(username);
        //如果用户不存在，抛出异常
        if(user==null){
            throw new UsernameNotFoundException("学号或密码错误");
        }
        //获取用户角色和权限
        List<String> roles = userRoleMapper.listRoleCodesByUserId(user.getId());
        List<String> permissions = permissionMapper.selectCodesByUserId(user.getId());
        return new LoginUser(user, roles, permissions);
    }
}
