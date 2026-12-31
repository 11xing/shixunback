package spring.shixunback.common; // 公共包

import lombok.Getter; // 只生成 getter，不生成 setter

@Getter // 为 code 生成 getCode()
public class BizException extends RuntimeException { // 运行时异常：方法签名无需 throws；Spring 事务默认对 RuntimeException 回滚
    private final int code; // final 保证状态码创建后不可修改，@Getter 提供只读访问

    public BizException(String msg) { this(400, msg); } // 单参数构造：默认业务错误码 400

    // super(msg) 把消息传给父类，供 e.getMessage() 读取；同时保存自定义状态码
    public BizException(int code, String msg) { super(msg); this.code = code; }
}
