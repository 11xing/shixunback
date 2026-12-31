package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Damage;
import java.time.LocalDateTime;
import java.util.List;

public interface DamageMapper {

    Damage selectById(Long id);

    Damage selectByIdForUpdate(@Param("id") Long id);

    Damage selectPendingByLoanId(@Param("loanId") Long loanId);

    List<Damage> selectByQuery(@Param("status") String status,
                               @Param("userId") Long userId,
                               @Param("scopeType") String scopeType,
                               @Param("scopeValue") String scopeValue);

    int insert(Damage damage);

    int confirm(@Param("id") Long id,
                @Param("handledBy") Long handledBy,
                @Param("handledAt") LocalDateTime handledAt);

    long countPending();
}
