<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfif structKeyExists(session, "flashMsg") AND len(trim(session.flashMsg))>
  <div class="alert alert-success"><cfoutput>#encodeForHTML(session.flashMsg)#</cfoutput></div>
  <cfset structDelete(session, "flashMsg")>
</cfif>
<cfif structKeyExists(session, "errorMsg") AND len(trim(session.errorMsg))>
  <div class="alert alert-danger"><cfoutput>#encodeForHTML(session.errorMsg)#</cfoutput></div>
  <cfset structDelete(session, "errorMsg")>
</cfif>

<cfparam name="attributes.clientID" default="0">

<cfstoredproc procedure="sspJOBSelect">
  <cfprocparam type="in" dbVarName="@ai_clientid" value="#val(attributes.clientID)#" cfsqltype="CF_SQL_INTEGER">
  <cfprocresult name="qJob" resultset="1">
</cfstoredproc>

<div class="container py-4">

  <!--- Header --->
  <div class="d-flex justify-content-between align-items-center mb-3">
    <div>
      <h4 class="mb-0">
        <cfif val(attributes.clientID) GT 0 AND qJob.recordCount GT 0>
          <cfoutput>Job Tickets: #encodeForHTML(qJob.vaCLIENTNAME)#</cfoutput>
        <cfelse>
          All Job Tickets
        </cfif>
      </h4>
      <cfoutput>
        <small class="text-muted">#qJob.recordCount# ticket#(qJob.recordCount EQ 1 ? '' : 's')#</small>
      </cfoutput>
    </div>

    <a class="btn btn-primary btn-sm"
       href="index.cfm?fusebox=job&fuseaction=dsp_job_form">
      + Create New Ticket
    </a>
  </div>

  <!--- Tickets Table --->
  <div class="card">
    <div class="table-responsive">
      <table class="table table-hover mb-0">
        <thead class="thead-light">
          <tr>
            <th scope="col">Job No</th>
            <th scope="col">Type</th>
            <th scope="col">Client</th>
            <th scope="col">Lift</th>
            <th scope="col">Tech</th>
            <th scope="col">Priority</th>
            <th scope="col">Reported Fault</th>
            <th scope="col">Created</th>
            <th scope="col">Status</th>
          </tr>
        </thead>
        <tbody>
          <cfif qJob.recordCount EQ 0>
            <tr>
              <td colspan="9" class="text-center text-muted py-4">
                No job tickets found.
              </td>
            </tr>
          <cfelse>
            <cfoutput query="qJob">
              <tr>
                <th scope="row" class="align-middle text-nowrap">
                  <a href="index.cfm?fusebox=job&fuseaction=dsp_job_details&jobid=#val(qJob.iJOBID)#" class="font-weight-bold">
                    #encodeForHTML(qJob.vaJOBNO)#
                  </a>
                </th>

                <!--- Job Type badge --->
                <td class="align-middle">
                  <cfif qJob.vaJOBTYPE EQ "EM">
                    <span class="badge badge-pill badge-danger" title="#encodeForHTMLAttribute(qJob.vaTYPENAME)#">EM</span>
                  <cfelseif qJob.vaJOBTYPE EQ "BD">
                    <span class="badge badge-pill badge-warning" title="#encodeForHTMLAttribute(qJob.vaTYPENAME)#">BD</span>
                  <cfelse>
                    <span class="badge badge-pill badge-info" title="#encodeForHTMLAttribute(qJob.vaTYPENAME)#">#encodeForHTML(qJob.vaJOBTYPE)#</span>
                  </cfif>
                </td>

                <td class="align-middle text-nowrap">
                  <a href="index.cfm?fusebox=cli&fuseaction=dsp_client_details&clientID=#val(qJob.iCLIENTID)#">
                    #encodeForHTML(qJob.vaCLIENTCODE)#
                  </a>
                </td>

                <td class="align-middle text-nowrap">#encodeForHTML(len(trim(qJob.vaLIFTLABEL)) ? qJob.vaLIFTLABEL : '—')#</td>

                <td class="align-middle text-nowrap">
                  <cfif val(qJob.iASSIGNEDTECHID) GT 0>
                    Tech ###val(qJob.iASSIGNEDTECHID)#
                  <cfelse>
                    <span class="text-muted">Unassigned</span>
                  </cfif>
                </td>

                <!--- Priority badge --->
                <td class="align-middle">
                  <cfif qJob.siPRIORITY EQ 3>
                    <span class="badge badge-danger">High</span>
                  <cfelseif qJob.siPRIORITY EQ 2>
                    <span class="badge badge-warning">Medium</span>
                  <cfelse>
                    <span class="badge badge-secondary">Low</span>
                  </cfif>
                </td>

                <td class="align-middle text-truncate" style="max-width: 240px;" title="#encodeForHTMLAttribute(qJob.vaREPORTEDFAULT)#">
                  #encodeForHTML(qJob.vaREPORTEDFAULT)#
                </td>

                <td class="align-middle text-nowrap text-muted small">
                  #isDate(qJob.dtCREATED) ? dateTimeFormat(qJob.dtCREATED, "dd mmm yyyy HH:nn") : '—'#
                </td>

                <!--- Status badge --->
                <td class="align-middle text-nowrap">
                  <cfif uCase(qJob.vaSTATUSNAME) EQ "OPEN">
                    <span class="badge badge-dark">#encodeForHTML(qJob.vaSTATUSNAME)#</span>
                  <cfelseif uCase(qJob.vaSTATUSNAME) CONTAINS "COMPLETE">
                    <span class="badge badge-success">#encodeForHTML(qJob.vaSTATUSNAME)#</span>
                  <cfelseif uCase(qJob.vaSTATUSNAME) CONTAINS "CANCEL">
                    <span class="badge badge-secondary">#encodeForHTML(qJob.vaSTATUSNAME)#</span>
                  <cfelseif uCase(qJob.vaSTATUSNAME) CONTAINS "ASSIGNED">
                    <span class="badge badge-primary">#encodeForHTML(qJob.vaSTATUSNAME)#</span>
                  <cfelse>
                    <span class="badge badge-info">#encodeForHTML(qJob.vaSTATUSNAME)#</span>
                  </cfif>
                </td>
              </tr>
            </cfoutput>
          </cfif>
        </tbody>
      </table>
    </div>
  </div>

</div>