<cfcomponent output="false">
  <cfset this.name = "TotoApp_v1">
  <cfset this.applicationTimeout = createTimeSpan(0, 2, 0, 0)>
  <cfset this.sessionManagement = true>
  <cfset this.sessionTimeout = createTimeSpan(0, 0, 30, 0)>
  <cfset this.datasource = "TotoDSN_v1">

  <!--- Trigger the first time user access the system --->
  <cffunction name="onSessionStart" returntype="void" output="false">
    <cfset session.isLoggedIn = false>
    <cfset session.userID = 0>
    <cfset session.roleID = 0>
    <cfset session.roleCode = "">
    <cfset session.roleName = "">
    <cfset session.contactMask = 0>
    <cfset session.permMask = 0>
    <cfset session.fullName = "">
  </cffunction>

  <!--- every http request will go here first, so make sure the function is lightweight --->
  <cffunction name="onRequestStart" returntype="boolean" output="false">
    <cfargument name="targetPage" type="string" required="true">

    <cfparam name="session.isLoggedIn" default="false">
    <cfset var reqFuseBox = lCase(trim(url.fusebox ? : form.fusebox ?: "sec"))>

    <!--- If user trying to directly access the protected url using fusebox=usr, fuseaction=dsp_landing --->
    <cfif NOT session.isLoggedIn AND reqFuseBox NEQ "sec">
      <cfset session.errorMsg = "Please log in to continue">
      <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
      <cfreturn false>
    </cfif>

    <cfreturn true>
  </cffunction>
</cfcomponent>