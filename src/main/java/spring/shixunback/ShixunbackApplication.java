package spring.shixunback;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.web.servlet.support.SpringBootServletInitializer;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@MapperScan("spring.shixunback.mapper")
@EnableScheduling
public class ShixunbackApplication extends SpringBootServletInitializer {

    public static void main(String[] args) {
        SpringApplication.run(ShixunbackApplication.class, args);
    }

    @Override
    protected SpringApplicationBuilder configure(SpringApplicationBuilder builder) {
        return builder.sources(ShixunbackApplication.class);
    }

}
