package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.RolePermission;
import java.util.List;

public interface RolePermissionMapper {

    List<RolePermission> selectByRoleId(@Param("roleId") Long roleId);

    List<Long> listPermissionIdsByRoleId(@Param("roleId") Long roleId);

    int insert(RolePermission rolePermission);

    int insertBatch(@Param("list") List<RolePermission> list);

    int deleteByRoleIdAndPermissionId(@Param("roleId") Long roleId, @Param("permissionId") Long permissionId);

    int deleteByRoleId(@Param("roleId") Long roleId);

    int deleteByPermissionId(@Param("permissionId") Long permissionId);
}
