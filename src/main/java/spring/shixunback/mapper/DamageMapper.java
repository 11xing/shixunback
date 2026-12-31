package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Damage;
import java.time.LocalDateTime;
import java.util.List;

/** 报损 / 遗失登记 mapper：确认后由 Service 关闭借阅记录并处理图书库存与信用分。 */
public interface DamageMapper {

    Damage selectById(Long id);

    Damage selectByIdForUpdate(@Param("id") Long id);

    /** 同一笔借阅是否已有待核验的报损单（防重复登记）。 */
    Damage selectPendingByLoanId(@Param("loanId") Long loanId);

    List<Damage> selectByQuery(@Param("status") String status,
                               @Param("userId") Long userId,
                               @Param("scopeType") String scopeType,
                               @Param("scopeValue") String scopeValue);

    int insert(Damage damage);

    /** PENDING -> CONFIRMED：仅待核验状态可确认，保证幂等。 */
    int confirm(@Param("id") Long id,
                @Param("handledBy") Long handledBy,
                @Param("handledAt") LocalDateTime handledAt);

    long countPending();
}
