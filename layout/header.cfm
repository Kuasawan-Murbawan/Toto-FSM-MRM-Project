<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=devide-width, initial-scale=1">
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
          <div class="ml-auto d-flex align-items-center text-white">
            <span class="mr-3">
              <cfoutput>
                #encodeForHTML(session.fullName)# ([#encodeForHTML(session.roleCode)#])
              </cfoutput>
            </span>
            <a class="btn btn-outline-light btn-sm" href="index.cfm?fusebox=sec&fuseaction=act_logout">Logout</a>
          </div>
      </cfif>
    </div>
  </nav>

  <div class="container">
