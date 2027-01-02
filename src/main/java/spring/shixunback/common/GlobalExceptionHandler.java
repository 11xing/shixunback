package spring.shixunback.common; // 公共包

import org.springframework.http.ResponseEntity; // 用 ResponseEntity 才能同时写回真实 HTTP 状态码与 JSON 体
import org.springframework.security.access.AccessDeniedException; // Spring Security 权限不足异常（403）
import org.springframework.web.bind.annotation.ExceptionHandler;  // 声明处理哪一类异常
import org.springframework.web.bind.annotation.RestControllerAdvice; // 全局异常通知 + 返回 JSON
import org.springframework.web.multipart.MaxUploadSizeExceededException; // 上传文件超过 multipart 限制时抛出

@RestControllerAdvice // 等价于 @ControllerAdvice + @ResponseBody：拦截所有 Controller 异常并序列化为 JSON
public class GlobalExceptionHandler {
    // 优先精确匹配我们抛出的业务异常，返回业务码与提示语，同时把 HTTP 状态设为业务码
    @ExceptionHandler(BizException.class)
    public ResponseEntity<Result<Void>> handleBiz(BizException e) {
        // 例如 403 越权时 HTTP 状态也是 403，不再是“HTTP 200 但 body 里 code=403”
        return ResponseEntity.status(e.getCode()).body(Result.fail(e.getCode(), e.getMessage()));
    }

    // 已登录但权限不足时由 Spring Security 抛出，统一转成 HTTP 403
    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<Result<Void>> handleDenied(AccessDeniedException e) {
        return ResponseEntity.status(403).body(Result.fail(403, "无权限访问"));
    }

    // 上传文件超过 5MB 时单独捕获，返回 400 而不是兜底成 500
    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ResponseEntity<Result<Void>> handleTooLarge(MaxUploadSizeExceededException e) {
        return ResponseEntity.status(400).body(Result.fail(400, "上传文件超过 5MB 限制"));
    }

    // 兜底处理其余未预期异常：先打印堆栈便于排查，再返回 HTTP 500
    @ExceptionHandler(Exception.class)
    public ResponseEntity<Result<Void>> handleOther(Exception e) {
        e.printStackTrace(); // 实训阶段打印控制台；正式项目可换成日志框架
        return ResponseEntity.status(500).body(Result.fail(500, "系统异常：" + e.getMessage()));
    }
}
