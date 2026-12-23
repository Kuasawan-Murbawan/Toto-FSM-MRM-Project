<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

  <cfset searchTerm = trim(attributes.q ? : '')>
  <cfparam name="attributes.activeClientOnly" default="0">

  <cfstoredproc procedure="dbo.sspCLISelect">
        <cfprocparam  type="in" dbVarName="@ai_clientid"  null="true"   cfsqltype="CF_SQL_INTEGER">
        <cfprocparam  type="in" dbVarName="@ava_search"   value="#searchTerm#"  cfsqltype="CF_SQL_NVARCHAR" null="#NOT len(searchTerm)#">
        <cfprocparam  type="in" dbVarName="@abt_active_only_bit"  value="#attributes.activeClientOnly#" cfsqltype="CF_SQL_BIT">
        <cfprocresult name="qClients" resultset="1">
  </cfstoredproc>

  <cfif structKeyExists(session, "flashMsg") AND len(trim(session.flashMsg))>
        <div class="alert alert-success"><cfoutput>#encodeForHTML(session.flashMsg)#</cfoutput></div>
        <cfset structDelete(session, "flashMsg")>
  </cfif>
  <cfif structKeyExists(session, "errorMsg") AND len(trim(session.errorMsg))>
      <div class="alert alert-danger"><cfoutput>#encodeForHTML(session.errorMsg)#</cfoutput></div>
      <cfset structDelete(session, "errorMsg")>
  </cfif>

  <div class="d-flex justify-content-between align-items-center mb-3">
        <h4 class="mb-0">Clients</h4>
        <a class="btn btn-primary btn-sm" href="index.cfm?fusebox=cli&fuseaction=dsp_client_form">+ Add Client</a>
  </div>

  <form method="get" action="index.cfm" class="form-inline mb-3">
        <input type="hidden"  name="fusebox"  value="cli">
        <input type="hidden"  name="fuseaction" value="dsp_list">
        <input type="text" name="q" class="form-control mr-2" placeholder="Search code or name..." value="<cfoutput>#encodeForHTMLAttribute(searchTerm)#</cfoutput>">

        <input type="checkbox" class="form-check-input" id="btActive" name="activeClientOnly" value="1">
        <label class="form-check-label mr-2" for="btActive">Only show active clients</label>

        <button type="submit" class="btn btn-outline-secondary btn-sm">Search</button>
  </form>

  <div class="card shadow-sm">
    <div class="table-responsive">
        <table class="table table-striped mb-0">
            <thead class="thead-dark">
                <tr>
                    <th>Code</th>
                    <th>Client Name</th>
                    <th>Contact</th>
                    <th>Status</th>
                    <th class="text-right">Actions</th>
                </tr>
            </thead>
            <tbody>
                <cfoutput query="qClients">
                    <tr>
                        <td>#encodeForHTML(vaCLIENTCODE)#</td>
                        <td>
                            <a href="index.cfm?fusebox=cli&fuseaction=dsp_client_details&clientID=#iCLIENTID#">
                                #encodeForHTML(vaCLIENTNAME)#
                            </a>                            
                        </td>
                        <td>#encodeForHTML(vaCONTACTNAME ?: "-")# <cfif len(vaCONTACTPHONE ?: "")>(#encodeForHTML(vaCONTACTPHONE)#)</cfif></td>
                        <td>
                            <cfif btACTIVE>
                                <span class="badge badge-success">Active</span>
                            <cfelse>
                                <span class="badge badge-secondary">Inactive</span>
                            </cfif>
                        </td>
                        <td class="text-right">
                            <a class="btn btn-sm btn-info" href="index.cfm?fusebox=cli&fuseaction=dsp_client_details&clientID=#iCLIENTID#">Assets</a>
                            <a class="btn btn-sm btn-outline-primary" href="index.cfm?fusebox=cli&fuseaction=dsp_client_update&clientID=#iCLIENTID#">Edit</a>
                        </td>
                    </tr>
                </cfoutput>
            </tbody>
        </table>
    </div>
</div>