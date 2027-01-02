package spring.shixunback.security;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import spring.shixunback.common.PageResult;
import spring.shixunback.entity.Book;
import spring.shixunback.mapper.BookMapper;
import spring.shixunback.query.BookQuery;

import java.util.List;

@Service
public class BookService {
    @Autowired private BookMapper bookMapper;
    @Autowired private DataScopeUtils dataScopeUtils;

    /** 图书列表：先注入数据范围，再查列表+总数，组装分页 */
    public PageResult<Book> listBooks(BookQuery query) {
        dataScopeUtils.applyBookScope(query);          // ① 塞 scopeType/scopeValue
        List<Book> list = bookMapper.selectByQuery(query, query.getScopeType(), query.getScopeValue()); // ② 查当前页
        long total = bookMapper.countByQuery(query, query.getScopeType(), query.getScopeValue());       // ③ 查总数
        return new PageResult<>(list, total, query.getPageNum(), query.getPageSize());
    }

    public Book getById(Long id) {
        return bookMapper.selectById(id);
    }
}
