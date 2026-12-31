package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class Reservation {

    private Long id;
    private Long userId;
    private Long bookId;
    private LocalDateTime reserveTime;
    private String status;
    private LocalDateTime expireTime;
    private LocalDateTime notifyTime;
    private LocalDateTime handledAt;
}
