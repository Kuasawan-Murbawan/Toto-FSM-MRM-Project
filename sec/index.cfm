<cfparam name="attributes.fuseaction" default="dsp_login">

<!--- fuseaction="" is still considered as having values so cfparam will not overwrite --->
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
    <cfinvoke
      component="sec.index"
      method="act_login"
      argumentcollection="#attributes#"
      returnvariable="stLoginResult"
    >
    <cfif stLoginResult.code EQ 0>
        <cflocation url="index.cfm?fusebox=usr&fuseaction=dsp_landing" addtoken="false">
    <cfelse>
        <cfset session.errorMsg = stLoginResult.message>
        <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
    </cfif>
  </cfcase>

  <cfcase value="act_logout">
    <cfinvoke 
      component="sec.index"
      method="act_logout"
      argumentCollection="#attributes#"
    >

    <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
  </cfcase>

  <cfdefaultcase>
    <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
  </cfdefaultcase>

</cfswitch>