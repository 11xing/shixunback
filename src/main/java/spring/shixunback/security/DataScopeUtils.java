package spring.shixunback.security;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import spring.shixunback.entity.AdminScope;
import spring.shixunback.mapper.AdminScopeMapper;
import spring.shixunback.query.BookQuery;

import java.util.List;

@Component
public class DataScopeUtils {
    @Autowired
    private AdminScopeMapper adminScopeMapper;
    /**
     * 给图书查询对象注入「数据范围」过滤条件
     * 规则：SUPER_ADMIN 不限；LIBRARY_ADMIN 按 admin_scope；其余（读者/未登录）不限
     */
    public void applyBookScope(BookQuery query) {
        LoginUser lu = SecurityUtils.getLoginUser();

        // ① 未登录：公开列表，不过滤
        if (lu == null) { query.setScopeType("ALL"); return; }

        List<String> roles = lu.getRoles();
        if (roles == null) { query.setScopeType("ALL"); return; }

        // ② 超级管理员：看全部
        if (roles.contains("SUPER_ADMIN")) { query.setScopeType("ALL"); return; }

        // ③ 图书管理员：查他管辖范围，塞进 query
        if (roles.contains("LIBRARY_ADMIN")) {
            AdminScope scope = adminScopeMapper.selectByUserId(lu.getUser().getId());
            if (scope != null && !"ALL".equals(scope.getScopeType())) {
                query.setScopeType(scope.getScopeType());   // DEPARTMENT / FLOOR / LIBRARY
                query.setScopeValue(scope.getScopeValue()); // 具体值，如 "计算机学院" / "3楼"
                return;
            }
        }

        // ④ 兜底（普通读者等）：不限
        query.setScopeType("ALL");
    }
}
