USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspJOBSelect
    @ai_clientid    INT = NULL,
    @ava_search     NVARCHAR(50) = NULL
AS
/*******************************************************************************
sspJOBSelect
----------------
Fetch Job details.
Can be searched or by Client ID
TODO: separate by terminal, by date

Parameters:
            @ai_clientid          : user's prompt for client id
            @ava_search           : any searched inputs (vaJOBNO, vaREPORTEDFAULT, vaISSUE)

*******************************************************************************/
BEGIN
    SET NOCOUNT ON;

    SELECT
      J.iJIOID,
      J.vaJOBNO,
      J.iCLIENTID,
      J.iLIFTID,
      J.iASSIGNEDTECHID,
      J.siSTATUSID,
      J.siPRIORITY,
      J.vaREPORTEDFAULT,
      J.dtCREATED
    FROM dbo.JOB_TICKET J WITH(NOLOCK)
    WHERE @ai_clientid IS NULL OR iCLIENTID = @ai_clientid
    ORDER BY dtCREATED DESC;
END;
GO