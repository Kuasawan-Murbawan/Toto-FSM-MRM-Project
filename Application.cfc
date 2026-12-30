component{
    this.name               = "TotoApp_v1";
    this.sessionManagement  = true;
    this.sessionTimeout     = createTimeSpan(0, 0, 30, 0);
    this.datasource         = "TotoDSN_v1";

  public boolean function onApplicationStart(){

    // APP CONSTANTS: 6-bit, max=63
    application.PERM = {
      FIELD_WORK  : 1, // BIT 0: execute field work (check in, upload evidence)
      MANAGE_ASSET: 2, // BIT 1: manage clients & assets (lifts, etc)
      ASSIGN_JOB  : 4, // BIT 2: create, assign job to technicians
      REVIEW_JOB  : 8, // BIT 3: review completed job (docs, signed doc)
      VIEW_AUDIT  : 16, // BIT 4: view system auditing logs
      MANAGE_SYS  : 32  // BIT 5: manage users, roles and permission
    }

    // Fusebox-level roles rules
    // allowed roles for each module
    application.FUSEBOX_ROLES = {
      "usr" : "DEV,ADM,TECH",
      "cli" : "DEV,ADM",
      // "ast" : "DEV,ADM",  now in cli
      "job" : "DEV,ADM,TECH",
      "dev" : "DEV"
    }

    // compiled and created once on the whole app
    application.rbac = createObject("component", "sec.rbac");

    return true;
  }


  // Trigger the first time user access the system 
  public void function onSessionStart() {
        session.isLoggedIn  = false;
        session.userID      = 0;
        session.roleID      = 0;
        session.roleCode    = "";
        session.roleName    = "";
        session.permMask    = 0;
        session.contactMask = 0;
        session.fullName    = "";
  }

 
  // every http request will go here first, so make sure the function is lightweight --->
  public boolean function onRequestStart(required string targetPage){
    // reset the app vars
    if(structKeyExists(url, "reinit") && url.reinit EQ "1"){
      onApplicationStart();
    }

    //- Fetch fusebox value in url --->
    var reqFuseBox = lCase(trim(url.fusebox ? : form.fusebox ? : "sec"));

    // 1. allow login & register --->
    if(reqFuseBox EQ "sec"){
      return true;
    }

    // 2. Other request must be authenticated --->
    if(!structKeyExists(session, "isLoggedIn") || !session.isLoggedIn){
      session.errorMsg = "Please log in to continue";
      location(url="index.cfm?fusebox=sec&fuseaction=dsp_login", addtoken="false");
      return false;
    }

    // 3. Roles check --->
    if(structKeyExists(application.FUSEBOX_ROLES, reqFuseBox)){

      var allowedRoles = application.FUSEBOX_ROLES[reqFuseBox];

      if(listFindNoCase(allowedRoles, session.roleCode) EQ 0){
        session.errorMsg = "Access denied: your role can't access this page";
        location(url="index.cfm?fusebox=usr&fuseaction=dsp_landing", addtoken="false");
        return false;
      }
    }

    return true;

  }

}