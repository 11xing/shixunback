# shixunback - 书舟在线图书借阅管理系统后端

## 技术栈

Spring Boot 2.7.18 / Spring MVC / MyBatis 2.3.1 / Spring Security / MySQL 8 / Java 17 / Maven（WAR）

## 快速启动

1. 启动 MySQL 8，创建数据库并导入初始化脚本：

```bash
mysql -uroot -p < sql/shuzhou.sql
```

2. 按本机情况修改 `src/main/resources/application.yaml` 中的数据库连接与账号密码。

3. 运行启动类 `spring.shixunback.ShixunbackApplication`（默认端口 8080）。

## Mapper 层说明

Mapper 层已完整实现并合入 `main` 分支，共 37 个文件、216 条 SQL statement：

- 接口：`src/main/java/spring/shixunback/mapper/`（18 个，含 17 张表与 StatsMapper）
- XML：`src/main/resources/mapper/`（18 个）
- 契约测试：`src/test/java/spring/shixunback/mapper/MapperXmlParseTest.java`

对应提交：`c9f7287`（实现）、`32ad055`（去除注释）。建库脚本见 `sql/shuzhou.sql`（最初由 `ab58dad` 引入，后经队友更新）。

## Service 层对接约定

- 库存变更先调用 `BookMapper.selectByIdForUpdate(id)` 获取行锁与 `version`，再调用 `decreaseAvailable / increaseAvailable / reserveCopy / releaseReservedCopy / consumeReservedForBorrow / adjustTotalQty`，并检查返回行数是否为 1（为 0 表示乐观锁冲突或条件不满足，需抛异常回滚）。
- 加锁顺序统一为 book 再 loan / reservation，避免死锁。
- 预约状态流转方法 `markReady / markFulfilled / markExpired / markCancelled` 的 WHERE 条件带原状态，重复调用返回 0，天然幂等。
- 信用分扣减前先用 `CreditLogMapper.existsByLoanDateType` 预检，配合唯一键保证同一天同类型只扣一次；`UserMapper.updateCreditScore` 将分数限制在 [0,100]。
- 列表与统计查询传 `scopeType`（DEPARTMENT / FLOOR；ALL 或 null 不限）与 `scopeValue`。
- `BookQuery` 提供 `pageNum / pageSize / getOffset()`；多标签筛选取交集，分类筛选覆盖两级子分类。
- `StatsMapper` 返回 Map，键名为小驼峰。

## 质量验证

- Maven 编译与 `MapperXmlParseTest` 通过（216 条 statement 与接口方法一一匹配）。
- 静态映射一致性检查通过。
- MySQL 8.4 独立临时库真实 SQL 烟测 55/55 通过。
