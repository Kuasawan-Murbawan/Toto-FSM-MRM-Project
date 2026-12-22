<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

  <!--- Fetch client details using clientID and procedure --->
  <cfparam name="attributes.clientID" default="">
  <cfset currentClientID = val(attributes.clientID)>

  <cfstoredproc procedure="sspCLISelect">
    <cfprocparam type="in" dbVarName="@ai_clientid" value="#currentClientID#" cfsqltype="CF_SQL_INTEGER">
    <cfprocresult name="qClient" resultset="1">
  </cfstoredproc>

 <h4>Update Client</h4>

 <!--- If found client, populate using existing data --->
  <cfif currentClientID NEQ 0>

    <form method="post" action="index.cfm?fusebox=cli&fuseaction=act_update_client">
      <div class="form-row">
        <div class="form-group">
          <label>Client Code</label>
          <cfoutput>
            <input type="text" name="clientCode" value="#qClient.vaCLIENTCODE#" maxlength="20" class="form-control" disabled>
          </cfoutput>
        </div>
        <div class="form-group ml-4">
          <label>Client Name</label>
          <cfoutput>
            <input type="text" name="clientName" value="#qClient.vaCLIENTNAME#" required maxlength="100" class="form-control">
          </cfoutput>
        </div>
      </div>

      <div class="form-group">
          <label>Address</label>
          <cfoutput>
          <input type="text" name="clientAddress" value="#qClient.vaADDRESS#" class="form-control" maxlength="255">
          </cfoutput>
      </div>

      <div class="form-row">
        <div class="form-group col-md-6">
          <label>Contact Name</label>
          <cfoutput>
            <input type="text" name="contactName" value="#qClient.vaCONTACTNAME#" class="form-control" maxlength="100">
          </cfoutput>
          
        </div>
        <div class="form-group col-md-6">
          <label>Contact Phone</label>
          <cfoutput>
            <input type="text" name="contactPhone" value="#qClient.vaCONTACTPHONE#" class="form-control" maxlength="30">
          </cfoutput>
        </div>
      </div>

      <div class="form-group form-check">
        <input type="checkbox" class="form-check-input" id="btActive" name="btActive" value="1"
              <cfif val(qClient.btActive) EQ 1> checked </cfif>
        >
        <label class="form-check-label" for="btActive">Active (soft-delete)</label>
      </div>

      <cfoutput>
        <input type="hidden" name="clientID" value="#currentClientID#">
      </cfoutput>

      <button type="submit" class="btn btn-primary">Update Client</button>

    </form>

  </cfif>


 