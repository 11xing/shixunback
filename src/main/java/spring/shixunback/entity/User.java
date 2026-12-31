package spring.shixunback.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
public class User {
    private Long id;
    private String studentNo;
    private String name;
    private String email;
    private String passwordHash;
    private String readerType;
    private Integer creditScore;
    private String avatarUrl;
    private String college;
    private String grade;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
