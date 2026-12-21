
USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspCLISelect
  @ai_clientid          INT = NULL,
  @ava_search           NVARCHAR(150) = NULL,
  @abt_active_only_bit  BIT = 0
AS
/*******************************************************************************
sspCLISelect
----------------
Fetch client procedure.
Can be searched or by Client ID
NO INFO ABOUT THE ASSETS YET

Parameters:
            @ai_clientid          : user's prompt for client id
            @ava_search           : any searched inputs
            @abt_active_only_bit  : signifies if user wants all client or only active client

*******************************************************************************/
BEGIN
  SET NOCOUNT ON;

  SELECT 
    iCLIENTID,
    vaCLIENTCODE,
    vaCLIENTNAME,
    vaADDRESS,
    vaCONTACTNAME,
    vaCONTACTPHONE,
    btACTIVE,
    dtCREATED,
    dtUPDATED
  FROM dbo.CLI_CLIENT WITH(NOLOCK)
  WHERE (@ai_clientid IS NULL OR iCLIENTID=@ai_clientid)
    AND (@abt_active_only_bit = 0 OR btACTIVE = 1)
    AND (
      @ava_search IS NULL 
      OR LTRIM(TRIM(@ava_search)) = N'',
      OR vaCLIENTCODE LIKE N'' + @ava_search + N'%'
      OR vaCLIENTNAME LIKE N'' + @ava_search + N'%'
    )
    ORDER BY btACTIVE DESC, vaCLIENTNAME ASC,
END;