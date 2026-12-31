package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.OperationLog;
import java.time.LocalDateTime;
import java.util.List;

/** 操作审计日志 mapper：AOP 自动落库 + 后台按条件检索。 */
public interface OperationLogMapper {

    int insert(OperationLog operationLog);

    OperationLog selectById(Long id);

    List<OperationLog> selectByQuery(@Param("userId") Long userId,
                                     @Param("roleCode") String roleCode,
                                     @Param("module") String module,
                                     @Param("action") String action,
                                     @Param("fromTime") LocalDateTime fromTime,
                                     @Param("toTime") LocalDateTime toTime,
                                     @Param("offset") Integer offset,
                                     @Param("limit") Integer limit);

    long countByQuery(@Param("userId") Long userId,
                      @Param("roleCode") String roleCode,
                      @Param("module") String module,
                      @Param("action") String action,
                      @Param("fromTime") LocalDateTime fromTime,
                      @Param("toTime") LocalDateTime toTime);

    /** 日志清理（定时任务可按保留期调用）。 */
    int deleteBefore(@Param("before") LocalDateTime before);
}
