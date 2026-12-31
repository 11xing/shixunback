package spring.shixunback.mapper;

import spring.shixunback.entity.AdminScope;
import java.util.List;

public interface AdminScopeMapper {

    AdminScope selectByUserId(Long userId);

    List<AdminScope> selectAll();

    int upsert(AdminScope scope);

    int deleteByUserId(Long userId);
}
