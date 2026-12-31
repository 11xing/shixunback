package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.Message;
import java.util.List;

public interface MessageMapper {

    int insert(Message message);

    Message selectById(Long id);

    List<Message> selectByUser(@Param("userId") Long userId,
                               @Param("isRead") Integer isRead,
                               @Param("limit") Integer limit);

    int countUnreadByUser(@Param("userId") Long userId);

    int markRead(@Param("id") Long id, @Param("userId") Long userId);

    int markAllRead(@Param("userId") Long userId);

    int deleteById(Long id);
}
