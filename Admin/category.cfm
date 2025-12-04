<cfif NOT structKeyExists(session, "username")>
    <cflocation url="../SignIn/index.cfm" addtoken="false">
</cfif>

<cfset variables.dataObj = createObject("component", "BLOG_PROJECT.Controller.admin")>
<cfset variables.categoryObj = variables.dataObj.getCategories()>

<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>category</title>

    <link href="../Includes/CSS/bootstrap.min" rel="stylesheet">
    <link href="../Assets/CSS/Admin.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" rel="stylesheet">

    <script src="https://cdn.ckeditor.com/ckeditor5/34.0.0/classic/ckeditor.js"></script>
    <link rel="stylesheet" href="https://cdn.datatables.net/2.3.4/css/dataTables.dataTables.css" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.min.css">

    <script src="../Includes/JS/jquery.min"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.all.min.js"></script>
    <script src="../Includes/JS/bootstrap.bundle.min"></script>
    <script src="https://cdn.datatables.net/2.3.4/js/dataTables.js"></script>
    <script src="../Assets/JS/dashboard.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>

<body>
<cfoutput>

    <cfinclude template="../Includes/CFM/navbar.cfm">
    <cfinclude template="../Includes/CFM/sidebar.cfm">

    <div id="content">

        <div class="col-10 text-end">
            <span id="catUpdateAlert" class="alert alert-success d-none" role="alert">Category Updated Successfully...</span>
        </div>

        <h2>Categories</h2>

        <button class="btn rounded-pill mt-3" 
                data-bs-toggle="modal" 
                data-bs-target="##createCategoryModal" 
                type="button" 
                id="newCategory">
            <i class="fa-solid fa-plus me-2"></i>Create Category
        </button>

        <div class="categoryBody card mt-3 px-4">
            <table class="table table-bordered table-striped text-center table-light" id="categoryTable">
                <thead>
                    <tr>
                        <th class="text-center">Category</th>
                        <th class="text-center">Description</th>
                        <th class="text-center">Action</th>
                    </tr>
                </thead>

                <tbody>
                    <cfloop query="variables.categoryObj">
                        <tr data-id="#variables.categoryObj.ID#">
                            <td>#variables.categoryObj.CATEGORY#</td>
                            <td>#variables.categoryObj.DESCRIPTION#</td>
                            <td class="px-2">
                                <i class="fa-regular fa-pen-to-square text-success categoryEdit fs-4 me-2 ms-3" style="cursor:pointer"></i>
                                <i class="fa-regular fa-trash-can categoryDelete text-danger fs-4 me-3" style="cursor:pointer"></i>
                            </td>
                        </tr>
                    </cfloop>
                </tbody>

            </table>
        </div>

    </div>

    <!-- Modal -->
    <div class="modal fade modal-lg" id="createCategoryModal" data-bs-backdrop="static">
        <div class="modal-dialog">
            <div class="modal-content">

                <form method="POST" enctype="multipart/form-data" id="categoryForm">

                    <div class="modal-header px-4 py-3">
                        <h4 class="modal-title text-secondary" id="categoryModalheader">Create Category</h4>
                        <button type="button" class="btn border-0">
                            <i class="fa-solid fa-xmark catModalX" data-bs-dismiss="modal"></i>
                        </button>
                    </div>

                    <div class="modal-body px-5 py-3">

                        <div class="form-group">
                            <label class="form-label">Category<span class="requiredStar">*</span></label>
                            <input type="text" 
                                   class="form-control" 
                                   id="categoryTitle" 
                                   name="category" 
                                   placeholder="Enter any category..">
                            <div id="categoryTitleError" class="categoryError"></div>
                        </div>

                        <div class="form-group">
                            <label class="form-label">Description<span class="requiredStar">*</span></label>
                            <textarea class="form-control" 
                                      id="categoryDescription" 
                                      name="description" 
                                      placeholder="Type your description here..."></textarea>
                            <div id="categoryDescriptionError" class="categoryError"></div>
                        </div>

                    </div>

                    <div class="modal-footer text-center">
                        <button class="btn px-3 fw-medium rounded-pill categoryBtn" type="reset" id="categoryReset">Reset</button>
                        <button class="btn px-3 fw-medium rounded-pill categoryBtn" type="button" id="categorySubmit" name="submit">Submit</button>
                    </div>

                </form>

            </div>
        </div>
    </div>

</cfoutput>

<script>
    $('.sidebarLinks').removeClass('active');
    $('#navCategories').addClass('active');
</script>

</body>
</html>

<!-- Logout Confirmation -->
<cfif structKeyExists(form, "logout")>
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

<!-- Login Alert -->
<cfif structKeyExists(session, "login")>
    <script>
        $('#myAlert').removeClass('d-none').fadeOut(3000);
    </script>
    <cfset structDelete(session, "login")>
</cfif>
