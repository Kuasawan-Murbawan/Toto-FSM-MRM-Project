<cfcomponent displayname="sec" output="false">

  <cffunction name="act_login" access="public" returntype="struct" output="false">
    <cfargument name="username" type="string" required="false" default="">
    <cfargument name="password" type="string" required="false" default="">

    <cfset var stResult = {code=-2, message="Invalid username or password"}>
    <cfset arguments.username = trim(arguments.username)>
    <cfset arguments.password = trim(arguments.password)>

    <!--- dsp_login will return caller.result --->
    <cfmodule template="act_login.cfm" attributecollection="#arguments#">
    <cfreturn result>
  </cffunction>

  <cffunction name="act_logout" access="public" returntype="void" output="false">
    <cfmodule template="act_logout.cfm" attributeCollection="#arguments#">
  </cffunction>

</cfcomponent>