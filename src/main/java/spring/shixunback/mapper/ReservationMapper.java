package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Reservation;
import java.time.LocalDateTime;
import java.util.List;

public interface ReservationMapper {

    Reservation selectById(Long id);

    Reservation selectByIdForUpdate(@Param("id") Long id);

    Reservation selectActiveByUserAndBook(@Param("userId") Long userId, @Param("bookId") Long bookId);

    List<Reservation> selectQueueByBookId(@Param("bookId") Long bookId);

    Reservation selectNextWaiting(@Param("bookId") Long bookId);

    List<Reservation> selectExpiredReady(@Param("now") LocalDateTime now);

    List<Reservation> selectByUser(@Param("userId") Long userId, @Param("status") String status);

    List<Reservation> selectByQuery(@Param("bookId") Long bookId,
                                    @Param("userId") Long userId,
                                    @Param("status") String status,
                                    @Param("scopeType") String scopeType,
                                    @Param("scopeValue") String scopeValue);

    int insert(Reservation reservation);

    int markReady(@Param("id") Long id,
                  @Param("expireTime") LocalDateTime expireTime,
                  @Param("notifyTime") LocalDateTime notifyTime);

    int markFulfilled(@Param("id") Long id, @Param("handledAt") LocalDateTime handledAt);

    int markExpired(@Param("id") Long id, @Param("handledAt") LocalDateTime handledAt);

    int markCancelled(@Param("id") Long id, @Param("handledAt") LocalDateTime handledAt);

    int countQueueByBookId(@Param("bookId") Long bookId);
}
