package spring.shixunback.enums;

/**
 * 读者类型：仅决定借阅规则（borrow_rule.reader_type），与角色权限无关
 */
public enum ReaderType {
    JUNIOR,     // 专科生
    UNDERGRAD,  // 本科生
    GRAD,       // 研究生
    TEACHER     // 教师
}
