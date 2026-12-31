package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class Permission {
    private Long id;
    private String code;
    private String name;
    private String description;
    private String type;
}
