<cfparam name="attributes.fuseaction" default="dsp_login">

<!--- Handle "" is still considered as having values so cfparam will not overwrite --->
<cfif NOT len(trim(attributes.fuseaction))>
  <cfset attributes.fuseaction = "dsp_login">
</cfif>

<cfswitch expression="#lCase(trim(attributes.fuseaction))#">

  <cfcase value="dsp_login">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_login.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="act_login">

  </cfcase>

  <cfcase value="act_logout">
  </cfcase>

  <cfdefaultcase>
    <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
  </cfdefaultcase>

</cfswitch>