
<cfif NOT structKeyExists(attributes, "fuseaction") OR NOT len(trim(attributes.fuseaction))>
  <cfset attributes.fuseaction = "dsp_list">
</cfif>

<cfswitch expression="#lCase(trim(attributes.fuseaction))#">

  <cfcase value="dsp_list">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_list.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_client_form">
    <cfinclude template="../layout/header.cfm">  
    <cfinclude template="dsp_client_form.cfm">  
    <cfinclude template="../layout/footer.cfm">  
  </cfcase>

  <cfcase value="dsp_client_details">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_cli_details.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_client_update">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_client_update.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="dsp_asset_form">
    <cfinclude template="../layout/header.cfm">
    <cfinclude template="dsp_asset_form.cfm">
    <cfinclude template="../layout/footer.cfm">
  </cfcase>

  <cfcase value="act_save_client">
    <cfinvoke
      component="cli.index"
      method="act_save_client"
      argumentcollection="#attributes#"
      returnvariable="stSaveResult"
    >
    <cfif stSaveResult.code EQ 0>
        <cfset session.flashMsg = stSaveResult.message>
        <cflocation url="index.cfm?fusebox=cli&fuseaction=dsp_list" addtoken="false">
    <cfelse>
        <cfset session.errorMsg = stSaveResult.message>
        <cflocation url="index.cfm?fusebox=cli&fuseaction=dsp_client_form" addtoken="false">
    </cfif>
  </cfcase>

  <cfcase value="act_update_client">
    <cfinvoke
      component="cli.index"
      method="act_update_client"
      argumentcollection="#attributes#"
      returnvariable="stUpdateResult"
    >
    <cfif stUpdateResult.code EQ 0>
        <cfset session.flashMsg = stUpdateResult.message>
    <cfelse>
        <cfset session.errorMsg = stUpdateResult.message>
    </cfif>

    <cflocation url="index.cfm?fusebox=cli&fuseaction=dsp_list" addtoken="false">
  </cfcase>

  <cfcase value="act_save_asset">
      <cfinvoke
          component="cli.index"
          method="act_save_asset"
          argumentcollection="#attributes#"
          returnvariable="stSaveResult"
      >
      <cfset targetClientID = val(stSaveResult.clientID ?: attributes.clientID ?: 0)>
      <cfif stSaveResult.code EQ 0>
          <cfset session.flashMsg = stSaveResult.message>
          <cflocation url="index.cfm?fusebox=cli&fuseaction=dsp_client_details&clientID=#targetClientID#" addtoken="false">
      <cfelse>
          <cfset session.errorMsg = stSaveResult.message>
          <cflocation url="index.cfm?fusebox=cli&fuseaction=dsp_asset_form&clientID=#targetClientID#" addtoken="false">
      </cfif>
  </cfcase>

  <cfcase value="act_toggle_asset">
      <cfinvoke
          component="cli.index"
          method="act_toggle_asset"
          argumentcollection="#attributes#"
          returnvariable="stToggleResult"
      >
      <cfset targetClientID = val(stToggleResult.clientID ?: attributes.clientID ?: 0)>
      <cfif stToggleResult.code EQ 0>
          <cfset session.flashMsg = stToggleResult.message>
      <cfelse>
          <cfset session.errorMsg = stToggleResult.message>
      </cfif>
      <cflocation url="index.cfm?fusebox=cli&fuseaction=dsp_client_details&clientID=#targetClientID#" addtoken="false">
  </cfcase>
</cfswitch>