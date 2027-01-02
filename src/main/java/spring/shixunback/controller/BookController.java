package spring.shixunback.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import spring.shixunback.common.PageResult;
import spring.shixunback.entity.Book;
import spring.shixunback.entity.BookCategory;
import spring.shixunback.entity.BorrowRule;
import spring.shixunback.entity.Loan;
import spring.shixunback.entity.User;
import spring.shixunback.mapper.BookCategoryMapper;
import spring.shixunback.mapper.BorrowRuleMapper;
import spring.shixunback.mapper.LoanMapper;
import spring.shixunback.mapper.UserMapper;
import spring.shixunback.query.BookQuery;
import spring.shixunback.security.BookService;
import spring.shixunback.security.LoginUser;
import spring.shixunback.security.SecurityUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Controller
@RequestMapping("/books")
public class BookController {
    @Autowired
    private BookService bookService;
    @Autowired
    private BookCategoryMapper categoryMapper; // 仅用于检索区"分类下拉"、详情页分类名
    @Autowired
    private UserMapper userMapper;             // 详情页取当前读者最新信用分/读者类型
    @Autowired
    private BorrowRuleMapper borrowRuleMapper; // 详情页展示借阅规则
    @Autowired
    private LoanMapper loanMapper;             // 详情页判断在借 / 额度 / 逾期

    /** GET /books  分页 + 检索 + 数据范围 */
    @GetMapping
    public String list(BookQuery query, Model model) {
        PageResult<Book> page = bookService.listBooks(query);
        model.addAttribute("page", page);
        model.addAttribute("query", query);                 // 回填检索框
        model.addAttribute("categories", categoryMapper.selectAll()); // 分类下拉
        return "book/list"; // -> /WEB-INF/jsp/book/list.jsp
    }

    /** GET /books/{id}  详情（含借阅按钮状态） */
    @GetMapping("/{id}")
    public String detail(@PathVariable Long id, Model model) {
        Book book = bookService.getById(id);
        model.addAttribute("book", book);
        if (book == null) {
            return "book/detail";
        }

        // 分类名（book.category_id -> book_category.name）
        if (book.getCategoryId() != null) {
            BookCategory category = categoryMapper.selectById(book.getCategoryId());
            if (category != null) {
                model.addAttribute("categoryName", category.getName());
            }
        }

        // 未登录：只能看详情，借阅按钮显示为「登录后借阅」
        LoginUser loginUser = SecurityUtils.getLoginUser();
        if (loginUser == null || loginUser.getUser() == null) {
            model.addAttribute("borrowState", resolveState(book, null, null, false, 0, false));
            return "book/detail";
        }

        // 已登录：取最新的读者信息、借阅规则、当前在借数与逾期情况
        User me = userMapper.selectById(loginUser.getUser().getId());
        BorrowRule rule = me == null ? null : borrowRuleMapper.selectByReaderType(me.getReaderType());
        boolean alreadyBorrowed = me != null && loanMapper.selectActiveByUserAndBook(me.getId(), id) != null;
        int borrowingCount = me == null ? 0 : loanMapper.countBorrowingByUser(me.getId());
        boolean hasOverdue = false;
        if (me != null) {
            for (Loan loan : loanMapper.selectByUser(me.getId(), "BORROWING")) {
                if (loan.getDueAt() != null && loan.getDueAt().isBefore(LocalDateTime.now())) {
                    hasOverdue = true;
                    break;
                }
            }
        }

        model.addAttribute("me", me);
        model.addAttribute("rule", rule);
        model.addAttribute("borrowingCount", borrowingCount);
        model.addAttribute("alreadyBorrowed", alreadyBorrowed);
        model.addAttribute("hasOverdue", hasOverdue);
        model.addAttribute("expectDueDate", rule == null ? null : LocalDate.now().plusDays(rule.getLoanDays()));
        model.addAttribute("borrowState", resolveState(book, me, rule, alreadyBorrowed, borrowingCount, hasOverdue));
        return "book/detail";
    }

    /**
     * 计算详情页借阅按钮状态（与 BorrowService 的校验顺序保持一致，前端能提前告知原因）：
     * OFF_SHELF 已下架 / NO_STOCK 无可借 / NEED_LOGIN 未登录 / CREDIT_LOW 信用分不足 /
     * ALREADY_BORROWED 已借阅 / OVERDUE 有逾期 / NO_RULE 无规则 / LIMIT_REACHED 达上限 / CAN_BORROW 可借
     */
    private String resolveState(Book book, User me, BorrowRule rule, boolean alreadyBorrowed,
                                int borrowingCount, boolean hasOverdue) {
        if (!"ACTIVE".equals(book.getStatus())) return "OFF_SHELF";
        if (book.getAvailableQty() == null || book.getAvailableQty() <= 0) return "NO_STOCK";
        if (me == null) return "NEED_LOGIN";
        if (me.getCreditScore() != null && me.getCreditScore() < 60) return "CREDIT_LOW";
        if (alreadyBorrowed) return "ALREADY_BORROWED";
        if (rule == null) return "NO_RULE";
        if (hasOverdue) return "OVERDUE";
        if (borrowingCount >= rule.getMaxBorrow()) return "LIMIT_REACHED";
        return "CAN_BORROW";
    }
}
