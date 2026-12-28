<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">Customer Relations &amp; Dispatch Dashboard</h4>
    <span class="badge badge-primary"><cfoutput>#encodeForHTML(session.roleName)#</cfoutput></span>
</div>

<!--- 1. CREATE/ASSIGN JOB --->
<cfif application.rbac.hasPermission(application.PERM.ASSIGN_JOB)>
  <a href="index.cfm?fusebox=job&fuseaction=dsp_job_form">Create a New Job</a>
</cfif>

</br>

<!--- 2. SHOW ALL JOBS --->
<cfif application.rbac.hasPermission(application.PERM.ASSIGN_JOB)>
  <a href="index.cfm?fusebox=job&fuseaction=dsp_job_list">Show All Jobs</a>
</cfif>


<br/>

<!--- 3. MANAGE CLIENTS & ASSETS --->
<cfif application.rbac.hasPermission(application.PERM.MANAGE_ASSET)>
  <a href="index.cfm?fusebox=cli&fuseaction=dsp_list">Manage Clients</a>
</cfif>

<br/>

<!--- 4. REVIEW DOCUMENTS --->
<cfif application.rbac.hasPermission(application.PERM.REVIEW_JOB)>
  <a href="index.cfm?fusebox=job&fuseaction=dsp_list">Review Documents</a>
</cfif>
