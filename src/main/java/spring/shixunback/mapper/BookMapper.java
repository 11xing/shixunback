package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Book;
import spring.shixunback.query.BookQuery;
import java.util.List;

/**
 * 图书表 mapper（核心）。
 *
 * 库存恒等式：total_qty = available_qty + reserved_qty + 在借(BORROWING)记录数
 * 所有文档库存变更必须通过下方带 version 乐观锁的原子方法执行，禁止先查后覆盖整行，
 * 这样并发借书 / 预约 / 还书时不会互相覆盖造成库存漂移。
 */
public interface BookMapper {

    Book selectById(Long id);

    /** SELECT ... FOR UPDATE：事务内先锁图书行，再加锁借阅/预约行，统一锁序避免死锁。 */
    Book selectByIdForUpdate(@Param("id") Long id);

    /**
     * 高级检索与分页：支持关键字、分类（含子分类）、多标签交集、仅可借、状态，
     * 以及管理员数据范围（scopeType = DEPARTMENT / FLOOR，ALL 或 null 表示不限）。
     */
    List<Book> selectByQuery(@Param("query") BookQuery query,
                             @Param("scopeType") String scopeType,
                             @Param("scopeValue") String scopeValue);

    long countByQuery(@Param("query") BookQuery query,
                      @Param("scopeType") String scopeType,
                      @Param("scopeValue") String scopeValue);

    int insert(Book book);

    int update(Book book);

    int deleteById(Long id);

    /** 借书：available_qty - 1，version + 1；仅 ACTIVE 且可借量大于 0 时成功。 */
    int decreaseAvailable(@Param("id") Long id, @Param("version") Integer version);

    /** 还书：available_qty + 1，version + 1；不得超过馆藏总量。 */
    int increaseAvailable(@Param("id") Long id, @Param("version") Integer version);

    /** 预约占位：available_qty - 1、reserved_qty + 1，version + 1。 */
    int reserveCopy(@Param("id") Long id, @Param("version") Integer version);

    /** 取消/超时释放 READY 占位：reserved_qty - 1、available_qty + 1。 */
    int releaseReservedCopy(@Param("id") Long id, @Param("version") Integer version);

    /** READY 预约到馆借阅：reserved_qty - 1（书已交给读者，可借量不变）。 */
    int consumeReservedForBorrow(@Param("id") Long id, @Param("version") Integer version);

    /** 上架 / 下架。 */
    int setStatus(@Param("id") Long id, @Param("status") String status, @Param("version") Integer version);

    /** 调整馆藏总量：增量同步到可借量，且新总量不得小于在借册数。 */
    int adjustTotalQty(@Param("id") Long id, @Param("totalQty") Integer totalQty,
                       @Param("version") Integer version);
}
