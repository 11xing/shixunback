package spring.shixunback.mapper;

import org.apache.ibatis.annotations.Param;
import spring.shixunback.entity.User;
import java.util.List;

/** 用户表 mapper：登录、注册、读者管理、信用分变更均经此访问。 */
public interface UserMapper {

    User selectById(Long id);

    /** 按学号查登录账号（管理员登录名 admin / libadmin 也存 student_no）。 */
    User selectByStudentNo(String studentNo);

    User selectByEmail(String email);

    /** 后台读者列表：关键字模糊匹配学号/姓名/邮箱，可按读者类型与信用分区间筛选。 */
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

    /**
     * 原子增减信用分，并把结果限制在 [0, 100] 内；
     * 返回影响行数，为 0 表示越界或用户不存在，Service 据此抛业务异常。
     */
    int updateCreditScore(@Param("id") Long id, @Param("delta") int delta);

    /** 管理员人工恢复信用分到指定值。 */
    int setCreditScore(@Param("id") Long id, @Param("score") int score);

    long countAll();
}
