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
    <cfargument name="clientID" type="numeric" required="true" default="">
    
    <cfset var result = {code=-1, message ="Failed to update client"}>

    <cfmodule template="act_update_client.cfm" attributecollection="#arguments#">
    <cfreturn result>
  </cffunction>

  <cffunction name="act_save_asset" access="public" returntype="struct" output="false">
      <cfargument name="clientID"      type="numeric" required="false" default="0">
      <cfargument name="clientCode"    type="string"  required="false" default="">
      <cfargument name="buildingBlock" type="string"  required="false" default="">
      <cfargument name="liftLabel"     type="string"  required="false" default="">
      <cfargument name="btActive"      type="string"  required="false" default="0">

      <cfset var result = { code = -1, message = "Failed to save asset", clientID = val(arguments.clientID) }>

      <cfmodule template="act_save_asset.cfm" attributeCollection="#arguments#">
      <cfreturn result>
  </cffunction>

  <cffunction name="act_toggle_asset" access="public" returntype="struct" output="false">
      <cfargument name="clientID"   type="numeric" required="false" default="0">
      <cfargument name="liftID"     type="numeric" required="false" default="0">
      <cfargument name="nextActive" type="string"  required="false" default="0">

      <cfset var result = {code = -1,message  = "Failed to update lift status.", clientID = val(arguments.clientID)}>

      <cfmodule template="act_toggle_asset.cfm" attributeCollection="#arguments#">
      <cfreturn result>
  </cffunction>

</cfcomponent>