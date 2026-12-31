package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.BookTag;
import java.util.List;

/** 图书与标签多对多关联 mapper：新增/编辑图书时整体替换标签集合。 */
public interface BookTagMapper {

    List<BookTag> selectByBookId(@Param("bookId") Long bookId);

    List<Long> listTagIdsByBookId(@Param("bookId") Long bookId);

    List<Long> listBookIdsByTagId(@Param("tagId") Long tagId);

    int insert(BookTag bookTag);

    /** 批量绑定标签：在 Service 事务内先调用 deleteByBookId 再调用本方法，实现整体替换。 */
    int insertBatch(@Param("bookId") Long bookId, @Param("tagIds") List<Long> tagIds);

    int deleteByBookId(@Param("bookId") Long bookId);
}
