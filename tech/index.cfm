<cfif NOT structKeyExists(attributes, "fuseaction") OR NOT len(trim(attributes.fuseaction))>
  <cfset attributes.fuseaction = "dsp_tech_jobs">
</cfif>

<cfswitch expression="#lCase(trim(attributes.fuseaction))#">

  <cfcase value="dsp_tech_jobs">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_tech_jobs.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

</cfswitch>