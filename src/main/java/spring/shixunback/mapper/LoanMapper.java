package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Loan;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public interface LoanMapper {

    Loan selectById(Long id);

    Loan selectByIdForUpdate(@Param("id") Long id);

    Loan selectActiveByUserAndBook(@Param("userId") Long userId, @Param("bookId") Long bookId);

    List<Loan> selectByUser(@Param("userId") Long userId, @Param("status") String status);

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

    int markReturned(@Param("id") Long id, @Param("returnedAt") LocalDateTime returnedAt);

    int renew(@Param("id") Long id, @Param("dueAt") LocalDateTime dueAt, @Param("maxRenew") int maxRenew);

    int updateLastOverdueDate(@Param("id") Long id, @Param("lastOverdueDate") LocalDate lastOverdueDate);

    int countBorrowingByUser(@Param("userId") Long userId);

    List<Loan> selectOverdue(@Param("now") LocalDateTime now);

    List<Loan> selectDueSoon(@Param("now") LocalDateTime now, @Param("days") int days);

    long countBorrowingByBook(@Param("bookId") Long bookId);
}
