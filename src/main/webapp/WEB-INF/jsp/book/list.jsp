<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="pageTitle" value="馆藏检索 · 书舟"/>
<c:set var="crumbName" value="馆藏检索"/>
<c:set var="subDesc" value="/books · 分类 / 关键字 / 仅看可借 / 状态"/>
<c:set var="showBack" value="false"/>
<%@ include file="../common/head.jspf" %>

<div class="inner">
  <div class="card">
    <div class="card-h">馆藏检索 <small>共 ${page.total} 条 · 第 ${page.pageNum} / ${page.pages} 页</small></div>

    <%-- GET /books，参数与 BookQuery 一一对应 --%>
    <form class="filters" action="${ctx}/books" method="get">
      <input type="text" name="keyword" value="${query.keyword}" placeholder="书名 / 作者 / ISBN">
      <select name="categoryId">
        <option value="">全部分类（含子分类）</option>
        <c:forEach var="c" items="${categories}">
          <c:if test="${empty c.parentId}">
            <option value="${c.id}" ${query.categoryId eq c.id ? 'selected' : ''}>${c.name}</option>
          </c:if>
        </c:forEach>
      </select>
      <select name="status">
        <option value="">全部状态</option>
        <option value="ACTIVE" ${query.status eq 'ACTIVE' ? 'selected' : ''}>ACTIVE 在架</option>
        <option value="OFF_SHELF" ${query.status eq 'OFF_SHELF' ? 'selected' : ''}>OFF_SHELF 下架</option>
      </select>
      <label><input type="checkbox" name="availableOnly" value="true" ${query.availableOnly eq true ? 'checked' : ''}> 仅看可借</label>
      <input type="hidden" name="pageNum" value="1">
      <button class="btn" type="submit">检索</button>
      <a class="btn ghost" href="${ctx}/books">重置</a>
    </form>

    <c:choose>
      <c:when test="${empty page.list}">
        <div class="empty">没有符合条件的馆藏图书，请调整检索条件后重试。</div>
      </c:when>
      <c:otherwise>
        <table class="tb">
          <thead>
          <tr>
            <th style="width:64px">封面</th>
            <th>书名 / 作者</th>
            <th style="width:150px">ISBN</th>
            <th style="width:110px">主分类</th>
            <th style="width:120px">馆藏位置</th>
            <th style="width:130px">总量 / 可借 / 保留</th>
            <th style="width:90px">状态</th>
            <th style="width:80px">操作</th>
          </tr>
          </thead>
          <tbody>
          <c:forEach var="b" items="${page.list}" varStatus="s">
            <tr>
              <td>
                <c:choose>
                  <c:when test="${not empty b.coverUrl}">
                    <div class="cover"><img src="${b.coverUrl}" alt="${b.title}"></div>
                  </c:when>
                  <c:otherwise>
                    <div class="cover c${(s.index % 5) + 1}"><c:out value="${b.title}"/></div>
                  </c:otherwise>
                </c:choose>
              </td>
              <td>
                <a class="title" href="${ctx}/books/${b.id}"><c:out value="${b.title}"/></a>
                <div style="color:var(--mute);font-size:12px"><c:out value="${b.author}"/></div>
              </td>
              <td><c:out value="${b.isbn}"/></td>
              <td>
                <c:forEach var="c" items="${categories}">
                  <c:if test="${c.id eq b.categoryId}"><c:out value="${c.name}"/></c:if>
                </c:forEach>
              </td>
              <td><c:out value="${b.department}"/> <c:out value="${b.floor}"/></td>
              <td class="qty">${b.totalQty} / <b class="${b.availableQty eq 0 ? 'zero' : ''}">${b.availableQty}</b> / ${b.reservedQty}</td>
              <td>
                <c:choose>
                  <c:when test="${b.status eq 'ACTIVE'}"><span class="tag t-green">在架</span></c:when>
                  <c:otherwise><span class="tag t-gray">已下架</span></c:otherwise>
                </c:choose>
              </td>
              <td><a href="${ctx}/books/${b.id}">详情</a></td>
            </tr>
          </c:forEach>
          </tbody>
        </table>

        <%-- 分页链接保留当前查询条件 --%>
        <c:url var="baseUrl" value="/books">
          <c:param name="keyword" value="${query.keyword}"/>
          <c:param name="categoryId" value="${query.categoryId}"/>
          <c:param name="availableOnly" value="${query.availableOnly}"/>
          <c:param name="status" value="${query.status}"/>
          <c:param name="pageSize" value="${page.pageSize}"/>
        </c:url>
        <div class="pager">
          <c:choose>
            <c:when test="${page.hasPrev}"><a href="${baseUrl}&amp;pageNum=${page.prev}">上一页</a></c:when>
            <c:otherwise><span class="off">上一页</span></c:otherwise>
          </c:choose>
          <c:forEach begin="1" end="${page.pages}" var="pn">
            <c:choose>
              <c:when test="${pn eq page.pageNum}"><span class="on">${pn}</span></c:when>
              <c:otherwise><a href="${baseUrl}&amp;pageNum=${pn}">${pn}</a></c:otherwise>
            </c:choose>
          </c:forEach>
          <c:choose>
            <c:when test="${page.hasNext}"><a href="${baseUrl}&amp;pageNum=${page.next}">下一页</a></c:when>
            <c:otherwise><span class="off">下一页</span></c:otherwise>
          </c:choose>
          <span class="info">每页 ${page.pageSize} 条 · 共 ${page.total} 条</span>
        </div>
      </c:otherwise>
    </c:choose>
  </div>
  <div class="foot">书舟 · /books 馆藏检索页 · 数据来自 shuzhou 库 book 表</div>
</div>
</body>
</html>
