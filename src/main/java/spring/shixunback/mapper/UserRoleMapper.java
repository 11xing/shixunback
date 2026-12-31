package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.UserRole;
import java.util.List;

public interface UserRoleMapper {

    List<UserRole> selectByUserId(@Param("userId") Long userId);

    List<Long> listRoleIdsByUserId(@Param("userId") Long userId);

    List<String> listRoleCodesByUserId(@Param("userId") Long userId);

    List<Long> listUserIdsByRoleId(@Param("roleId") Long roleId);

    int insert(UserRole userRole);

    int insertBatch(@Param("list") List<UserRole> list);

    int deleteByUserIdAndRoleId(@Param("userId") Long userId, @Param("roleId") Long roleId);

    int deleteByUserId(@Param("userId") Long userId);

    int deleteByRoleId(@Param("roleId") Long roleId);
}
