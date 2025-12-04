<html>
<head>
  <title>Sign Up</title>
  <link rel="stylesheet" href="../Includes/CSS/bootstrap.min">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css">
  <link rel="stylesheet" href="../Assets/CSS/Admin.css">
   <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.all.min.js"></script>
  <script src="../Includes/JS/jquery.min"></script>
  <script src="../Includes/JS/bootstrap.bundle.min"></script>
  <script src="../Assets/JS/dashboard.js"></script>
</head>
<body id="signupbody">

  <div class="signUp-container">
    
    <div class="signUp-left">
      <h2>Registration</h2>

      <form method="post" name="adminForm" id="adminForm">
        <div class="signUp-field">
          <input type="text" placeholder="Username" id="signUpName" name="name" required>
          <i class="bi bi-person-fill"></i>
          <div class="signUpError" id="signUpNameError"></div>
        </div>

        <div class="signUp-field">
          <input type="password" placeholder="Password" id="signUpPassword" name="password" required>
          <i class="bi bi-lock-fill"></i>
          <div class="signUpError" id="signUpPasswordError"></div>
        </div>

        <div class="signUp-field">
          <input type="password" placeholder="Confirm Password" id="signUpConfirmPassword" name="confirmPassword" required>
          <i class="bi bi-lock-fill"></i>
          <div class="signUpError" id="signUpConfirmPasswordError"></div>
        </div>

        <button class="signUp-btn rounded-pill" type="button" id="signUp" name="signUp">Register</button>
      </form>
    </div>

    <div class="signUp-right">
      <h2>Welcome Back!</h2>
      <p>Already have an account?</p>
      <a href="../SignIn/index.cfm" class="signUp-login-btn rounded-pill">Login</a>
    </div>
  </div>
</body>
</html>
