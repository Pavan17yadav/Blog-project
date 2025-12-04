$(document).ready(function () {
    $('.uploadButton').on('click', function () {
        let image = $('#userImage')[0].files[0].name;
        if (image.length !== 0) {
            $.post('../Controller/admin.cfc?method=addImage', { userID: userID, image: image }, function () {
                $('#uploadProfile').modal('hide');
                userImageFunc();
                Swal.fire({
                    title: "Image Uploaded Successfully",
                    icon: "success",
                    showConfirmButton: true
                })
            })
        } else {
            alert("image not found")
        }
    })

    let userID = $("#idValue").val();
    $('#userlogout').on('click', function () {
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
                    window.location.href = "../Admin/logout.cfm";
                });
            }
        });
    })
    
    function userImageFunc() {
        $.getJSON('../Controller/admin.cfc?method=getUserImage', { userID: userID }, function (response) {
            if (response[0].image.length !== 0) {
                $('.profile').addClass('d-none');
                $('.imageX').removeClass('d-none');
                $('.userImage').removeClass('d-none').attr('src', `../Assets/Images/${response[0].image}`);
                $('.userModalIcon').addClass('d-none');
                $('.userModalImage').removeClass('d-none').attr('src', `../Assets/Images/${response[0].image}`);
            }
        })
    }
    
    userImageFunc();
    $('.imageX').on('click', function () {
        Swal.fire({
            title: "Are you sure?",
            icon: "warning",
            showCancelButton: true,
            confirmButtonColor: "#3085d6",
            cancelButtonColor: "#d33",
            confirmButtonText: "Yes, delete it!"
        }).then((result) => {
            if (result.isConfirmed) {
                $.post('../Controller/admin.cfc?method=removeImage', { userID: userID });
                Swal.fire({
                    title: "Deleted!",
                    text: "Your file has been deleted.",
                    icon: "success"
                });
                $('#uploadProfile').modal('hide');
                $('.profile').removeClass('d-none');
                $('.userImage').addClass('d-none');
                $('.userModalIcon').removeClass('d-none');
                $('.userModalImage').addClass('d-none');
                $('.imageX').addClass('d-none');
            }
        });
    })

    $.ajax({
        url: '../Controller/admin.cfc?method=getCategoriesForUser',
        type: 'GET',
        dataType: 'json',
        success: function (data) {
            let list = '';
            $.each(data, function (index, post) {
                list += `<li class="py-3 fw-medium categories sideCard" id="${post.id}">${post.category}</li>`;
            });
            $(".cat-list").append(list);
        },
        error: function (xhr, status, error) {
            console.error('AJAX error occurred: ', error);
        }
    });

    function reactionsCount(postID) {
        $.ajax({
            url: '../Controller/admin.cfc?method=getReactionsCount',
            type: 'POST',
            data: {
                postID: postID
            },
            dataType: 'json',
            success: function (response) {
                $(`#${postID}`).find('.like-count').text(response.likes);
                $(`#dislike-${postID}`).find('.dislike-count').text(response.dislikes);
            },
            error: function (err) {
                console.log(err);
            }
        });
    }

    function commentsCount(postID) {
        $.ajax({
            url: '../Controller/admin.cfc?method=commentsCount',
            type: 'POST',
            data: {
                postID: postID
            },
            dataType: 'json',
            success: function (response) {
                $(`#comment-${postID}`).text(response.commentCount)
            },
            error: function (err) {
                console.log(err);
            }
        });
    }

    function pagination(totalItems, itemsPerPage) {
        const totalPages = Math.ceil(totalItems / itemsPerPage);
        $(".result .post").hide();
        function showPage(pageNumber) {
            const startIndex = (pageNumber - 1) * itemsPerPage;
            const endIndex = pageNumber * itemsPerPage;
            $(".result .post").hide();
            $(".result .post").slice(startIndex, endIndex).show();

            $('.page-number').removeClass('active');
            $(`.page-number[data-page=${pageNumber}]`).addClass('active');
        }
        $('#pagination').empty();
        for (let i = 1; i <= totalPages; i++) {
            $('#pagination').append(`<span class="page-number btn me-3" data-page="${i}">${i}</span> `);
        }
        showPage(1);
        $('#pagination').off('click').on('click', '.page-number', function () {
            const page = $(this).data('page');
            showPage(page);
        });
    }

    function limitCharacters(text, numChars) {
        let textValue = $(text).text();
        return textValue.slice(0, numChars) + '...';
    }

    loadPosts(0);

    function loadPosts(categoryId) {
        $.ajax({
            url: '../Controller/admin.cfc?method=getPostsForUserView',
            type: 'GET',
            data: { categoryID: categoryId },
            dataType: 'json',
            success: function (response) {
                $(".result").empty();
                let postsHtml = '';
                $.getJSON('../Controller/admin.cfc?method=getArchivedPosts', { userID: userID }, function (archivedResponse) {
                    const archivedIDs = archivedResponse.map(a => a.id);
                    $.each(response, function (index, post) {
                        let postDate = new Date(post.date);
                        let updateDate = ("0" + postDate.getDate()).slice(-2) + '-' + ("0" + (postDate.getMonth() + 1)).slice(-2) + '-' + postDate.getFullYear();    
                        let categoryHtml = '';
                        let postExcertValue = limitCharacters(post.excert, 40);
                        let postContentValue = limitCharacters(post.content, 80);

                        if (archivedIDs.includes(post.id)) {
                            return;
                        }

                        if (post.categories && post.categories.length > 0) {
                            let catArr = post.categories.split(",");
                            $.each(catArr, function (index, item) {
                                categoryHtml += `<span class="border rounded px-2 py-1 fw-medium postCategories">${item.trim()}</span> `;
                            });
                        } else {
                            categoryHtml = '<span class="text-muted">No categories available</span>';
                        }

                        postsHtml += `<div class="card post rounded-5" id="post-${post.id}">
                            <img src="../Assets/Images/${post.image}" class="card-img-top rounded-top-5" alt="${post.image}"/>
                            <div class="card-body">
                                <div class="row mb-2">
                                    <div class="col-8">
                                        <h5 class="card-title">${post.title}</h5>
                                    </div>
                                    <div class="col-4 text-end d-flex justify-content-end align-items-center reactions">
                                        <a class="like me-2" data-postid="${post.id}" id="${post.id}">
                                            <i class="bi bi-heart fs-4 text-danger reactionIcons"></i>
                                            <b class="like-count text-secondary"></b>
                                        </a>
                                        <a class="dislike" data-postid="${post.id}" id="dislike-${post.id}">
                                            <i class="bi bi-hand-thumbs-down fs-4 text-primary reactionIcons"></i>
                                            <b class="dislike-count text-secondary">0</b>
                                        </a>
                                    </div>
                                </div>
                                <i class="fw-medium">${postExcertValue}</i>
                                <p class="mt-2">${postContentValue}</p>
                                <b class="text-secondary">Categories: </b> <span>${categoryHtml}</span><br>
                                <b class="text-secondary">Posted on: ${updateDate}</b> <br>
                                <div class="d-flex justify-content-between">
                                    <button class="btn mt-3 rounded-pill readMore" type="button" id="${post.id}">Read more</button>
                                    <div class="mt-3 postFooter">
                                        <i class="bi bi-chat-dots-fill commentsIcon text-muted"></i>
                                        <b class="fs-5  text-secondary" id="comment-${post.id}">3</b>
                                        <i class="bi bi-archive fs-4 ms-3 archivedPost" id="${post.id}"></i>
                                    </div>
                                </div>
                            </div>
                        </div>`;
                    });
                    $(".result").append(postsHtml);
                    $(".result .post").each(function () {
                        let pid = $(this).attr('id').replace('post-', '');
                        reactionsCount(pid);
                        commentsCount(pid);
                        $.ajax({
                            url: '../Controller/admin.cfc?method=getLikes',
                            type: 'POST',
                            data: { userID, postID: pid },
                            dataType: 'json',
                            success: function (resp) {
                                let likeIcon = $(`#${pid}`).find('i');
                                if (resp.status === "success") {
                                    likeIcon.removeClass('bi-heart').addClass('bi-heart-fill');
                                }
                            }
                        });

                        $.ajax({
                            url: '../Controller/admin.cfc?method=getDisLikes',
                            type: 'POST',
                            data: { userID, postID: pid },
                            dataType: 'json',
                            success: function (resp) {
                                let disIcon = $(`#dislike-${pid}`).find('i');
                                if (resp.status === "success") {
                                    disIcon.removeClass('bi-hand-thumbs-down').addClass('bi-hand-thumbs-down-fill');
                                }
                            }
                        });
                    });
                    pagination($(".result .post").length, 6);
                });
            }
        });
    }
    $(document).on("click", ".like", async function () {
        let postId = $(this).data("postid");
        let likeIcon = $(this).find('i');
        let dislikeIcon = $(`#dislike-${postId}`).find('i');
        try {
            if (likeIcon.hasClass('bi-heart')) {
                $('#myAlert').removeClass('d-none').text(' Post Liked...  ').fadeIn().delay(1000).fadeOut();
                likeIcon.removeClass('bi-heart').addClass('bi-heart-fill');
                dislikeIcon.removeClass('bi-hand-thumbs-down-fill').addClass('bi-hand-thumbs-down');
                await $.post('../Controller/admin.cfc?method=storeLikes', { userID, postID: postId });
                await $.post('../Controller/admin.cfc?method=deleteDisLikesFromPost', { userID, postID: postId });
            } else {
                $('#myAlert').removeClass('d-none').text(' Post UnLiked...  ').fadeIn().delay(1000).fadeOut();
                likeIcon.removeClass('bi-heart-fill').addClass('bi-heart');
                await $.post('../Controller/admin.cfc?method=deleteLikesFromPost', { userID, postID: postId });
            }
            reactionsCount(postId);
        } catch (err) {
            console.log(err);
        }
    });
    $(document).on("click", ".dislike", async function () {
        let postId = $(this).data("postid");
        let dislikeIcon = $(this).find('i');
        let likeIcon = $(`#${postId}`).find('i');
        try {
            if (dislikeIcon.hasClass('bi-hand-thumbs-down')) {
                $('#myAlert').removeClass('d-none').text(' Post Disliked ').fadeIn().delay(1000).fadeOut();
                dislikeIcon.removeClass('bi-hand-thumbs-down').addClass('bi-hand-thumbs-down-fill');
                likeIcon.removeClass('bi-heart-fill').addClass('bi-heart');
                await $.post('../Controller/admin.cfc?method=storeDisLikes', { userID, postID: postId });
                await $.post('../Controller/admin.cfc?method=deleteLikesFromPost', { userID, postID: postId });
            } else {
                $('#myAlert').removeClass('d-none').text(' Post Undisliked  ').fadeIn().delay(1000).fadeOut();
                dislikeIcon.removeClass('bi-hand-thumbs-down-fill').addClass('bi-hand-thumbs-down');
                await $.post('../Controller/admin.cfc?method=deleteDisLikesFromPost', { userID, postID: postId });
            }
            reactionsCount(postId);
        } catch (err) {
            console.log(err);
        }
    });
    $("#logo").on("click", function () {
        $('.postBodyHeader').text("All Posts")
        loadPosts(0);
    })
    $(document).on("click", ".archivedPost", function () {
        let postID = $(this).attr('id');
        let postCard = $(`#post-${postID}`);

        if ($(this).hasClass('bi-archive')) {
            $('#myAlert').removeClass('d-none').text(' Post Archived  ').fadeIn().delay(1000).fadeOut();
            $(this).removeClass("bi-archive").addClass("bi-archive-fill");
            $.post('../Controller/admin.cfc?method=saveArchives', { userID, postID }, function () {
                postCard.fadeOut(500, function () {
                    postCard.remove();
                    pagination($(".result .post").length, 6);
                });
            });
        } else {
            $('#myAlert').removeClass('d-none').text(' Post Unarchived ').fadeIn().delay(1000).fadeOut();
            $(this).removeClass("bi-archive-fill").addClass("bi-archive");
            $.post('../Controller/admin.cfc?method=removeArchives', { userID, postID }, function () {
                postCard.fadeOut(500, function () {
                    postCard.remove();
                    pagination($(".result .post").length, 6);
                });
            });
        }
    });
    $("#allPosts").on("click", function () {
        $('#carouselExampleIndicators').css('display', 'block');
        $('.postBodyHeader').text("All Posts")
        loadPosts(0);
        $(this).fadeOut(1000);
        $(".categories").removeClass("active");
        $('#archived').removeClass('active');
    });
    $(document).on("click", ".categories", function () {
        $('#carouselExampleIndicators').css('display', 'none');
        $('#archived').removeClass('active');
        $('.postBodyHeader').text("Categorized Posts")
        var categoryId = $(this).attr('id');
        $(".categories").removeClass("active");
        $(this).addClass("active");
        $("#allPosts").css('display', 'block');
        loadPosts(categoryId);
    });

    $('#archived').removeClass('active');
    $("#archived").on("click", function () {
        $('#carouselExampleIndicators').css('display', 'none');
        $('#archived').addClass('active');
        $('.categories').removeClass('active');
        $("#allPosts").css('display', 'block');
        $('.postBodyHeader').text("Archived Posts")
        $.ajax({
            url: '../Controller/admin.cfc?method=getArchivedPosts',
            type: 'GET',
            data: { userID: userID },
            dataType: 'json',
            success: function (response) {
                $(".result").empty();
                if (response.length === 0) {
                    $(".result").html("<h4>No Archived Posts Found</h4>");
                    $('#pagination').empty();
                } else {
                    let postsHtml = '';
                    $.each(response, function (index, post) {
                        let postID = post.id;
                        let postExcertValue = limitCharacters(post.excert, 40);
                        let postContentValue = limitCharacters(post.content, 80);
                        $.ajax({
                            url: '../Controller/admin.cfc?method=getLikes',
                            type: 'POST',
                            data: {
                                userID: userID,
                                postID: postID
                            },
                            dataType: 'json',
                            success: function (response) {
                                let likeIcon = $(`#${postID}`).find('i');
                                if (response.status === "success") {
                                    likeIcon.removeClass('bi-heart').addClass('bi-heart-fill');
                                } else {
                                    likeIcon.removeClass('bi-heart-fill').addClass('bi-heart');
                                }
                            },
                            error: function (err) {
                                console.log(err);
                            }
                        });
                        $.ajax({
                            url: '../Controller/admin.cfc?method=getDisLikes',
                            type: 'POST',
                            data: {
                                userID: userID,
                                postID: postID
                            },
                            dataType: 'json',
                            success: function (response) {
                                let DislikeIcon = $(`#dislike-${post.id}`).find('i');
                                if (response.status === "success") {
                                    DislikeIcon.removeClass('bi-hand-thumbs-down').addClass('bi-hand-thumbs-down-fill');
                                } else {
                                    DislikeIcon.removeClass('bi-hand-thumbs-down-fill').addClass('bi-hand-thumbs-down');
                                }
                            },
                            error: function (err) {
                                console.log(err);
                            }
                        });
                        let a = post.id;
                        reactionsCount(a);
                        commentsCount(a);
                        let postDate = new Date(post.date);
                        let updateDate = ("0" + postDate.getDate()).slice(-2) + '-' +
                            ("0" + (postDate.getMonth() + 1)).slice(-2) + '-' +
                            postDate.getFullYear();

                        let categoryHtml = '';
                        if (post.categories && post.categories.length > 0) {
                            let catArr = post.categories.split(",");
                            $.each(catArr, function (index, item) {
                                categoryHtml += `<span class="border rounded px-2 py-1 fw-medium postCategories">${item.trim()}</span> `;
                            });
                        } else {
                            categoryHtml = '<span class="text-muted">No categories available</span>';
                        }
                        postsHtml += `<div class="card post rounded-5" id="posts-${post.id}">
                                    <img src="../Assets/Images/${post.image}" class="card-img-top rounded-top-5" alt="${post.image}" height="300px" />
                                    <div class="card-body">
                                        <div class="row mb-2">
                                            <div class="col-8">
                                                <h4 class="card-title">${post.title}</h4>
                                            </div>
                                            <div class="col-4 text-end d-flex justify-content-end align-items-center reactions">
                                                <a class="like" data-postid="${post.id}" id="${post.id}"><i class="bi bi-heart fs-4 text-danger reactionIcons"></i><span class="text-dark fs-5 me-2 ms-1 like-count">0<span></a>
                                                <a class="dislike" data-postid="${post.id}" id="dislike-${post.id}"><i class="bi bi-hand-thumbs-down fs-4 text-primary reactionIcons"></i><span class="text-dark fs-5 me-2 ms-1 dislike-count">0<span></a>
                                            </div>
                                        </div>
                                        <i class="fw-medium">${postExcertValue}</i>
                                        <p>${postContentValue}</p>
                                        <b class="text-secondary">Categories: </b> <span>${categoryHtml}</span><br>
                                        <b class="text-secondary">Posted on: ${updateDate}</b> <br>
                                        <div class="d-flex justify-content-between">
                                            <div>
                                                <button class="btn mt-3 rounded-pill readMore" type="button" id="${post.id}">Read more</button>
                                            </div> 
                                            <div class="mt-3 postFooter">
                                                <i class="bi bi-chat-dots-fill commentsIcon"></i>
                                                <span class="fs-5" id="comment-${post.id}">3</span>
                                                <i class="bi bi-archive-fill fs-4 ms-3 archivedPost" id="${post.id}"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>`;
                    });
                    $(".result").append(postsHtml);
                    $('#pagination').empty();
                    pagination(response.length, 6);
                }
            },
            error: function (error) {
                console.error('AJAX error occurred: ', error);
            }
        });
    })

    $(document).on('click', '.archivedPost', function () {
        let id = $(this).attr('id');
        $(this).closest('.post').fadeOut(1000);
    })
    $(document).on("click", ".readMore", function () {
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
            data: { postID: cardPostID },
            dataType: 'json',
            success: function (response) {
                $('.postModalLikes').text(response.likes);
                $('.postModalDislikes').text(response.dislikes);
            },
            error: function (err) {
                console.log(err);
            }
        });
        $(document).off("click", ".commentSubmit").on("click", ".commentSubmit", function () {
            let postID = $(".postIDmodal").val();
            let comment = $(".postComment").val().trim();
            $('.postComment').attr('placeholder', comment === "" ? 'Type here something...' : 'Add your comment');
            let btn = $(this);
            let isEdit = btn.data("edit-mode") === true;
            let editCommentID = btn.data("comment-id");
            if (comment === "") return;
            btn.prop("disabled", true);
            if (isEdit) {
                $.ajax({
                    url: '../Controller/admin.cfc?method=editComments',
                    type: 'POST',
                    dataType: 'json',
                    data: { commentID: editCommentID, comment: comment },
                    success: function (res) {
                        if (res.status === "success") {
                            $(`#${editCommentID}`).find(".commentValue").text(comment);
                            $(".postComment").val("");
                            btn.data("edit-mode", false);
                            btn.data("comment-id", "");
                            commentDisplay(postID, userID);
                        } else {
                            alert("Error updating comment: " + res.message);
                        }
                    },
                    error: function (err) {
                        console.error(err);
                    },
                    complete: function () {
                        btn.prop("disabled", false);
                    }
                });
            }
            else {
                let newCommentHTML = '';
                $.ajax({
                    url: '../Controller/admin.cfc?method=saveComments',
                    type: 'POST',
                    dataType: 'json',
                    data: { userID, postID, comment },
                    success: function (data) {
                        if (data.status === "success") {

                            let dateObj = new Date();
                            let formattedDate = `${("0" + dateObj.getDate()).slice(-2)}-${("0" + (dateObj.getMonth() + 1)).slice(-2)}-${dateObj.getFullYear()}`;

                            newCommentHTML = `
                            <div class="py-1 px-3 my-3 commentDiv" id="${data.commentID}">
                                <div class="d-flex justify-content-between">
                                    <div><h5><i class="bi bi-person-circle me-2"></i>You</h5></div>
                                    <div class="text-end fw-medium text-secondary commetedDate">${formattedDate}</div>
                                </div>
                                <div class="d-flex justify-content-between commentEditDiv">
                                    <div><i class="commentValue">${comment}</i></div>
                                    <div>
                                        <i class="fa-solid fa-pen-to-square commentEdit me-1"></i>
                                        <i class="bi bi-trash-fill text-danger commentDelete"></i>
                                    </div>
                                </div>
                            </div>`;
                            $("#postDisplayModal .currentUser").show().append(newCommentHTML);
                            $("#postDisplayModal .comment-section").show();
                            $(".postComment").val("");
                            commentsCount(postID);
                        } else {
                            alert("Error saving comment: " + data.message);
                        }
                    },
                    error: function (err) {
                        console.error(err);
                    },
                    complete: function () {
                        btn.prop("disabled", false);
                    }
                });
            }
        });
        commentDisplay(cardPostID, userID);
        $(document).on("click", ".commentDelete", function () {
            let commentDiv = $(this).closest('.commentDiv');
            let commentID = commentDiv.attr('id');
            let postID = $(".postIDmodal").val();
            $.post('../Controller/admin.cfc?method=removeCommentDetails', { userID: userID, commentID: commentID }, function () {
                commentDiv.fadeOut(1000, function () {
                    $(this).remove();
                });
                commentsCount(postID);
            }).fail(function () {
                alert("Error deleting the comment.");
            });
        });
        $(document).on('click', '.commentEdit', function () {
            let commentDiv = $(this).closest('.commentDiv');
            let commentID = commentDiv.attr('id');
            let currentComment = commentDiv.find('.commentValue').text().trim();
            $(".postComment").val(currentComment).focus();
            $(".commentSubmit").data("edit-mode", true);
            $(".commentSubmit").data("comment-id", commentID);
        });
    });
    
    function commentDisplay(a, b) {
        $('.comment-section').html(`
            <div class="fw-medium fs-5 my-2">Comments</div>
            <div class="previousUser"></div>
            <div class="currentUser"></div>
        `);
        $.getJSON('../Controller/admin.cfc?method=getCommentDetails', { postID: a }, function (response) {
            if (response[0].message) {
                $("#postDisplayModal .previousUser").html("<h6>No comments found</h6>");
            } else {
                $("#postDisplayModal .currentUser").html("");
                $("#postDisplayModal .previousUser").html("");
                $("#postDisplayModal .comment-section").show();
                $.each(response, function (i, data) {
                    let dateObj = new Date(data.date);
                    let day = ("0" + dateObj.getDate()).slice(-2);
                    let month = ("0" + (dateObj.getMonth() + 1)).slice(-2);
                    let year = dateObj.getFullYear();
                    let formattedDate = day + "-" + month + "-" + year;

                    let currentusercomments = '';
                    let previoususercomments = '';
                    let userIDNumber = parseInt(b);

                    if (data.userID === userIDNumber) {
                        currentusercomments = `
                        <div class="py-1 px-3 my-3 commentDiv" id="${data.commentID}">
                            <div class="d-flex justify-content-between">
                                <div><h5><i class="bi bi-person-circle me-2"></i>${data.username}</h5></div>
                                <div class="text-end fw-medium text-secondary commetedDate">${formattedDate}</div>
                            </div>
                            <div class="d-flex justify-content-between commentEditDiv">
                                <div>
                                    <i class="commentValue">${data.comment}</i>
                                </div>
                                <div>
                                    <i class="fa-solid fa-pen-to-square commentEdit me-1"></i>
                                    <i class="bi bi-trash-fill text-danger commentDelete"></i>
                                </div>
                            </div>
                        </div>`;
                    } else {
                        previoususercomments = `
                        <div class="py-1 px-3 my-1 commentDiv" id="${data.commentID}">
                            <div class="d-flex justify-content-between">
                                <div><h5><i class="bi bi-person-circle me-2"></i>${data.username}</h5></div>
                                <div class="text-end fw-medium text-secondary">${formattedDate}</div>
                            </div>
                            <div class="d-flex justify-content-between">
                                <i>${data.comment}</i>
                            </div> 
                        </div>`;
                    }
                    $("#postDisplayModal .previousUser").append(previoususercomments);
                    $("#postDisplayModal .currentUser").append(currentusercomments);
                    $("#postDisplayModal .previousUser").show();
                    $("#postDisplayModal .currentUser").show();
                });
            }
        });
    }
    $('#carouselExampleIndicators').css('display', 'block');
    $('.deleteAccount').on('click', function () {
        Swal.fire({
            title: "Are you sure?",
            text: "You won't be able to revert this!",
            icon: "warning",
            showCancelButton: true,
            confirmButtonColor: "#3085d6",
            cancelButtonColor: "#d33",
            confirmButtonText: "Yes, delete it!"
        }).then((result) => {
            if (result.isConfirmed) {
                Swal.fire({
                    title: "Deleted!",
                    text: "Your file has been deleted.",
                    icon: "success"
                }).then(() => {
                    $.post('../Controller/admin.cfc?method=deleteUser', { userID: userID })
                    window.location.href = '../SignIn/index.cfm';
                });
            }
        });
    })
    $('#contactSubmit').click((e) => {
     let firstName = $('#ContactFirstname').val();
     let lastName = $('#ContactLastname').val();
     let email = $('#ContactEmail').val();
     let message = $('#ContactMessage').val();
     let valid = true;
     $('.invalid-field').removeClass('invalid-field');
     if (firstName === "") {
         valid = false;
         $('#ContactFirstname').addClass('invalid-field');
     }
     if (lastName === "") {
         valid = false;
         $('#ContactLastname').addClass('invalid-field');
     }
     if (email === "") {
         valid = false;
         $('#ContactEmail').addClass('invalid-field');
     }
     if (message === "") {
         valid = false;
         $('#ContactMessage').addClass('invalid-field');
     }
     console.log(valid);
     if (!valid) {
         e.preventDefault();
     }
     $('#ContactFirstname').on('input', function() {
        let firstName = $('#ContactFirstname').val();
        if (firstName === "") {
            $('#ContactFirstname').addClass('invalid-field');
        } else {
            $('#ContactFirstname').removeClass('invalid-field');
        }
     })
     $('#ContactLastname').on('input', function() {
        let lastName = $('#ContactLastname').val();
        if (lastName === "") {
            $('#ContactLastname').addClass('invalid-field');
        } else {
            $('#ContactLastname').removeClass('invalid-field');
        }
     })
     $('#ContactEmail').on('input', function() {
        let email = $('#ContactEmail').val();
        if (email === "") {
            $('#ContactEmail').addClass('invalid-field');
        } else {
            $('#ContactEmail').removeClass('invalid-field');
        }
     })
     $('#ContactMessage').on('input', function() {
        let message = $('#ContactMessage').val();
        if (message === "") {
            $('#ContactMessage').addClass('invalid-field');
        } else {
            $('#ContactMessage').removeClass('invalid-field');
        }
     })
 });
 $("#allPosts").css('display', 'none');
});