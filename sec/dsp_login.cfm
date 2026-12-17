<cfmodule template="../CustomTags/disable_direct.cfm" path="#getCurrentTemplatePath()#">

<div class="row justify-content-center">
    <div class="col-md-5">
        <div class="card shadow-sm">
            <div class="card-header bg-primary text-white">
                <h5 class="mb-0">Sign In</h5>
            </div>
            <div class="card-body">
                <cfif structKeyExists(session, "errorMsg")>
                    <div class="alert alert-danger">
                        <cfoutput>#encodeForHTML(session.errorMsg)#</cfoutput>
                    </div>
                    <cfset structDelete(session, "errorMsg")>
                </cfif>

                <form method="post" action="index.cfm?fusebox=sec&fuseaction=act_login">
                    <input type="hidden" name="fusebox" value="sec">
                    <input type="hidden" name="fuseaction" value="act_login">

                    <div class="form-group">
                        <label for="username">Username or Email</label>
                        <input type="text" class="form-control" id="username" name="username" required autofocus>
                    </div>

                    <div class="form-group">
                        <label for="password">Password</label>
                        <input type="password" class="form-control" id="password" name="password" required>
                    </div>

                    <button type="submit" class="btn btn-primary btn-block">Login</button>
                </form>
            </div>
        </div>
    </div>
</div>