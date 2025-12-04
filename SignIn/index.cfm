<html>
<head>
  <title>Sign in</title>
  <link rel="stylesheet" href="../Includes/CSS/bootstrap.min">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css">
  <link rel="stylesheet" href="../Assets/CSS/Admin.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.min.css">
  <script src="../Includes/JS/bootstrap.bundle.min"></script>
  <script src="../Includes/JS/jquery.min"></script>
  <script src="../Assets/JS/dashboard.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.all.min.js"></script>
</head>
<body id="signInbody">
  <cfset dataObj = createObject("component", "BLOG_PROJECT.Controller.admin")>
  <div class="d-flex justify-content-end me-3">
    <div id="loginAlert" class="alert alert-danger d-none" role="alert">
      Logged Out Successfully!......
    </div>
  </div>
  <cfif structKeyExists(COOKIE, "logout")>
    <cfif COOKIE.logout EQ 1>
        <script>
          $('#loginAlert').removeClass('d-none').fadeOut(3000);
        </script>
        <cfset COOKIE.logout = "">
    </cfif>
  </cfif>
  <div class="login-container">
    <div class="section1">
      <h1>Hello, Welcome!</h1>
      <p>Don't have an account?</p>
      <a href="../User/signUp.cfm" class="register-btn">Register</a>
    </div>
    <div class="section2">
      <div class="login-box">
        <h2>Sign In</h2>
        <form method="post" name="adminForm">
          <div class="form-section">
            <i class="bi bi-person-fill"></i>
            <input type="text" class="form-control loginsection" id="loginName" name="loginName" placeholder="Username">
            <div class="loginError" id="loginNameError"></div>
          </div>
          <div class="form-section">
            <i class="bi bi-lock-fill"></i>
            <input type="password" class="form-control loginsection" id="loginPassword" name="loginPassword" placeholder="Password">
            <i class="bi bi-eye-slash-fill eye" id="togglePassword"></i>
            <div class="loginError" id="loginPasswordError"></div>
          </div>
          <button class="login-btn" type="submit" id="signIn" name="signIN">Sign In</button>
        </form>
      </div>
    </div>
  </div>
</body>
</html>
<cfif structKeyExists(FORM, "signIN")>
  <cfset data = dataObj.getMember(FORM.loginName, FORM.loginPassword)>
  <cfif data.status EQ "admin">
    <cfset SESSION.login = "success">
    <cfset SESSION.username = FORM.loginName>
    <meta http-equiv="refresh" content="0.5;URL=../Admin/overview.cfm">
  <cfelseif data.status EQ "user">
    <cfset SESSION.login = "success">
    <cfset SESSION.username = FORM.loginName> 
    <meta http-equiv="refresh" content="0.5;URL=../User/userView.cfm">
  <cfelse>
      <script>
        Swal.fire({
          icon: "error",
          title: "Oops...",
          text: "Invalid credentials",
          footer: '<a href="#">Please enter valid details</a>'
        });
      </script>
  </cfif>
</cfif>

