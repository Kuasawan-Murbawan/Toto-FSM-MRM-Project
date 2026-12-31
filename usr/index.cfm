
<cfparam name="attributes.fuseaction" default="dsp_landing">

<cfif NOT structKeyExists(attributes, "fuseaction") OR NOT len(trim(attributes.fuseaction))>
  <cfset attributes.fuseaction = "dsp_landing">
</cfif>

<cfswitch expression="#lCase(trim(attributes.fuseaction))#">
    <cfcase value="dsp_landing">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_landing.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfdefaultcase>
    <cflocation url="index.cfm?fusebox=usr&fuseaction=dsp_landing" addtoken="false">
  </cfdefaultcase>


</cfswitch>