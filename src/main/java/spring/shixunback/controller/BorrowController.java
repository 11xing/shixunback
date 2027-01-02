package spring.shixunback.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import spring.shixunback.common.BizException;
import spring.shixunback.security.LoginUser;
import spring.shixunback.security.SecurityUtils;
import spring.shixunback.service.BorrowService;

import java.time.LocalDateTime;

@Controller
@RequestMapping("/books")
public class BorrowController {

    @Autowired
    private BorrowService borrowService;

    /**
     * POST /books/{id}/borrow
     * 详情页「立即借阅」表单提交：成功后重定向回详情页并带 flash 提示。
     */
    @PostMapping("/{id}/borrow")
    @PreAuthorize("hasAuthority('API_LOAN_CREATE')")
    public String borrow(@PathVariable Long id, RedirectAttributes ra) {
        LoginUser loginUser = SecurityUtils.getLoginUser();
        try {
            LocalDateTime dueAt = borrowService.borrow(id, loginUser);
            ra.addFlashAttribute("okMsg", "借阅成功，应还日期为 " + dueAt.toLocalDate() + "。");
        } catch (BizException e) {
            ra.addFlashAttribute("errMsg", e.getMessage());
        }
        return "redirect:/books/" + id;
    }
}
