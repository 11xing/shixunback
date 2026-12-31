package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Message;
import java.util.List;

/** 站内消息中心 mapper：预约到馆、逾期提醒、下架通知等。 */
public interface MessageMapper {

    int insert(Message message);

    Message selectById(Long id);

    /** 读者消息列表：isRead 为 null 表示全部；limit 为 null 表示不限条数。 */
    List<Message> selectByUser(@Param("userId") Long userId,
                               @Param("isRead") Integer isRead,
                               @Param("limit") Integer limit);

    int countUnreadByUser(@Param("userId") Long userId);

    /** 单条已读：带 userId 条件避免越权标记他人消息。 */
    int markRead(@Param("id") Long id, @Param("userId") Long userId);

    int markAllRead(@Param("userId") Long userId);

    int deleteById(Long id);
}
