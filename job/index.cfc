<cfcomponent displayname="job" output="false"> 

    <cffunction name="act_save_job" access="public" returntype="struct" output="false">
        <cfargument name="clientID"       type="numeric" required="false" default="0">
        <cfargument name="liftID"         type="numeric" required="false" default="0">
        <cfargument name="assignedTechID" type="numeric" required="false" default="0">
        <cfargument name="priority"       type="numeric" required="false" default="0">
        <cfargument name="jobtype"        type="string" required="false" default="">
        <cfargument name="reportedFault"  type="string" required="false" default="0">
        <cfargument name="callername"     type="string" required="false" default="">
        <cfargument name="callerphone"    type="string" required="false" default="">

        <cfset var result = {code=-1, message="Failed to create job"}>

        <cfmodule template="act_save_job.cfm" attributecollection="#arguments#">
        <cfreturn result>
    </cffunction>

    <cffunction name="act_assign_tech" access="public" returntype="struct" output="false">
        <cfargument name="jobID"            type="numeric"  required="false" default="0">
        <cfargument name="assignedTechID"   type="numeric"  required="false" default="0">
        
        <cfset var result = {code=-1, message="Failed to assign technician to job", jobID=val(arguments.jobID)}>

        <cfmodule template="act_assign_tech.cfm" attributecollection="#arguments#">
        <cfreturn result>
    </cffunction>

    <cffunction name="act_checkin_job" access="public" returntype="struct" output="false">
        <cfargument name="jobID"    type="numeric" required="false" default="0">
        <cfargument name="techID"    type="numeric" required="false" default="0">

        <cfset result = {code=-1, message="Failed to check in", jobID=val(arguments.jobID)}>

        <cfmodule template="act_checkin_job.cfm" attributecollection="#arguments#">
        <cfreturn result>
    </cffunction>

</cfcomponent>