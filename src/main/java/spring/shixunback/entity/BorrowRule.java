package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class BorrowRule {
    private String readerType;
    private Integer maxBorrow;
    private Integer loanDays;
    private Integer renewDays;
    private Integer maxRenew;
    private Integer reserveHoldDays;
    private Integer overdueCreditDeduct;
    private LocalDateTime updatedAt;
}
