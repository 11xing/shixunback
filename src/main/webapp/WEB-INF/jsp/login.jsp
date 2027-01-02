<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>登录 · 书舟</title>
  <link rel="icon" type="image/svg+xml" href="${ctx}/images/favicon.svg">
  <style>
    :root{
      --blue:#2f6fed; --blue-dark:#1f55c7; --navy:#1b365d;
      --text:#1f2937; --muted:#6b7280; --line:#e2e8f0; --soft:#f3f6fb;
    }
    *{box-sizing:border-box}
    html,body{height:100%}
    body{
      margin:0; color:var(--text); background:#f7f9fc;
      font-family:"Microsoft YaHei","PingFang SC","Helvetica Neue",Arial,sans-serif;
      -webkit-font-smoothing:antialiased;
    }
    a{text-decoration:none}

    /* 主体：左表单 + 右插画 */
    .auth-wrap{
      max-width:1080px; margin:0 auto; padding:52px 40px 40px;
      display:flex; align-items:center; justify-content:center; gap:70px;
    }
    .auth-left{flex:1; max-width:400px; min-width:0}
    .brand{display:flex; align-items:center; gap:12px; margin-bottom:26px}
    .brand .mark{width:46px; height:46px; flex:0 0 auto; filter:drop-shadow(0 6px 14px rgba(26,79,196,.22))}
    .brand .mark svg{display:block; width:100%; height:100%}
    .brand .wm{display:flex; flex-direction:column}
    .brand .cn{font-family:"Noto Serif SC","Source Han Serif SC","STZhongsong","Songti SC","SimSun",serif; font-size:31px; font-weight:700; color:var(--navy); letter-spacing:.14em; line-height:1}
    .brand .en{margin-top:7px; font-family:"HarmonyOS Sans SC","Noto Sans SC","Microsoft YaHei",sans-serif; font-size:8px; font-weight:500; letter-spacing:.34em; color:#6c86ad}

    .tabs{display:flex; align-items:center; gap:14px; margin-bottom:28px}
    .seg{
      display:inline-flex; background:#fff; border:1px solid #e6edf7;
      border-radius:999px; padding:4px; box-shadow:0 2px 8px rgba(31,54,93,.05);
    }
    .seg a{
      font-size:13px; padding:6px 22px; border-radius:999px; color:#64748b;
    }
    .seg a.on{background:#eaf2ff; color:var(--blue); font-weight:700}
    .visitor{margin-left:auto; font-size:12.5px; color:#94a3b8}
    .visitor:hover{color:var(--blue)}

    .welcome{font-size:24px; font-weight:700; color:#17233d; margin:0 0 8px; letter-spacing:1px}
    .welcome-desc{font-size:12.5px; color:#8a94a6; margin:0 0 24px; line-height:1.7}

    /* 提示条 */
    .msg{
      display:flex; align-items:center; gap:8px;
      font-size:12.5px; border-radius:8px; padding:10px 12px; margin-bottom:16px;
    }
    .msg.info{background:#eef5ff; color:#2f6fed; border-left:3px solid #2f6fed}
    .msg.warn{background:#fff6e8; color:#b45309; border-left:3px solid #f59e0b}

    .field{
      display:flex; align-items:center; gap:10px;
      height:44px; padding:0 14px; background:#fff;
      border:1px solid #dfe6f0; border-radius:9px;
      transition:border-color .15s, box-shadow .15s;
    }
    .field + .field{margin-top:14px}
    .field:focus-within{border-color:var(--blue); box-shadow:0 0 0 3px rgba(47,111,237,.12)}
    .field svg{width:17px; height:17px; flex:none; color:#9aa7ba}
    .field input{
      flex:1; min-width:0; height:100%; border:0; outline:0; background:transparent;
      font-size:13.5px; color:var(--text);
    }
    .field input::placeholder{color:#b3bdcc}
    .eye-btn{
      border:0; background:transparent; padding:0; cursor:pointer; display:flex;
    }
    .eye-btn:hover svg{color:var(--blue)}

    .row{display:flex; align-items:center; justify-content:space-between; margin:16px 0 22px}
    .remember{display:flex; align-items:center; gap:7px; font-size:12.5px; color:#5b6779; cursor:pointer; user-select:none}
    .remember input{width:14px; height:14px; accent-color:var(--blue); margin:0}
    .hint{font-size:12px; color:#b0b9c8}

    .submit{
      width:100%; height:44px; border:0; border-radius:9px; cursor:pointer;
      background:linear-gradient(180deg,#3a7bf2,#2f6fed);
      color:#fff; font-size:14px; font-weight:700; letter-spacing:4px;
      box-shadow:0 8px 18px rgba(47,111,237,.26);
      transition:transform .12s, box-shadow .12s;
    }
    .submit:hover{box-shadow:0 10px 22px rgba(47,111,237,.34)}
    .submit:active{transform:translateY(1px)}

    .to-register{
      text-align:center; margin-top:18px; font-size:12.5px; color:#7c8798;
    }
    .to-register a{color:var(--blue); font-weight:600}

    /* 右侧插画区 */
    .auth-right{flex:1; max-width:430px; text-align:center}
    .art-box{width:100%; max-width:380px; margin:0 auto; display:block}
    .quote{
      font-family:"KaiTi","STKaiti","SimSun",serif;
      font-size:19px; color:#22344f; margin:6px 0 10px; letter-spacing:1px;
    }
    .quote-by{font-size:12px; color:#9aa6b8}

    .foot{text-align:center; font-size:11.5px; color:#aab4c4; padding:14px 0 26px}

    @media (max-width:900px){
      .auth-wrap{flex-direction:column; gap:34px; padding:32px 22px 30px}
      .auth-right{order:2; max-width:340px}
      .auth-left{order:1; max-width:420px; width:100%}
    }
  </style>
</head>
<body>

<div class="auth-wrap">

  <!-- 左：登录表单 -->
  <div class="auth-left">
    <div class="brand">
      <span class="mark" aria-hidden="true">
        <svg viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
          <defs>
            <linearGradient id="szBrandBg" x1="6" y1="2" x2="42" y2="46" gradientUnits="userSpaceOnUse">
              <stop offset="0" stop-color="#4c95f5"/><stop offset="1" stop-color="#1a4fc4"/>
            </linearGradient>
            <linearGradient id="szBrandGold" x1="8" y1="30" x2="40" y2="38" gradientUnits="userSpaceOnUse">
              <stop offset="0" stop-color="#ffd98a"/><stop offset="1" stop-color="#f0a52f"/>
            </linearGradient>
          </defs>
          <circle cx="24" cy="24" r="24" fill="url(#szBrandBg)"/>
          <path d="M24.7 8.8C30.4 10.4 34.8 15.2 36.4 21.4V27.2H24.7V8.8Z" fill="#fff"/>
          <path d="M23.3 11.2C18.4 12.8 14.6 16.8 13.2 22.2V27.2H23.3V11.2Z" fill="#fff" fill-opacity=".74"/>
          <path d="M6.6 30.2H41.4C39 35.2 32.4 38.2 24 38.2C15.6 38.2 9 35.2 6.6 30.2Z" fill="url(#szBrandGold)"/>
          <circle cx="35.6" cy="9.6" r="2.3" fill="#ffd98a"/>
        </svg>
      </span>
      <span class="wm">
        <span class="cn">书舟</span>
        <span class="en">SHUZHOU LIBRARY</span>
      </span>
    </div>

    <div class="tabs">
      <div class="seg">
        <a href="${ctx}/login" class="on">登录</a>
        <a href="${ctx}/register">注册</a>
      </div>
      <a class="visitor" href="${ctx}/books">暂不登录，先逛逛</a>
    </div>

    <h1 class="welcome">欢迎回来</h1>
    <p class="welcome-desc">登录书舟，检索馆藏、在线借阅、预约图书，查看你的借还与信用记录</p>

    <c:if test="${param.error eq 'true'}">
      <div class="msg warn">学号或密码错误，请重新输入。</div>
    </c:if>
    <c:if test="${param.registered eq '1'}">
      <div class="msg info">注册成功，请使用新账号登录。</div>
    </c:if>
    <c:if test="${param.logout eq 'true'}">
      <div class="msg info">已安全退出登录。</div>
    </c:if>

    <form action="${ctx}/doLogin" method="post" autocomplete="off">
      <div class="field">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round">
          <circle cx="12" cy="8" r="3.6"/>
          <path d="M4.8 20c0-3.6 3.2-6 7.2-6s7.2 2.4 7.2 6"/>
        </svg>
        <input type="text" name="username" id="username" required autofocus
               value="<c:out value="${param.username}"/>"
               placeholder="学号 / 管理员账号，如 20230101 或 A00002">
      </div>

      <div class="field">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round">
          <rect x="5" y="10.5" width="14" height="9.5" rx="2"/>
          <path d="M8.2 10.5V7.8a3.8 3.8 0 017.6 0v2.7"/>
        </svg>
        <input type="password" name="password" id="password" required placeholder="请输入密码">
        <button class="eye-btn" type="button" onclick="togglePwd(this)" title="显示 / 隐藏密码" aria-label="显示或隐藏密码">
          <svg viewBox="0 0 24 24" fill="none" stroke="#9aa7ba" stroke-width="1.7" stroke-linecap="round">
            <path d="M2.5 12s3.6-6.2 9.5-6.2S21.5 12 21.5 12s-3.6 6.2-9.5 6.2S2.5 12 2.5 12z"/>
            <circle cx="12" cy="12" r="2.7"/>
          </svg>
        </button>
      </div>

      <div class="row">
        <label class="remember">
          <input type="checkbox" name="remember-me" value="true"> 记住登录
        </label>
        <span class="hint">演示账号密码 123456</span>
      </div>

      <button class="submit" type="submit">登录</button>
    </form>

    <div class="to-register">还没有账号？<a href="${ctx}/register">注册读者账号</a></div>
  </div>

  <!-- 右：书舟插画 + 标语 -->
  <div class="auth-right">
    <svg class="art-box" viewBox="0 0 400 330" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="书舟插画">
      <defs>
        <linearGradient id="gBg" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stop-color="#eaf3ff"/><stop offset="1" stop-color="#dbe9ff"/>
        </linearGradient>
        <linearGradient id="gSail" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#dbe8ff"/>
        </linearGradient>
        <linearGradient id="gWave" x1="0" y1="0" x2="1" y2="0">
          <stop offset="0" stop-color="#b9d3ff"/><stop offset="1" stop-color="#8fb4ff"/>
        </linearGradient>
      </defs>

      <!-- 背景圆 -->
      <circle cx="200" cy="160" r="132" fill="url(#gBg)"/>
      <!-- 装饰小书 / 星点 -->
      <g opacity=".85">
        <rect x="62" y="82" width="34" height="26" rx="4" fill="#ffffff" stroke="#c7dafc"/>
        <rect x="66" y="88" width="18" height="3" rx="1.5" fill="#d6e3fb"/>
        <rect x="66" y="95" width="24" height="3" rx="1.5" fill="#e6eefc"/>
        <rect x="306" y="70" width="30" height="24" rx="4" fill="#ffffff" stroke="#c7dafc"/>
        <rect x="310" y="76" width="16" height="3" rx="1.5" fill="#d6e3fb"/>
        <rect x="310" y="82" width="20" height="3" rx="1.5" fill="#e6eefc"/>
        <circle cx="90" cy="196" r="4" fill="#ffd48a"/>
        <circle cx="322" cy="180" r="3" fill="#9fc3ff"/>
        <path d="M118 54l3 7 7 3-7 3-3 7-3-7-7-3 7-3z" fill="#ffd48a"/>
        <path d="M286 40l2.4 5.6 5.6 2.4-5.6 2.4L286 56l-2.4-5.6L278 48l5.6-2.4z" fill="#b9d3ff"/>
      </g>

      <!-- 船身：一本摊开的书 -->
      <g>
        <path d="M92 214h216l-28 44H120z" fill="#2f6fed"/>
        <path d="M92 214h216l-7 11H99z" fill="#5a8ff7"/>
        <path d="M108 225c26 8 54 8 92 0 38 8 66 8 92 0" fill="none" stroke="#dbe8ff" stroke-width="3" stroke-linecap="round"/>
      </g>

      <!-- 桅杆 + 帆（书页造型） -->
      <rect x="196" y="92" width="6" height="124" rx="3" fill="#1b365d"/>
      <path d="M202 100c34 10 56 34 62 88-30 8-48 2-62-10z" fill="url(#gSail)" stroke="#bcd2fb" stroke-width="2"/>
      <path d="M192 110c-24 9-40 30-45 74 22 6 34 1 45-8z" fill="#ffffff" stroke="#bcd2fb" stroke-width="2"/>
      <g fill="none" stroke="#d5e2fa" stroke-width="2" stroke-linecap="round">
        <path d="M212 132c16 8 28 22 35 44"/>
        <path d="M212 150c13 7 22 18 28 36"/>
        <path d="M188 130c-11 7-18 18-22 34"/>
      </g>
      <!-- 桅顶小旗 -->
      <path d="M199 88l30 10-30 10z" fill="#ffd48a"/>

      <!-- 水波 -->
      <g>
        <path d="M48 268c26-12 50-12 76 0s50 12 76 0 50-12 76 0 50 12 76 0" fill="none" stroke="url(#gWave)" stroke-width="7" stroke-linecap="round"/>
        <path d="M72 290c22-10 42-10 64 0s42 10 64 0 42-10 64 0 42 10 64 0" fill="none" stroke="#cfe0ff" stroke-width="6" stroke-linecap="round"/>
      </g>
    </svg>
    <div class="quote">“ 让每一本书，都能找到它的读者。”</div>
    <div class="quote-by">—— 书舟 · 图书馆在线借阅管理系统</div>
  </div>
</div>

<div class="foot">书舟 · 登录页 · 表单提交到 /doLogin</div>

<script>
  function togglePwd(btn){
    var input = document.getElementById('password');
    if(!input) return;
    var show = input.type === 'password';
    input.type = show ? 'text' : 'password';
    btn.style.opacity = show ? '.95' : '1';
    input.focus();
  }
</script>
</body>
</html>
