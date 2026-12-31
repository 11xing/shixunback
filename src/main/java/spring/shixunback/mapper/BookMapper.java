package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Book;
import spring.shixunback.query.BookQuery;
import java.util.List;

public interface BookMapper {

    Book selectById(Long id);

    Book selectByIdForUpdate(@Param("id") Long id);

    List<Book> selectByQuery(@Param("query") BookQuery query,
                             @Param("scopeType") String scopeType,
                             @Param("scopeValue") String scopeValue);

    long countByQuery(@Param("query") BookQuery query,
                      @Param("scopeType") String scopeType,
                      @Param("scopeValue") String scopeValue);

    int insert(Book book);

    int update(Book book);

    int deleteById(Long id);

    int decreaseAvailable(@Param("id") Long id, @Param("version") Integer version);

    int increaseAvailable(@Param("id") Long id, @Param("version") Integer version);

    int reserveCopy(@Param("id") Long id, @Param("version") Integer version);

    int releaseReservedCopy(@Param("id") Long id, @Param("version") Integer version);

    int consumeReservedForBorrow(@Param("id") Long id, @Param("version") Integer version);

    int setStatus(@Param("id") Long id, @Param("status") String status, @Param("version") Integer version);

    int adjustTotalQty(@Param("id") Long id, @Param("totalQty") Integer totalQty,
                       @Param("version") Integer version);
}
