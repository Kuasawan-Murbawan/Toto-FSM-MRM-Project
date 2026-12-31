USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspJOBGetDetails
  @ai_jobid INT = NULL

AS
/*******************************************************************************
sspJOBSelect
----------------
Fetch a Job full details.

Parameters:
            @ai_jobid          : user's prompt for job id

*******************************************************************************/
BEGIN
    SET NOCOUNT ON;

    SELECT 
      J.iJOBID,
      J.vaJOBNO,
      J.iCLIENTID,
      C.vaCLIENTCODE,
      C.vaCLIENTNAME,
      C.vaADDRESS,
      C.vaCONTACTNAME AS vaCLIENTCONTACTNAME,
      C.vaCONTACTPHONE AS vaCLIENTPHONE,
      J.iCREATEDBY,
      UC.vaFULLNAME AS vaCREATEDBYNAME,
      UC.vaEMAIL AS vaCREATEDBYUSEREMAIL,
      J.iASSIGNEDTECHID,
      UT.vaFULLNAME AS vaTECHNAME,
      UT.vaPHONE AS vaTECHPHONE,
      J.siSTATUSID,
      S.vaSTATUSCODE,
      S.vaSTATUSNAME,
      S.btTERMINAL,
      L.iLIFTID,
      L.vaBUILDINGBLOCK,
      L.vaLIFTLABEL,
      J.vaJOBTYPE,
      T.vaTYPENAME,
      J.siPRIORITY,
      J.vaREPORTEDFAULT,
      J.vaCALLERNAME,
      J.vaCALLERPHONE,
      J.vaISSUE,
      J.vaSOLUTION,
      J.vaREMARKS,
      J.dtASSIGNED,
      J.dtCHECKIN,
      J.dtCOMPLETED,
      J.dtCREATED
    FROM dbo.JOB_TICKET J WITH(NOLOCK)
    INNER JOIN dbo.CLI_CLIENT C WITH(NOLOCK)
    ON J.iCLIENTID = C.iCLIENTID
    LEFT JOIN dbo.AST_LIFT L WITH(NOLOCK)
    ON J.iLIFTID = L.iLIFTID
    LEFT JOIN dbo.JOB_STATUS S WITH(NOLOCK)
    ON J.siSTATUSID = S.siSTATUSID
    LEFT JOIN dbo.JOB_TYPE T WITH(NOLOCK)
    ON J.vaJOBTYPE = T.vaJOBTYPE
    LEFT JOIN dbo.USR_USER UC WITH(NOLOCK)
    ON J.iCREATEDBY = UC.iUSERID
    LEFT JOIN dbo.USR_USER UT WITH(NOLOCK)
    ON J.iASSIGNEDTECHID = UT.iUSERID
    WHERE J.iJOBID = @ai_jobid;
END;
GO