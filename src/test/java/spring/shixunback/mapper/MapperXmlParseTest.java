package spring.shixunback.mapper;

import org.apache.ibatis.builder.xml.XMLMapperBuilder;
import org.apache.ibatis.session.Configuration;
import org.junit.jupiter.api.Test;

import java.io.InputStream;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

class MapperXmlParseTest {

    private static final String[] MAPPERS = {
            "UserMapper", "RoleMapper", "PermissionMapper", "UserRoleMapper",
            "RolePermissionMapper", "AdminScopeMapper", "BorrowRuleMapper",
            "BookCategoryMapper", "TagMapper", "BookTagMapper", "BookMapper",
            "LoanMapper", "ReservationMapper", "MessageMapper", "CreditLogMapper",
            "OperationLogMapper", "DamageMapper", "StatsMapper"
    };

    @Test
    void allMapperXmlParseAndMatchInterfaces() throws Exception {
        Configuration configuration = new Configuration();
        configuration.setMapUnderscoreToCamelCase(true);

        for (String simpleName : MAPPERS) {
            String resource = "mapper/" + simpleName + ".xml";
            try (InputStream in = getClass().getClassLoader().getResourceAsStream(resource)) {
                assertTrue(in != null, "缺少 XML: " + resource);
                new XMLMapperBuilder(in, configuration, resource, configuration.getSqlFragments()).parse();
            }

            Class<?> iface = Class.forName("spring.shixunback.mapper." + simpleName);
            for (Method method : iface.getDeclaredMethods()) {
                String statement = iface.getName() + "." + method.getName();
                assertTrue(configuration.hasStatement(statement), "接口方法缺少 SQL statement: " + statement);
            }
        }

        List<String> statements = new ArrayList<>(configuration.getMappedStatementNames());
        assertTrue(statements.size() >= 130, "statement 总数异常: " + statements.size());
        System.out.println("Mapper XML 解析通过，statement 总数 = " + statements.size());
    }
}
