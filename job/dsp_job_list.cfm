<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfparam name="attributes.clientID" default="">

<cfset qJob = "">


<cfstoredproc procedure="sspJOBSelect">
    <cfprocparam type="in" dbVarName="@ai_clientid" value="#attributes.clientID#" cfsqltype="CF_SQL_INTEGER">
    <!--- <cfprocparam type="in" dbVarName="@ava_search"  value="#attributes.search#"   cfsqltype="CF_SQL_NVARCHAR"> --->
    <cfprocresult name="qJob" resultset="1">
</cfstoredproc>

<cfoutput>
    <h1>Job Tickets for Client: #attributes.clientID#</h1>
</cfoutput>

<table class="table">
  <thead class="thead-light">
    <tr>
      <th scope="col">Job No</th>
      <th scope="col">ClientID</th> <!-- TODO: Change to client's code -->
      <th scope="col">Lift ID</th> <!-- TODO: change to lift label -->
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
          <th scope="row">#qJob.iJOBID#</th>
          <td>#qJob.iCLIENTID#</td>
          <td>#qJob.iLIFTID#</td>
          <td>#qJob.iASSIGNEDTECHID#</td>
          <td>#qJob.siPRIORITY#</td>
          <td>#qJob.vaREPORTEDFAULT#</td>
          <td>#qJob.dtCREATED#</td>
          <td>#qJob.siSTATUSID#</td>
        </tr>
    </cfoutput>

  </tbody>
</table>