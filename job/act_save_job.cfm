<cfmodule template="../CustomTags/disable_direct.cfm">
  
<cfparam name="attributes.clientID"       default="0">
<cfparam name="attributes.liftID"         default="0">
<cfparam name="attributes.assignedtechid" default="0">
<cfparam name="attributes.priority"       default="0">
<cfparam name="attributes.jobtype"        default="">
<cfparam name="attributes.reportedfault"  default="">
<cfparam name="attributes.callername"     default="">
<cfparam name="attributes.callerphone"    default="">
<cfparam name="session.userid"            default="0">

<cfset res = {code=-1, message="Failed to create job"}>

<cfset attributes.jobtype         = trim(attributes.jobtype)>
<cfset attributes.reportedfault   = trim(attributes.reportedfault)>
<cfset attributes.callername      = trim(attributes.callername)>
<cfset attributes.callerphone     = trim(attributes.callerphone)>
<cfset cleanedUserID              = trim(session.userID)>

<cfset resultStatus = 1>
<cfset resultMessage = "">
<cfset newJobNo = "">

<cfset technicianID = val(attributes.assignedtechid)>

<cfif val(attributes.clientID) GT 0 AND val(attributes.liftID) GT 0>
  <cfstoredproc procedure="sspJOBInsert" result="spResult">
    <cfprocparam type="in" dbVarName="@ai_clientid"       value="#attributes.clientID#"       cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="in" dbVarName="@ai_liftid"         value="#attributes.liftID#"         cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="in" dbVarName="@ai_createdby"      value="#cleanedUserID#"            cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="in" dbVarName="@ai_assignedtechid" value="#technicianID#" cfsqltype="CF_SQL_INTEGER" null="#technicianID LTE 0#"> // this will send null
    <cfprocparam type="in" dbVarName="@asi_priority"      value="#attributes.priority#"       cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="in" dbVarName="@ava_jobtype"       value="#attributes.jobtype#"        cfsqltype="CF_SQL_VARCHAR">
    <cfprocparam type="in" dbVarName="@ava_reportedfault" value="#attributes.reportedfault#"  cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in" dbVarName="@ava_callername"    value="#attributes.callername#"     cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in" dbVarName="@ava_callerphone"   value="#attributes.callerphone#"    cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in" dbVarName="@ai_adminuserid"    value="#cleanedUserID#"             cfsqltype="CF_SQL_INTEGER">
  
    <cfprocparam type="out" dbVarName="@ava_newjobno" variable="newJobNo"       cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="out" dbVarName="@ai_status"    variable="resultStatus"   cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="out" dbVarName="@ava_message"  variable="resultMessage"  cfsqltype="CF_SQL_NVARCHAR">
  </cfstoredproc>

  <cfset res = {code= val(resultStatus), message=resultMessage}>
</cfif>

<cfset caller.result = res>
