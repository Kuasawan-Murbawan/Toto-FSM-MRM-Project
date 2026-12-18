<!--- Helper to check if user has permission to access this page --->

component{

  <!--- Receive required bit to perform bitAND operation --->
  public boolean function hasPermission(required numeric requiredBit){
    if (!structKeyExists(session, "isLoggedIn") || !session.isLoggedIn) {
        return false;
    }

    var  userMask = val(session.permMask ?: 0);
    return (bitAnd(userMask, arguments.requiredBit) EQ arguments.requiredBit);
  }
  <!--- EXPLANATION for hasPermission()--->

  <!--- 
          BitAND: becuase it is an AND operations, if you line up both bit, the result will
          only be if the same byte is 1, the others will be 0
          so thats why we check if the result of the bit is EQ required bit

          userMask    : 011110 = admin
          requiredBit : 000100 = BIT 2: assign job operations
          bitAnd      : 000100 = result is the same as requiredbit
  --->

  <!--- Check if role exists [ADM, DEV, TECH] --->
  public boolean function hasRole(required string roleList){
    if (!structKeyExists(session, "isLoggedIn") || !session.isLoggedIn) {
      return false;
    }

    return (listFindNoCase(arguments.roleList, session.roleCode ? : "") GT 0);
  }

}