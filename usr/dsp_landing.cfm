<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<!--- flash error/success messages --->
<cfif structKeyExists(session, "errorMsg") AND len(trim(session.errorMsg))>
    <div class="alert alert-danger">
        <cfoutput>#encodeForHTML(session.errorMsg)#</cfoutput>
    </div>
    <cfset structDelete(session, "errorMsg")>
</cfif>

<!--- CONTROL PAGES TO BE CREATED USING session roleCode --->
<cfswitch expression="#uCase(trim(session.roleCode))#">
    <cfcase value="DEV">
        <cfinclude template="dsp_landing_dev.cfm">
    </cfcase>
    <cfcase value="ADM">
        <cfinclude template="dsp_landing_adm.cfm">
    </cfcase>
    <cfcase value="TECH">
        <cfinclude template="dsp_landing_tech.cfm">
    </cfcase>

    <cfdefaultcase>
        <div class="alert alert-warning">
            Your account does not have a valid role assigned.
            Pleaso contact system administrator.
        </div>
    </cfdefaultcase>
</cfswitch>