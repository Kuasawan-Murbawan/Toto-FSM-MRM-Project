<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">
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

<div class="container py-4">

  <cfif qClient.recordCount EQ 0>
    <div class="alert alert-warning mb-0">
      Client not found.
      <a href="index.cfm?fusebox=cli&fuseaction=dsp_list" class="alert-link">Back to clients</a>
    </div>
  <cfelse>

    <!--- Header --->
    <div class="d-flex justify-content-between align-items-center mb-3">
      <cfoutput>
        <div>
          <h4 class="mb-0">
            #encodeForHTML(qClient.vaCLIENTNAME)#
            <span class="text-muted font-weight-normal small">[#encodeForHTML(qClient.vaCLIENTCODE)#]</span>
          </h4>
        </div>
        <div class="text-nowrap">
          <a href="index.cfm?fusebox=cli&fuseaction=dsp_list" class="btn btn-outline-secondary btn-sm mr-1">
            Clients
          </a>
          <a href="index.cfm?fusebox=job&fuseaction=dsp_job_list&clientID=#val(clientID)#" class="btn btn-primary btn-sm">
            View Job Tickets
          </a>
        </div>
      </cfoutput>
    </div>

    <!--- Contact Info Card --->
    <div class="card mb-4">
      <div class="card-body">
        <h6 class="text-uppercase text-muted small mb-2">Contact Information</h6>
        <cfoutput>
          <div class="row small">
            <div class="col-md-6 mb-2 mb-md-0">
              <div class="text-muted">Address</div>
              <div>#encodeForHTML(len(trim(qClient.vaADDRESS)) ? qClient.vaADDRESS : '—')#</div>
            </div>
            <div class="col-md-3 mb-2 mb-md-0">
              <div class="text-muted">Contact Person</div>
              <div>#encodeForHTML(len(trim(qClient.vaCONTACTNAME)) ? qClient.vaCONTACTNAME : '—')#</div>
            </div>
            <div class="col-md-3">
              <div class="text-muted">Phone</div>
              <div>#encodeForHTML(len(trim(qClient.vaCONTACTPHONE)) ? qClient.vaCONTACTPHONE : '—')#</div>
            </div>
          </div>
        </cfoutput>
      </div>
    </div>

    <!--- Asset List --->
    <div id="asset">
      <div class="d-flex justify-content-between align-items-center mb-3">
        <div>
          <h5 class="mb-0">Asset List</h5>
          <small class="text-muted"><cfoutput>#qAssetLift.recordCount# asset#(qAssetLift.recordCount EQ 1 ? '' : 's')#</cfoutput></small>
        </div>
        <a class="btn btn-primary btn-sm"
           href="index.cfm?fusebox=cli&fuseaction=dsp_asset_form&clientID=<cfoutput>#val(qClient.iCLIENTID)#</cfoutput>">
          + Add Asset
        </a>
      </div>

      <cfif qAssetLift.recordCount EQ 0>
        <div class="card">
          <div class="card-body text-center text-muted py-4">No records found.</div>
        </div>
      <cfelse>
        <div class="card">
          <div class="table-responsive">
            <table class="table table-hover mb-0">
              <thead class="thead-light">
                <tr>
                  <th>Lift ID</th>
                  <th>Label</th>
                  <th>Building Block</th>
                  <th>Date Created</th>
                  <th>Status</th>
                  <th class="text-right">Action</th>
                </tr>
              </thead>
              <tbody>
                <cfoutput query="qAssetLift">
                  <cfset isActive = (val(qAssetLift.btACTIVE) EQ 1)>
                  <cfset nextActive = isActive ? 0 : 1>
                  <cfset actionWord = isActive ? "deactivate" : "activate">
                  <tr<cfif NOT isActive> class="table-secondary text-muted"</cfif>>
                    <td class="align-middle">#val(qAssetLift.iLIFTID)#</td>
                    <td class="align-middle font-weight-bold">#encodeForHTML(qAssetLift.vaLIFTLABEL)#</td>
                    <td class="align-middle">#encodeForHTML(qAssetLift.vaBUILDINGBLOCK)#</td>
                    <td class="align-middle text-nowrap small">
                      #isDate(qAssetLift.dtCREATED) ? dateTimeFormat(qAssetLift.dtCREATED, "yyyy-mm-dd HH:nn") : '—'#
                    </td>
                    <td class="align-middle">
                      <cfif isActive>
                        <span class="badge badge-success">In service</span>
                      <cfelse>
                        <span class="badge badge-secondary">Inactive</span>
                      </cfif>
                    </td>
                    <td class="align-middle text-right text-nowrap">
                      <form method="post"
                            action="index.cfm?fusebox=cli&fuseaction=act_toggle_asset"
                            class="d-inline"
                            onsubmit="return confirm('Are you sure you want to #actionWord# #encodeForJavaScript(qAssetLift.vaLIFTLABEL)#?');">
                        <input type="hidden" name="clientID" value="#val(qAssetLift.iCLIENTID)#">
                        <input type="hidden" name="liftID" value="#val(qAssetLift.iLIFTID)#">
                        <input type="hidden" name="nextActive" value="#nextActive#">
                        <button type="submit"
                                class="btn btn-sm <cfif isActive>btn-outline-danger<cfelse>btn-outline-secondary</cfif>">
                          #isActive ? 'Deactivate' : 'Activate'#
                        </button>
                      </form>
                    </td>
                  </tr>
                </cfoutput>
              </tbody>
            </table>
          </div>
        </div>
      </cfif>
    </div>

  </cfif>

</div>