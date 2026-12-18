<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

  <div class="d-flex justify-content-between align-items-center mb-3">
  <h4 class="mb-0">Developer Control Panel</h4>
  <span class="badge badge-dark"><cfoutput>#encodeForHTML(session.roleName)# (Mask: #session.permMask#)</cfoutput></span>
</div>

<cfif application.rbac.hasPermission(application.PERM.MANAGE_SYS)>
  <a href="index.cfm?fusebox=dev&fuseaction=dsp_users">Manage Users</a>
</cfif>

<br/>

<cfif application.rbac.hasPermission(application.PERM.VIEW_AUDIT)>
  <a href="index.cfm?fusebox=dev&fuseaction=dsp_audit">View Audit Logs</a>
</cfif>

<br/>

<cfif application.rbac.hasPermission(application.PERM.ASSIGN_JOB)>
  <a href="index.cfm?fusebox=job&fuseaction=dsp_list">View Jobs</a>
</cfif>