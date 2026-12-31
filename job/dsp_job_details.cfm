<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfif structKeyExists(session, "flashMsg") AND len(trim(session.flashMsg))>
  <div class="alert alert-success"><cfoutput>#encodeForHTML(session.flashMsg)#</cfoutput></div>
  <cfset structDelete(session, "flashMsg")>
</cfif>
<cfif structKeyExists(session, "errorMsg") AND len(trim(session.errorMsg))>
  <div class="alert alert-danger"><cfoutput>#encodeForHTML(session.errorMsg)#</cfoutput></div>
  <cfset structDelete(session, "errorMsg")>
</cfif>

<cfparam name="attributes.jobID" default="0">

<cfset userID = val(session.userID)>
<cfset jobID = val(attributes.jobID)>
<cfset isAdmin = application.RBAC.hasPermission(application.PERM.ASSIGN_JOB)>

<cfif jobID EQ 0>
  <cfset session.errorMsg = "Job not found">
  <cflocation url="index.cfm?fusebox=job&fuseaction=default_case" addtoken="false">
</cfif>

<cfstoredproc procedure="sspJOBGetDetails">
  <cfprocparam type="in" dbVarName="@ai_jobid" value="#jobID#" cfsqltype="CF_SQL_INTEGER">
  <cfprocresult name="qJob" resultset="1">
</cfstoredproc>

<cfif NOT isAdmin AND qJob.iASSIGNEDTECHID NEQ userID>
    <cfset session.errorMsg = "You can't access this job details">
    <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_my_jobs" addtoken="false">
</cfif>

<div class="container py-4">

  <cfif qJob.recordCount EQ 0>
    <div class="alert alert-warning mb-0">
      Job ticket not found.
      <a href="index.cfm?fusebox=job&fuseaction=dsp_job_list" class="alert-link">Back to jobs</a>
    </div>
  <cfelse>
    <cfoutput query="qJob">

      <!--- Header --->
      <div class="d-flex justify-content-between align-items-center mb-3">
        <div>
          <h4 class="mb-0">#encodeForHTML(vaJOBNO)#</h4>
          <p class="mb-0 small"><strong>Created By:</strong> #encodeForHTML(vaCREATEDBYNAME)#
            <cfif len(trim(vaCREATEDBYUSEREMAIL))><span class="text-muted">(#encodeForHTML(vaCREATEDBYUSEREMAIL)#)</span></cfif>
          </p>
        </div>
        <div class="d-flex align-items-center">
          <span class="badge badge-info mr-2">#encodeForHTML(vaTYPENAME)#</span>
          <cfif siPRIORITY EQ 3>
            <span class="badge badge-danger mr-2">High Priority</span>
          <cfelseif siPRIORITY EQ 2>
            <span class="badge badge-warning mr-2">Medium Priority</span>
          <cfelse>
            <span class="badge badge-secondary mr-2">Low Priority</span>
          </cfif>
            <span class="badge mr-2
                <cfif vaSTATUSCODE EQ 'DONE'>
                  badge-success
                <cfelseif vaSTATUSCODE EQ "CANCEL">
                  badge-dark
                <cfelse>
                  badge-primary
                </cfif>
            ">#encodeForHTML(vaSTATUSNAME)#</span>
 
          <a href="index.cfm?fusebox=job&fuseaction=dsp_job_list" class="btn btn-sm btn-outline-secondary">Back</a>

        </div>
      </div>

      <!--- Summary Cards --->
      <div class="row mb-3">
        <div class="col-md-6 mb-3 mb-md-0">
          <div class="card h-100">
            <div class="card-body">
              <h6 class="text-uppercase text-muted small mb-2">Client &amp; Asset</h6>
              <p class="mb-1 font-weight-bold">
                <cfif isAdmin>
                  <a href="index.cfm?fusebox=cli&fuseaction=dsp_client_details&clientID=#iCLIENTID#">
                </cfif>
                #encodeForHTML(vaCLIENTNAME)# 
                </a>
                <span class="text-muted font-weight-normal">(#encodeForHTML(vaCLIENTCODE)#)</span></p>
              <p class="mb-2 text-muted small">#encodeForHTML(len(trim(vaADDRESS)) ? vaADDRESS : '—')#</p>
              <p class="mb-1 small"><strong>Lift:</strong> #encodeForHTML(vaBUILDINGBLOCK)# &dash; #encodeForHTML(vaLIFTLABEL)#</p>
              <p class="mb-0 small"><strong>Client Contact:</strong> #encodeForHTML(len(trim(vaCLIENTPHONE)) ? vaCLIENTPHONE : '—')#</p>
            </div>
          </div>
        </div>

        <div class="col-md-6">
          <div class="card h-100">
            <div class="card-body">
              <h6 class="text-uppercase text-muted small mb-2">Technician &amp; Report</h6>
              <p class="mb-1 small"><strong>Technician:</strong> #encodeForHTML(len(trim(vaTECHNAME)) ? vaTECHNAME : 'Unassigned')#
                <cfif len(trim(vaTECHPHONE))><span class="text-muted">(#encodeForHTML(vaTECHPHONE)#)</span></cfif>
              </p>
              <p class="mb-1 small"><strong>Reported by:</strong> #encodeForHTML(len(trim(vaCALLERNAME)) ? vaCALLERNAME : '—')#
                <cfif len(trim(vaCALLERPHONE))><span class="text-muted">(#encodeForHTML(vaCALLERPHONE)#)</span></cfif>
              </p>

              <cfif application.RBAC.hasPermission(application.PERM.ASSIGN_JOB) AND btTERMINAL EQ 0>
                <a href="index.cfm?fusebox=job&fuseaction=dsp_assign_tech&jobID=#iJOBID#">
                    <cfif iASSIGNEDTECHID GT 0>
                      Reassign Technician

                    <cfelse>
                      Assign Technician
                    </cfif>
                </a>
              </cfif>
              
            </div>
          </div>
        </div>
      </div>

      <!--- Fault & Resolution --->
      <div class="card mb-3">
        <div class="card-body">
          <h6 class="text-uppercase text-muted small mb-2">Job Details</h6>
          <div class="mb-2">
            <div class="small font-weight-bold">Reported Fault</div>
            <div>#encodeForHTML(len(trim(vaREPORTEDFAULT)) ? vaREPORTEDFAULT : '—')#</div>
          </div>
          <div class="mb-2">
            <div class="small font-weight-bold">Issue Found</div>
            <div>#encodeForHTML(len(trim(vaISSUE)) ? vaISSUE : '—')#</div>
          </div>
          <div class="mb-2">
            <div class="small font-weight-bold">Solution</div>
            <div>#encodeForHTML(len(trim(vaSOLUTION)) ? vaSOLUTION : '—')#</div>
          </div>
          <div>
            <div class="small font-weight-bold">Remarks</div>
            <div>#encodeForHTML(len(trim(vaREMARKS)) ? vaREMARKS : '—')#</div>
          </div>
          <div>
            <form method="post" action="index.cfm?fusebox=job&fuseaction=act_checkin_job">
                <input type="hidden" name="jobID" value="#val(iJOBID)#">
                <input type="hidden" name="techID" value="#val(session.userID)#">
                <button type="submit" class="btn btn-primary">Check-In</button>
            </form>
          </div>
        </div>
      </div>

      <!--- Timestamps --->
      <div class="card">
        <div class="card-body">
          <h6 class="text-uppercase text-muted small mb-3">Timeline</h6>

          <div class="border-left pl-3 ml-1">
            <div class="mb-3 position-relative">
              <span class="position-absolute rounded-circle #(isDate(dtCOMPLETED) ? 'bg-success' : 'bg-light border')#"
                    style="width:10px; height:10px; left:-21px; top:5px;"></span>
              <div class="small font-weight-bold #(isDate(dtCOMPLETED) ? 'text-dark' : 'text-muted')#">Completed</div>
              <div class="small text-muted">#isDate(dtCOMPLETED) ? dateTimeFormat(dtCOMPLETED, "dd mmm yyyy HH:nn") : 'Pending'#</div>
            </div>

            <div class="mb-3 position-relative">
              <span class="position-absolute rounded-circle #(isDate(dtCHECKIN) ? 'bg-primary' : 'bg-light border')#"
                    style="width:10px; height:10px; left:-21px; top:5px;"></span>
              <div class="small font-weight-bold #(isDate(dtCHECKIN) ? 'text-dark' : 'text-muted')#">Check-in</div>
              <div class="small text-muted">#isDate(dtCHECKIN) ? dateTimeFormat(dtCHECKIN, "dd mmm yyyy HH:nn") : 'Pending'#</div>
            </div>

            <div class="mb-3 position-relative">
              <span class="position-absolute rounded-circle #(isDate(dtASSIGNED) ? 'bg-info' : 'bg-light border')#"
                    style="width:10px; height:10px; left:-21px; top:5px;"></span>
              <div class="small font-weight-bold #(isDate(dtASSIGNED) ? 'text-dark' : 'text-muted')#">Assigned</div>
              <div class="small text-muted">#isDate(dtASSIGNED) ? dateTimeFormat(dtASSIGNED, "dd mmm yyyy HH:nn") : 'Pending'#</div>
            </div>

            <div class="position-relative">
              <span class="position-absolute rounded-circle #(isDate(dtCREATED) ? 'bg-secondary' : 'bg-light border')#"
                    style="width:10px; height:10px; left:-21px; top:5px;"></span>
              <div class="small font-weight-bold #(isDate(dtCREATED) ? 'text-dark' : 'text-muted')#">Created</div>
              <div class="small text-muted">#isDate(dtCREATED) ? dateTimeFormat(dtCREATED, "dd mmm yyyy HH:nn") : '—'#</div>
            </div>
          </div>

        </div>
      </div>

    </cfoutput>
  </cfif>

</div>