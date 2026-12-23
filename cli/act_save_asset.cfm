<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfset res = {code=-1, message="Failed to add new asset"}>

<cfparam name="attributes.clientID" default="">
<cfparam name="attributes.buildingBlock" default="">
<cfparam name="attributes.clientCode" default="">

<cfset buildingBlock  = trim(attributes.buildingBlock)>
<cfset liftLabel      = trim(attributes.liftLabel)>
<cfset clientCode     = trim(attributes.clientCode)>
<cfset fusebox        = trim(attributes.fusebox)>
<cfset fuseaction     = trim(attributes.fuseaction)>

<cfif val(attributes.clientID) GT 0 AND (len(buildingBlock) AND len(liftLabel))>
    <cfstoredproc procedure="dbo.sspASTLiftInsert">
        <cfprocparam type="in"  dbVarName="@ai_clientid"          value="#val(attributes.clientID)#"    cfsqltype="CF_SQL_INTEGER">
        <cfprocparam type="in"  dbVarName="@ava_buildingblock"    value="#buildingBlock#" cfsqltype="CF_SQL_NVARCHAR">
        <cfprocparam type="in"  dbVarName="@ava_liftlabel"        value="#liftLabel#"     cfsqltype="CF_SQL_NVARCHAR">
        <cfprocparam type="in"  dbVarName="@abt_active"           value="#val(attributes.btActive)#" cfsqltype="CF_SQL_NVARCHAR">
        <cfprocparam type="in"  dbVarName="@ava_clientcode"       value="#clientCode#"     cfsqltype="CF_SQL_NVARCHAR">

        <cfprocparam type="in"  dbVarName="@ai_userid"            value="#val(session.userid)#"     cfsqltype="CF_SQL_NVARCHAR">
        <cfprocparam type="in"  dbVarName="@ava_fusebox"          value="#fusebox#"   cfsqltype="CF_SQL_NVARCHAR">
        <cfprocparam type="in"  dbVarName="@ava_fuseaction"       value="#fuseaction#"   cfsqltype="CF_SQL_NVARCHAR">

        <cfprocparam type="out" dbVarName="@ai_status"            variable="resultStatus" cfsqltype="CF_SQL_NVARCHAR">
        <cfprocparam type="out" dbVarName="@ava_message"          variable="resultMessage"  cfsqltype="CF_SQL_NVARCHAR">
    </cfstoredproc>

    <cfset res = {code=val(resultStatus), message=resultMessage}>
</cfif>


<cfset caller.result = res>


