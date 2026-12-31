package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class BookTag {
    private Long bookId;
    private Long tagId;
}
