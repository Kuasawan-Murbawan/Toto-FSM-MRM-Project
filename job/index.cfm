
<cfif NOT structKeyExists(attributes, "fuseaction") OR NOT len(trim(attributes.fuseaction))>
  <cfset attributes.fuseaction = "dsp_list">
</cfif>

<cfswitch  expression="#lCase(trim(attributes.fuseaction))#">

  <cfcase value="dsp_job_list">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_job_list.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_job_form">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_job_form.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_job_details">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_job_details.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_assign_tech">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_assign_tech.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="act_save_job">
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
    <cfinvoke
      component="job.index"
      method="act_assign_Tech"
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

</cfswitch>