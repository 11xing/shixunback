package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.BookTag;
import java.util.List;

public interface BookTagMapper {

    List<BookTag> selectByBookId(@Param("bookId") Long bookId);

    List<Long> listTagIdsByBookId(@Param("bookId") Long bookId);

    List<Long> listBookIdsByTagId(@Param("tagId") Long tagId);

    int insert(BookTag bookTag);

    int insertBatch(@Param("bookId") Long bookId, @Param("tagIds") List<Long> tagIds);

    int deleteByBookId(@Param("bookId") Long bookId);
}
