<cfif NOT structKeyExists(SESSION, "username")>
    <cflocation url="../SignIn/index.cfm" addtoken="false">
</cfif>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Overview</title>

    <link href="../Includes/CSS/bootstrap.min" rel="stylesheet">
    <link href="../Assets/CSS/Admin.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.all.min.js"></script>
    <script src="../Includes/JS/jquery.min"></script>
    <script src="https://cdn.datatables.net/2.3.4/js/jquery.dataTables.min.js"></script>
    <script src="https://code.highcharts.com/highcharts.js"></script> 
    <script src="https://code.highcharts.com/modules/exporting.js"></script>
    <script src="https://code.highcharts.com/modules/drilldown.js"></script>
    <script src="../Assets/JS/dashboard.js"></script>
    <script src="../Includes/JS/bootstrap.bundle.min"></script>
</head>
<body id="overviewBody">
  <cfinclude  template="../Includes/CFM/navbar.cfm">
  <cfinclude  template="../Includes/CFM/sidebar.cfm">
  <div id="content" class="w-100">
    <div class="col-10 text-end">
        <span id="myAlert" class="alert alert-success d-none" role="alert">
            <b>Welcome back, </b>Successfully logged In...
        </span>
    </div>
    <h1 class="mb-5">Overview</h1>
    <div class="container-fluid">
      <ul class="nav nav-tabs" id="tabSwitch">
        <li class="nav-item">
          <button class="nav-link active" id="tableTab" data-bs-toggle="tab" data-bs-target="#textual" type="button">
            Textual View
          </button>
        </li>
        <li class="nav-item">
          <button class="nav-link" id="chartTab" data-bs-toggle="tab" data-bs-target="#graphical" type="button">
            Graphical View
          </button>
        </li>
      </ul>
      <div class="tab-content" id="tabsContent">
        <div class="tab-pane fade show active d-flex mt-3" id="textual">
            <div class="left-item">
              <div class="overviewCard">
                <h5>Last Post Posted on:</h5>
                <div class="lastPost fw-medium"></div>
              </div>
              <div class="overviewCard mt-5">
                <h4 class="text-center mb-5 fw-bold">Posts Based on Categories</h4>
                <table class="table table-light table-bordered rounded overflow-hidden table-striped">
                  <thead>
                    <tr>
                      <th>Categories</th>
                      <th>No.of Posts</th>
                    </tr>
                  </thead>
                  <tbody class="categoryTable">
                    <tr class="fw-medium">
                    </tr>
                  </tbody>
                </table>
              </div>
            </div>
            <div class="right-item ms-3">
              <div class="overviewCard">
                <h4 class="text-center mb-3 fw-bold">Posts Reactions</h4>
                <table class="table table-light table-bordered rounded overflow-hidden table-striped" id="reactionsTable">
                  <thead>
                    <tr>
                      <th>PostID</th>
                      <th>Posts Titles</th>
                      <th>No.of likes</th>
                      <th>No.of dislikes</th>
                      <th>No.of comments</th>
                    </tr>
                  </thead>
                  <tbody class="Reactions">
                  </tbody>
                </table>
              </div>
            </div>
        </div>
        <div class="tab-pane fade" id="graphical" aria-labelledby="chartTab">
          <div class="d-flex">
            <div class="graphicalCard" id="postsCard">
              <div id="postsChart"></div>
            </div>
            <div class="graphicalCard" id="reactionsCard">
              <div id="likesChart"></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
  <script>
    $('.sidebarLinks').removeClass('active');
    $('#navOverview').addClass('active');
  </script>
</body>
</html>
<cfif structKeyExists(SESSION, "login")>
  <script>
    $('#myAlert').removeClass('d-none').fadeOut(3000);
  </script>
  <cfset StructDelete(session, "login")>
</cfif>
<cfif structKeyExists(FORM, "logout")>
  <script>
    Swal.fire({
        title: "Are you sure?",
        text: "You will be logged out!",
        icon: "warning",
        showCancelButton: true,
        confirmButtonColor: "#3085d6",
        cancelButtonColor: "#d33",
        confirmButtonText: "Yes, log me out!"
    }).then((result) => {
        if (result.isConfirmed) {
          Swal.fire({
              title: "Logged Out!",
              text: "You have been logged out successfully.",
              icon: "success"
          }).then(() => {
              window.location.href = "logout.cfm"; 
          });
        }
    });
  </script>
</cfif>