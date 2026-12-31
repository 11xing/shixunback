package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class Role {
    private Long id;
    private String code;
    private String name;
    private String description;
    private LocalDateTime createdAt;
}
