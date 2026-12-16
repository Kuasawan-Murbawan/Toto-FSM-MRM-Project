
<cfparam name="attributes.fuseaction" default="">

<cfswitch expression="#lCase(trim(attributes.fuseaction))#">
    <cfcase value="dsp_landing">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_landing.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfdefaultcase>
    <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
  </cfdefaultcase>


</cfswitch>