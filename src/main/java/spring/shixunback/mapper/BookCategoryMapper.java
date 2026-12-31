package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.BookCategory;
import java.util.List;

/** 多级图书分类树 mapper：parent_id 构成树，支持查所有后代分类 id。 */
public interface BookCategoryMapper {

    BookCategory selectById(Long id);

    List<BookCategory> selectAll();

    List<BookCategory> selectByParentId(@Param("parentId") Long parentId);

    /** 含自身在内的所有后代分类 id（用于按父分类检索图书）。 */
    List<Long> selectDescendantIds(@Param("parentId") Long parentId);

    int insert(BookCategory category);

    int update(BookCategory category);

    int deleteById(Long id);

    long countByParentId(@Param("parentId") Long parentId);
}
