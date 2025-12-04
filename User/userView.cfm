<cfif NOT structKeyExists(SESSION, "username")>
    <cflocation url="../SignIn/index.cfm" addtoken="false">
</cfif>
<cfset variables.obj = createObject("component", "BLOG_PROJECT.Controller.admin")>
<cfset variables.data = variables.obj.getUserID(SESSION.username)>
<cfset variables.slidingObj = variables.obj.getPostsforCarousel()>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Blogs</title>
    <link href="../Includes/CSS/bootstrap.min" rel="stylesheet" />
    <link href="../Assets/CSS/user.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.min.css">
    <script src="../Includes/JS/jquery.min"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11.26.3/dist/sweetalert2.all.min.js"></script>
    <script src="../Includes/JS/bootstrap.bundle.min"></script>
    <script src="../Assets/JS/userpage.js"></script>
</head>
<body id="userBody">
    <cfoutput>
        <nav class="navbar fixed-top">
            <div class="container-fluid">
                <div id="logo">
                    <i class="fas fa-blog"></i><span id="myblog">My Blog</span>
                </div>
                <span class="navbar-text text-white profileSpanItem">
                    <span class="fs-4"> Hi, #SESSION.username#</span>
                    <div class="btn-group">
                        <button class="btn" type="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="bi bi-person-circle text-light profile"></i>
                            <image src="" alt="userimage" class="d-none userImage">
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end">
                            <li class="ddMenu"><a class="dropdown-item fw-medium" href="##" data-bs-toggle="modal" data-bs-target="##uploadProfile"><i class="fa-solid fa-user-gear me-2"></i>Profile</a></li>
                            <li class="ddMenu"><a class="dropdown-item fw-medium" href="##" data-bs-toggle="modal" data-bs-target="##contactFormModal"><i class="fa-solid fa-headset me-2"></i>Contact Us</a></li>
                            <li class="ddMenu"><a class="dropdown-item fw-medium deleteAccount" href="##"><i class="fa-solid fa-user-xmark me-2"></i>Delete Account</a></li>
                            <li class="ddMenu">
                                <button name="submit" type="submit" id="userlogout" 
                                        class="dropdown-item fw-medium w-100 text-start"><i class="fa-solid fa-right-from-bracket me-2"></i>
                                    Log Out
                                </button>
                            </li>
                        </ul>
                    </div>
                </span>
            </div>
        </nav>
        <div class="container-fluid postBody">
            <div id="carouselExampleIndicators" class="carousel slide" data-bs-ride="carousel" data-bs-interval="5000">
                <ol class="carousel-indicators">
                    <cfloop from="1" to="#variables.slidingObj.recordCount#" index="i">
                        <li data-bs-target="##carouselExampleIndicators" data-bs-slide-to="#i-1#" class="<cfif i EQ 1>active</cfif>"></li>
                    </cfloop>
                </ol>
                <div class="carousel-inner">
                    <cfloop query="variables.slidingObj">
                        <div class="carousel-item <cfif variables.slidingObj.currentRow EQ 1>active</cfif>">
                            <img class="d-block slidingImages rounded-3 overflow-hidden" src="../Assets/Images/#image#" alt="Slide #variables.slidingObj.currentRow#">
                            <div class="overlay"></div>
                            <div class="carousel-caption">
                                <h3>#title#</h3>
                                <p>#content#</p>
                            </div>
                        </div>
                    </cfloop>
                </div>
                <a class="carousel-control-prev" role="button" data-bs-target="##carouselExampleIndicators" data-bs-slide="prev">
                    <span class="carousel-control-prev-icon" aria-hidden="true"></span>
                    <span class="visually-hidden">Previous</span>
                </a>
                <a class="carousel-control-next" role="button" data-bs-target="##carouselExampleIndicators" data-bs-slide="next">
                    <span class="carousel-control-next-icon" aria-hidden="true"></span>
                    <span class="visually-hidden">Next</span>
                </a>
            </div>
            <div class="row alrtMsg">
                <div class="col-12 text-end">
                    <span id="myAlert" class="alert alert-success d-none" role="alert">
                        <b>Welcome back, </b>Successfully logged In
                    </span>
                </div>
            </div>
            <input type='text' id="idValue" value="#variables.data.id#">
            <div class="row">
                <div class="col-9 ps-3">
                    <h3 class="ps-4 py-2 rounded-4 text-light ms-3 postBodyHeader">All Posts</h3>
                    <div class="text-start">
                        <button type="button" id="allPosts" class="btn fw-medium my-2 rounded-pill">All Posts</button>
                    </div>
                    <div class="result"></div>
                    <div id="pagination" class="pagination d-flex justify-content-center my-5"></div>
                </div>
                <div class="col-3 text-center">
                    <div class="categoriesCard rounded-5 overflow-hidden">
                        <h4 class="card m-4 cardheader">Categories</h4>
                        <ul class="cat-list card mx-4 mb-4">
                        </ul>
                    </div>
                    <div class="archivesCard rounded-5 overflow-hidden">
                        <h4 class="card m-4 cardheader">Archives</h4>
                        <ul class="info-list card mx-4">
                            <li class="fw-medium py-3 sideCard" id="archived">Archived Posts</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal fade" id="postDisplayModal" role="modal" aria-hidden="true" data-bs-backdrop="static">       
            <div class="modal-dialog modal-lg">
                <div class="modal-content rounded-5">
                    <div class="modal-body position-relative postDisplay">
                        <div class="crossBtn">
                            <button type="button" data-bs-dismiss="modal" id="modalClose"><i class="fa-solid fa-xmark postViewX"></i></button>
                        </div>
                        <img src="" class="postImage w-100 rounded-top-4" style="height:320px;">
                        <div class="row mt-1">
                            <div class="col-8">
                                <h4 class="postHeader"></h4>
                            </div>
                            <div class="col-4 text-end">
                                <i class="bi-heart-fill text-danger fs-3"></i>
                                <span class="postModalLikes"></span>
                                <i class="bi-hand-thumbs-down-fill text-primary fs-3"></i>
                                <span class="postModalDislikes"></span>
                            </div>
                        </div>
                        <p class="postContent my-1"></p>
                        <i class="postExcert fw-medium"></i>
                        <div class="comment-section">
                        </div>
                        <form method="POST" id="postCommentsForm" class="text-end">
                            <input type="text" class="postIDmodal">
                            <textarea class="form-control postComment my-2" placeholder="add your comment"></textarea>
                            <button class="btn rounded-pill commentSubmit" type="button">Submit</button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal" tabindex="-1" id="contactFormModal" data-bs-backdrop="static">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header px-4">
                        <h4 class="modal-title contactheader">Contact us</h4>
                        <button type="button" data-bs-dismiss="modal" aria-label="Close" class="btn"><i class="fa-solid fa-xmark contactX"></i></button>
                    </div>
                    <div class="modal-body">
                        <form method="POST" class="px-3">
                            <label class="form-label fw-medium">FullName<span class='text-danger'>*</span></label>
                            <div class="d-flex">
                                <div class="me-3">
                                    <input type="text" class="form-control" id="ContactFirstname">
                                    <p class="text-secondary">firstname</p>
                                </div>
                                <div>
                                    <input type="text" class="form-control" id="ContactLastname">
                                    <p class="text-secondary">lastname</p>
                                </div>
                            </div>
                            <div>
                                <label class="form-label fw-medium">Email<span class='text-danger'>*</span></label>
                                <input type="email" class="form-control" name="contactEmail" id="ContactEmail">
                                <p class="text-secondary">example@gmail.com</p>
                            </div>
                            <div>
                                <label class="form-label fw-medium">Message/Issue<span class='text-danger'>*</span></label>
                                <textarea class="form-control" id="ContactMessage" name="message"></textarea>
                            </div>
                            <div class="modal-footer d-flex justify-content-center">
                                <button type="submit" id="contactSubmit" class="btn" name="contactForm">Submit</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        <div class="modal" tabindex="-1" id="uploadProfile" data-bs-backdrop="static">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header px-4">
                        <h4 class="modal-title uploadheader">Profile</h4>
                        <button type="button" data-bs-dismiss="modal" aria-label="Close" class="btn"><i class="fa-solid fa-xmark contactX"></i></button>
                    </div>
                    <div class="modal-body">
                        <form method="POST" class="px-3">
                            <i class="fa-solid fa-xmark bg-danger text-light imageX d-none"></i>
                            <i class="bi bi-person-circle userModalIcon"></i>
                            <img src="" alt="userImage" class="userModalImage d-none"><br>
                            <label class="form-label fw-medium">Profile</label>
                            <input type="file" placeholder="upload your image" class="form-control" id="userImage">
                        </form>
                    </div>
                    <div class="modal-footer">
                        <button class="btn uploadButton">Upload</button>
                    </div>
                </div>
            </div>
        </div>
    </cfoutput>
</body>
</html>
<cfif structKeyExists(SESSION, "login")>
    <script>
        $('#myAlert').removeClass('d-none').fadeOut(3000);
    </script>
    <cfset StructDelete(session, "login")>
</cfif>
<cfif structKeyExists(FORM, "contactForm")>
    <cfmail  from="#FORM.contactEmail#"  subject="Issue regarding project"  to="admin123@gmail.com" type="text" server="smtp.example.com">
            <p>
                Dear Admin, <br>
                #FORM.message#<br>
                Regards 
                #SESSION.username#.
            </p>
        </cfmail>
        <script>
            swal.fire({
                title:"Mail sent successfully",
                icon:"success",
                showConfirmButton:true
            })
        </script>
</cfif>