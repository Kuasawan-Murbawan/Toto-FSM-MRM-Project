<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfparam name="attributes.assignedTechID" default="0">
<cfparam name="attributes.jobID" default="0">

<cfset attributes.jobID = val(attributes.jobID)>
<cfset session.userID = val(session.userID)>
<cfset attributes.assignedTechID = val(attributes.assignedTechID)>

<cfset spResult = {code=-1, message="", jobID=attributes.jobID}>

<cfstoredproc procedure="sspJOBAssign">
  <cfprocparam type="in" dbVarName="@ai_jobid"        value="#attributes.jobID#"          cfsqltype="CF_SQL_INTEGER">
  <cfprocparam type="in" dbVarName="@ai_assigntechid" value="#attributes.assignedTechID#" cfsqltype="CF_SQL_INTEGER">
  <cfprocparam type="in" dbVarName="@ai_userid"       value="#session.userid#"            cfsqltype="CF_SQL_INTEGER">

  <cfprocparam type="out" dbVarName="@ai_status"  variable="statusCode" cfsqltype="CF_SQL_INTEGER">
  <cfprocparam type="out" dbVarName="@ava_message" variable="statusMessage" cfsqltype="CF_SQL_NVARCHAR">
</cfstoredproc>

<cfset spResult = {code=statusCode, message=statusMessage, jobID=attributes.jobID}>
<cfset caller.result = spResult>

