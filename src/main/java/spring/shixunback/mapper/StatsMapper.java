package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import java.util.List;
import java.util.Map;

/**
 * 统计报表 mapper：总览卡片、分类分布、热门图书、借阅趋势、逐本馆藏汇总核对。
 * 所有与图书相关的统计均接受 scopeType / scopeValue，遵守管理员数据范围隔离。
 * 返回 Map 的键统一使用小驼峰命名，方便直接序列化为 JSON 或渲染看板。
 */
public interface StatsMapper {

    /** 看板总览：读者数、书目数、在架数、馆藏/可借/保留册数、在借/逾期/待处理数等。 */
    Map<String, Object> overview(@Param("scopeType") String scopeType,
                                 @Param("scopeValue") String scopeValue);

    /** 按主分类统计书目数与馆藏册数。 */
    List<Map<String, Object>> categoryDistribution(@Param("scopeType") String scopeType,
                                                   @Param("scopeValue") String scopeValue);

    /** 热门图书 TOP N（按历史借阅次数降序）。 */
    List<Map<String, Object>> hotBooks(@Param("limit") int limit,
                                       @Param("scopeType") String scopeType,
                                       @Param("scopeValue") String scopeValue);

    /** 最近 N 个月借阅量趋势。 */
    List<Map<String, Object>> monthlyBorrowTrend(@Param("months") int months,
                                                 @Param("scopeType") String scopeType,
                                                 @Param("scopeValue") String scopeValue);

    /**
     * 逐本馆藏汇总：计算 total_qty - available_qty - reserved_qty 与实际在借数是否一致，
     * 供 /admin/collection-summary 与 JDBC 演示查询交叉核对。
     */
    List<Map<String, Object>> collectionSummary(@Param("scopeType") String scopeType,
                                                @Param("scopeValue") String scopeValue);
}
