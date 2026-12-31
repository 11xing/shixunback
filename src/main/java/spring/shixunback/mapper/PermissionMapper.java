package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Permission;
import java.util.List;

/** 权限表 mapper：权限码与角色、用户的关联查询。 */
public interface PermissionMapper {

    Permission selectById(Long id);

    Permission selectByCode(String code);

    List<Permission> selectAll();

    /** 某角色拥有的权限列表（角色权限配置页回显）。 */
    List<Permission> selectByRoleId(@Param("roleId") Long roleId);

    /** 某用户经 user_role -> role_permission 汇总后的去重权限码，供登录与权限刷新使用。 */
    List<String> selectCodesByUserId(@Param("userId") Long userId);

    int insert(Permission permission);

    int deleteById(Long id);
}
