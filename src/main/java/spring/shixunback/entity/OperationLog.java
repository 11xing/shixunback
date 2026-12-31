package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class OperationLog {

    private Long id;
    private Long userId;
    private String roleCode;
    private String module;
    private String action;
    private String targetType;
    private Long targetId;
    private String ip;
    private String detail;
    private LocalDateTime createdAt;
}
