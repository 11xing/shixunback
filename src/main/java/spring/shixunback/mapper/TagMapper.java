package spring.shixunback.mapper;

import spring.shixunback.entity.Tag;
import java.util.List;

public interface TagMapper {

    Tag selectById(Long id);

    Tag selectByName(String name);

    List<Tag> selectAll();

    int insert(Tag tag);

    int update(Tag tag);

    int deleteById(Long id);
}
