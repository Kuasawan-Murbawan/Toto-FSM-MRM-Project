<cfinclude template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfset sessionRotate()>
<cfset structClear(session)>
<cfset session.isLoggedIn = false>
      