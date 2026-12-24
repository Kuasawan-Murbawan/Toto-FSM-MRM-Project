<cfmodule template="../CustomTags/disable_direct.cfm">
<cfset clientID = val(attributes.clientID)>

<cfif structKeyExists(session, "flashMsg") AND len(trim(session.flashMsg))>
      <div class="alert alert-success"><cfoutput>#encodeForHTML(session.flashMsg)#</cfoutput></div>
      <cfset structDelete(session, "flashMsg")>
</cfif>
<cfif structKeyExists(session, "errorMsg") AND len(trim(session.errorMsg))>
    <div class="alert alert-danger"><cfoutput>#encodeForHTML(session.errorMsg)#</cfoutput></div>
    <cfset structDelete(session, "errorMsg")>
</cfif>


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

  <cfoutput>
      <a href="index.cfm?fusebox=job&fuseaction=dsp_job_list&clientID=#clientID#">Job Tickets</a>

  </cfoutput>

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
              <tr>
                <th>Lift ID</th>
                <th>Label</th>
                <th>Building Block</th>
                <th>Date Created</th>
                <th>Status</th>
                <th>Action</th>
              </tr>
            </thead>

            <tbody>
              <cfoutput query="qAssetLift">
                <cfset nextActive = (val(qAssetLift.btACTIVE) EQ 1) ? 0 : 1>
                <tr<cfif val(qAssetLift.btACTIVE) EQ 0> class="bg-secondary text-white"</cfif>>
                  <td>#val(qAssetLift.iLIFTID)#</td>
                  <td>#encodeForHTML(qAssetLift.vaLIFTLABEL)#</td>
                  <td>#encodeForHTML(qAssetLift.vaBUILDINGBLOCK)#</td>
                  <td>#dateTimeFormat(qAssetLift.dtCREATED, "yyyy-mm-dd HH:nn")#</td>
                  <td>
                    <cfif val(qAssetLift.btACTIVE) EQ 1>
                      <span class="badge badge-success">In service</span>
                    <cfelse>
                      <span class="badge badge-light text-dark">Inactive</span>
                    </cfif>
                  </td>
                  <td>
                    <form method="post" action="index.cfm?fusebox=cli&fuseaction=act_toggle_asset" class="d-inline"
                          onsubmit="return confirm('Are you sure you want to 
                          <cfif val(qAssetLift.btACTIVE) EQ 1>
                            deactivate
                          <cfelse>
                            activate
                          </cfif> 
                          lift #encodeForJavaScript(qAssetLift.vaLIFTLABEL)#?');"
                      >
                      <input type="hidden" name="clientID" value="#val(qAssetLift.iCLIENTID)#">
                      <input type="hidden" name="liftID" value="#val(qAssetLift.iLIFTID)#">
                      <input type="hidden" name="nextActive" value="#nextActive#">
                      <button type="submit" class="btn btn-sm <cfif val(qAssetLift.btACTIVE) EQ 1>btn-outline-danger<cfelse>btn-outline-light</cfif>">
                        <cfif val(qAssetLift.btACTIVE) EQ 1>
                          Deactivate
                        <cfelse>
                          Activate
                        </cfif>
                      </button>
                    </form>
                  </td>
                </tr>
              </cfoutput>
            </tbody>
          </table>
        </cfif>


  </div>

</div>
