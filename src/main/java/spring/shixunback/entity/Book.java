package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class Book {

    private Long id;
    private String isbn;
    private String title;
    private String author;
    private String summary;
    private Long categoryId;
    private Integer totalQty;
    private Integer availableQty;
    private Integer reservedQty;
    private String status;
    private String coverUrl;
    private Integer version;
    private String department;
    private String floor;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
