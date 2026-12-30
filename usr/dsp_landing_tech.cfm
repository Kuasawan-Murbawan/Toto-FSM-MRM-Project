<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">My Field Assignments</h4>
    <span class="badge badge-success"><cfoutput>#encodeForHTML(session.roleName)#</cfoutput></span>
</div>

<div class="card shadow-sm mb-3">
    <div class="card-body">
        <p class="mb-2">
            Welcome, <strong><cfoutput>#encodeForHTML(session.fullName)#</cfoutput></strong>.
            Your assigned lift fault jobs will appear here for on-site Check-In and evidence upload.
        </p>
        <cfif application.rbac.hasPermission(application.PERM.FIELD_WORK)>
            <a href="index.cfm?fusebox=tech&fuseaction=dsp_tech_jobs" class="btn btn-success btn-block">
                View All My Assigned Jobs
            </a>
        </cfif>
    </div>
</div>