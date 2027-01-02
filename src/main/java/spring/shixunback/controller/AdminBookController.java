package spring.shixunback.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import spring.shixunback.common.BizException;
import spring.shixunback.common.PageResult;
import spring.shixunback.common.Result;
import spring.shixunback.entity.AdminScope;
import spring.shixunback.entity.Book;
import spring.shixunback.mapper.AdminScopeMapper;
import spring.shixunback.mapper.BookCategoryMapper;
import spring.shixunback.mapper.BookMapper;
import spring.shixunback.query.BookQuery;
import spring.shixunback.security.BookService;
import spring.shixunback.security.DataScopeUtils;
import spring.shixunback.security.LoginUser;
import spring.shixunback.security.SecurityUtils;

import java.io.File;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.List;

/** 管理端图书维护：仅 LIBRARY_ADMIN / SUPER_ADMIN 可进入，读者对书籍信息只读 */
@Controller
@RequestMapping("/admin/books")
public class AdminBookController {

    @Autowired private BookService bookService;
    @Autowired private BookMapper bookMapper;
    @Autowired private BookCategoryMapper categoryMapper;
    @Autowired private AdminScopeMapper adminScopeMapper;
    @Autowired private DataScopeUtils dataScopeUtils;

    @Value("${book.cover-dir:upload/covers}")
    private String coverDir;

    /** GET /admin/books 管理员图书列表（自动按 admin_scope 过滤） */
    @GetMapping
    public String list(BookQuery query, Model model) {
        dataScopeUtils.applyBookScope(query);
        PageResult<Book> page = bookService.listBooks(query);
        model.addAttribute("page", page);
        model.addAttribute("query", query);
        model.addAttribute("categories", categoryMapper.selectAll());
        return "admin/book/list";
    }

    /** GET /admin/books/{id}/edit 进入图书编辑页（含封面上传） */
    @GetMapping("/{id}/edit")
    public String edit(@PathVariable Long id, Model model) {
        Book book = bookMapper.selectById(id);
        if (book == null) throw new BizException(404, "图书不存在");
        checkBookScope(book);
        model.addAttribute("book", book);
        model.addAttribute("categories", categoryMapper.selectAll());
        return "admin/book/edit";
    }

    /** POST /admin/books/{id}/edit 保存书籍基础信息；不改 cover_url、total_qty（库存由专门接口维护） */
    @PostMapping("/{id}/edit")
    @PreAuthorize("hasAuthority('API_ADMIN_BOOK_MANAGE')")
    public String save(@PathVariable Long id,
                       @RequestParam String title,
                       @RequestParam String author,
                       @RequestParam(required = false) String isbn,
                       @RequestParam(required = false) String summary,
                       @RequestParam(required = false) Long categoryId,
                       @RequestParam(required = false) String department,
                       @RequestParam(required = false) String floor,
                       @RequestParam(required = false) String status) {
        Book book = bookMapper.selectById(id);
        if (book == null) throw new BizException(404, "图书不存在");
        checkBookScope(book);
        if (title == null || title.trim().isEmpty()) throw new BizException("书名不能为空");
        book.setTitle(title.trim());
        book.setAuthor(author == null ? "" : author.trim());
        book.setIsbn(isbn);
        book.setSummary(summary);
        book.setCategoryId(categoryId);
        book.setDepartment(department);
        book.setFloor(floor);
        if ("ACTIVE".equals(status) || "OFF_SHELF".equals(status)) book.setStatus(status);
        bookMapper.update(book);
        return "redirect:/admin/books/" + id + "/edit?saved=1";
    }

    /**
     * POST /admin/books/{id}/cover  管理员上传图书封面（multipart/form-data）
     * 读者调用会被 SecurityConfig 的 /admin/** 与 @PreAuthorize 双重拦截（403）
     * 成功返回 {"code":200,"msg":"success","data":"/covers/book-xxx.png"}
     */
    @PostMapping(value = "/{id}/cover", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseBody
    @PreAuthorize("hasAuthority('API_ADMIN_BOOK_MANAGE')")
    public ResponseEntity<Result<String>> uploadCover(@PathVariable Long id, @RequestParam("cover") MultipartFile file) {
        Book book = bookMapper.selectById(id);
        if (book == null) return ResponseEntity.status(404).body(Result.fail(404, "图书不存在"));
        checkBookScope(book);   // 抛 BizException(403) 交给 GlobalExceptionHandler → HTTP 403

        if (file == null || file.isEmpty()) return ResponseEntity.status(400).body(Result.fail(400, "请选择要上传的封面图片"));
        if (file.getSize() > 5L * 1024 * 1024) return ResponseEntity.status(400).body(Result.fail(400, "封面图片不能超过 5MB"));

        String ext = extOf(file);
        if (ext == null) return ResponseEntity.status(400).body(Result.fail(400, "仅支持 JPG、PNG、WEBP、GIF 格式的图片"));

        try {
            File dir = new File(coverDir);
            Files.createDirectories(dir.toPath());
            String filename = "book-" + id + "-" + System.currentTimeMillis() + "." + ext;
            Files.copy(file.getInputStream(), Paths.get(dir.getAbsolutePath(), filename),
                    StandardCopyOption.REPLACE_EXISTING);
            String url = "/covers/" + filename;   // 由 WebConfig 映射到本地目录，读者只读访问
            book.setCoverUrl(url);
            bookMapper.update(book);              // 把 cover_url 写回 book 表
            return ResponseEntity.ok(Result.ok(url));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body(Result.fail(500, "封面保存失败：" + e.getMessage()));
        }
    }

    /** 读取文件头魔数判定真实图片格式，伪造后缀/Content-Type 的文件会被拒绝 */
    private String extOf(MultipartFile file) {
        try (java.io.InputStream in = file.getInputStream()) {
            byte[] h = new byte[12];
            int n = in.read(h);
            if (n < 4) return null;
            // PNG: 89 50 4E 47 0D 0A 1A 0A
            if (n >= 8 && (h[0] & 0xFF) == 0x89 && h[1] == 'P' && h[2] == 'N' && h[3] == 'G'
                    && h[4] == 0x0D && h[5] == 0x0A && h[6] == 0x1A && h[7] == 0x0A) return "png";
            // JPEG: FF D8 FF
            if ((h[0] & 0xFF) == 0xFF && (h[1] & 0xFF) == 0xD8 && (h[2] & 0xFF) == 0xFF) return "jpg";
            // GIF: GIF87a / GIF89a
            if (n >= 6 && h[0] == 'G' && h[1] == 'I' && h[2] == 'F' && h[3] == '8'
                    && (h[4] == '7' || h[4] == '9') && h[5] == 'a') return "gif";
            // WEBP: RIFF....WEBP
            if (n >= 12 && h[0] == 'R' && h[1] == 'I' && h[2] == 'F' && h[3] == 'F'
                    && h[8] == 'W' && h[9] == 'E' && h[10] == 'B' && h[11] == 'P') return "webp";
            return null;
        } catch (Exception e) {
            return null;
        }
    }

    /** 校验管理员角色与数据范围：SUPER_ADMIN 不限；LIBRARY_ADMIN 只能改管辖院系/楼层的图书 */
    private void checkBookScope(Book book) {
        LoginUser lu = SecurityUtils.getLoginUser();
        if (lu == null) throw new BizException(401, "请先登录");
        List<String> roles = lu.getRoles();
        if (roles == null || (!roles.contains("LIBRARY_ADMIN") && !roles.contains("SUPER_ADMIN"))) {
            throw new BizException(403, "读者只有只读权限，不能编辑图书或上传封面");
        }
        if (roles.contains("SUPER_ADMIN")) return;
        AdminScope scope = adminScopeMapper.selectByUserId(lu.getUser().getId());
        if (scope == null || "ALL".equals(scope.getScopeType()) || "LIBRARY".equals(scope.getScopeType())) return;
        if ("DEPARTMENT".equals(scope.getScopeType()) && !scope.getScopeValue().equals(book.getDepartment())) {
            throw new BizException(403, "超出管辖院系范围");
        }
        if ("FLOOR".equals(scope.getScopeType()) && !scope.getScopeValue().equals(book.getFloor())) {
            throw new BizException(403, "超出管辖楼层范围");
        }
    }
}
