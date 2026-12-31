package spring.shixunback.common; // 公共包

import org.springframework.security.access.AccessDeniedException; // Spring Security 权限不足异常（403）
import org.springframework.web.bind.annotation.ExceptionHandler;  // 声明处理哪一类异常
import org.springframework.web.bind.annotation.RestControllerAdvice; // 全局异常通知 + 返回 JSON

@RestControllerAdvice // 等价于 @ControllerAdvice + @ResponseBody：拦截所有 Controller 异常并序列化为 JSON
public class GlobalExceptionHandler {
    // 优先精确匹配我们抛出的业务异常，返回业务码与提示语
    @ExceptionHandler(BizException.class)
    public Result<Void> handleBiz(BizException e) {
        return Result.fail(e.getCode(), e.getMessage()); // 例如 {"code":400,"msg":"已有在借记录","data":null}
    }

    // 已登录但权限不足时由 Spring Security 抛出，统一转成 403
    @ExceptionHandler(AccessDeniedException.class)
    public Result<Void> handleDenied(AccessDeniedException e) {
        return Result.fail(403, "无权限访问");
    }

    // 兜底处理其余未预期异常：先打印堆栈便于排查，再返回 500
    @ExceptionHandler(Exception.class)
    public Result<Void> handleOther(Exception e) {
        e.printStackTrace(); // 实训阶段打印控制台；正式项目可换成日志框架
        return Result.fail(500, "系统异常：" + e.getMessage());
    }
}
