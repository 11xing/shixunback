package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class BookCategory {
    private Long id;
    private Long parentId;
    private String name;
    private String code;
}
