package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class Loan {

    private Long id;
    private Long userId;
    private Long bookId;
    private String status;
    private LocalDateTime borrowedAt;
    private LocalDateTime dueAt;
    private LocalDateTime returnedAt;
    private Integer renewCount;
    private LocalDate lastOverdueDate;
}
