package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class Damage {

    private Long id;
    private Long loanId;
    private Long userId;
    private Long bookId;
    private String type;
    private String description;
    private BigDecimal compensation;
    private String status;
    private Long handledBy;
    private LocalDateTime handledAt;
    private LocalDateTime createdAt;
}
