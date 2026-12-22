USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspASTLift
  @ai_clientid    INT
AS
/*******************************************************************************
sspAssetDetails
----------------
Fetch Asset Details

Parameters:
            @ai_clientid          : user's prompt for client id

*******************************************************************************/
BEGIN
  SET NOCOUNT ON;

    SELECT 
      iLIFTID,
      iCLIENTID,
      vaBUILDINGBLOCK,
      vaLIFTLABEL,
      btACTIVE,
      dtCREATED,
      vaCLIENTCODE
    FROM dbo.AST_LIFT WITH(NOLOCK)
    WHERE 
      iCLIENTID = @ai_clientid
      AND btACTIVE = 1
    ORDER BY iLIFTID ASC;

END;