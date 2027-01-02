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

    // 区域筛选类型
    private String scopeType;
    // 区域筛选值
    private String scopeValue;

    // 获取关键字
   public String getKeyword(){
       return keyword;
   }
   // 设置关键字
   public void setKeyword(String keyword) {
       this.keyword = keyword;
   }
   // 获取主分类 ID
    public Long getCategoryId() { return categoryId; }
    // 设置主分类 ID
    public void setCategoryId(Long categoryId) { this.categoryId = categoryId; }
    // 获取标签 ID 集合
    public List<Long> getTagIds() { return tagIds; }
    public void setTagIds(List<Long> tagIds) { this.tagIds = tagIds; }
    // 获取是否只看可借
    public Boolean getAvailableOnly() { return availableOnly; }
    public void setAvailableOnly(Boolean availableOnly) { this.availableOnly = availableOnly; }
    // 获取状态
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    // 获取当前页码
    public Integer getPageNum() { return pageNum; }
    public void setPageNum(Integer pageNum) { this.pageNum = pageNum; }
    // 获取每页条数
    public Integer getPageSize() { return pageSize; }
    public void setPageSize(Integer pageSize) { this.pageSize = pageSize; }
    // 获取区域筛选类型
    public String getScopeType() { return scopeType; }
    public void setScopeType(String scopeType) { this.scopeType = scopeType; }
    // 获取区域筛选值
    public String getScopeValue() { return scopeValue; }
    public void setScopeValue(String scopeValue) { this.scopeValue = scopeValue; }
    // 计算 LIMIT offset, size 的起始行：第 1 页 (1-1)*10=0，第 2 页 10
    public int getOffset() {
       int pn=(pageNum==null || pageNum<1)?1:pageNum;
       int ps=(pageSize==null || pageSize<1)?10:pageSize;
       // 最多允许 100 条
       if(ps>100){
           ps=100;
       }
       // 计算起始行
       return (pn-1)*ps;
    }
}
