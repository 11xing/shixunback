package spring.shixunback.common; // 公共包

import lombok.Data;   // 生成 getter / setter 等
import java.util.List; // 列表集合

@Data // 自动生成 getter、setter、toString 等
public class PageResult<T> { // 泛型类：T 是每页中的数据类型，如 Book
    private List<T> list;     // 当前页的数据集合
    private long total;       // 符合条件的总记录数（用 long 避免 COUNT(*) 溢出）
    private int pageNum;      // 当前页码，回传给前端做分页控件
    private int pageSize;     // 每页条数
    private int pages;        // 总页数

    // 由 Service 传入查询结果、总数和分页参数
    public PageResult(List<T> list, long total, int pageNum, int pageSize) {
        this.list = list; this.total = total;          // 数据集合与总数
        this.pageNum = pageNum; this.pageSize = pageSize; // 分页参数原样回传
    }
    public int getPages(){
        return pageSize<=0?0:(int)((total+pageSize-1)/pageSize);
    }
    /** 上一页页码，最小为 1 */
    public int getPrev() { return pageNum > 1 ? pageNum - 1 : 1; }
    /** 下一页页码，最大为总页数 */
    public int getNext() { return pageNum < getPages() ? pageNum + 1 : getPages(); }
    /** 是否还有下一页，JSP 用来禁用「下一页」按钮 */
    public boolean getHasNext() { return pageNum < getPages(); }
    public boolean getHasPrev() { return pageNum > 1; }

    public List<T> getList() { return list; }
    public long getTotal() { return total; }
    public int getPageNum() { return pageNum; }
    public int getPageSize() { return pageSize; }
}
