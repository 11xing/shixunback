<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:set var="pageTitle" value="${book.title} · 图书详情 · 书舟"/>
<c:set var="crumbName" value="图书详情"/>
<c:set var="subDesc" value="/books/${book.id}"/>
<c:set var="showBack" value="true"/>
<%@ include file="../common/head.jspf" %>

<div class="inner">
  <c:choose>
    <c:when test="${empty book}">
      <div class="bd-panel">
        <div class="empty">未找到该图书，<a href="${ctx}/books">返回馆藏检索</a>。</div>
      </div>
    </c:when>
    <c:otherwise>

      <%-- 借阅结果提示：POST 重定向后的 flash 消息 --%>
      <c:if test="${not empty okMsg}">
        <div class="bd-flash ok">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M8.5 12.4l2.3 2.3 4.7-4.9"/></svg>
          <span><c:out value="${okMsg}"/></span>
        </div>
      </c:if>
      <c:if test="${not empty errMsg}">
        <div class="bd-flash err">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.2"/><circle cx="12" cy="16.3" r=".8" fill="currentColor" stroke="none"/></svg>
          <span><c:out value="${errMsg}"/></span>
        </div>
      </c:if>

      <%-- 主信息卡：封面 + 标题 / 馆藏数据 / 借阅按钮 --%>
      <section class="bd-hero">
        <div class="bd-cover">
          <c:choose>
            <c:when test="${not empty book.coverUrl}">
              <img src="${book.coverUrl}" alt="${book.title}">
            </c:when>
            <c:otherwise>
              <div class="bd-cover-ph">
                <span class="ph-cat"><c:out value="${empty categoryName ? '馆藏图书' : categoryName}"/></span>
                <strong><c:out value="${book.title}"/></strong>
                <span class="ph-author"><c:out value="${book.author}"/></span>
                <span class="ph-brand">书舟 · SHUZHOU LIBRARY</span>
              </div>
            </c:otherwise>
          </c:choose>
        </div>

        <div class="bd-info">
          <div class="bd-meta-top">
            <c:if test="${not empty categoryName}">
              <span class="bd-pill cat"><c:out value="${categoryName}"/></span>
            </c:if>
            <c:choose>
              <c:when test="${book.status eq 'ACTIVE'}"><span class="bd-pill on">在架可借</span></c:when>
              <c:otherwise><span class="bd-pill off">已下架</span></c:otherwise>
            </c:choose>
          </div>

          <h1 class="bd-title"><c:out value="${book.title}"/></h1>

          <div class="bd-sub">
            <span class="bd-sub-item">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M12 12a4 4 0 100-8 4 4 0 000 8z"/><path d="M4.5 20c.7-3.4 3.6-5.5 7.5-5.5s6.8 2.1 7.5 5.5"/></svg>
              <c:out value="${book.author}"/>
            </span>
            <span class="bd-sub-item">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M4 6v14"/><path d="M8 6v14"/><path d="M12 6v14"/><path d="M16 6v14"/><path d="M4 9h4"/><path d="M8 12h4"/><path d="M12 9h4"/><path d="M16 12h4"/></svg>
              ISBN <c:out value="${book.isbn}"/>
            </span>
          </div>

          <p class="bd-lead">
            <c:choose>
              <c:when test="${not empty book.summary}">
                <c:out value="${fn:substring(book.summary, 0, 96)}"/><c:if test="${fn:length(book.summary) gt 96}">…</c:if>
              </c:when>
              <c:otherwise>暂无内容简介。</c:otherwise>
            </c:choose>
          </p>

          <div class="bd-stats">
            <div class="stat">
              <span class="num ${book.availableQty gt 0 ? 'pos' : 'zero'}">${book.availableQty}<i>册</i></span>
              <span class="lbl">当前可借</span>
            </div>
            <div class="stat">
              <span class="num">${book.totalQty}<i>册</i></span>
              <span class="lbl">馆藏总量</span>
            </div>
            <div class="stat">
              <span class="num">${book.reservedQty}<i>册</i></span>
              <span class="lbl">预约保留</span>
            </div>
          </div>

          <div class="bd-facts">
            <span>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M12 21s6.5-5.3 6.5-10.4A6.5 6.5 0 005.5 10.6C5.5 15.7 12 21 12 21z"/><circle cx="12" cy="10.4" r="2.2"/></svg>
              馆藏位置：<b><c:out value="${book.department}"/> <c:out value="${book.floor}"/></b>
            </span>
            <c:if test="${not empty categoryName}">
              <span>
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M4 5.5h7c1 0 1.8.8 1.8 1.8v12c0-.9-.7-1.6-1.6-1.6H4z"/><path d="M20 5.5h-7c-1 0-1.8.8-1.8 1.8v12c0-.9.7-1.6 1.6-1.6H20z"/></svg>
                图书分类：<b><c:out value="${categoryName}"/></b>
              </span>
            </c:if>
          </div>

          <%-- 按状态给出说明条 --%>
          <c:choose>
            <c:when test="${borrowState eq 'CAN_BORROW'}">
              <div class="bd-tip ok">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M8.5 12.4l2.3 2.3 4.7-4.9"/></svg>
                <span>当前可借 ${book.availableQty} 册，今天借阅预计 <b>${expectDueDate}</b> 前归还。</span>
              </div>
            </c:when>
            <c:when test="${borrowState eq 'ALREADY_BORROWED'}">
              <div class="bd-tip info">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 11v5.5"/><circle cx="12" cy="7.8" r=".9" fill="currentColor" stroke="none"/></svg>
                <span>你已借阅本书，归还前不能重复借阅。</span>
              </div>
            </c:when>
            <c:when test="${borrowState eq 'LIMIT_REACHED'}">
              <div class="bd-tip warn">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3.5l9 16H3z"/><path d="M12 10v4"/><circle cx="12" cy="16.7" r=".9" fill="currentColor" stroke="none"/></svg>
                <span>当前在借 ${borrowingCount} 册，已达 ${rule.maxBorrow} 册上限，请先归还后再借。</span>
              </div>
            </c:when>
            <c:when test="${borrowState eq 'OVERDUE'}">
              <div class="bd-tip warn">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3.5l9 16H3z"/><path d="M12 10v4"/><circle cx="12" cy="16.7" r=".9" fill="currentColor" stroke="none"/></svg>
                <span>你有逾期未还的图书，请先归还后再借阅。</span>
              </div>
            </c:when>
            <c:when test="${borrowState eq 'CREDIT_LOW'}">
              <div class="bd-tip warn">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3.5l9 16H3z"/><path d="M12 10v4"/><circle cx="12" cy="16.7" r=".9" fill="currentColor" stroke="none"/></svg>
                <span>信用分低于 60，暂不能新增借阅与预约。</span>
              </div>
            </c:when>
            <c:when test="${borrowState eq 'NO_STOCK'}">
              <div class="bd-tip warn">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 8v4.5"/><circle cx="12" cy="15.8" r=".9" fill="currentColor" stroke="none"/></svg>
                <span>当前可借 0 册，馆藏均已借出或为预约保留，归还后库存会自动更新。</span>
              </div>
            </c:when>
            <c:when test="${borrowState eq 'OFF_SHELF'}">
              <div class="bd-tip warn">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M8.5 15.5l7-7"/></svg>
                <span>该图书已下架，暂不提供借阅。</span>
              </div>
            </c:when>
          </c:choose>

          <div class="bd-action">
            <c:choose>
              <c:when test="${borrowState eq 'CAN_BORROW'}">
                <form class="bd-borrow-form" method="post" action="${ctx}/books/${book.id}/borrow"
                      onsubmit="var b=this.querySelector('button');b.disabled=true;b.innerHTML='借阅处理中…';">
                  <button class="bd-btn-main" type="submit">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M4 5.5h6.5c1 0 1.5.6 1.5 1.5v12c0-.9-.6-1.5-1.5-1.5H4z"/><path d="M20 5.5h-6.5c-1 0-1.5.6-1.5 1.5v12c0-.9.6-1.5 1.5-1.5H20z"/></svg>
                    立即借阅
                  </button>
                </form>
              </c:when>
              <c:when test="${borrowState eq 'NEED_LOGIN'}">
                <a class="bd-btn-main" href="${ctx}/login">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M4 5.5h6.5c1 0 1.5.6 1.5 1.5v12c0-.9-.6-1.5-1.5-1.5H4z"/><path d="M20 5.5h-6.5c-1 0-1.5.6-1.5 1.5v12c0-.9.6-1.5 1.5-1.5H20z"/></svg>
                  登录后借阅
                </a>
              </c:when>
              <c:otherwise>
                <button class="bd-btn-main" type="button" disabled>
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M4 5.5h6.5c1 0 1.5.6 1.5 1.5v12c0-.9-.6-1.5-1.5-1.5H4z"/><path d="M20 5.5h-6.5c-1 0-1.5.6-1.5 1.5v12c0-.9.6-1.5 1.5-1.5H20z"/></svg>
                  <c:choose>
                    <c:when test="${borrowState eq 'OFF_SHELF'}">已下架</c:when>
                    <c:when test="${borrowState eq 'NO_STOCK'}">暂无可借</c:when>
                    <c:when test="${borrowState eq 'ALREADY_BORROWED'}">你已借阅本书</c:when>
                    <c:when test="${borrowState eq 'OVERDUE'}">有逾期图书未还</c:when>
                    <c:when test="${borrowState eq 'CREDIT_LOW'}">信用分不足</c:when>
                    <c:when test="${borrowState eq 'LIMIT_REACHED'}">已达借阅上限</c:when>
                    <c:otherwise>暂不可借</c:otherwise>
                  </c:choose>
                </button>
              </c:otherwise>
            </c:choose>
            <a class="bd-btn-ghost" href="${ctx}/books">返回检索</a>
            <div class="bd-action-note">
              <c:choose>
                <c:when test="${not empty rule}">
                  你的借阅额度：已借 <b>${borrowingCount}</b> / ${rule.maxBorrow} 册 · 借期 ${rule.loanDays} 天 · 可续借 ${rule.maxRenew} 次
                </c:when>
                <c:otherwise>登录后可查看个人借阅额度与借期规则</c:otherwise>
              </c:choose>
            </div>
          </div>
        </div>
      </section>

      <%-- 下方两栏：内容简介 + 馆藏与借阅 --%>
      <div class="bd-grid">
        <section class="bd-panel">
          <h2 class="bd-panel-title">内容简介</h2>
          <%-- 注意：.bd-summary 用了 pre-wrap，标签之间不能留换行和缩进，否则会渲染成空白行 --%>
          <div class="bd-summary"><c:choose><c:when test="${not empty book.summary}"><c:out value="${book.summary}"/></c:when><c:otherwise>暂无内容简介。</c:otherwise></c:choose></div>
        </section>

        <aside class="bd-panel">
          <h2 class="bd-panel-title">馆藏与借阅</h2>
          <ul class="bd-list">
            <li><span>图书分类</span><b><c:out value="${empty categoryName ? '—' : categoryName}"/></b></li>
            <li><span>馆藏位置</span><b><c:out value="${book.department}"/> <c:out value="${book.floor}"/></b></li>
            <li><span>ISBN</span><b><c:out value="${book.isbn}"/></b></li>
            <li><span>上架时间</span><b>${fn:replace(fn:substring(book.createdAt, 0, 10), 'T', ' ')}</b></li>
          </ul>

          <c:choose>
            <c:when test="${not empty rule}">
              <div class="bd-rule">
                <div class="bd-rule-h">
                  <span>我的借阅规则</span>
                  <span class="bd-rule-tag">
                    <c:choose>
                      <c:when test="${me.readerType eq 'JUNIOR'}">专科生</c:when>
                      <c:when test="${me.readerType eq 'GRAD'}">研究生</c:when>
                      <c:when test="${me.readerType eq 'TEACHER'}">教师</c:when>
                      <c:otherwise>本科生</c:otherwise>
                    </c:choose>
                  </span>
                </div>
                <div class="bd-rule-grid">
                  <div><b>${rule.loanDays}</b><span>借期(天)</span></div>
                  <div><b>${rule.maxBorrow}</b><span>最多可借</span></div>
                  <div><b>${rule.maxRenew}</b><span>可续借(次)</span></div>
                  <div><b>${rule.overdueCreditDeduct}</b><span>逾期日扣分</span></div>
                </div>
                <div class="bd-quota">
                  <div class="bd-quota-t"><span>本人在借</span><b>${borrowingCount} / ${rule.maxBorrow} 册</b></div>
                  <div class="bd-quota-bar">
                    <i style="width:${borrowingCount ge rule.maxBorrow ? 100 : (borrowingCount * 100 / rule.maxBorrow)}%"></i>
                  </div>
                </div>
              </div>
            </c:when>
            <c:otherwise>
              <div class="bd-rule-anon">
                <a href="${ctx}/login">登录</a>后可查看你的借阅额度与借期规则。
              </div>
            </c:otherwise>
          </c:choose>
        </aside>
      </div>
    </c:otherwise>
  </c:choose>
  <div class="foot">书舟 · 图书馆书目检索系统</div>
</div>
</body>
</html>
