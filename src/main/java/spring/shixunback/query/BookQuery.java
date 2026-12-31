package spring.shixunback.query; // 查询条件对象包

import lombok.Data;    // 生成 getter / setter 等
import java.util.List; // 多标签 id 集合

@Data // 自动生成 getter、setter、toString 等
public class BookQuery {
    // 用包装类型 Integer 而非 int：未传参时为 null，便于 MyBatis 用 <if test="pageNum != null"> 判断
    private Integer pageNum = 1;     // 当前页码，默认第 1 页
    private Integer pageSize = 10;   // 每页条数，默认 10 条

    private String keyword;          // 书名 / 作者 / ISBN 模糊检索关键字
    private Long categoryId;         // 主分类筛选（查询时含其子分类）
    private List<Long> tagIds;       // 多标签筛选
    private Boolean availableOnly;   // 是否只看可借（available_qty > 0）
    private String status;           // 状态筛选：ACTIVE 上架 / OFF_SHELF 下架

    // 不是数据库字段，但 MyBatis XML 中可直接写 #{query.offset} 调用这个 getter
    // 计算 LIMIT offset, size 的起始行：第 1 页 (1-1)*10=0，第 2 页 10
    public int getOffset() { return (pageNum - 1) * pageSize; }
}
