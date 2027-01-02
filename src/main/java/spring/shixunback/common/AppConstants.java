package spring.shixunback.common;

public class AppConstants {
    public interface Perm {
        String MENU_BOOK = "MENU_BOOK"; // 图书管理
        String MENU_MY = "MENU_MY"; // 我的
        String MENU_ADMIN_BOOK = "MENU_ADMIN_BOOK"; // 管理图书
        String MENU_ADMIN_RESERVATION = "MENU_ADMIN_RESERVATION"; // 管理预约
        String MENU_ADMIN_DAMAGE = "MENU_ADMIN_DAMAGE"; // 管理损坏
        String MENU_ADMIN_STATS = "MENU_ADMIN_STATS"; // 管理统计
        String MENU_ADMIN_LOG = "MENU_ADMIN_LOG"; // 管理日志
        String MENU_ADMIN_SYSTEM = "MENU_ADMIN_SYSTEM"; // 管理系统

        String BTN_BOOK_BORROW = "BTN_BOOK_BORROW"; // 借书
        String BTN_BOOK_RESERVE = "BTN_BOOK_RESERVE"; // 预约
        String BTN_LOAN_RETURN = "BTN_LOAN_RETURN"; // 还书
        String BTN_LOAN_RENEW = "BTN_LOAN_RENEW"; // 续借
        String BTN_ADMIN_BOOK_ADD = "BTN_ADMIN_BOOK_ADD"; // 管理图书添加
        String BTN_ADMIN_BOOK_EDIT = "BTN_ADMIN_BOOK_EDIT"; // 管理图书编辑
        String BTN_ADMIN_BOOK_OFF_SHELF = "BTN_ADMIN_BOOK_OFF_SHELF"; // 管理图书下架
        String BTN_ADMIN_RES_CANCEL = "BTN_ADMIN_RES_CANCEL"; // 管理预约取消
        String BTN_ADMIN_CREDIT_RESTORE = "BTN_ADMIN_CREDIT_RESTORE"; // 管理信用恢复

        String API_LOAN_CREATE = "API_LOAN_CREATE"; // 借书API
        String API_LOAN_RETURN = "API_LOAN_RETURN"; // 还书API
        String API_LOAN_RENEW = "API_LOAN_RENEW"; // 续借API
        String API_RESERVATION_CREATE = "API_RESERVATION_CREATE"; // 预约API
        String API_RESERVATION_CANCEL = "API_RESERVATION_CANCEL"; // 取消预约API
        String API_ADMIN_BOOK_MANAGE = "API_ADMIN_BOOK_MANAGE"; // 管理图书API
        String API_ADMIN_RULE_MANAGE = "API_ADMIN_RULE_MANAGE"; // 管理规则API
        String API_ADMIN_ROLE_MANAGE = "API_ADMIN_ROLE_MANAGE"; // 管理角色API
        String API_ADMIN_SCOPE_MANAGE = "API_ADMIN_SCOPE_MANAGE"; // 管理范围API
        String API_ADMIN_STATS_VIEW = "API_ADMIN_STATS_VIEW"; // 管理统计API
        String API_ADMIN_LOG_VIEW = "API_ADMIN_LOG_VIEW"; // 管理日志API
    }
}
