<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

  <cfset jobID = val(attributes.jobID)>

  <cfstoredproc procedure="sspJOBGetDetails">
    <cfprocparam type="in" dbVarName="@ai_jobid" value="#jobID#" cfsqltype="CF_SQL_INTEGER">
    <cfprocresult name="qJob" resultset="1">
  </cfstoredproc>
  <cfoutput>
      Job Details for : #jobID#

      Client: #qJob.vaCLIENTNAME#
      Technician Name: #qJob.vaTECHNAME#
  </cfoutput>
