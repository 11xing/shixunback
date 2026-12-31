package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Loan;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/** 借阅记录 mapper：借还、续借、逾期扫描、后台检索与 CSV 导出的数据来源。 */
public interface LoanMapper {

    Loan selectById(Long id);

    Loan selectByIdForUpdate(@Param("id") Long id);

    /** 查某读者对某书是否已有 BORROWING 记录（防止重复借阅）。 */
    Loan selectActiveByUserAndBook(@Param("userId") Long userId, @Param("bookId") Long bookId);

    List<Loan> selectByUser(@Param("userId") Long userId, @Param("status") String status);

    /**
     * 后台借阅记录检索：按用户、图书、状态、仅逾期及管理员数据范围过滤。
     * scopeType = DEPARTMENT / FLOOR 时按图书所在院系/楼层过滤；ALL 或 null 不限。
     */
    List<Loan> selectByQuery(@Param("userId") Long userId,
                             @Param("bookId") Long bookId,
                             @Param("status") String status,
                             @Param("overdueOnly") Boolean overdueOnly,
                             @Param("keyword") String keyword,
                             @Param("scopeType") String scopeType,
                             @Param("scopeValue") String scopeValue,
                             @Param("offset") Integer offset,
                             @Param("limit") Integer limit);

    long countByQuery(@Param("userId") Long userId,
                      @Param("bookId") Long bookId,
                      @Param("status") String status,
                      @Param("overdueOnly") Boolean overdueOnly,
                      @Param("keyword") String keyword,
                      @Param("scopeType") String scopeType,
                      @Param("scopeValue") String scopeValue);

    int insert(Loan loan);

    /** 归还：仅 BORROWING 可转 RETURNED，避免重复归还。 */
    int markReturned(@Param("id") Long id, @Param("returnedAt") LocalDateTime returnedAt);

    /** 续借：仅 BORROWING 且续借次数小于 maxRenew 时延长应还日期。 */
    int renew(@Param("id") Long id, @Param("dueAt") LocalDateTime dueAt, @Param("maxRenew") int maxRenew);

    /** 记录最近一次逾期扣分日期，配合 credit_log 唯一键实现按日幂等。 */
    int updateLastOverdueDate(@Param("id") Long id, @Param("lastOverdueDate") LocalDate lastOverdueDate);

    /** 读者当前在借册数，用于借阅规则 maxBorrow 校验。 */
    int countBorrowingByUser(@Param("userId") Long userId);

    /** 逾期扫描：已过应还时间且仍 BORROWING 的记录。 */
    List<Loan> selectOverdue(@Param("now") LocalDateTime now);

    /** 到期提醒：未来 N 天内到期且仍 BORROWING 的记录。 */
    List<Loan> selectDueSoon(@Param("now") LocalDateTime now, @Param("days") int days);

    /** 按图书统计在借册数（核对库存恒等式）。 */
    long countBorrowingByBook(@Param("bookId") Long bookId);
}
