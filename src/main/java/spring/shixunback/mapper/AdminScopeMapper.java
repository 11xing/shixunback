package spring.shixunback.mapper;

import spring.shixunback.entity.AdminScope;
import java.util.List;

/** 管理员数据管辖范围 mapper：ALL / DEPARTMENT / FLOOR / LIBRARY。 */
public interface AdminScopeMapper {

    AdminScope selectByUserId(Long userId);

    List<AdminScope> selectAll();

    /** 无则插入、有则更新（依赖 user_id 唯一约束）。 */
    int upsert(AdminScope scope);

    int deleteByUserId(Long userId);
}
