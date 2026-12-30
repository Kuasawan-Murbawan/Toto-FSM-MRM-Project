<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<div class="container py-4">

  <!--- Header --->
  <div class="d-flex justify-content-between align-items-center mb-4">
    <div>
      <h4 class="mb-0">Customer &amp; Dispatch</h4>
    </div>
    <span class="badge badge-primary px-2 py-1">
      <cfoutput>#encodeForHTML(session.roleName)#</cfoutput>
    </span>
  </div>

  <!--- Action Cards --->
  <div class="row">

    <!--- 1. CREATE/ASSIGN JOB --->
    <cfif application.rbac.hasPermission(application.PERM.ASSIGN_JOB)>
      <div class="col-md-6 mb-3">
        <div class="card h-100 shadow-sm">
          <div class="card-body d-flex flex-column">
            <h5 class="card-title mb-1">Create a New Job</h5>
            <p class="card-text text-muted small mb-3">Log a new ticket and assign it to a client lift and technician.</p>
            <a href="index.cfm?fusebox=job&fuseaction=dsp_job_form" class="btn btn-primary btn-sm mt-auto align-self-start">
              + Create Job
            </a>
          </div>
        </div>
      </div>
    </cfif>

    <!--- 2. SHOW ALL JOBS --->
    <cfif application.rbac.hasPermission(application.PERM.ASSIGN_JOB)>
      <div class="col-md-6 mb-3">
        <div class="card h-100 shadow-sm">
          <div class="card-body d-flex flex-column">
            <h5 class="card-title mb-1">Show All Jobs</h5>
            <p class="card-text text-muted small mb-3">View, track, and open details for all active and past job tickets.</p>
            <a href="index.cfm?fusebox=job&fuseaction=dsp_job_list" class="btn btn-outline-primary btn-sm mt-auto align-self-start">
              View Jobs
            </a>
          </div>
        </div>
      </div>
    </cfif>

    <!--- 3. MANAGE CLIENTS & ASSETS --->
    <cfif application.rbac.hasPermission(application.PERM.MANAGE_ASSET)>
      <div class="col-md-6 mb-3">
        <div class="card h-100 shadow-sm">
          <div class="card-body d-flex flex-column">
            <h5 class="card-title mb-1">Manage Clients</h5>
            <p class="card-text text-muted small mb-3">Maintain client accounts, contact details, and registered lifts.</p>
            <a href="index.cfm?fusebox=cli&fuseaction=dsp_list" class="btn btn-outline-secondary btn-sm mt-auto align-self-start">
              Manage Clients
            </a>
          </div>
        </div>
      </div>
    </cfif>

    <!--- 4. REVIEW DOCUMENTS --->
    <cfif application.rbac.hasPermission(application.PERM.REVIEW_JOB)>
      <div class="col-md-6 mb-3">
        <div class="card h-100 shadow-sm">
          <div class="card-body d-flex flex-column">
            <h5 class="card-title mb-1">Review Documents</h5>
            <p class="card-text text-muted small mb-3">Review submitted job reports and service documentation.</p>
            <a href="index.cfm?fusebox=job&fuseaction=dsp_list" class="btn btn-outline-info btn-sm mt-auto align-self-start">
              Review Documents
            </a>
          </div>
        </div>
      </div>
    </cfif>

  </div>

</div>