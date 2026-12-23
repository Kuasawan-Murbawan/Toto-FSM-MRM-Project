<cfmodule template="../CustomTags/disable_direct.cfm">
<cfset clientID = val(attributes.clientID)>

<!--- 1. FETCH CLIENT DETAILS --->
<cfstoredproc procedure="dbo.sspCLISelect">
  <cfprocparam type="in" dbVarName="@ai_clientid" value="#clientID#" cfsqltype="CF_SQL_INTEGER">
  <cfprocresult name="qClient" resultset="1">  
</cfstoredproc>

<!--- 2. FETCH ASSET DETAILS --->
<cfstoredproc procedure="dbo.sspASTLift">
  <cfprocparam type="in" dbVarName="@ai_clientid" value="#clientID#" cfsqltype="CF_SQL_INTEGER">
  <cfprocresult name="qAssetLift" resultset="1">
</cfstoredproc>

<div container>
  <div class="title" id="title">
    <h1>
      <cfoutput>
        #qClient.vaCLIENTNAME# [#qClient.vaCLIENTCODE#]
      </cfoutput>
    </h1>
  </div>

  <div class="container" id="contact-info">
    <div class="row justify-content-between">
      <div class="col-sm p-0">
        <cfoutput>
          #qClient.vaADDRESS#
        </cfoutput>
      </div>

      <div class="row">
        <div class="col-md-auto">
        <cfoutput>
          #qClient.vaCONTACTNAME# :
        </cfoutput>
      </div>

      <div class="col-sm">
        <cfoutput>
          #qClient.vaCONTACTPHONE#
        </cfoutput>
      </div>
      </div>
      
    </div>
  </div>

  <div class="container mt-5 p-0" id="asset">

    <div class="row justify-content-between">
        <div class="col-4">
            <h2>Asset List</h2>
        </div>
       <div class="mr-3">
            <a class="btn btn-primary btn-sm"
              href="index.cfm?fusebox=cli&fuseaction=dsp_asset_form&clientID=<cfoutput>#val(qClient.iCLIENTID)#</cfoutput>">
                + Add Asset
            </a>
        </div>
    </div>

    <cfif qAssetLift.recordCount EQ 0>
      No records found.
    <cfelse>
      <table class="table table-hover">
        <thead class="thead-dark">
          <th>Lift ID</th>
          <th>Label</th>
          <th>Building Block</th>
          <th>Date Created</th>
          <th>Status</th>
        </thead>

        <tbody>
          <cfoutput query="qAssetLift">
            <tr <cfif qAssetLift.btACTIVE EQ 0>
              class="bg-secondary text-white"
            </cfif>>
              <td>#iLIFTID#</td>
              <td>#vaLIFTLABEL#</td>
              <td>#vaBUILDINGBLOCK#</td>
              <td>#dtCREATED#</td>
              <td>
                <cfif qAssetLift.btACTIVE EQ 1>
                  In service
                <cfelse>
                  Inactive
                </cfif>
              </td>
            </tr>
          </cfoutput>
        </tbody>
      </table>
    </cfif>

  </div>

</div>
