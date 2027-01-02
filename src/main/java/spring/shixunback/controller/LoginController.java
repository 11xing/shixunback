package spring.shixunback.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import spring.shixunback.entity.Role;
import spring.shixunback.entity.User;
import spring.shixunback.entity.UserRole;
import spring.shixunback.mapper.RoleMapper;
import spring.shixunback.mapper.UserMapper;
import spring.shixunback.mapper.UserRoleMapper;

import java.util.Set;

@Controller
public class LoginController {
    // 静态常量
    private static final Set<String> READER_TYPES = Set.of("UNDERGRAD", "GRAD", "TEACHER", "JUNIOR");
    @Autowired
    private UserMapper userMapper;
    @Autowired private RoleMapper roleMapper;
    @Autowired private UserRoleMapper userRoleMapper;
    @Autowired private PasswordEncoder passwordEncoder;

    @GetMapping("/login")
    // 登录页面
    public String loginPage() { return "login"; }

    @GetMapping("/register")
    // 注册页面
    public String registerPage() { return "register"; }

    @PostMapping("/register")
    // 注册处理
    @Transactional
    public String register(@RequestParam String studentNo, @RequestParam String name,
                           @RequestParam String email, @RequestParam String password,
                           @RequestParam(defaultValue = "UNDERGRAD") String readerType,
                           @RequestParam(required = false) String college,
                           @RequestParam(required = false) String grade,
                           Model model) {// 页面请求：回页面提示，不抛异常（否则会被全局处理器转成 JSON）
        studentNo = studentNo == null ? "" : studentNo.trim();
        name = name == null ? "" : name.trim();
        email = email == null ? "" : email.trim();

        String err = null;
        if (studentNo.isEmpty() || studentNo.length() > 32) err = "学号不能为空且不超过 32 位";
        else if (name.isEmpty() || name.length() > 64) err = "姓名不能为空且不超过 64 位";
        else if (email.isEmpty() || !email.contains("@")) err = "请填写正确邮箱";
        else if (password == null || password.length() < 6 || password.length() > 32) err = "密码长度需 6–32 位";
        else if (!READER_TYPES.contains(readerType)) err = "读者类型不合法";
        else if (userMapper.selectByStudentNo(studentNo) != null) err = "该学号已注册";
        else if (userMapper.selectByEmail(email) != null) err = "该邮箱已注册";

        if (err != null) {              // 页面请求：回页面提示，不抛异常（否则会被全局处理器转成 JSON）
            model.addAttribute("error", err);
            return "register";
        }

        User u = new User();// 创建用户对象
        u.setStudentNo(studentNo);// 设置学号
        u.setName(name);// 设置姓名
        u.setEmail(email);// 设置邮箱
        u.setPasswordHash(passwordEncoder.encode(password));// 设置密码
        u.setReaderType(readerType);// 设置读者类型
        u.setCreditScore(100);          // 初始信用分
        u.setCollege(college);// 设置学院
        u.setGrade(grade);// 设置年级
        userMapper.insert(u);           // useGeneratedKeys 回填 u.id

        Role reader = roleMapper.selectByCode("READER");
        if (reader != null) {           // 注册只绑定 READER，管理角色不开放自注册
            UserRole ur = new UserRole();   // 创建用户角色对象
            ur.setUserId(u.getId());// 设置用户 ID
            ur.setRoleId(reader.getId());// 设置角色 ID
            userRoleMapper.insert(ur);
        }
        return "redirect:/login?registered=1";// 注册成功，重定向到登录页面
    }
}
