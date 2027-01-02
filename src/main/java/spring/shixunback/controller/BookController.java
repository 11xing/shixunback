package spring.shixunback.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.stereotype.Repository;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import spring.shixunback.common.PageResult;
import spring.shixunback.entity.Book;
import spring.shixunback.mapper.BookCategoryMapper;
import spring.shixunback.query.BookQuery;
import spring.shixunback.security.BookService;

@Controller
@RequestMapping("/books")
public class BookController {
    @Autowired
    private BookService bookService;
    @Autowired
    private BookCategoryMapper categoryMapper; // 仅用于检索区"分类下拉"

    /** GET /books  分页 + 检索 + 数据范围 */
    @GetMapping
    public String list(BookQuery query, Model model) {
        PageResult<Book> page = bookService.listBooks(query);
        model.addAttribute("page", page);
        model.addAttribute("query", query);                 // 回填检索框
        model.addAttribute("categories", categoryMapper.selectAll()); // 分类下拉
        return "book/list"; // -> /WEB-INF/jsp/book/list.jsp
    }

    /** GET /books/{id}  详情 */
    @GetMapping("/{id}")
    public String detail(@PathVariable Long id, Model model) {
        Book book = bookService.getById(id);
        model.addAttribute("book", book);
        return "book/detail";
    }
}
