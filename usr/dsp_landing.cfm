<!--- usr/dsp_landing.cfm --->
<cfmodule template="../customtags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<div class="card shadow-sm">
    <div class="card-header bg-dark text-white">
        <h5 class="mb-0">User Dashboard</h5>
    </div>
    <div class="card-body">
        <cfoutput>
            <p><strong>Name:</strong> #encodeForHTML(session.fullName)#</p>
            <p><strong>Role:</strong> #encodeForHTML(session.roleName)# [#encodeForHTML(session.roleCode)#]</p>
            <p><strong>Role Permission Mask (iPERMMASK):</strong> #session.permMask# (Binary: #formatBaseN(session.permMask, 2)#)</p>
            <p><strong>Contact Mask (iCONTACTMASK):</strong> #session.contactMask# (Binary: #formatBaseN(session.contactMask, 2)#)</p>
        </cfoutput>
    </div>
</div>