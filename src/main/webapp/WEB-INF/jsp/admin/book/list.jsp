<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags"%>
<c:set var="pageTitle" value="管理后台 · 图书管理 · 书舟"/>
<c:set var="crumbName" value="管理后台 · 图书管理"/>
<c:set var="subDesc" value="/admin/books · 仅管理员"/>
<c:set var="activeNav" value="admin"/>
<c:set var="showBack" value="false"/>
<%@ include file="../../common/head.jspf" %>

<div class="inner">
  <div class="card">
    <div class="card-h">图书管理 <small>共 ${page.total} 条 · 数据范围由 admin_scope 控制</small></div>
    <form class="filters" action="${ctx}/admin/books" method="get">
      <input type="text" name="keyword" value="${query.keyword}" placeholder="书名 / 作者 / ISBN">
      <select name="categoryId">
        <option value="">全部分类</option>
        <c:forEach var="c" items="${categories}">
          <c:if test="${empty c.parentId}"><option value="${c.id}" ${query.categoryId eq c.id ? 'selected' : ''}>${c.name}</option></c:if>
        </c:forEach>
      </select>
      <input type="hidden" name="pageNum" value="1">
      <button class="btn" type="submit">检索</button>
    </form>

    <c:choose>
      <c:when test="${empty page.list}">
        <div class="empty">当前数据范围内没有图书。</div>
      </c:when>
      <c:otherwise>
        <table class="tb">
          <thead>
          <tr><th style="width:64px">封面</th><th>书名 / 作者</th><th style="width:130px">馆藏位置</th>
              <th style="width:120px">库存（总/可借/保留）</th><th style="width:90px">状态</th><th style="width:80px">操作</th></tr>
          </thead>
          <tbody>
          <c:forEach var="b" items="${page.list}">
            <tr>
              <td>
                <c:choose>
                  <c:when test="${not empty b.coverUrl}"><div class="cover"><img src="${ctx}${b.coverUrl}" alt="${b.title}"></div></c:when>
                  <c:otherwise><div class="cover c5" style="font-size:11px">无封面</div></c:otherwise>
                </c:choose>
              </td>
              <td><a class="title" href="${ctx}/books/${b.id}"><c:out value="${b.title}"/></a>
                <div style="color:var(--mute);font-size:12px"><c:out value="${b.author}"/></div></td>
              <td><c:out value="${b.department}"/> <c:out value="${b.floor}"/></td>
              <td class="qty">${b.totalQty} / ${b.availableQty} / ${b.reservedQty}</td>
              <td><c:choose><c:when test="${b.status eq 'ACTIVE'}"><span class="tag t-green">在架</span></c:when>
                  <c:otherwise><span class="tag t-gray">已下架</span></c:otherwise></c:choose></td>
              <td>
                <sec:authorize access="hasAuthority('BTN_ADMIN_BOOK_EDIT')">
                  <a href="${ctx}/admin/books/${b.id}/edit">编辑 / 传封面</a>
                </sec:authorize>
              </td>
            </tr>
          </c:forEach>
          </tbody>
        </table>
      </c:otherwise>
    </c:choose>
  </div>
  <div class="foot">书舟 · /admin/books 管理员图书管理页</div>
</div>
</body>
</html>
