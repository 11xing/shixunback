package spring.shixunback.service; // 业务层包

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import spring.shixunback.common.BizException;
import spring.shixunback.entity.Book;
import spring.shixunback.entity.BorrowRule;
import spring.shixunback.entity.Loan;
import spring.shixunback.entity.User;
import spring.shixunback.enums.LoanStatus;
import spring.shixunback.mapper.BookMapper;
import spring.shixunback.mapper.BorrowRuleMapper;
import spring.shixunback.mapper.LoanMapper;
import spring.shixunback.mapper.UserMapper;
import spring.shixunback.security.LoginUser;

import java.time.LocalDateTime;

/**
 * 借阅业务：把「查规则 → 锁库存 → 扣可借数 → 写借阅记录」放进同一个事务，
 * 任何一步失败都整体回滚，避免出现“书扣了但没借阅记录”的脏数据。
 */
@Service
public class BorrowService {

    @Autowired private BookMapper bookMapper;
    @Autowired private LoanMapper loanMapper;
    @Autowired private BorrowRuleMapper borrowRuleMapper;
    @Autowired private UserMapper userMapper;

    /**
     * 读者借书
     *
     * @param bookId    图书 id
     * @param loginUser 当前登录用户（未登录为 null）
     * @return 应还时间，供页面提示
     */
    @Transactional(rollbackFor = Exception.class)
    public LocalDateTime borrow(Long bookId, LoginUser loginUser) {
        // 1. 必须登录
        if (loginUser == null || loginUser.getUser() == null) {
            throw new BizException(401, "请先登录后再借阅");
        }

        // 2. 重新查一次用户，信用分、读者类型以数据库当前值为准（登录时缓存的可能是旧值）
        User user = userMapper.selectById(loginUser.getUser().getId());
        if (user == null) {
            throw new BizException(401, "用户不存在，请重新登录");
        }
        if (user.getCreditScore() != null && user.getCreditScore() < 60) {
            throw new BizException("信用分低于 60，暂不能新增借阅");
        }

        // 3. 行锁图书：同一本书的并发借阅在这里排队，避免超借
        Book book = bookMapper.selectByIdForUpdate(bookId);
        if (book == null) {
            throw new BizException(404, "图书不存在");
        }
        if (!"ACTIVE".equals(book.getStatus())) {
            throw new BizException("该图书已下架，暂不能借阅");
        }
        if (book.getAvailableQty() == null || book.getAvailableQty() <= 0) {
            throw new BizException("当前可借册数为 0，暂无法借阅");
        }

        // 4. 同一读者同一本书只能有一条在借记录
        if (loanMapper.selectActiveByUserAndBook(user.getId(), bookId) != null) {
            throw new BizException("你已借阅这本书，无需重复借阅");
        }

        // 5. 按读者类型取借阅规则（本科生 / 研究生 / 教师 / 专科生）
        BorrowRule rule = borrowRuleMapper.selectByReaderType(user.getReaderType());
        if (rule == null) {
            throw new BizException("未配置当前读者类型的借阅规则，请联系管理员");
        }

        // 6. 在借数量不能超过上限
        int borrowing = loanMapper.countBorrowingByUser(user.getId());
        if (borrowing >= rule.getMaxBorrow()) {
            throw new BizException("当前在借 " + borrowing + " 册，已达上限 " + rule.getMaxBorrow() + " 册，请先归还");
        }

        // 7. 有逾期未还的图书时暂停借阅
        LocalDateTime now = LocalDateTime.now();
        for (Loan active : loanMapper.selectByUser(user.getId(), LoanStatus.BORROWING.name())) {
            if (active.getDueAt() != null && active.getDueAt().isBefore(now)) {
                throw new BizException("你有逾期未还的图书，请先归还后再借阅");
            }
        }

        // 8. 乐观锁扣减可借数：版本号被别的请求改过就扣减失败，整个事务回滚
        int decreased = bookMapper.decreaseAvailable(bookId, book.getVersion());
        if (decreased == 0) {
            throw new BizException("库存刚刚发生变化，请刷新后重试");
        }

        // 9. 写借阅记录，应还时间 = 当前时间 + 该读者类型的借期
        LocalDateTime dueAt = now.plusDays(rule.getLoanDays());
        Loan loan = new Loan();
        loan.setUserId(user.getId());
        loan.setBookId(bookId);
        loan.setStatus(LoanStatus.BORROWING.name());
        loan.setBorrowedAt(now);
        loan.setDueAt(dueAt);
        loan.setRenewCount(0);
        try {
            loanMapper.insert(loan);
        } catch (DuplicateKeyException e) {
            // active_loan_key 生成列唯一索引兜底：并发重复提交时拦住第二条 BORROWING
            throw new BizException("你已借阅这本书，无需重复借阅");
        }
        return dueAt;
    }
}
