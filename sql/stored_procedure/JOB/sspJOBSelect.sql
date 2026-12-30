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
      J.iJOBID,
      J.vaJOBNO,
      J.iCLIENTID,
      J.iLIFTID,
      J.iASSIGNEDTECHID,
      J.siSTATUSID,
      J.siPRIORITY,
      J.vaREPORTEDFAULT,
      J.dtCREATED,
      C.vaCLIENTCODE,
      C.vaCLIENTNAME,
      L.vaLIFTLABEL,
	    J.vaJOBTYPE,
	    T.vaTYPENAME,
      S.vaSTATUSNAME
    FROM dbo.JOB_TICKET J WITH(NOLOCK)
    INNER JOIN dbo.CLI_CLIENT C WITH(NOLOCK)
      ON J.iCLIENTID = C.iCLIENTID
    LEFT JOIN dbo.AST_LIFT L WITH(NOLOCK)
      ON J.iLIFTID = L.iLIFTID
    LEFT JOIN dbo.JOB_STATUS S WITH(NOLOCK)
      ON J.siSTATUSID = S.siSTATUSID
    LEFT JOIN dbo.JOB_TYPE T WITH(NOLOCK)
		  ON J.vaJOBTYPE = T.vaJOBTYPE
    WHERE (@ai_clientid IS NULL OR @ai_clientid = 0 OR J.iCLIENTID = @ai_clientid)
    ORDER BY J.dtCREATED DESC;
END;
GO