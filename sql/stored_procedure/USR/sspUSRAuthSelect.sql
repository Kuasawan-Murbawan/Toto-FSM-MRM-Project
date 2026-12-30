USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspUSRAuthSelect
  @as_username NVARCHAR(150 )
AS
/*******************************************************************************
sspUSRAuthSelect
----------------
Fetches user and role authentication data by username or email.

Parameters:
            @as_loginId : Submitted username or email address

*******************************************************************************/

BEGIN
  SET NOCOUNT ON

  SELECT TOP(1)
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
  INNER JOIN dbo.USR_ROLE R WITH (NOLOCK)
  ON U.siROLEID = R.siROLEID
  WHERE U.vaUSERNAME = @as_username
    OR  U.vaEMAIL = @as_username
END;
GO