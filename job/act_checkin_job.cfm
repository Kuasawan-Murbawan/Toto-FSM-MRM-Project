<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfparam name="attributes.jobID" default="0">

<cfset userID = val(session.userID)>
<cfset jobID = val(attributes.jobID)>
<cfset canFieldWork = application.RBAC.hasPermission(application.PERM.FIELD_WORK)>

<cfif userID LTE 0>
  <cfset session.errorMsg = "Invalid user session. Please log in again.">
  <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
</cfif>

<cfif jobID LTE 0>
  <cfset session.errorMsg = "Invalid job ID.">
  <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
</cfif>

<cfset resultStatus  = -1>
<cfset resultMessage = "">

<cftry>
  <cfstoredproc procedure="dbo.sspJOBCheckIN">
    <cfprocparam type="in"  dbVarName="@ai_jobid"    value="#jobID#"  cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="in"  dbVarName="@ai_userid"   value="#userID#" cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="out" dbVarName="@ai_status"   variable="resultStatus"  cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="out" dbVarName="@ava_message" variable="resultMessage" cfsqltype="CF_SQL_NVARCHAR">
  </cfstoredproc>

  <cfcatch type="any">
    <cfset resultStatus  = -99>
    <cfset resultMessage = "Database error during check-in: " & cfcatch.message>
  </cfcatch>
</cftry>

<cfif val(resultStatus) EQ 0>
  <cfset session.flashMsg = len(trim(resultMessage)) ? resultMessage : "Successfully checked in!">
  <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_field_form&jobID=#jobID#" addtoken="false">
<cfelse>
  <cfset session.errorMsg = len(trim(resultMessage)) ? resultMessage : "Unable to check in to this job.">
  <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_details&jobID=#jobID#" addtoken="false">
</cfif>