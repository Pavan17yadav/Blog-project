<cfcomponent>
    <cfset this.name = "MyBlogApp">
    <cfset this.sessionManagement = "true">
    <cfset this.applicationTimeout = "#createTimespan(0, 1, 0, 0)#">
    <cfset this.sessionTimeout = "#createTimespan(0, 0, 30, 0)#">
    <cfset this.datasource="exercise_pavanKumar">

    <cffunction name="customLog" returntype="void" access="public">
        <cfargument  name="info" type="string" required="true">
        <cfset data = "#ARGUMENTS.info#">
        <cfset files = expandPath("../Log/customLog.log")>
        <cfif NOT fileExists(files)>
            <cfset customLog("Log file does not exist. Creating file...")>
        </cfif>
        <cffile action="append" file="#files#" output="#data#">
    </cffunction>

    <cffunction name="onApplicationStart" returntype="void" access="public">
        <cfset applicationStart = "Application started at #now()#">
        <cfset customLog(applicationStart)>
    </cffunction>

    <cffunction name="onSessionStart" returntype="void" access="public">
        <cfset sessionStart = "Session started at #now()#">
        <cfset customLog(sessionStart)>
    </cffunction>

    <cffunction name="onRequestStart" returntype="void" access="public">
        <cfset requestStart = "Request started at #now()#">
        <cfset customLog(requestStart)>
    </cffunction>

    <cffunction name="onError" returntype="void" access="public">
        <cfargument name="exception" type="any" required="true">
        <cfargument name="eventname" type="string" required="true">
        <cfset errorMessage = "Error occurred at #ARGUMENTS.eventname# || #ARGUMENTS.exception.message#">
        <cfset customLog(errorMessage)>
    </cffunction>

    <cffunction name="onRequestEnd" returntype="void" access="public">
        <cfset requestEnd= "Request ended at #now()#">
        <cfset customLog(requestEnd)>
    </cffunction>

    <cffunction name="onSessionEnd" returntype="void" access="public">
        <cfset sessionEnd = "Session ended at #now()#">
        <cfset customLog(sessionEnd)>
    </cffunction>

    <cffunction name="onApplicationEnd" returntype="void" access="public">
        <cfset applicationEnd = "Application ended at #now()#">
        <cfset customLog(applicationEnd)>
    </cffunction>
</cfcomponent>