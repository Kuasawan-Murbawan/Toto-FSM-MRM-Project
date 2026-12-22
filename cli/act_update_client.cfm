<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

  <cfparam name="attributes.clientCode" default="">
  <cfparam name="attributes.clientID" default="">
  <cfparam name="attributes.clientName" default="">
  <cfparam name="attributes.clientAddress" default="">
  <cfparam name="attributes.contactName" default="">
  <cfparam name="attributes.contactPhone" default="">
  <cfparam name="attributes.btActive" default="">

  <cfset res = { code=-1, message="Client is failed to update"}>

  <cfset attributes.clientCode    = trim(attributes.clientCode)>
  <cfset attributes.clientName    = trim(attributes.clientName)>
  <cfset attributes.clientAddress = trim(attributes.clientAddress)>
  <cfset attributes.contactName   = trim(attributes.contactName)>
  <cfset attributes.contactPhone  = trim(attributes.contactPhone)>
  <cfset attributes.fusebox       = trim(attributes.fusebox)>
  <cfset attributes.fuseaction    = trim(attributes.fuseaction)>
  <cfset attributes.btActive      = trim(attributes.btActive)>
  <cfset cleanedUserID            = trim(session.userID)>

  <cfset resultStatus = "">
  <cfset resultMessage = "">

  <cfif attributes.btActive EQ ''>
    <cfset attributes.btActive = 0>
  </cfif>

  <cfif len(attributes.clientName)>

  <!--- Call insert client SP --->
  <cfstoredproc procedure="sspCLIUpdate" result="spResult">
    <cfprocparam type="in"  dbVarName="@ai_clientid"      value="#attributes.clientID#"      cfsqltype="CF_SQL_INTEGER"> 
    <cfprocparam type="in"  dbVarName="@ava_clientcode"   value="#attributes.clientCode#"    cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in"  dbVarName="@ava_clientname"   value="#attributes.clientName#"    cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in"  dbVarName="@ava_address"      value="#attributes.clientAddress#" cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in"  dbVarName="@ava_contactname"  value="#attributes.contactName#"   cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in"  dbVarName="@ava_contactphone" value="#attributes.contactPhone#"  cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in"  dbVarName="@abt_active"       value="#attributes.btActive#"      cfsqltype="CF_SQL_BIT">

    <cfprocparam type="in"  dbVarName="@ava_fusebox"      value="#attributes.fusebox#"       cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in"  dbVarName="@ava_fuseaction"   value="#attributes.fuseaction#"    cfsqltype="CF_SQL_NVARCHAR">
    <cfprocparam type="in"  dbVarName="@ai_userid"        value="#cleanedUserID#"           cfsqltype="CF_SQL_INTEGER" >
    
    <cfprocparam type="out"  dbVarName="@ai_status"       variable="resultStatus"   cfsqltype="CF_SQL_INTEGER">
    <cfprocparam type="out"  dbVarName="@ava_message"     variable="resultMessage"  cfsqltype="CF_SQL_NVARCHAR">
  </cfstoredproc>

  <cfset res = {code= val(resultStatus), message=resultMessage}>
</cfif>

<cfset caller.result = res>