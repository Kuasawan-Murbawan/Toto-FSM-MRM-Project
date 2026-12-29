<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfparam name="attributes.clientID" default="0">

<cfset qJob = "">


<cfstoredproc procedure="sspJOBSelect">
    <cfprocparam type="in" dbVarName="@ai_clientid" value="#attributes.clientID#" cfsqltype="CF_SQL_INTEGER">
    <!--- <cfprocparam type="in" dbVarName="@ava_search"  value="#attributes.search#"   cfsqltype="CF_SQL_NVARCHAR"> --->
    <cfprocresult name="qJob" resultset="1">
</cfstoredproc>

<div class="container">
  <div class="row justify-content-between">
    <div class="ml-3">
      <h1>
        <cfif val(attributes.clientID) GT 0>
            <cfoutput>
                Job Tickets: #qJob.vaCLIENTNAME#
            </cfoutput>
            <cfelse>
              All Job Tickets
        </cfif>
      </h1>
    </div>

    <div class="mr-3">
      <a  class="btn btn-primary"
          href="index.cfm?fusebox=job&fuseaction=dsp_job_form">
        + Create new ticket
      </a>
    </div>
  </div>


  <!--- TODO: JOB TYPE DIFFERS BY COLOR --->

  <table class="table">
    <thead class="thead-light">
      <tr>
        <th scope="col">Job No</th>
        <th scope="col">Client</th>
        <th scope="col">Lift Label</th>
        <th scope="col">Assigned Tech</th>
        <th scope="col">Priority</th>
        <th scope="col">Reported Fault</th>
        <th scope="col">Date Created</th>
        <th scope="col">Status</th>
      </tr>
    </thead>
    <tbody>
      <cfoutput query="qJob">
          <tr>
            <th scope="row">
              <a href="index.cfm?fusebox=job&fuseaction=dsp_job_details&jobid=#qJob.iJOBID#">
              #qJob.vaJOBNO#
              </a>
            </th>
            <td>
              <a href="index.cfm?fusebox=cli&fuseaction=dsp_client_details&clientID=#qJob.iCLIENTID#">
                  #qJob.vaCLIENTCODE#
              </a>
            </td>
            <td>#qJob.vaLIFTLABEL#</td>
            <td>#qJob.iASSIGNEDTECHID#</td>
            <td>#qJob.siPRIORITY#</td>
            <td>#qJob.vaREPORTEDFAULT#</td>
            <td>#qJob.dtCREATED#</td>
            <td>#qJob.vaSTATUSNAME#</td>
          </tr>
      </cfoutput>

    </tbody>
  </table>

</div>