package spring.shixunback.common; // 放到公共包，controller / service / 异常处理都能引用

import lombok.Data; // 引入 Lombok 的 @Data 注解

@Data // 自动生成 getter、setter、toString、equals、hashCode 和无参构造
public class Result<T> { // 泛型类：T 代表本次响应携带的具体业务数据类型
    private int code;    // 状态码：200 成功 / 400 业务错误 / 401 未登录 / 403 无权限 / 500 系统异常
    private String msg;  // 提示文案，供页面弹窗或接口调用方展示
    private T data;      // 真正的业务数据，失败时一般为 null

    // 方法级泛型 <T>：调用处 Result.ok(book) 可自动推断出 Result<Book>
    public static <T> Result<T> ok(T data) {
        Result<T> r = new Result<>();              // 菱形推断，等价于 new Result<T>()
        r.code = 200; r.msg = "success"; r.data = data; // 成功统一返回 200
        return r;
    }

    public static <T> Result<T> ok() { return ok(null); }               // 无数据成功（如新增、删除）
    public static <T> Result<T> fail(String msg) { return fail(400, msg); } // 业务失败默认 400

    // 可指定状态码的失败返回，例如 Result.fail(403, "信用分不足")
    public static <T> Result<T> fail(int code, String msg) {
        Result<T> r = new Result<>();
        r.code = code; r.msg = msg;                // 失败时只写 code 和 msg，data 保持 null
        return r;
    }
}
