package spring.shixunback.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.io.File;

/** 静态资源配置：把管理员上传的图书封面暴露为 /covers/**（读者只读） */
@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Value("${book.cover-dir:upload/covers}")
    private String coverDir;

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // Windows/Linux 统一转成 /，保证 file: 前缀后是合法路径
        String location = new File(coverDir).getAbsolutePath().replace("\\", "/");
        if (!location.endsWith("/")) location += "/";
        registry.addResourceHandler("/covers/**").addResourceLocations("file:" + location);
    }
}
