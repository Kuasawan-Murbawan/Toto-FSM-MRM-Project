<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfparam name="attributes.clientID" default="">

<cfif structKeyExists(session, "errorMsg") AND len(session.errorMsg)>
  <cfoutput>
      <div class="alert alert-warning">#session.errorMsg#</div>
  </cfoutput>
</cfif>


<cfif val(attributes.clientID) NEQ 0>
  <cfstoredproc procedure="sspCLISelect">
    <cfprocparam type="in" dbVarName="@ai_clientid" value="#attributes.clientID#" cfsqltype="CF_SQL_INTEGER">
    <cfprocresult name="qClient" resultset="1">
  </cfstoredproc>
</cfif>

<cfif qClient.recordCount EQ 0>
    <div class="alert alert-warning">Client not found.</div>
    <cfexit>
</cfif>

<div class="container">

  <div class="mb-5">
    <h1><cfoutput>Asset for #qClient.vaCLIENTNAME#</cfoutput></h1>
  </div>

  <div class="">
    <form method="post" action="index.cfm?fusebox=cli&fuseaction=act_save_asset">
        <cfoutput>
            <input type="hidden" name="clientID" value="#val(attributes.clientID)#">
            <input type="hidden" name="clientCode" value="#encodeForHTMLAttribute(qClient.vaCLIENTCODE)#">
        </cfoutput>


        <div class="form-row">
          <div class="form-group col-md-5">
              <label for="inputBuildingBlock">Building Block</label>
              <input type="text" class="form-control" id="inputBuildingBlock" name="buildingBlock" required>
          </div>
          <div class="form-group col-md-3">
              <label for="inputLiftLabel">Lift Label</label>
              <input type="text" class="form-control" id="inputLiftLabel" name="liftLabel" required>
          </div> 
        </div>

        <div class="form-group form-check mb-4">
            <input type="checkbox" class="form-check-input" id="btActive" name="btActive" value="1">
            <label class="form-check-label" for="btActive">Currently Active</label>
        </div>

        <button type="submit" class="btn btn-primary">Save Asset</button>
    </form>
  <div>
</div>

