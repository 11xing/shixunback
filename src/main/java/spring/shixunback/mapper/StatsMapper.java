package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import java.util.List;
import java.util.Map;

public interface StatsMapper {

    Map<String, Object> overview(@Param("scopeType") String scopeType,
                                 @Param("scopeValue") String scopeValue);

    List<Map<String, Object>> categoryDistribution(@Param("scopeType") String scopeType,
                                                   @Param("scopeValue") String scopeValue);

    List<Map<String, Object>> hotBooks(@Param("limit") int limit,
                                       @Param("scopeType") String scopeType,
                                       @Param("scopeValue") String scopeValue);

    List<Map<String, Object>> monthlyBorrowTrend(@Param("months") int months,
                                                 @Param("scopeType") String scopeType,
                                                 @Param("scopeValue") String scopeValue);

    List<Map<String, Object>> collectionSummary(@Param("scopeType") String scopeType,
                                                @Param("scopeValue") String scopeValue);
}
