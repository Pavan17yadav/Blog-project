<cfif NOT structKeyExists(SESSION, "username")>
    <cflocation  url="../SignIn/index.cfm" addtoken="false">
</cfif>
<cfset variables.dataObj = createObject("component", "BLOG_PROJECT.Controller.admin")>
<cfset variables.categories = variables.dataObj.getCategories()>
<cfset variables.posts = variables.dataObj.getPosts()>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Posts</title>
    <link href="../Includes/CSS/bootstrap.min" rel="stylesheet">
    <link href="../Assets/CSS/Admin.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.min.css">
    <script src="../Includes/JS/jquery.min"></script>
    <link rel="stylesheet" href="https://cdn.datatables.net/2.3.4/css/dataTables.dataTables.css" />
    <script src="https://cdn.datatables.net/2.3.4/js/dataTables.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.all.min.js"></script>
    <script src="https://cdn.ckeditor.com/ckeditor5/34.0.0/classic/ckeditor.js"></script>
    <script src="../Assets/JS/dashboard.js"></script>
    <script src="../Includes/JS/bootstrap.bundle.min"></script>
</head>
<body>
<cfoutput>
    <cfinclude  template="../Includes/CFM/navbar.cfm">
    <cfinclude  template="../Includes/CFM/sidebar.cfm">
    <div id="content">
        <div class="postBody">
            <div class="col-10 text-end">
                <span id="postUpdateAlert" class="alert alert-success d-none" role="alert">
                    Post Updated Successfully
                </span>
            </div>
            <h1>Posts</h1>
            <button class="btn rounded-pill mt-4" data-bs-toggle="modal" data-bs-target="##createPostModal" type="button" id="newPost"><i class="fa-solid fa-plus me-2"></i>New Post</button>
            <div class="card px-5 mt-3 postTableDiv">
                <table class="table table-bordered table-striped table-light text-center rounded-2 overflow-hidden" id="postsTable">
                    <thead>
                        <tr>
                            <th>Title</th>
                            <th>Date</th>
                            <th>Likes</th>
                            <th>Dislikes</th>
                            <th class="text-center">Comments</th>
                            <th class="text-center">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <cfset date = dateFormat(now(), "dd-mm-yyyy")>
                        <cfloop query="variables.posts">
                            <tr data-id="#id#">
                                <td class="text-start">#title#</td>
                                <td>#posteddate#</td>
                                <td id="likes-#id#">0</td>
                                <td id="dislikes-#id#">0</td>
                                <td><a href="##" class="commentsView" id="#id#"><i class="bi bi-eye-fill me-2"></i>view</a></td>
                                <td>
                                <i class="fa-regular fa-pen-to-square fs-5 me-3 text-success postEdit" style="cursor:pointer"></i>
                                <i class="fa-regular fa-trash-can fs-5 postDelete text-danger" style="cursor:pointer"></i>
                                </td>
                            </tr>
                        </cfloop>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <div class="modal fade" id="postDisplayModal" role="modal" data-bs-backdrop="static">       
        <div class="modal-dialog modal-lg">
            <div class="modal-content rounded-5">
                <div class="modal-body position-relative postDisplay">
                    <button type="button" data-bs-dismiss="modal" class="btn"><i class="fa-solid fa-xmark postModalX"></i></button>
                    <img src="" class="postImage w-100 mb-2 rounded-top-4" style="height:350px;">
                    <div class="row">
                        <div class="col-8">
                            <h3 class="postHeader"></h3>
                        </div>
                        <div class="col-4 text-end">
                            <i class="bi-heart-fill text-danger fs-3"></i>
                            <span class="postModalLikes"></span>
                            <i class="bi-hand-thumbs-down-fill text-primary fs-3"></i>
                            <span class="postModalDislikes"></span>
                        </div>
                    </div>
                    <p class="postContent my-1"></p>
                    <i class="postExcert fw-bold"></i>
                    <div class="comment-section">
                        <label class="form-label ps-3 fw-bold">Comments</label>
                        <div class="container mb-3">
                            <div class="p-1" id="commentsDivSection">
                                <div class="currentUser px-2 mb-3"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
  <div class="modal fade modal-xl" id="createPostModal" data-bs-backdrop="static">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="POST" enctype="multipart/form-data" id="postForm" class="postsubmissionform">
                <div class="modal-header">
                    <h4 class="modal-title text-secondary" id="postModalHeader">Add New Post</h4>
                    <button type="button" class="btn border-0" id="createPostCloseBtn">
                        <i class="fa-solid fa-xmark postModalX" data-bs-dismiss="modal"></i>
                    </button>
                </div>
                <div class="modal-body bg-light rounded-bottom">
                    <div class="row">
                      <div class="col-8 card mx-4 px-4 py-3">
                        <div class="form-group">
                            <label class="form-label">Title<span class="requiredStar">*</span></label>
                            <input type="text" class="form-control" id="postsTitle" placeholder="Enter post title..">
                            <p id="postsTitleError" class="postsError"></p>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Content<span class="requiredStar">*</span></label>
                            <textarea class="form-control" id="postsContent" rows="4" cols="50" placeholder="Type your content here..."></textarea>
                            <p id="postsContentError" class="postsError"></p>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Excert<span class="requiredStar">*</span></label>
                            <textarea class="form-control" id="postsExcert" rows="4" cols="50" placeholder="Type your excert here..."></textarea>
                            <p id="postsExcertError" class="postsError"></p>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Upload File<span class="requiredStar">*</span></label>
                            <input type="file" class="form-control" id="postsFile">
                            <p id="postsFileError" class="postsError"></p>
                        </div>
                        <input type="hidden" id="postId" name="postId" value="">
                      </div>
                      <!---  style="height:200px;" --->
                      <div class="col-3 card">
                         <div class="form-group">
                            <label class="form-label my-3">Categories<span class="requiredStar">*</span></label> <br>
                            <cfloop query="variables.categories">
                              <input type="checkbox" class="form-check-input category" value="#id#"> <span>#category#</span><br>
                            </cfloop>
                            <p id="categoryCheckError" class="postsError"></p>
                         </div>
                      </div>
                    <div>
                </div>
                <div class="modal-footer text-end mt-3">
                    <button class="btn px-3 fw-medium rounded-pill createPostBtn" type="reset" id="postReset">Reset</button>
                    <button class="btn px-3 fw-medium rounded-pill me-4 createPostBtn" type="button" id="postSubmit">Submit</button>
                </div>
            </form>
        </div>
    </div>
  </div>
    <script>
        $('.sidebarLinks').removeClass('active');
        $('##navPosts').addClass('active');
    </script>
    </cfoutput>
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
</body>
</html>