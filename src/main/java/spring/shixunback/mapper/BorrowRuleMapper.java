package spring.shixunback.mapper;

import spring.shixunback.entity.BorrowRule;
import java.util.List;

public interface BorrowRuleMapper {

    BorrowRule selectByReaderType(String readerType);

    List<BorrowRule> selectAll();

    int update(BorrowRule rule);

    int upsert(BorrowRule rule);
}
