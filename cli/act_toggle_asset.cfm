<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfset clientID = val(attributes.clientID ?: 0)>
<cfset liftID   = val(attributes.liftID ?: 0)>
<cfset nextAct  = (structKeyExists(attributes, "nextActive") AND val(attributes.nextActive) EQ 1) ? 1 : 0>
<cfset userID   = val(session.userID ?: 0)>

<cfif clientID LTE 0 OR liftID LTE 0>
    <cfset caller.result = { code = -2, message = "Invalid lift or client ID.", clientID = clientID }>
    <cfexit>
</cfif>

<cfstoredproc procedure="dbo.sspASTLiftUpdate">
    <cfprocparam type="in"  dbvarname="@ai_liftid"      value="#liftID#"   cfsqltype="cf_sql_integer">
    <cfprocparam type="in"  dbvarname="@ai_clientid"    value="#clientID#" cfsqltype="cf_sql_integer">
    <!--- <cfprocparam type="in"  dbvarname="@abt_active"     value="#nextAct#"  cfsqltype="cf_sql_bit"> --->
    <cfprocparam type="in"  dbvarname="@ai_userid"      value="#userID#"   cfsqltype="cf_sql_integer">
    <cfprocparam type="in"  dbvarname="@ava_fusebox"   value="cli"        cfsqltype="cf_sql_nvarchar">
    <cfprocparam type="in"  dbvarname="@ava_fuseaction" value="act_toggle_asset" cfsqltype="cf_sql_nvarchar">
    <cfprocparam type="out" dbvarname="@ai_status"     variable="spStatus" cfsqltype="cf_sql_integer">
    <cfprocparam type="out" dbvarname="@ava_message"   variable="spMsg"    cfsqltype="cf_sql_nvarchar">
</cfstoredproc>

<cfset caller.result = { code = val(spStatus), message = spMsg, clientID = clientID }>