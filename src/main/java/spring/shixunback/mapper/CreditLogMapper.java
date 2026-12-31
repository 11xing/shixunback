package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.CreditLog;
import java.time.LocalDate;
import java.util.List;

public interface CreditLogMapper {

    int insert(CreditLog creditLog);

    int existsByLoanDateType(@Param("loanId") Long loanId,
                             @Param("bizDate") LocalDate bizDate,
                             @Param("changeType") String changeType);

    List<CreditLog> selectByUser(@Param("userId") Long userId);

    List<CreditLog> selectByLoanId(@Param("loanId") Long loanId);

    int sumChangeByUser(@Param("userId") Long userId);
}
