<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfparam name="attributes.jobID" default="0">

<cfif val(attributes.jobID) EQ 0>
    <div class="alert alert-warning mb-0">
    Job ticket not found.
    <a href="index.cfm?fusebox=job&fuseaction=dsp_job_list" class="alert-link">Back to jobs</a>
    <cfexit method="exittemplate">
</cfif>


<cfstoredproc procedure="sspJOBGetDetails">
    <cfprocparam type="in" dbVarName="@ai_jobid" value="#val(attributes.jobID)#" cfsqltype="CF_SQL_INTEGER">
    <cfprocresult name="qJobDetails" resultset="1">
</cfstoredproc>

<!--- Completed and cancelled job cant assign/reassign --->
<cfif qJobDetails.btTERMINAL EQ 1>
  <cfset session.errorMsg = "Cannot edit completed/cancelled job">
  <cflocation url="index.cfm?fusebox=job&fuseaction=dsp_job_list" addtoken="false">
</cfif>

<cfquery name="qTechUSR">
  SELECT iUSERID, vaFULLNAME
  FROM dbo.USR_USER WITH(NOLOCK)
  WHERE btACTIVE = 1
    AND siROLEID = 3;
</cfquery>

  <div class="container">
    <div class="">
      <cfoutput>

      <div>
        <h1>#qJobDetails.vaJOBNO#</h1>

        <p>#qJobDetails.vaCLIENTNAME#</p>
        <p>#qJobDetails.vaADDRESS#</p>
      </div>

      <div>
        <p>#qJobDetails.vaSTATUSNAME#</p>
      </div>
      </cfoutput>
        <div>
          <h4>Technician Information</h4>
          <form method="post" action="index.cfm?fusebox=job&fuseaction=act_assign_tech">
            <cfoutput>
                <input type="hidden" name="jobID" value="#qJobDetails.iJOBID#">
            </cfoutput>

            <label for="assignTechInput">Assign Technician</label>
            <select class="form-control" id="assignTechInput" name="assignedTechID">
              <option value="0">-- Unassigned --</option>
              <cfoutput query="qTechUSR">
                <option value="#encodeForHTMLAttribute(qTechUSR.iUSERID)#" <cfif qTechUSR.iUSERID EQ val(qJobDetails.iASSIGNEDTECHID)>selected</cfif>>
                  #encodeForHTML(qTechUSR.vaFULLNAME)#
                </option>
              </cfoutput>
            </select> 
            
            <button type="submit" class="btn btn-primary">Assign</button>
          </form>
        </div>

    </div>
  </div>

