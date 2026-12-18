<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ToTo Portal</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css">
</head>

<body>
  <nav class="navbar navbar-expand-lg navbar-dark bg-dark mb-4">
    <div class="container">
      <a class="navbar-brand" href="index.cfm?fusebox=usr&fuseaction=dsp_landing">
        Toto Portal
      </a>

      <cfif structKeyExists(session, "isLoggedIn") AND session.isLoggedIn>
        <button class="navbar-toggler" type="button" data-toggle="collapse" data-target="#totoNavbar"
                aria-controls="totoNavbar" aria-expanded="false" aria-label="Toggle navigation">
          <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="totoNavbar">
          <ul class="navbar-nav mr-auto">
            <li class="nav-item">
              <a class="nav-link" href="index.cfm?fusebox=usr&fuseaction=dsp_landing">Dashboard</a>
            </li>

            <cfif application.rbac.hasPermission(application.PERM.MANAGE_ASSET)>
              <li class="nav-item">
                <a class="nav-link" href="index.cfm?fusebox=cli&fuseaction=dsp_list">Clients &amp; Lifts</a>
              </li>
            </cfif>

            <cfif application.rbac.hasPermission(application.PERM.ASSIGN_JOB)>
              <li class="nav-item">
                <a class="nav-link" href="index.cfm?fusebox=job&fuseaction=dsp_list">All Jobs</a>
              </li>
            <cfelseif application.rbac.hasPermission(application.PERM.FIELD_WORK)>
              <li class="nav-item">
                <a class="nav-link" href="index.cfm?fusebox=job&fuseaction=dsp_my_jobs">My Jobs</a>
              </li>
            </cfif>

            <cfif application.rbac.hasPermission(application.PERM.MANAGE_SYS)>
              <li class="nav-item">
                <a class="nav-link" href="index.cfm?fusebox=dev&fuseaction=dsp_users">System</a>
              </li>
            </cfif>
          </ul>

          <div class="ml-auto d-flex align-items-center text-white">
            <span class="mr-3">
              <cfoutput>
                #encodeForHTML(session.fullName)# (#encodeForHTML(session.roleCode)#)
              </cfoutput>
            </span>
            <a class="btn btn-outline-light btn-sm" href="index.cfm?fusebox=sec&fuseaction=act_logout">Logout</a>
          </div>
        </div>
      </cfif>
    </div>
  </nav>

  <div class="container">