<cfset COOKIE.logout = 1>
<cfset structClear(session)>
<cflocation url="../SignIn/index.cfm" addtoken="false">