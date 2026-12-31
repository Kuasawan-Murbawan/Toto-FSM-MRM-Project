<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfif structKeyExists(session, "flashMsg") AND len(trim(session.flashMsg))>
  <div class="alert alert-success"><cfoutput>#encodeForHTML(session.flashMsg)#</cfoutput></div>
  <cfset structDelete(session, "flashMsg")>
</cfif>
<cfif structKeyExists(session, "errorMsg") AND len(trim(session.errorMsg))>
  <div class="alert alert-danger"><cfoutput>#encodeForHTML(session.errorMsg)#</cfoutput></div>
  <cfset structDelete(session, "errorMsg")>
</cfif>

myjobs