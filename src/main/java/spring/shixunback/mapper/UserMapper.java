package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.User;
import java.util.List;

public interface UserMapper {

    User selectById(Long id);

    User selectByStudentNo(String studentNo);

    User selectByEmail(String email);

    List<User> selectList(@Param("keyword") String keyword,
                          @Param("readerType") String readerType,
                          @Param("minCredit") Integer minCredit,
                          @Param("maxCredit") Integer maxCredit);

    long countList(@Param("keyword") String keyword,
                   @Param("readerType") String readerType,
                   @Param("minCredit") Integer minCredit,
                   @Param("maxCredit") Integer maxCredit);

    int insert(User user);

    int update(User user);

    int updateCreditScore(@Param("id") Long id, @Param("delta") int delta);

    int setCreditScore(@Param("id") Long id, @Param("score") int score);

    long countAll();
}
