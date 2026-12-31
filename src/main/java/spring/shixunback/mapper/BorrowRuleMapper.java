package spring.shixunback.mapper;

import spring.shixunback.entity.BorrowRule;
import java.util.List;

/** 按读者类型配置的借阅规则 mapper（最大册数、借期、续借、预约保留、逾期扣分）。 */
public interface BorrowRuleMapper {

    BorrowRule selectByReaderType(String readerType);

    List<BorrowRule> selectAll();

    int update(BorrowRule rule);

    /** 初始化或覆盖某读者类型的规则。 */
    int upsert(BorrowRule rule);
}
