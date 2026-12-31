package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class RolePermission {
    private Long roleId;
    private Long permissionId;
}
