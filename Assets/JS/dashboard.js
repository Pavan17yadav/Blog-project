$(document).ready(function () {
    //login
    const passwordField = $("#loginPassword");
    const icon = $(".eye");
    icon.hide();
    passwordField.on("input", function () {
        if ($(this).val().length > 0) {
            icon.show();
        } else {
            icon.hide();
        }
    });

    icon.click(function () {
        if (passwordField.attr("type") === "password") {
            passwordField.attr("type", "text");
            icon.removeClass("bi-eye-slash-fill").addClass("bi-eye-fill");
        } else {
            passwordField.attr("type", "password");
            icon.removeClass("bi-eye-fill").addClass("bi-eye-slash-fill");
        }
    });
    $("#signIn").on("click", function (e) {
        $(".loginError").text("");
        let loginName = $("#loginName").val().trim();
        let loginPassword = $("#loginPassword").val().trim();
        let valid = true;

        if (loginName === "") {
            $("#loginNameError").text("Plaese enter your name");
            valid = false;
        }
        if (loginPassword === "") {
            $("#loginPasswordError").text("Plaese enter your password");
            valid = false;
        }
        if (!valid) {
            e.preventDefault();
        }
        $("#loginName").on("input", function () {
            let loginName = $("#loginName").val().trim();
            if (loginName === "") {
                $("#loginNameError").text("Plaese enter your name");
            } else {
                $("#loginNameError").text("");
            }
        })
        $("#loginPassword").on("input", function () {
            let loginName = $("#loginPassword").val().trim();
            if (loginName === "") {
                $("#loginPasswordError").text("Plaese enter your password");
            } else {
                $("#loginPasswordError").text("");
            }
        })
    })

    //sign up 
    $("#signUp").on("click", function (e) {
        $(".signUpError").text("");
        let Name = $("#signUpName").val().trim();
        let Password = $("#signUpPassword").val().trim();
        let confirmPassword = $("#signUpConfirmPassword").val().trim();
        let valid = true;

        if (Name === "") {
            $("#signUpNameError").text("Please enter your name");
            valid = false;
        }
        if (Password === "") {
            $("#signUpPasswordError").text("Please enter your password");
            valid = false;
        }
        if (confirmPassword === "") {
            $("#signUpConfirmPasswordError").text("Please enter your confirm password");
            valid = false;
        } else if (confirmPassword !== Password) {
            $("#signUpConfirmPasswordError").text("confirm password is not matching");
            valid = false;
        }
        if (!valid) {
            e.preventDefault();
        } else {
            try {
                $.ajax({
                    url: "../Controller/admin.cfc?method=insertUser",
                    method: "POST",
                    dataType: "JSON",
                    data: {
                        name: Name,
                        password: Password
                    },
                    success: function (response) {
                        if (response.message) {
                            if (response.message === "success") {
                                $('#adminForm')[0].reset(); 
                                swal.fire({
                                    title: "Account Created Successfully",
                                    icon: "success",
                                    showConfirmButton: true
                                }).then((result) => {
                                    if (result.isConfirmed) {
                                        window.location.href = "../SignIn/index.cfm";
                                    }
                                });
                            } else {
                                $("#signUpNameError").text("Username is already taken");
                                e.preventDefault();  
                            }
                        }
                    },
                    error: function (err) {
                        console.log("ajax error ", err);   
                    }
                })
            } catch (error) {
                alert(error.message)
            }
        }
        $("#signUpName").on("input", function () {
            let Name = $("#signUpName").val().trim();
            if (Name === "") {
                $("#signUpNameError").text("Please enter your name");
            } else {
                $("#signUpNameError").text("");
            }
        })
        $("#signUpPassword").on("input", function () {
            let Password = $("#signUpPassword").val().trim();
            if (Password === "") {
                $("#signUpPasswordError").text("Please enter your password");
            } else {
                $("#signUpPasswordError").text("");
            }
        })
        $("#signUpConfirmPassword").on("input", function () {
            let confirmPassword = $("#signUpConfirmPassword").val().trim();
            if (confirmPassword === "") {
                $("#signUpConfirmPasswordError").text("Please enter your password");
            } else {
                $("#signUpConfirmPasswordError").text("");
            }
        })
    })

    //dashboard
    $('#toggle-btn').on('click', function () {
        $('#sidebar').toggleClass('collapsed');
        if ($('#sidebar').hasClass('collapsed')) {
            $('#content').css('margin-left', '70px');
        } else {
            $('#content').css('margin-left', '240px');
        }
    });

    //overview
    let postCategories = [];
    let postCount = [];
    $.getJSON('../Controller/admin.cfc?method=getPostsByCategory', function (response) {
        for (let i = 0; i < response.length; i++) {
            let categoryTableRow = '';
            categoryTableRow = `<tr>
                    <td>${response[i].category}</td>
                    <td>${response[i].count}</td>
                  </tr>`
            $('.categoryTable').prepend(categoryTableRow);
            postCategories.push(response[i].category);
            postCount.push(response[i].count);
        }

        const formattedCategories = postCategories.map(category => (category.toLowerCase()));
        Highcharts.chart('postsChart', {
            chart: {
                type: 'pie'
            },
            title: {
                text: 'Posts Based on Categories'
            },
            plotOptions: {
                pie: {
                    innerSize: '50%',
                    dataLabels: {
                        enabled: true,
                        format: '{point.name}: {point.percentage:.1f}%',
                        style: {
                            fontWeight: 'bold'
                        }
                    },
                    showInLegend: true
                }
            },
            series: [{
                name: 'No. of Posts',
                data: formattedCategories.map((category, index) => ({
                    name: category,
                    y: postCount[index]
                })),
                color: '#1abc9c'
            }],
            exporting: {
                enabled: true,
                buttons: {
                    contextButton: {
                        menuItems: [
                            'downloadPNG',
                            'downloadJPEG',
                            'downloadSVG',
                        ]
                    }
                }
            }
        });
    });

    let postIDs = [];
    let postLikes = [];
    let postDislikes = [];
    let postComments = [];
    fetchPostData();
    async function fetchPostData() {
        let getPostReactions = '';
        try {
            const postsResponse = await $.getJSON('../Controller/admin.cfc?method=getPostsForGraph');
            if (!postsResponse || postsResponse.length === 0) {
                console.error("No posts data found.");
                return;
            }
            postIDs = postsResponse.map(post => post.postId);
            postTitles = postsResponse.map(post => post.title);
            for (let i = 0; i < postIDs.length; i++) {
                const postID = postIDs[i];
                const postName = postTitles[i];

                const reactionData = await $.getJSON('../Controller/admin.cfc?method=getReactionsCount', { postID });
                const commentData = await $.getJSON('../Controller/admin.cfc?method=commentsCount', { postID });

                getPostReactions = `<tr>
                    <td>${postID}</td>
                    <td>${postName}</td>
                    <td>${reactionData.likes}</td>
                    <td>${reactionData.dislikes}</td>
                    <td>${commentData.commentCount}</td>
                  </tr>`
                $('.Reactions').append(getPostReactions);
                postLikes.push(reactionData.likes || 0);
                postDislikes.push(reactionData.dislikes || 0);
                postComments.push(commentData.commentCount || 0);
            }
            renderGraph(postIDs, postLikes, postDislikes, postComments);
        } catch (error) {
            console.error("Error fetching post data or reactions:", error);
        }
    }

    function renderGraph(postIDs, postLikes, postDislikes, postComments) {
        Highcharts.chart('likesChart', {
            chart: { type: 'line' },
            title: { text: 'Likes, Dislikes, and Comments' },
            xAxis: {
                categories: postIDs.map(id => `Post ${id}`)
            },
            yAxis: {
                title: { text: 'Count' }
            },
            series: [
                {
                    name: 'Likes',
                    data: postLikes,
                    color: '#3498db',
                    lineWidth: 2
                },
                {
                    name: 'Dislikes',
                    data: postDislikes,
                    color: '#e74c3c',
                    lineWidth: 2
                },
                {
                    name: 'Comments',
                    data: postComments,
                    color: '#2ecc71',
                    lineWidth: 2
                }
            ],
            exporting: {
                enabled: true,
                buttons: {
                    contextButton: {
                        menuItems: [
                            'downloadPNG',
                            'downloadJPEG',
                            'downloadSVG',
                        ]
                    }
                }
            }
        });
    }
    $.getJSON('../Controller/admin.cfc?method=getLastDate', function (response) {
        if (response && response.date) {
            let date = response.date;
            let newDate = new Date(date);
            if (newDate.getTime()) {           // to validate date
                let day = ('0' + newDate.getDate()).slice(-2);
                let month = ('0' + (newDate.getMonth() + 1)).slice(-2);
                let year = newDate.getFullYear();
                let formattedDate = `${day}-${month}-${year}`;

                $('.lastPost').text(formattedDate);
            } else {
                console.log('Invalid date received from the server');
            }
        } else {
            console.log('No date received from the server');
        }
    });
    //posts
    let postsTable = $("#postsTable").DataTable({
        ordering: false
    });
    function reactionsCount() {
        let visibleRows = postsTable.rows({ page: 'current' }).nodes();

        $(visibleRows).each(function () {
            let postId = $(this).data('id');
            if (postId) {
                $.getJSON('../Controller/admin.cfc?method=getReactionsCount', { POSTID: postId }, function (response) {
                    $(`#likes-${postId}`).text(response.likes);
                    $(`#dislikes-${postId}`).text(response.dislikes);
                });
            }
        });
    }
    reactionsCount();
    //to get reactions count on pagination in datatables
    postsTable.on('draw', function () {
        reactionsCount();
    });

    $('#postsTable').on('click', '.commentsView', function () {
        $("#postDisplayModal").modal("show");
        let cardPostID = $(this).attr('id');
        $(".postIDmodal").val(cardPostID);
        $.getJSON('../Controller/admin.cfc?method=getPostsById', { id: cardPostID }, function (data) {
            $('.postHeader').text(data.title);
            $('.postImage').attr("src", `../Assets/Images/${data.image}`);
            $('.postExcert').html(data.excert);
            $('.postContent').html(data.content);
        });

        $.ajax({
            url: '../Controller/admin.cfc?method=getReactionsCount',
            type: 'POST',
            data: {
                postID: cardPostID
            },
            dataType: 'json',
            success: function (response) {
                $('.postModalLikes').text(response.likes);
                $('.postModalDislikes').text(response.dislikes);
            },
            error: function (err) {
                console.log(err);
            }
        });
        $(".currentUser").html("");
        let pId = parseInt(cardPostID);
        $.getJSON('../Controller/admin.cfc?method=getCommentDetails', { postID: pId}, function (response) {
            if (response[0].message) {
                $(".currentUser").text("No comments found")
            } else {
                $.each(response, function (i, data) {
                    var dateObj = new Date(data.date);
                    var day = ("0" + dateObj.getDate()).slice(-2);
                    var month = ("0" + (dateObj.getMonth() + 1)).slice(-2);
                    var year = dateObj.getFullYear();
                    var formattedDate = day + "-" + month + "-" + year;
                    let currentusercomments = `
                    <div class="my-3 commentSection">
                        <div class="d-flex justify-content-between">
                            <div><h5><i class="bi bi-person-circle me-2"></i><span class="userNameCm">${data.username}</span></h5></div>
                            <div class="text-end fw-medium text-secondary">${formattedDate}</div>
                        </div>
                        <div class="d-flex justify-content-between commentDiv" id="${data.commentID}">
                            <i>${data.comment}</i>
                            <i class="bi bi-trash-fill fs-4 text-danger commentDelete"></i>
                        </div> 
                    </div>
                    <input type="text" class="postIDmodal" value="${pId}">`;
                    $(".currentUser").append(currentusercomments);
                });
                $('.postIDmodal').css('display', 'none');
            }
        });
        $(document).off('click').on('click', '.commentDelete', function () {
            let div = $(this).closest('.commentSection');
            let IDval = $(this).closest('div').attr('id');
            let ID = parseInt(IDval);

            Swal.fire({
                title: 'Delete Comment?',
                text: "Are you sure you want to delete this comment?",
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#1d4ed8',
                cancelButtonColor: '#6b7280',
                confirmButtonText: 'Delete',
                cancelButtonText: 'Cancel'
            }).then((result) => {
                if (result.isConfirmed) {
                    $.post('../Controller/admin.cfc?method=removeCommentInAdmin', { commentID: ID }, function () {
                        Swal.fire('Deleted!', 'Comment has been deleted.', 'success');
                        div.fadeOut(1000);
                    }).fail(function () {
                        Swal.fire('Error!', 'Failed to delete the comment.', 'error');
                    });
                }
            });
        });
    });
    let postsContentValue;
    let postsExcertValue;
    ClassicEditor
        .create(document.querySelector('#postsContent'))
        .then(editor => {
            postsContentValue = editor;
            editor.model.document.on('change:data', () => {
                let data = editor.getData().trim();
                if (data === "") {
                    $("#postsContentError").text("Please enter the post content");
                } else {
                    $("#postsContentError").text("");
                }
            });
        })
    ClassicEditor
        .create(document.querySelector('#postsExcert'))
        .then(editor => {
            postsExcertValue = editor;
            editor.model.document.on('change:data', () => {
                let data = editor.getData().trim();
                if (data === "") {
                    $("#postsExcertError").text("Please enter the post excert");
                } else {
                    $("#postsExcertError").text("");
                }
            });
        })

    $('#newPost,#postReset,.postModalX').on('click', function () {
        $('.postsubmissionform')[0].reset();
        postsContentValue.setData('');
        postsExcertValue.setData('');
        $(".postsError").text("");
        $("#postModalHeader").text("Create Post");
        $("#postSubmit").html("Create");
        $("#postSubmit").off("click").on("click", handleCreatePost);
    })
    $('#newPost').on('click', function () {
        $('#postReset').show();
    })
    function handleCreatePost(e) {
        e.preventDefault();
        let postsTitle = $("#postsTitle").val().trim();
        let postsContent = postsContentValue.getData();
        let postsExcert = postsExcertValue.getData();
        let postsFile = $("#postsFile").get(0).files[0];
        let categoryCheck = $(".category:checked");

        $(".postsError").text("");
        let valid = true;

        if (postsTitle === "") { $("#postsTitleError").text("Please enter the title"); valid = false; }
        if (postsContent === "") { $("#postsContentError").text("Please enter the content"); valid = false; }
        if (postsExcert === "") { $("#postsExcertError").text("Please enter the excerpt"); valid = false; }
        if (!postsFile) { $("#postsFileError").text("Please select an image"); valid = false; }
        if (categoryCheck.length === 0) { $("#categoryCheckError").text("Please select at least one category"); valid = false; }

        $("#postsTitle").on("input", function () {
            let postsTitle = $("#postsTitle").val().trim();
            postsTitle === "" ? $("#postsTitleError").text("Please enter the title") : $("#postsTitleError").text("")
        })
        $("#postsFile").on("change", function () {
            let postsFile = $("#postsFile").get(0).files[0];
            if (!postsFile)
                $("#postsFileError").text("Please select an image");
            else
                $("#postsFileError").text("")
        })
        $(".category").on("change", function () {
            let categoryCheck = $(".category:checked");
            if (!categoryCheck)
                $("#categoryCheckError").text("Please select at least one category");
            else
                $("#categoryCheckError").text("")
        })
        if (!valid) return;

        let options = [];
        $(".category:checked").each(function () {
            options.push($(this).val());
        });
        $.ajax({
            url: "../Controller/admin.cfc?method=savePosts",
            method: "POST",
            data: {
                title: postsTitle,
                content: postsContent,
                excert: postsExcert,
                image: postsFile.name,
                categories: JSON.stringify(options)
            },
            success: function () {
                $('#createPostModal').modal('hide');
                $('#postUpdateAlert')
                    .removeClass('d-none')
                    .text('Post saved successfully!')
                    .fadeIn()
                    .delay(3000)
                    .fadeOut();
                setTimeout(() => location.reload(), 1500);
            },
            error: function (err) {
                console.log("Error saving post:", err);
            }
        });
    }
    $('#postsTable').on('click', '.postEdit', function () {
        let row = $(this).closest('tr');
        let postID = row.data('id');

        $('#postReset').hide();
        $("#postModalHeader").text("Update Post");
        $(".postsError").text("");
        $("#postSubmit").html("Update");

        $.ajax({
            url: "../Controller/admin.cfc?method=getPostsById",
            method: "GET",
            dataType: "json",
            data: { id: postID },
            success: function (result) {
                $("#postsTitle").val(result.title);
                postsContentValue.setData(result.content);
                postsExcertValue.setData(result.excert);
                $("#postsFileError").text(result.image);
                let innerPOstID = postID;
                $.ajax({
                    url: "../Controller/admin.cfc?method=selectedCategories",
                    method: "POST",
                    data: { id: innerPOstID },
                    dataType: "json",
                    success: function (response) {
                        for (const id of response) {
                            $(".category").each(function () {
                                if ($(this).val() == id) {
                                    $(this).prop("checked", true);
                                }
                            });
                        }
                    },
                    error: function (err) {
                        console.log("AJAX error:", err);
                    }
                });
                $('#createPostModal').modal('show');
                if (!$("#postId").length) {
                    $('<input>').attr({
                        type: 'hidden',
                        id: 'postId',
                        name: 'postId'
                    }).appendTo('#createPostModal form');
                }
                $("#postId").val(postID);

                $("#postSubmit").off("click").on("click", function () {
                    let postId = $("#postId").val();
                    let postsTitle = $("#postsTitle").val().trim();
                    let postsContent = postsContentValue.getData();
                    let postsExcerpt = postsExcertValue.getData();
                    let postsFile = $("#postsFile").get(0).files[0];
                    let selectedCategories = [];

                    $(".category:checked").each(function () {
                        selectedCategories.push($(this).val());
                    });

                    let postData = {
                        id: postId,
                        title: postsTitle,
                        content: postsContent,
                        excert: postsExcerpt,
                        categories: JSON.stringify(selectedCategories)
                    };
                    if (postsFile) {
                        postData.image = postsFile.name;
                    } else {
                        postData.image = "";
                    }

                    $.ajax({
                        url: "../Controller/admin.cfc?method=updatePostById",
                        type: "POST",
                        data: postData,
                        dataType: "json",
                        success: function () {
                            $('#createPostModal').modal('hide');
                            row.find("td:first").text(postsTitle);
                            row.find("td:nth-child(2)").text(new Date().toLocaleDateString('en-GB'));
                            $('#postUpdateAlert')
                                .removeClass('d-none')
                                .text('Post Updated Successfully...')
                                .fadeIn()
                                .delay(3000)
                                .fadeOut();
                        },
                        error: function (error) {
                            console.log("AJAX Error:", error);
                            alert("An error occurred while updating the post.");
                        }
                    });

                });
            },
            error: function (err) {
                console.log("AJAX error:", err);
            }
        });
    });

    $('#postsTable').on('click', '.postDelete', function () {
        let row = $(this).closest('tr');
        let postID = row.data('id');

        Swal.fire({
            title: 'Delete Post?',
            text: "Are you sure you want to delete this post?",
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#1d4ed8',
            cancelButtonColor: '#6b7280',
            confirmButtonText: 'Delete',
            cancelButtonText: 'Cancel'
        }).then((result) => {
            if (result.isConfirmed) {
                $.ajax({
                    url: "../Controller/admin.cfc?method=deletePostByID",
                    method: "GET",
                    data: { id: postID },
                    success: function () {
                        row.fadeOut(1000);
                        Swal.fire('Deleted!', 'The post has been removed.', 'success');
                    },
                    error: function (error) {
                        console.log("AJAX error", error);
                        Swal.fire('Error!', 'Something went wrong while deleting the post.', 'error');
                    }
                });
            }
        });
    });

    // category
    $("#categoryTable").DataTable({
        ordering: false
    });
    let categoryText;
    ClassicEditor.create(document.querySelector("#categoryDescription"))
        .then(value => {
            categoryText = value;
            value.model.document.on('change:data', function () {
                let data = value.getData();
                if (data === "") {
                    $("#categoryDescriptionError").text("Please enter category description");
                } else {
                    $("#categoryDescriptionError").text("");
                }
            })
        })
    $("#categoryTitle").on("input", function () {
        let categoryTitleValue = $("#categoryTitle").val().trim();
        if (categoryTitleValue === "") {
            $("#categoryTitleError").text("Please enter category title");
        } else {
            $("#categoryTitleError").text("");
        }
    })
    $("#newCategory, #categoryReset").on('click', function () {
        $('.categoryError').text('');
        $("#categoryTitle").val('');
        $("#categoryModalheader").text("Create Category");
        $("#categorySubmit").html("submit");
        categoryText.setData('');
        $("#categoryDescriptionError").text("");
        $("#categorySubmit").off('click').on("click", handleCreateCategory);
    })
    $("#newCategory").on('click', function () {
        $('#categoryReset').show();
    })

    function handleCreateCategory(e) {
        e.preventDefault();
        $(".categoryError").text("");
        let categoryTitle = $("#categoryTitle").val().trim();
        let categoryDescription = categoryText.getData();
        let categoryFormValidate = true;
        if (categoryTitle === "") {
            $("#categoryTitleError").text("Please enter category title");
            categoryFormValidate = false;
        }
        if (categoryDescription === "") {
            $("#categoryDescriptionError").text("Please enter category description");
            categoryFormValidate = false;
        }
        if (!categoryFormValidate) {
            return;
        } else {
            $.ajax({
                url: "../Controller/admin.cfc?method=addCategories",
                method: "POST",
                data: {
                    category: categoryTitle,
                    description: categoryDescription
                },
                success: function () {
                    $('#createCategoryModal').modal('hide');
                    $('#catUpdateAlert')
                        .removeClass('d-none')
                        .text('Category saved successfully!')
                        .fadeIn()
                        .delay(3000)
                        .fadeOut();
                    setTimeout(() => location.reload(), 1500);
                },
                error: function (err) {
                    console.log("Ajx err", err);
                }
            })
        }
    }
    $(".categoryEdit").on("click", function () {
        $('#categoryReset').hide();
        let row = $(this).closest('tr');
        let categoryID = row.data('id');
        $("#categoryModalheader").text("Update Category")
        $("#categorySubmit").html("update");
        $.ajax({
            url: "../Controller/admin.cfc?method=getCategoryById",
            method: "GET",
            data: {
                id: categoryID
            },
            dataType: "json",
            success: function (result) {
                $("#categoryTitle").val(result.category);
                categoryText.setData(result.description);
                $('#createCategoryModal').modal('show');
                $("#categorySubmit").off("click").on("click", function () {
                    $("#categorySubmit").attr("name", "update");
                    let category = $("#categoryTitle").val();
                    let description = categoryText.getData();
                    $.ajax({
                        url: "../Controller/admin.cfc?method=updateCategoryById",
                        method: "POST",
                        data: {
                            id: categoryID,
                            category: category,
                            description: description
                        },
                        success: function () {
                            row.find("td:first").text(category);
                            row.find("td:nth-child(2)").html(description);
                            console.log("updated successfully....");
                            $('#createCategoryModal').modal('hide');
                            $('#catUpdateAlert')
                                .removeClass('d-none')
                                .text('Category Updated Successfully...')
                                .fadeIn()
                                .delay(3000)
                                .fadeOut();
                        },
                        error: function (error) {
                            console.log("ajx error", error);
                        }
                    })
                    $("#categorySubmit").html("submit");
                })
            },
            error: function (err) {
                console.log("AJAX error:", err);
            }
        });
    });
    $(".categoryDelete").on("click", function () {
        let row = $(this).closest('tr');
        let categoryID = row.data('id');
        Swal.fire({
            title: 'Delete Category?',
            text: "Are you sure you want to delete this category?",
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#1d4ed8',
            cancelButtonColor: '#6b7280',
            confirmButtonText: 'Delete',
            cancelButtonText: 'Cancel'
        }).then((result) => {
            if (result.isConfirmed) {
                $.ajax({
                    url: "../Controller/admin.cfc?method=deleteCategoryByID",
                    method: "GET",
                    data: {
                        id: categoryID
                    },
                    success: function () {
                        row.fadeOut(1000);
                        Swal.fire('Deleted!', 'The Category has been removed.', 'success');
                    },
                    error: function (error) {
                        Swal.fire('Error!', 'Something went wrong while deleting the Category.', 'error');
                    }
                })
            }
        });
    })

});