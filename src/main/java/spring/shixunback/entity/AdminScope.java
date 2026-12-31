package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class AdminScope {
    private Long userId;
    private String scopeType;
    private String scopeValue;
}
