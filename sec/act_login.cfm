
<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfparam name="attributes.username" default="">
<cfparam name="attributes.password" default="">

<cfset res = { code = -2, message = "Invalid username or password." }>
<cfset cleanUser = trim(attributes.username)>

<cfif len(cleanUser) AND len(attributes.password)>

  <!--- 1. Check if user exist --->
  <cfstoredproc procedure="sspUSRAuthSelect" result="spAuthInfo">
    <cfprocparam type="in" dbvarname="@as_username" value="#cleanUser#" cfsqltype="cf_sql_nvarchar">
    <cfprocresult name="qUser" resultset="1">
  </cfstoredproc>

  <cfif qUser.recordCount EQ 1>
    <cfset inputHashed = lCase(hash(attributes.password, "SHA-256"))>
    <cfset dbHash = lCase(trim(qUser.vaPASSHASH))>
    <cfset isLoginValid =false>
    <cfset updateLastLogin=0>
    <cfset spResult = 0>

    <!--- 2. Check if role/account active --->
    <cfif NOT qUser.btACTIVE OR NOT qUser.btROLEACTIVE>
      <cfset res = {code = -3, message = "Account or role is inactive"}>

      <!--- 3. Check if password matched --->
    <cfelseif compare(inputHashed, dbHash) EQ 0>
      <cfset isLoginValid=true>
      <cfset updateLastLogin=1>
      <cfset res={code = 0, message="Valid Login"}>

    <cfelse>
      <cfset res= {code = -2, message="Invalid username or password"}>
    </cfif>


    <!--- 4. Log login attempt either pass or fail --->
    <cfstoredproc procedure="sspUSRLoginRecord" result="spLogInfo">
      <cfprocparam type="in"  dbvarname="@ai_userid"          value="#qUser.iUSERID#"       cfsqltype="CF_SQL_INTEGER">
      <cfprocparam type="in"  dbvarname="@as_action"          value="LOGIN"                 cfsqltype="CF_SQL_NVARCHAR">
      <cfprocparam type="in"  dbvarname="@as_fusebox"         value="sec"                   cfsqltype="CF_SQL_NVARCHAR">
      <cfprocparam type="in"  dbvarname="@as_fuseaction"      value="act_login"             cfsqltype="CF_SQL_NVARCHAR">
      <cfprocparam type="in"  dbvarname="@as_remarks"         value="#res.message#"         cfsqltype="CF_SQL_NVARCHAR">
      <cfprocparam type="in"  dbvarname="@ab_success"         value="#isLoginValid ? 1:0#"  cfsqltype="CF_SQL_BIT">
      <cfprocparam type="in"  dbvarname="@ab_updateLastLogin" value="#updateLastLogin#"     cfsqltype="CF_SQL_BIT">
      <cfprocparam type="out" dbvarname="@ai_result"          variable="spResult"           cfsqltype="CF_SQL_INTEGER">
    </cfstoredproc>

    <!--- 5. Log in successful attempt --->

    <cfif isLoginValid>
      <cfif spResult GT 0>
        <cfset sessionRotate()>
        <cfset session.isLoggedIn  = true>
        <cfset session.userID      = qUser.iUSERID>
        <cfset session.roleID      = qUser.siROLEID>
        <cfset session.roleCode    = qUser.vaROLECODE>
        <cfset session.roleName    = qUser.vaROLENAME>
        <cfset session.permMask    = qUser.iPERMMASK>
        <cfset session.contactMask = qUser.iCONTACTMASK>
        <cfset session.fullName    = qUser.vaFULLNAME>   
        
      <cfelse>
        <cfset res={code = -1, message="Unable to finalize login session."}>
      </cfif>
    </cfif>  
  </cfif>
</cfif>

<cfset caller.result = res>
