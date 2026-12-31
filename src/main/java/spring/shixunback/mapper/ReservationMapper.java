package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Reservation;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 预约队列 mapper。
 *
 * 状态机：WAITING -> READY -> FULFILLED / EXPIRED / CANCELLED；WAITING -> CANCELLED。
 * 所有状态流转方法都在 WHERE 中带原状态条件，保证重复调用幂等、不会跳状态。
 */
public interface ReservationMapper {

    Reservation selectById(Long id);

    Reservation selectByIdForUpdate(@Param("id") Long id);

    /** 查读者对该书是否已有 WAITING 或 READY 预约（防重复预约）。 */
    Reservation selectActiveByUserAndBook(@Param("userId") Long userId, @Param("bookId") Long bookId);

    /** 队列视图：WAITING 与 READY 按 reserve_time 升序，用于顺延。 */
    List<Reservation> selectQueueByBookId(@Param("bookId") Long bookId);

    /** 取下一位排队读者（WAITING 中最早预约的一条）。 */
    Reservation selectNextWaiting(@Param("bookId") Long bookId);

    /** 定时任务扫描：READY 且已超过保留截止时间。 */
    List<Reservation> selectExpiredReady(@Param("now") LocalDateTime now);

    List<Reservation> selectByUser(@Param("userId") Long userId, @Param("status") String status);

    /** 后台预约队列检索，支持按书、读者、状态与管理员数据范围过滤。 */
    List<Reservation> selectByQuery(@Param("bookId") Long bookId,
                                    @Param("userId") Long userId,
                                    @Param("status") String status,
                                    @Param("scopeType") String scopeType,
                                    @Param("scopeValue") String scopeValue);

    int insert(Reservation reservation);

    /** WAITING -> READY：设置到馆保留截止时间与通知时间。 */
    int markReady(@Param("id") Long id,
                  @Param("expireTime") LocalDateTime expireTime,
                  @Param("notifyTime") LocalDateTime notifyTime);

    /** READY -> FULFILLED：读者到馆完成借阅。 */
    int markFulfilled(@Param("id") Long id, @Param("handledAt") LocalDateTime handledAt);

    /** READY -> EXPIRED：保留超时未借。 */
    int markExpired(@Param("id") Long id, @Param("handledAt") LocalDateTime handledAt);

    /** WAITING / READY -> CANCELLED：读者取消或管理员清理。 */
    int markCancelled(@Param("id") Long id, @Param("handledAt") LocalDateTime handledAt);

    /** 当前排队占用数（WAITING + READY），应与 book.reserved_qty 一致。 */
    int countQueueByBookId(@Param("bookId") Long bookId);
}
