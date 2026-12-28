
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

</cfswitch>