package spring.shixunback.mapper;

import spring.shixunback.entity.Role;
import java.util.List;

/** 系统角色表 mapper：READER / LIBRARY_ADMIN / SUPER_ADMIN。 */
public interface RoleMapper {

    Role selectById(Long id);

    Role selectByCode(String code);

    List<Role> selectAll();

    int insert(Role role);

    int update(Role role);

    int deleteById(Long id);
}
