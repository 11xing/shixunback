<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags"%>
<c:set var="pageTitle" value="编辑图书 · ${book.title} · 书舟"/>
<c:set var="crumbName" value="管理后台 · 编辑图书"/>
<c:set var="subDesc" value="/admin/books/${book.id}/edit"/>
<c:set var="activeNav" value="admin"/>
<c:set var="showBack" value="false"/>
<%@ include file="../../common/head.jspf" %>

<div class="inner">
  <sec:authorize access="hasAuthority('BTN_ADMIN_BOOK_EDIT')">
    <c:if test="${param.saved eq '1'}">
      <div class="alert a-blue">图书基础信息已保存。</div>
    </c:if>
    <div class="card">
      <div class="card-h">编辑图书 <small>/admin/books/${book.id}/edit · <c:out value="${book.title}"/></small>
        <a class="more" href="${ctx}/admin/books">返回图书管理列表</a>
      </div>

      <div style="display:flex;gap:26px;align-items:flex-start">
        <%-- 封面预览与上传：仅管理员可见；读者端 /books/{id} 只读展示 --%>
        <div style="width:160px;flex:none;text-align:center">
          <c:choose>
            <c:when test="${not empty book.coverUrl}">
              <img id="coverPreview" src="${ctx}${book.coverUrl}" alt="${book.title}"
                   style="width:150px;height:205px;object-fit:cover;border:1px solid var(--line);border-radius:4px">
            </c:when>
            <c:otherwise>
              <div id="coverPreviewBox" style="width:150px;height:205px;border:1px dashed #cbd5e1;border-radius:4px;background:#f8fafc;display:flex;align-items:center;justify-content:center;color:var(--mute)">暂无封面</div>
              <img id="coverPreview" src="" alt="" style="display:none;width:150px;height:205px;object-fit:cover;border:1px solid var(--line);border-radius:4px">
            </c:otherwise>
          </c:choose>
          <div style="margin-top:12px">
            <input type="file" id="coverFile" name="cover" accept="image/jpeg,image/png,image/webp,image/gif" style="width:100%;font-size:11.5px">
          </div>
          <button class="btn" type="button" onclick="uploadCover()" style="margin-top:8px;width:100%">上传封面</button>
          <div id="coverMsg" style="margin-top:6px;font-size:11.5px;color:var(--mute)">支持 JPG/PNG/WEBP/GIF，≤ 5MB</div>
        </div>

        <%-- 基础信息编辑表单：不改 total_qty 与 cover_url --%>
        <form action="${ctx}/admin/books/${book.id}/edit" method="post" style="flex:1;min-width:0">
          <table class="tb">
            <tr><th style="width:110px">书名 *</th><td><input type="text" name="title" value="${book.title}" required style="width:100%"></td></tr>
            <tr><th>作者 *</th><td><input type="text" name="author" value="${book.author}" required style="width:100%"></td></tr>
            <tr><th>ISBN</th><td><input type="text" name="isbn" value="${book.isbn}" style="width:100%"></td></tr>
            <tr><th>主分类</th><td>
              <select name="categoryId" style="width:100%">
                <option value="">未分类</option>
                <c:forEach var="c" items="${categories}">
                  <option value="${c.id}" ${book.categoryId eq c.id ? 'selected' : ''}>${c.name}</option>
                </c:forEach>
              </select>
            </td></tr>
            <tr><th>院系 / 楼层</th><td>
              <input type="text" name="department" value="${book.department}" style="width:48%">
              <input type="text" name="floor" value="${book.floor}" style="width:48%">
            </td></tr>
            <tr><th>上下架状态</th><td>
              <select name="status" style="width:100%">
                <option value="ACTIVE" ${book.status eq 'ACTIVE' ? 'selected' : ''}>ACTIVE 在架</option>
                <option value="OFF_SHELF" ${book.status eq 'OFF_SHELF' ? 'selected' : ''}>OFF_SHELF 已下架</option>
              </select>
            </td></tr>
            <tr><th>内容简介</th><td><textarea name="summary" rows="5" style="width:100%;font-family:inherit;font-size:12.5px"><c:out value="${book.summary}"/></textarea></td></tr>
            <tr><th>库存信息</th><td>总量 ${book.totalQty} 册 · 可借 ${book.availableQty} 册 · 预约保留 ${book.reservedQty} 册（库存由专门业务接口维护，此处不直接改）</td></tr>
            <tr><th>当前封面路径</th><td><code><c:out value="${book.coverUrl}"/></code>（上传后自动更新）</td></tr>
          </table>
          <div style="margin-top:14px;display:flex;gap:10px">
            <button class="btn" type="submit">保存修改</button>
            <a class="btn ghost" href="${ctx}/books/${book.id}">查看读者端详情</a>
          </div>
        </form>
      </div>
    </div>
  </sec:authorize>
  <sec:authorize access="!hasAuthority('BTN_ADMIN_BOOK_EDIT')">
    <div class="card"><div class="empty">无权限：只有图书管理员可编辑图书或上传封面，读者为只读权限。</div></div>
  </sec:authorize>
  <div class="foot">书舟 · /admin/books/{id}/edit 管理员图书编辑与封面上传页</div>
</div>

<script>
function uploadCover(){
  const f=document.getElementById('coverFile').files[0];
  const msg=document.getElementById('coverMsg');
  if(!f){msg.textContent='请先选择一张图片';msg.style.color='#d9534f';return;}
  const fd=new FormData(); fd.append('cover',f);
  fetch('${ctx}/admin/books/${book.id}/cover',{method:'POST',body:fd,headers:{'X-Requested-With':'XMLHttpRequest'}})
    .then(r=>r.json())
    .then(j=>{
      if(j.code===200){
        const img=document.getElementById('coverPreview');
        const box=document.getElementById('coverPreviewBox');
        if(box) box.style.display='none';
        img.style.display='block';
        img.src='${ctx}'+j.data+'?t='+Date.now();
        msg.textContent='封面上传成功，已保存到 '+j.data;
        msg.style.color='#1a9c5b';
      }else{
        msg.textContent='上传失败：'+j.msg;
        msg.style.color='#d9534f';
      }
    })
    .catch(e=>{msg.textContent='上传请求失败：'+e;msg.style.color='#d9534f';});
}
</script>
</body>
</html>
