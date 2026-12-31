package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Permission;
import java.util.List;

public interface PermissionMapper {

    Permission selectById(Long id);

    Permission selectByCode(String code);

    List<Permission> selectAll();

    List<Permission> selectByRoleId(@Param("roleId") Long roleId);

    List<String> selectCodesByUserId(@Param("userId") Long userId);

    int insert(Permission permission);

    int deleteById(Long id);
}
