<cfcomponent>
	<!--- SIGN IN --->
	<cffunction name="getMember" returntype="struct" access="public">
		<cfargument name="name" type="string" required="true">
		<cfargument name="password" type="string" required="true">
		<cfset LOCAL.loginStatus = {}>
		<cfquery name="getAdmin">
			SELECT *
			FROM MEMBERS
			WHERE NAME = <cfqueryparam value="#ARGUMENTS.name#" cfsqltype="cf_sql_varchar">
				AND ROLE = <cfqueryparam value="Admin" cfsqltype="cf_sql_varchar">
		</cfquery>
		<cfquery name="getUser">
			SELECT *
			FROM MEMBERS
			WHERE NAME = <cfqueryparam value="#ARGUMENTS.name#" cfsqltype="cf_sql_varchar">
				AND ROLE = <cfqueryparam value="User" cfsqltype="cf_sql_varchar">
				AND SOFTDELETE = <cfqueryparam value="1" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfif getAdmin.recordCount NEQ 0>
			<cfset decrypted = decrypt(getAdmin.EncryptedPassword, getAdmin.PasswordKey, "AES", "Base64")>
			<cfif ARGUMENTS.password EQ decrypted>
				<cfset LOCAL.loginStatus["status"] = "admin">
			<cfelse>
				<cfset LOCAL.loginStatus["status"] = "failed">
			</cfif>
		<cfelseif getUser.recordCount NEQ 0>
			<cfset decrypted = decrypt(getUser.EncryptedPassword, getUser.PasswordKey, "AES", "Base64")>
			<cfif ARGUMENTS.password EQ decrypted>
				<cfset LOCAL.loginStatus["status"] = "user">
			<cfelse>
				<cfset LOCAL.loginStatus["status"] = "failed">
			</cfif>
		<cfelse>
			<cfset LOCAL.loginStatus["status"] = "data mismatched">
		</cfif>
		<cfreturn LOCAL.loginStatus>
	</cffunction>

	<!--- SIGN UP --->
	<cffunction name="insertUser" access="remote" returnformat="JSON">
		<cfargument name="name" type="string" required="true">
		<cfargument name="password" type="string" required="true">
		<cfset LOCAL.status= {}>
		<cfquery name="nameCheck">
			SELECT * 
			FROM MEMBERS
			WHERE NAME = <cfqueryparam value="#ARGUMENTS.name#" cfsqltype="cf_sql_varchar">
		</cfquery>
		<cfif nameCheck.recordCount GT 0>
			<cfset LOCAL.status["message"] = "username is already taken">
		<cfelse>
			<cfset data = {}>
			<cfset data.key = generateSecretKey("AES")>
			<cfset data.EncryptedPassword = encrypt(ARGUMENTS.password, data.key, "AES", "Base64")>
			<cfquery name="insertuserData">
				INSERT INTO MEMBERS 
				(
					NAME,
					ENCRYPTEDPASSWORD,
					PASSWORDKEY,
					ROLE
				)
				VALUES
				(
					<cfqueryparam value="#ARGUMENTS.name#" cfsqltype="cf_sql_varchar">,
					<cfqueryparam value="#data.EncryptedPassword#" cfsqltype="cf_sql_varchar">,
					<cfqueryparam value="#data.key#" cfsqltype="cf_sql_varchar">,
					<cfqueryparam value="User" cfsqltype="cf_sql_varchar">
				)
			</cfquery>
			<cfset LOCAL.status["message"] = "success">
		</cfif>
		<cfreturn LOCAL.status>
	</cffunction>

	<!--- Admin side --->
	<cffunction  name="addCategories" returntype="void" access="remote">
		<cfargument  name="category" type="string" required="true">
		<cfargument  name="description" type="string" required="true">
		<cfquery name="addCategory">
			INSERT INTO CATEGORIES
			(
				CATEGORY, 
				DESCRIPTION
			)
			VALUES
			(
				<cfqueryparam value="#ARGUMENTS.category#" cfsqltype="cf_sql_varchar">, 
				<cfqueryparam value="#ARGUMENTS.description#" cfsqltype="cf_sql_varchar">
			)
		</cfquery>
	</cffunction>
	
	<cffunction  name="getCategories" returntype="query" access="public">
		<cfquery name="getCategory">
			SELECT *
			FROM CATEGORIES
			ORDER BY ID DESC
		</cfquery>
		<cfreturn getCategory>
	</cffunction>

	<cffunction  name="getCategoryById" returnFormat="JSON" access="remote">
		<cfargument  name="id" type="integer" required="true">
		<cfset LOCAL.CatData = {}>
		<cfquery name="getData">
			SELECT *
			FROM CATEGORIES
			WHERE ID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfif getData.recordCount GT 0>
			<cfset LOCAL.CatData["category"] = getData.CATEGORY>
			<cfset LOCAL.CatData["description"]=getData.DESCRIPTION>
		<cfelse>
			<cfset LOCAL.CatData["error"]="No records found">
		</cfif>
		<cfreturn LOCAL.CatData>
	</cffunction>

	<cffunction  name="deleteCategoryByID" returntype="void" access="remote">
		<cfargument  name="id" type="integer" required="true">
		<cfquery name="deletePCData">
			DELETE FROM POSTCATEGORY
			WHERE CATEGORYID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfquery name="deleteData">
			DELETE FROM CATEGORIES
			WHERE ID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>

	<cffunction  name="updateCategoryById" returntype="void" access="remote">
		<cfargument  name="id" type="integer" required="true">
		<cfargument  name="category" type="string" required="true">
		<cfargument  name="description" type="string" required="true">
		<cfquery name="updateData">
			UPDATE CATEGORIES
			SET CATEGORY = <cfqueryparam value="#ARGUMENTS.category#" cfsqltype="cf_sql_varchar">,
			    DESCRIPTION = <cfqueryparam value="#ARGUMENTS.description#" cfsqltype="cf_sql_varchar">
			WHERE ID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>

	<cffunction name="savePosts" returntype="any" access="remote">
		<cfargument name="title" type="string" required="true">
		<cfargument name="content" type="string" required="true">
		<cfargument name="excert" type="string" required="true">
		<cfargument name="image" type="string" required="true">
		<cfargument name="categories" type="string" required="true">
		<cfset categoriesArray = deserializeJson(ARGUMENTS.categories)>
		<cfset LOCAL.date = dateFormat(now(), "yyyy-mm-dd")>
		<cfquery name="insertData" result="res">
			INSERT INTO POSTS 
			(
				TITLE,
				CONTENT,
				EXCERT,
				IMAGE,
				POSTEDDATE
			) 
			VALUES
			(
				<cfqueryparam value="#ARGUMENTS.title#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#ARGUMENTS.content#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#ARGUMENTS.excert#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#ARGUMENTS.image#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#LOCAL.date#" cfsqltype="cf_sql_date">
			)
		</cfquery>
		<cfloop array="#categoriesArray#" index="i">
			<cfquery name="insertID">
				INSERT INTO POSTCATEGORY (POSTID, CATEGORYID)
				VALUES
				(
					<cfqueryparam value="#res.generatedKey#" cfsqltype="cf_sql_integer">, 
					<cfqueryparam value="#i#" cfsqltype="cf_sql_integer">
				)
			</cfquery>
		</cfloop>
	</cffunction>

	<cffunction  name="getPosts" returntype="any" access="remote">
		<cfquery name="getPost">
			SELECT *
			FROM POSTS
			ORDER BY ID DESC
		</cfquery>
		<cfreturn getPost>
	</cffunction>

	<cffunction  name="getPostsForGraph" returntype="any" access="remote" returnFormat="JSON">
		<cfset LOCAL.postData = []>
		<cfquery name="getPost">
			SELECT *
			FROM POSTS
		</cfquery>
		<cfloop query="getPost">
			<cfset arrayAppend(LOCAL.postData, {
				"postId" : getPost.id,
				"title" : getPost.title
			})>
		</cfloop>
		<cfreturn LOCAL.postData>
	</cffunction>

	<cffunction name="getPostsById" access="remote" returnFormat="JSON" returntype="any">
		<cfargument name="id" type="integer" required="true">
		<cfset LOCAL.data = {}>
		<cfquery name="qPost">
			SELECT *
			FROM POSTS
			WHERE ID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfif qPost.recordCount>
			<cfset LOCAL.data["id"] = qPost.ID>
			<cfset LOCAL.data["title"] = qPost.TITLE>
			<cfset LOCAL.data["content"] = qPost.CONTENT>
			<cfset LOCAL.data["excert"] = qPost.EXCERT>
			<cfset LOCAL.data["image"] = qPost.IMAGE>
		</cfif>
		<cfreturn LOCAL.data>
	</cffunction>

	<cffunction name="updatePostById" access="remote" returnformat="json" returntype="any">
		<cfargument name="id" type="integer" required="true">
		<cfargument name="title" type="string" required="true">
		<cfargument name="content" type="string" required="true">
		<cfargument name="excert" type="string" required="true">
		<cfargument name="image" type="string" required="false" default="">
		<cfargument name="categories" type="string" required="true">
		<cfset LOCAL.imageFile = "">
		<cfset getImage = queryNew("")>
		<cfset LOCAL.categoriesArray = []>
		<cfset LOCAL.currentDate = now()>
		<cfif ARGUMENTS.image EQ "">
			<cfquery name="getImage">
				SELECT IMAGE
				FROM POSTS
				WHERE ID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
			</cfquery>
			<cfif getImage.recordCount>
				<cfset LOCAL.imageFile = getImage.image>
			<cfelse>
				<cfset LOCAL.imageFile = "">
			</cfif>
		<cfelse>
			<cfset LOCAL.imageFile = ARGUMENTS.image>
		</cfif>
		<cfset LOCAL.categoriesArray = deserializeJSON(ARGUMENTS.categories)>
		<cfquery name="updatePost">
			UPDATE POSTS
			SET TITLE = <cfqueryparam value="#ARGUMENTS.title#" cfsqltype="cf_sql_varchar">,
			    CONTENT = <cfqueryparam value="#ARGUMENTS.content#" cfsqltype="cf_sql_longvarchar">,
			    EXCERT = <cfqueryparam value="#ARGUMENTS.excert#" cfsqltype="cf_sql_varchar">,
			    IMAGE = <cfqueryparam value="#LOCAL.imageFile#" cfsqltype="cf_sql_varchar">,
			    POSTEDDATE = <cfqueryparam value="#LOCAL.currentDate#" cfsqltype="cf_sql_timestamp">
			WHERE ID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfquery>
			DELETE FROM POSTCATEGORY
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfloop array="#LOCAL.categoriesArray#" index="catId">
			<cfquery>
				INSERT INTO POSTCATEGORY 
				(
					POSTID, 
					CATEGORYID
				)
				VALUES
				(
					<cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">, 
					<cfqueryparam value="#catId#" cfsqltype="cf_sql_integer">
				)
			</cfquery>
		</cfloop>
		<cfreturn { "status" = "success", "message" = "Post updated successfully." }>
	</cffunction>

	<cffunction name="deletePostByID" returntype="void" access="remote">
		<cfargument name="id" type="integer" required="true">
		<cftransaction action="begin">
			<cftry>
				<cfquery>
					DELETE FROM POSTCATEGORY
					WHERE POSTID = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
				</cfquery>
				<cfquery>
					DELETE FROM LIKES
					WHERE POSTID = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
				</cfquery>
				<cfquery>
					DELETE FROM DISLIKES
					WHERE POSTID = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
				</cfquery>
				<cfquery>
					DELETE FROM COMMENTS
					WHERE POSTID = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
				</cfquery>
				<cfquery>
					DELETE FROM ARCHIVES
					WHERE POSTID = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
				</cfquery>
				<cfquery>
					DELETE FROM POSTS
					WHERE ID = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
				</cfquery>
				<cftransaction action="commit">
			<cfcatch>
				<cftransaction action="rollback">
			</cfcatch>
			</cftry>
		</cftransaction>
	</cffunction>

	<cffunction name="selectedCategories" access="remote" returnformat="json" returntype="any">
		<cfargument name="id" type="integer" required="true">
		<cfquery name="getCategory">
			SELECT CATEGORYID
			FROM POSTCATEGORY
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.id#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfif getCategory.recordCount GT 0>
			<cfset LOCAL.result = []>
			<cfloop query="getCategory">
				<cfset arrayAppend(LOCAL.result, getCategory.CATEGORYID)>
			</cfloop>
		<cfelse>
			<cfset LOCAL.result = ['0']>
		</cfif>
		<cfreturn LOCAL.result>
	</cffunction>

	<cffunction  name="getPostsByCategory" access="remote" returnformat="json" returntype="any">
		<cfset LOCAL.postsArray = []>
		<cfquery name="getPostsByCat">
			SELECT C.CATEGORY, COUNT(*) AS POSTSCOUNT 
			FROM POSTCATEGORY PC 
			INNER JOIN CATEGORIES C ON C.ID = PC.CATEGORYID 
			GROUP BY C.CATEGORY
		</cfquery>
		<cfloop query="getPostsByCat">
			<cfset arrayAppend(LOCAL.postsArray, {
				"category" : getPostsByCat.CATEGORY,
				"count" : getPostsByCat.POSTSCOUNT
			})>
		</cfloop>
		<cfreturn LOCAL.postsArray>
	</cffunction>

	<cffunction  name="getLastDate" returntype="any" access="remote" returnFormat="JSON">
		<cfset LOCAL.lastPost = {}>
		<cfquery name="getLastDate">
			SELECT MAX(POSTEDDATE) AS posteddate 
			FROM POSTS
		</cfquery>
		<cfset LOCAL.lastPost["date"] = getLastDate.posteddate>
		<cfreturn LOCAL.lastPost>
	</cffunction>

	<cffunction  name="removeCommentInAdmin" returntype="any" returnFormat="JSON" access="remote">
		<cfargument  name="commentID" type="integer" required="true">
		<cfquery name="deletecomments">
			DELETE FROM COMMENTS
			WHERE ID = <cfqueryparam value="#ARGUMENTS.commentID#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>

    <!--- 	User side --->
	<cffunction  name="getPostsforCarousel" returntype="any" access="remote">
		<cfquery name="getPost">
			SELECT TOP(10) *
			FROM POSTS
			ORDER BY ID DESC
		</cfquery>
		<cfreturn getPost>
	</cffunction>
	
	<cffunction name="getCategoriesForUser" returntype="any" access="remote" returnFormat="JSON">
		<cfquery name="getCategory">
			SELECT *
			FROM CATEGORIES
		</cfquery>
		<cfset LOCAL.result = []>
		<cfloop query="getCategory">
			<cfset arrayAppend(LOCAL.result, {
				"id" : getCategory.ID,
				"category" : getCategory.CATEGORY,
				"description" : getCategory.DESCRIPTION,
			})>
		</cfloop>
		<cfreturn serializeJSON(LOCAL.result)>
	</cffunction>

	<cffunction name="getPostsForUserView" returntype="any" access="remote" returnFormat="JSON">
		<cfargument name="categoryID" type="numeric" required="false" default="0">
		<cfif ARGUMENTS.categoryID EQ 0>
			<cfquery name="getPost">
				SELECT * 
				FROM POSTS 
				ORDER BY ID DESC
			</cfquery>
			<cfset LOCAL.result = []>
			<cfloop query="getPost">
				<cfquery name="getCategoriesByPostID">
					SELECT C.CATEGORY 
					FROM POSTCATEGORY PC 
					INNER JOIN CATEGORIES C ON C.ID = PC.CATEGORYID 
					WHERE PC.POSTID = <cfqueryparam value="#getPost.ID#" cfsqltype="cf_sql_integer">
				</cfquery>
				<cfset LOCAL.categoryNames = []>
				<cfloop query="getCategoriesByPostID">
					<cfset arrayAppend(LOCAL.categoryNames, getCategoriesByPostID.CATEGORY)>
				</cfloop>
				<cfset categoryList = arrayToList(LOCAL.categoryNames, ", ")>
				<cfset arrayAppend(LOCAL.result, {
					"id"       : getPost.ID,
					"title"    : getPost.TITLE,
					"content"  : getPost.CONTENT,
					"excert"   : getPost.EXCERT,
					"image"    : getPost.IMAGE,
					"date"     : getPost.POSTEDDATE,
					"categories": categoryList
				})>
			</cfloop>
			<cfreturn LOCAL.result>
		<cfelse>
			<cfquery name="userPosts">
				SELECT P.* 
				FROM POSTS P
				INNER JOIN POSTCATEGORY PC ON P.ID = PC.POSTID
				WHERE PC.CATEGORYID = <cfqueryparam value="#ARGUMENTS.categoryID#" cfsqltype="cf_sql_integer">
				ORDER BY P.ID DESC
			</cfquery>
			<cfset LOCAL.posts = []>
			<cfloop query="userPosts">
				<cfquery name="getCategoriesByPostID">
					SELECT C.CATEGORY 
					FROM POSTCATEGORY PC 
					INNER JOIN CATEGORIES C ON C.ID = PC.CATEGORYID 
					WHERE PC.POSTID = <cfqueryparam value="#userPosts.ID#" cfsqltype="cf_sql_integer">
				</cfquery>
				<cfset LOCAL.categoryNames = []>
				<cfloop query="getCategoriesByPostID">
					<cfset arrayAppend(LOCAL.categoryNames, getCategoriesByPostID.CATEGORY)>
				</cfloop>
				<cfset categoryList = arrayToList(LOCAL.categoryNames, ", ")>
				<cfset arrayAppend(LOCAL.posts, {
					"id"        : userPosts.ID,
					"title"     : userPosts.TITLE,
					"content"   : userPosts.CONTENT,
					"excert"    : userPosts.EXCERT,
					"image"     : userPosts.IMAGE,
					"date"      : userPosts.POSTEDDATE,
					"categories": categoryList
				})>
			</cfloop>
			<cfreturn LOCAL.posts>
		</cfif>
	</cffunction>

	<cffunction name="storeLikes" access="remote" returntype="void" returnFormat="JSON">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="postID" type="integer" required="true">
		<cfquery name="insertLikes">
			INSERT INTO LIKES (
				USERID,
				POSTID
			)
			VALUES (
				<cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">,
				<cfqueryparam value="#ARGUMENTS.postID#" cfsqltype="cf_sql_integer">
			)
		</cfquery>
	</cffunction>

	<cffunction name="getUserID" access="public" returntype="query">
		<cfargument  name="userName" type="string" required="true">
		<cfquery name="getUser">
			SELECT * 
			FROM MEMBERS 
			WHERE NAME = <cfqueryparam value="#ARGUMENTS.userName#" cfsqltype="cf_sql_varchar">
		</cfquery>
		<cfreturn getUser>
	</cffunction>

	<cffunction name="getLikes" returntype="any" returnFormat='JSON' access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="postId" type="integer" required="true">
		<cfset LOCAL.likes = {}>
		<cfquery name="getLikedItems">
			SELECT * 
			FROM LIKES 
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.postId#" cfsqltype="cf_sql_integer">
			AND USERID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfif getLikedItems.recordCount GT 0>
			<cfset LOCAL.likes["status"] = "success">
		<cfelse>
			<cfset LOCAL.likes["status"] = "failed">
		</cfif>
		<cfreturn LOCAL.likes>
	</cffunction>

	<cffunction  name="deleteLikesFromPost" returntype="void" returnFormat='JSON' access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="postId" type="integer" required="true">
		<cfquery name="deleteLikes">
			DELETE FROM LIKES 
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.postId#" cfsqltype="cf_sql_integer">
				AND USERID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>

	<cffunction name="storeDisLikes" access="remote" returntype="void" returnFormat="JSON">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="postID" type="integer" required="true">
		<cfquery name="insertLikes">
			INSERT INTO DISLIKES (
				USERID,
				POSTID
			)
			VALUES (
				<cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">,
				<cfqueryparam value="#ARGUMENTS.postID#" cfsqltype="cf_sql_integer">
			)
		</cfquery>
	</cffunction>

	<cffunction name="getDisLikes" returntype="any" returnFormat='JSON' access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="postId" type="integer" required="true">
		<cfset 	LOCAL.dislikes = {}>
		<cfquery name="getDisLikedItems">
			SELECT * 
			FROM DISLIKES 
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.postId#" cfsqltype="cf_sql_integer">
			AND USERID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfif getDisLikedItems.recordCount GT 0>
			<cfset LOCAL.dislikes["status"] = "success">
		<cfelse>
			<cfset LOCAL.dislikes["status"] = "failed">
		</cfif>
		<cfreturn LOCAL.dislikes>
	</cffunction>

	<cffunction name="deleteDisLikesFromPost" returntype="void" returnFormat='JSON' access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="postId" type="integer" required="true">
		<cfquery name="deleteDisLikes">
			DELETE FROM DISLIKES 
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.postId#" cfsqltype="cf_sql_integer">
			AND USERID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>

	<cffunction  name="getReactionsCount" returntype="any" returnFormat="JSON" access="remote">
		<cfargument  name="postID" type="integer" required="true">
		<cfset LOCAL.reactions={}>
		 <cfquery name="getLikesCount">
		 	SELECT * 
			FROM LIKES 
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.postID#" cfsqltype="cf_sql_varchar">
		 </cfquery>
		 <cfquery name="getDislikesCount">
		 	SELECT * 
			FROM DISLIKES 
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.postID#" cfsqltype="cf_sql_varchar">
		 </cfquery>
		 <cfif getLikesCount.recordCount GT 0>
			<cfset LOCAL.reactions["likes"] = getLikesCount.recordCount>
		 <cfelse>
			<cfset LOCAL.reactions["likes"] = 0 >
		 </cfif>
		 <cfif getDislikesCount.recordCount GT 0>
			<cfset LOCAL.reactions["dislikes"] = getDislikesCount.recordCount>
		 <cfelse>
			<cfset LOCAL.reactions["dislikes"] = 0 >
		 </cfif>
		 <cfreturn LOCAL.reactions>
	</cffunction>

	<cffunction name="saveComments" access="remote" returntype="any" returnFormat="json">
		<cfargument name="userID" type="integer" required="true">
		<cfargument name="postID" type="integer" required="true">
		<cfargument name="comment" type="string" required="true">
		<cfset LOCAL.commentStatus = {}>
		<cftry>
			<cfquery name="insertComment" result="res">
				INSERT INTO COMMENTS (
					USERID, 
					POSTID, 
					COMMENTS, 
					COMMENTEDDATE
				)
				VALUES (
					<cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">,
					<cfqueryparam value="#arguments.postID#" cfsqltype="cf_sql_integer">,
					<cfqueryparam value="#arguments.comment#" cfsqltype="cf_sql_varchar">,
					<cfqueryparam value="#dateFormat(now(), 'yyyy-mm-dd')#" cfsqltype="cf_sql_date">
				)
			</cfquery>
			<cfset LOCAL.commentStatus = {
				"status" = "success",
				"commentID" = res.generatedKey
			}>
			<cfcatch>
				<cfset LOCAL.commentStatus = {
					"status" = "error",
					"message" = cfcatch.message
				}>
			</cfcatch>
		</cftry>
		<cfreturn LOCAL.commentStatus>
	</cffunction>

	<cffunction  name="getCommentDetails" returntype="any" returnFormat="JSON" access="remote">
		<cfargument  name="postID" type="integer" required="true">
		<cfset commentData= []>
		<cfquery name="getcomments">
		  SELECT C.*, M.NAME
		  FROM COMMENTS C 
		  INNER JOIN MEMBERS M ON C.USERID = M.Id 
		  WHERE POSTID = <cfqueryparam value="#ARGUMENTS.postID#" cfsqltype="cf_sql_integer">;
		</cfquery>
		<cfif getcomments.recordCount GT 0>
			<cfloop query="getcomments">
				<cfset arrayAppend(commentData, {
					"postID":getcomments.POSTID,
					"userID": getcomments.USERID,
					"username": getcomments.NAME,
					"commentID" : getcomments.ID,
					"comment" : getcomments.COMMENTS,
					"date" : getcomments.COMMENTEDDATE
				})>
			</cfloop>
		<cfelse>
			<cfset arrayAppend(commentData, {"message":"no records found"})>
		</cfif>
		<cfreturn commentData>
	</cffunction>

	<cffunction  name="removeCommentDetails" returntype="any" returnFormat="JSON" access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="commentID" type="integer" required="true">
		<cfquery name="deletecomments">
			DELETE FROM COMMENTS
			WHERE USERID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer"> 
			AND ID = <cfqueryparam value="#ARGUMENTS.commentID#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>

	<cffunction  name="commentsCount" returntype="any" returnFormat="JSON" access="remote">
		<cfargument  name="postID" type="integer" required="true">
		<cfset LOCAL.count = {}>
		<cfquery name="commentCount">
			SELECT * 
			FROM COMMENTS 
			WHERE POSTID = <cfqueryparam value="#ARGUMENTS.postID#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfset LOCAL.count["commentCount"] = commentCount.recordCount>
		<cfreturn LOCAL.count>
	</cffunction>

	<cffunction name="getArchivedPosts" returntype="any" access="remote" returnFormat="JSON">
		<cfargument  name="userID" type="integer" required="true">
		<cfset LOCAL.arr = []>
		<cfquery name="getArchive">
			SELECT P.* , A.ARCHIVE
			FROM POSTS P 
			INNER JOIN ARCHIVES A ON P.ID = A.POSTID
			WHERE A.ARCHIVE = 1 AND 
			  	  USERID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
			ORDER BY P.ID DESC
		</cfquery>
		<cfloop query="getArchive">
			<cfquery name="getCategoriesByPostID">
				SELECT C.CATEGORY 
				FROM POSTCATEGORY PC 
				INNER JOIN CATEGORIES C ON C.ID = PC.CATEGORYID 
				WHERE PC.POSTID = <cfqueryparam value="#getArchive.ID#" cfsqltype="cf_sql_integer">
			</cfquery>
			<cfset categoryNames = []>
			<cfloop query="getCategoriesByPostID">
				<cfset arrayAppend(categoryNames, getCategoriesByPostID.CATEGORY)>
			</cfloop>
			<cfset categoryList = arrayToList(categoryNames, ", ")>
			<cfset arrayAppend(LOCAL.arr, {
				"id"       : getArchive.ID,
				"title"    : getArchive.TITLE,
				"content"  : getArchive.CONTENT,
				"excert"   : getArchive.EXCERT,
				"image"    : getArchive.IMAGE,
				"date"     : getArchive.POSTEDDATE,
				"archive"  : getArchive.ARCHIVE,
				"categories": categoryList
			})>
		</cfloop>
		<cfreturn LOCAL.arr>
	</cffunction>

	<cffunction  name="saveArchives" returntype="any" access="remote" returnFormat="JSON">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="postID" type="integer" required="true">
		<cfquery name="insertArchivedPost">
			INSERT INTO ARCHIVES (
					USERID, 
					POSTID, 
					ARCHIVE
				) 
			VALUES (
				<cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">,
				<cfqueryparam value="#ARGUMENTS.postID#" cfsqltype="cf_sql_integer">,
				<cfqueryparam value="1" cfsqltype="cf_sql_integer">
			)
		</cfquery>
	</cffunction>

	<cffunction  name="removeArchives" returntype="any" access="remote" returnFormat="JSON">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="postID" type="integer" required="true">
		<cfquery name="deleteArchivedPost">
			DELETE FROM ARCHIVES 
			WHERE USERID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
			AND POSTID = <cfqueryparam value="#ARGUMENTS.postID#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>

	<cffunction name="editComments" returntype="any" returnFormat="json" access="remote">
		<cfargument name="commentID" type="integer" required="true">
		<cfargument name="comment" type="string" required="true">
		<cfset LOCAL.result = {}>
		<cfset LOCAL.date = dateFormat(now(), "yyyy-mm-dd")>
		<cftry>
			<cfquery name="updateComment">
				UPDATE COMMENTS
				SET COMMENTS = <cfqueryparam value="#ARGUMENTS.comment#" cfsqltype="cf_sql_varchar">,
					COMMENTEDDATE = <cfqueryparam value="#LOCAL.date#" cfsqltype="cf_sql_date">
				WHERE ID = <cfqueryparam value="#ARGUMENTS.commentID#" cfsqltype="cf_sql_integer">
			</cfquery>
			<cfset LOCAL.result = { "status" = "success" }>
			<cfcatch>
				<cfset LOCAL.result = { "status" = "error", "message" = cfcatch.message }>
			</cfcatch>
		</cftry>
		<cfreturn LOCAL.result>
	</cffunction>

	<cffunction  name="deleteUser" returntype="any" returnFormat="json" access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfquery name="deleteUserById">
			UPDATE MEMBERS
			SET SOFTDELETE = 0
			WHERE ID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_varchar">
		</cfquery>
	</cffunction>

	<cffunction  name="addImage" returntype="any" returnFormat="json" access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfargument  name="image" type="string" required="true">
		<cfquery name="deletepic">
			UPDATE MEMBERS 
			SET IMAGEFILE = '' 
			WHERE ID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfquery name="uploadUserPhoto">
			UPDATE MEMBERS 
			SET IMAGEFILE = <cfqueryparam value="#ARGUMENTS.image#" cfsqltype="cf_sql_varchar">
			WHERE ID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>

	<cffunction  name="getUserImage" returntype="any" returnFormat="json" access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfset LOCAL.arr1= []>
		<cfquery name="getUserPhoto">
			SELECT IMAGEFILE FROM MEMBERS
			WHERE ID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfset arrayAppend(LOCAL.arr1, {
			"image" : getUserPhoto.imagefile 
		})>
		<cfreturn LOCAL.arr1>
	</cffunction>

	<cffunction  name="removeImage" returntype="any" returnFormat="json" access="remote">
		<cfargument  name="userID" type="integer" required="true">
		<cfquery name="deletepic">
			UPDATE MEMBERS 
			SET IMAGEFILE = '' 
			WHERE ID = <cfqueryparam value="#ARGUMENTS.userID#" cfsqltype="cf_sql_integer">
		</cfquery>
	</cffunction>
</cfcomponent>