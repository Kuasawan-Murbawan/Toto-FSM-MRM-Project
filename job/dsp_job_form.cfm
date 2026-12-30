<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfif structKeyExists(session, "flashMsg") AND len(trim(session.flashMsg))>
  <div class="alert alert-success"><cfoutput>#encodeForHTML(session.flashMsg)#</cfoutput></div>
  <cfset structDelete(session, "flashMsg")>
</cfif>
<cfif structKeyExists(session, "errorMsg") AND len(trim(session.errorMsg))>
  <div class="alert alert-danger"><cfoutput>#encodeForHTML(session.errorMsg)#</cfoutput></div>
  <cfset structDelete(session, "errorMsg")>
</cfif>

<!--- 1. Fetch All Client for user to pick --->
<cfquery name="qClient">
  SELECT iCLIENTID, vaCLIENTCODE, vaCLIENTNAME
  FROM dbo.CLI_CLIENT WITH(NOLOCK)
  WHERE btACTIVE = 1
  ORDER BY vaCLIENTNAME;
</cfquery>

<cfquery name="qAsset">
  SELECT iLIFTID, iCLIENTID, vaLIFTLABEL, vaBUILDINGBLOCK
  FROM dbo.AST_LIFT WITH(NOLOCK)
  WHERE btACTIVE = 1
  ORDER BY iCLIENTID, vaBUILDINGBLOCK, vaLIFTLABEL;
</cfquery>

<cfquery name="qTechUSR">
  SELECT iUSERID, vaFULLNAME
  FROM dbo.USR_USER WITH(NOLOCK)
  WHERE btACTIVE = 1
    AND siROLEID = 3;
</cfquery>

<cfquery name="qJobType">
  SELECT vaJOBTYPE, vaTYPENAME, siDEFAULTPRIO
  FROM dbo.JOB_TYPE WITH(NOLOCK)
  ORDER BY vaTYPENAME;
</cfquery>

<!--- CONVERT ALL ASSET INTO JSON array to filter in script --->
<cfset arrAssets = []>
<cfloop query="qAsset">
  <cfset arrayAppend(arrAssets, {
    "liftID"   :  val(qAsset.iLIFTID),
    "clientID" :  val(qAsset.iCLIENTID),
    "label"    :  qAsset.vaBUILDINGBLOCK & " - " & qAsset.vaLIFTLABEL
  })>
</cfloop>

<div class="container">

  <form method="POST" action="index.cfm?fusebox=job&fuseaction=act_save_job">
    
    <div class="form-group">

        <label for="clientInput">Client</label>
        <select class="form-control" id="clientInput" name="clientID" required>
          <option value="">---- Select Client -----</option>
          <cfoutput query="qClient">
            <option value="#val(qClient.iCLIENTID)#">
            #encodeForHTML(qClient.vaCLIENTCODE)#: #encodeForHTML(qClient.vaCLIENTNAME)#
          </option>
          </cfoutput>
        </select>

        <!--- 2. SELECT ASSET LIFT --->
        <label for="assetInput">Asset</label>
        <select class="form-control" id="assetInput" name="liftID" required disabled>            
          <option value="">---- Select Client first ----</option>
        </select>

        <!--- 3. ASSIGN TECHNICIAN --->
        <label for="assignTechInput">Assign Technician</label>
        <select class="form-control" id="assignTechInput" name="assignedTechID">
          <option value="0">-- Unassigned --</option>
          <cfoutput query="qTechUSR">
            <option value="#encodeForHTMLAttribute(qTechUSR.iUSERID)#">
              #encodeForHTML(qTechUSR.vaFULLNAME)#
            </option>
          </cfoutput>
        </select>

        <!--- 4. JOB TYPE --->
        <label for="jobTypeInput">Job Type</label>
        <select class="form-control" id="jobTypeInput" name="jobType" required>
          <option value="">-- Select Job Type --</option>
          <cfoutput query="qJobType">
            <option value="#encodeForHTMLAttribute(qJobType.vaJOBTYPE)#">
              #encodeForHTML(qJobType.vaJOBTYPE)# - #encodeForHTML(qJobType.vaTYPENAME)#
            </option>
          </cfoutput>
        </select>

        <!--- 5. Priority --->
        <div class="form-group">
          <label for="jobPriorityInput">Priority</label>
          <select class="form-control" id="jobPriorityInput" name="priority">
            <option value="0" selected>-- Select Priority --</option>
            <option value="3">High Priority</option>
            <option value="2">Medium Priority</option>
            <option value="1">Low Priority</option>
          </select>
        </div>


        <!--- 6. Caller Info --->
        <div class="form-group">
          <label for="callerNameInput">Caller Name</label>
          <input type="text" class="form-control" id="callerNameInput" name="callerName">
        </div>

        <div class="form-group">
          <label for="callerPhoneInput">Caller Phone</label>
          <input type="text" class="form-control" id="callerPhoneInput" name="callerPhone">
        </div>

        <!--- 7. Reported Fault / Issue --->
        <div class="form-group">
          <label for="reportInput">Reported Fault / Issue</label>
          <textarea class="form-control" id="reportInput" name="reportedFault" rows="3" required></textarea>
        </div>


        <button type="submit" class="btn btn-primary">Create Job</button>
    </div>
    

  </form>

</div>

<script>

  const allAssets       = <cfoutput>#serializeJSON(arrAssets)#</cfoutput>
  const clientSelect    = document.getElementById('clientInput');
  const assetSelect     = document.getElementById('assetInput');

  clientSelect.addEventListener('change', function(){
    const selectedClientID = Number(this.value);

    assetInput.innerHTML = ''; // reset the asset input to add client's assets

    if(!selectedClientID){
      assetSelect.disabled = true;
      assetSelect.add(new Option('---- Select a client first ----', ''));
      return;
    }

    // filter only keep current client's assets
    const matchingAssets = allAssets.filter(a => a.clientID === selectedClientID);

    if(matchingAssets.length === 0){
      assetSelect.disabled = true;
      assetSelect.add(new Option('-- No active lifts for this client --', ''));
      return;
    }

    assetSelect.disabled = false;
    assetSelect.add(new Option('-- Select Lift --', ''));

    // build options for each assets
    matchingAssets.forEach(a =>{
      assetSelect.add(new Option(a.label, a.liftID));
    })
  });
</script>