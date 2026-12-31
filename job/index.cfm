
<!--- RBAC --->
<cfset roleCode = uCase(trim(session.roleCode ? : ""))>

<cfif NOT structKeyExists(attributes, "fuseaction") OR NOT len(trim(attributes.fuseaction))>
  <cfif roleCode EQ "TECH">
    <cfset attributes.fuseaction = "dsp_my_jobs">
  <cfelse>
    <cfset attributes.fuseaction = "dsp_job_list">
  </cfif>
</cfif>

<!--- Admin privileges --->
<cfset canAssign = application.rbac.hasPermission(application.PERM.ASSIGN_JOB)>
<cfset canReview = application.rbac.hasPermission(application.PERM.REVIEW_JOB)>
<cfset canViewAllJobs = canAssign OR canReview> 

<!--- Tech privileges --->
<cfset canField = application.rbac.hasPermission(application.PERM.FIELD_WORK)>


<cfswitch  expression="#lCase(trim(attributes.fuseaction))#">

  <cfcase value="dsp_job_list">
    <!--- Prevent technician directly access all jobs --->
    <cfif NOT canViewAllJobs>
      <cfset session.errorMsg = "Showing your assigned job only">
      <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
    </cfif>

    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_job_list.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_job_form">

    <cfif NOT canAssign>
      <cfset session.errorMsg = "Only Admin can acess this page">
      <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
    </cfif>

    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_job_form.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_job_details">
    <!--- ADM & TECH can access, but need to have separate form for tech --->
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_job_details.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_assign_tech">

    <cfif NOT canAssign>
      <cfset session.errorMsg = "Only Admin can acess this page">
      <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
    </cfif>

    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_assign_tech.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_my_jobs">

    <!--- avoid admin --->
    <cfif canViewAllJobs>
        <cfset session.errorMsg = "Displaying all jobs">
        <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_list">
    </cfif>

    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_my_jobs.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_job_field_form">
    <cfif NOT canField>
      <cfset session.errorMsg = "Only technician can acess the page">
      <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_list" addtoken="false">
   
    </cfif>
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_job_field_form.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="act_save_job">

    <cfif NOT canAssign>
      <cfset session.errorMsg = "Only Admin can acess this page">
      <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
    </cfif>

    <cfinvoke
        component="job.index"
        method="act_save_job"
        argumentcollection="#attributes#"
        returnvariable="stSaveResult"
    >

    <cfif stSaveResult.code EQ 0>
        <cfset session.flashMsg = stSaveResult.message>
        <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_list" addtoken="false">
    <cfelse>
        <cfset session.errorMsg = stSaveResult.message>
        <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_form" addtoken="false">
    </cfif>
  </cfcase>

  <cfcase value="act_assign_tech">

    <cfif NOT canAssign>
      <cfset session.errorMsg = "Only Admin can acess this page">
      <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
    </cfif>

    <cfinvoke
      component="job.index"
      method="act_assign_tech"
      argumentcollection="#attributes#"
      returnvariable="stSaveResult"
    >

    <cfset jobID = val(stSaveResult.jobID ?: attributes.jobID ?: 0)>

    <cfif stSaveResult.code EQ 0>
        <cfset session.flashMsg = stSaveResult.message>
        <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_details&jobID=#jobID#" addtoken="false">
    <cfelse>
        <cfset session.errorMsg = stSaveResult.message>
        <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_details&jobID=#jobID#" addtoken="false">
    </cfif>
  </cfcase>

  <cfcase value="act_checkin_job">
    <cfif NOT application.rbac.hasPermission(application.PERM.FIELD_WORK)>
      <cfset session.errorMsg = "You do not have permission to check in to jobs.">
      <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
    </cfif>

    <cfinclude template="act_checkin_job.cfm">
  </cfcase>

  <cfdefaultcase>
    <cfset session.errorMsg = "Cant find the page you are looking for">
    <cfif canViewAllJobs>
      <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_list" addtoken="false">
      <cfelse>
        <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
    </cfif>

  </cfdefaultcase>

</cfswitch>