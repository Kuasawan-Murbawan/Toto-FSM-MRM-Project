
<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfparam name="attributes.username" default="">
<cfparam name="attributes.password" default="">

<cfset res = { code = -2, message = "Invalid username or password." }>

<cfif len(attributes.username) AND len(attributes.password)>

  <cfquery name="qUser">

    -- FETCH THE USER

    SELECT  
      U.iUSERID,
      U.siROLEID,
      U.vaUSERNAME,
      U.vaFULLNAME,
      U.vaPASSHASH,
      U.vaPASSSALT,
      U.iCONTACTMASK,
      U.btACTIVE,
      R.vaROLECODE,
      R.vaROLENAME,
      R.iPERMMASK,
      R.btACTIVE AS btROLEACTIVE
    FROM dbo.USR_USER U WITH (NOLOCK)
    JOIN dbo.USR_ROLE R WITH (NOLOCK)
    ON U.siROLEID = R.siROLEID
    WHERE U.vaUSERNAME=<cfqueryparam cfsqltype="cf_sql_nvarchar" value="#attributes.username#">
    OR U.vaEMAIL=<cfqueryparam cfsqltype="cf_sql_nvarchar" value="#attributes.username#">
  </cfquery>

  <cfif qUser.recordCount EQ 1>

    <cfset inputHashed = lCase(hash(attributes.password, "SHA-256"))>

    <cfif NOT qUser.btACTIVE OR NOT qUser.btROLEACTIVE>
      <cfset res = { code=-3, message = "Account or role is inactive"}>

    <cfelseif compare(inputHashed, lCase(trim(qUser.vaPASSHASH))) EQ 0>
      <cfset sessionRotate()>
      <cfset session.isLoggedIn  = true>
      <cfset session.userID      = qUser.iUSERID>
      <cfset session.roleID      = qUser.siROLEID>
      <cfset session.roleCode    = qUser.vaROLECODE>
      <cfset session.roleName    = qUser.vaROLENAME>
      <cfset session.permMask    = qUser.iPERMMASK>
      <cfset session.contactMask = qUser.iCONTACTMASK>
      <cfset session.fullName    = qUser.vaFULLNAME>

      <cfquery>
          UPDATE dbo.USR_USER
          SET dtLASTLOGIN = GETDATE()
          WHERE iUSERID = <cfqueryparam cfsqltype="cf_sql_integer" value="#qUser.iUSERID#">
      </cfquery>

      <cfset res = { code = 0, message = "Valid login." }>
    </cfif>

    <!--- Log attempt into USR_AUDITLOG --->
    <cfquery>
        INSERT INTO dbo.USR_AUDITLOG (iUSERID, vaACTION, vaFUSEBOX, vaFUSEACTION, vaREMARKS, btSUCCESS)
        VALUES (
            <cfqueryparam cfsqltype="cf_sql_integer" value="#qUser.iUSERID#">,
            <cfqueryparam cfsqltype="cf_sql_nvarchar" value="LOGIN">,
            <cfqueryparam cfsqltype="cf_sql_nvarchar" value="sec">,
            <cfqueryparam cfsqltype="cf_sql_nvarchar" value="act_login">,
            <cfqueryparam cfsqltype="cf_sql_nvarchar" value="#res.message#">,
            <cfqueryparam cfsqltype="cf_sql_bit" value="#res.code EQ 0 ? 1 : 0#">
        )
    </cfquery>
  </cfif>
</cfif>

<cfset caller.result = res>
