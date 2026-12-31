package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class CreditLog {

    private Long id;
    private Long userId;
    private Long loanId;
    private Integer changeAmount;
    private String reason;
    private String changeType;
    private LocalDate bizDate;
    private String description;
    private LocalDateTime createdAt;
}
