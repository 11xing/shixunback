package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.UserRole;
import java.util.List;

/** 用户角色关联表 mapper：登录加载角色、后台分配角色。 */
public interface UserRoleMapper {

    List<UserRole> selectByUserId(@Param("userId") Long userId);

    List<Long> listRoleIdsByUserId(@Param("userId") Long userId);

    /** 角色编码列表，用于 Spring Security 的 ROLE_ 前缀判断。 */
    List<String> listRoleCodesByUserId(@Param("userId") Long userId);

    List<Long> listUserIdsByRoleId(@Param("roleId") Long roleId);

    int insert(UserRole userRole);

    int insertBatch(@Param("list") List<UserRole> list);

    int deleteByUserIdAndRoleId(@Param("userId") Long userId, @Param("roleId") Long roleId);

    int deleteByUserId(@Param("userId") Long userId);

    int deleteByRoleId(@Param("roleId") Long roleId);
}
