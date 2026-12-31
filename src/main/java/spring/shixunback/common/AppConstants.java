package spring.shixunback.common; // 公共包

public final class AppConstants { // final：不允许被继承
    private AppConstants() {}     // 私有空构造：禁止实例化，只作为常量容器

    // 内部接口中的字段隐式为 public static final，可直接 AppConstants.Perm.BOOK_MANAGE 引用
    // 下列权限码必须与数据库 permission.code 的初始化数据保持一致
    public interface Perm {
        String BOOK_VIEW = "BOOK_VIEW";                     // 查看图书
        String BOOK_MANAGE = "BOOK_MANAGE";                 // 图书新增/编辑/上下架/总量调整
        String CATEGORY_MANAGE = "CATEGORY_MANAGE";         // 分类与标签维护
        String RULE_MANAGE = "RULE_MANAGE";                 // 借阅规则配置
        String RESERVATION_MANAGE = "RESERVATION_MANAGE";   // 预约队列管理
        String DAMAGE_MANAGE = "DAMAGE_MANAGE";             // 报损/遗失处理
        String STATS_VIEW = "STATS_VIEW";                   // 统计报表查看
        String LOG_VIEW = "LOG_VIEW";                       // 操作日志查看
        String ROLE_MANAGE = "ROLE_MANAGE";                 // 角色权限与用户角色配置
        String CREDIT_RESTORE = "CREDIT_RESTORE";           // 人工恢复信用分
    }

    // 写入 operation_log.module 的模块名
    public interface AuditModule {
        String BOOK = "BOOK", LOAN = "LOAN", RESERVATION = "RESERVATION",
               RULE = "RULE", ROLE = "ROLE", DAMAGE = "DAMAGE", CREDIT = "CREDIT";
    }

    // 写入 operation_log.action 的动作名
    public interface AuditAction {
        String ADD = "ADD", EDIT = "EDIT", OFF_SHELF = "OFF_SHELF",
               BORROW = "BORROW", RETURN = "RETURN", CANCEL = "CANCEL", UPDATE = "UPDATE";
    }

    // 信用分业务规则常量
    public interface Credit {
        int INIT = 100, MIN_BORROW = 60;                 // 初始 100 分；低于 60 禁止新增借阅与预约
        int RESERVE_NO_SHOW = -5, OVERDUE_DAILY = -2, DAMAGE = -10; // 三种扣分分值
        String REASON_OVERDUE = "OVERDUE", REASON_RESTORE = "RESTORE"; // credit_log.reason 原因码
        String CHANGE_TYPE_OVERDUE_DAILY = "OVERDUE_DAILY"; // 配合 (loan_id,biz_date,change_type) 唯一键保证逾期按日幂等
    }
}
