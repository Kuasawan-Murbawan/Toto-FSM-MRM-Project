<cfcomponent displayname="cli" output="false">

  <cffunction name="act_save_client" access="public" returntype="struct" output="false">
    <cfargument name="clientCode" type="string" required="true" default="">
    <cfargument name="clientName" type="string" required="true" default="">
    <cfargument name="clientAddress" type="string" required="true" default="">
    <cfargument name="contactName" type="string" required="true" default="">
    <cfargument name="contactPhone" type="string" required="true" default="">

    <cfset var result = {code=-1, message="Client failed to save"}>

    <cfmodule template="act_save_client.cfm" attributecollection="#arguments#">
    <cfreturn result>
  </cffunction>

  <cffunction name="act_update_client" access="public" returntype="struct" output="false">
    <cfargument name="clientID" type="integer" required="true" default="">
    
    <cfset var result = {code=-1, message ="Failed to update client"}>

    <cfmodule template="act_update_client.cfm" attributecollection="#arguments#">
    <cfreturn result>
  </cffunction>

</cfcomponent>