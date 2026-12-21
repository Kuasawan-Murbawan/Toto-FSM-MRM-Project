<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<cfset clientCode         = "">
<cfset clientName         = "">
<cfset clientAddress      = "">
<cfset clientContactName  = "">
<cfset clientContactPhone = "">

<h4>Add Client</h4>
<form method="post" action="index.cfm?fusebox=cli&fuseaction=act_save_client">
  <div class="form-row">
    <div class="form-group">
      <label>Client Code</label>
      <input type="text" name="clientCode" required maxlength="20" class="form-control">
    </div>
    <div class="form-group">
      <label>Client Name</label>
      <input type="text" name="clientName" required maxlength="20" class="form-control">
    </div>
  </div>

  <div class="form-group">
      <label>Address</label>
      <input type="text" name="address" class="form-control" maxlength="255">
  </div>

  <div class="form-row">
    <div class="form-group col-md-6">
      <label>Contact Name</label>
      <input type="text" name="contactName" class="form-control" maxlength="100">
    </div>
    <div class="form-group col-md-6">
      <label>Contact Phone</label>
      <input type="text" name="contactPhone" class="form-control" maxlength="30">
  </div>

</form>