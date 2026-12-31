package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.CreditLog;
import java.time.LocalDate;
import java.util.List;

/**
 * 信用分流水 mapper。
 *
 * 幂等口径由 (loan_id, biz_date, change_type) 唯一约束保证：
 * 同一笔借阅在同一天、同一变更类型只扣一次分，定时任务重复执行也不会多扣。
 */
public interface CreditLogMapper {

    int insert(CreditLog creditLog);

    /** 幂等预检：返回大于 0 表示该扣分已发生过。 */
    int existsByLoanDateType(@Param("loanId") Long loanId,
                             @Param("bizDate") LocalDate bizDate,
                             @Param("changeType") String changeType);

    List<CreditLog> selectByUser(@Param("userId") Long userId);

    List<CreditLog> selectByLoanId(@Param("loanId") Long loanId);

    /** 校验恒等式 user.credit_score = 100 + SUM(change_amount)。 */
    int sumChangeByUser(@Param("userId") Long userId);
}
