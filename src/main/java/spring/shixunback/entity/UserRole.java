package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class UserRole {
    private Long userId;
    private Long roleId;
}
