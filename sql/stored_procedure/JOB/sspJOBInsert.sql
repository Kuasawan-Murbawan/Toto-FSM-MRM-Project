USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspJOBInsert
  @ai_clientid        INT           NOT NULL,
  @ai_liftid          INT           NOT NULL,
  @ai_createdby       INT           NOT NULL,
  @ai_assignedtechid  INT           NULL,
  @asi_statusid       SMALLINT      NOT NULL,
  @asi_priority       SMALLINT      NOT NULL,
  @ava_jobtype        NVARCHAR(2)   NOT NULL,
  @ava_reportedfault  NVARCHAR(500) NULL,
  @ava_callername     NVARCHAR(200) NULL,
  @ava_callerphone    NVARCHAR(20)  NULL,
  @ava_issue          NVARCHAR(250) NULL,
  @ava_solution       NVARCHAR(500) NULL,
  @adt_assigned       DATETIME2(0)  NULL,
  @adt_checkin        DATETIME2(0)  NULL,
  @adt_completed      DATETIME2(0)  NULL,

  -- Audit logs for JOB_STATUSLOG
  @ai_adminuserid     INT           NOT NULL, -- separate because maybe in the future have different user id?
  @ava_remarks        NVARCHAR(250) NULL,   -- for logs (Ticket logged from client call)

  -- OUTPUT
  @ai_status          INT           OUTPUT,
  @ava_message        NVARCHAR(255) OUTPUT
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
    SET @ai_status = -1;
    SET @ava_message = N'Failed to create job';

    DECLARE @lva_jobno NVARCHAR(20) = N'';
    DECLARE @ldt_now DATETIME2(0) = SYSUTCDATETIME();

    BEGIN TRY
        BEGIN TRAN

            INSERT INTO dbo.JOB_TICKET (
                  vaJOBNO, 
                  iCLIENTID, 
                  iLIFTID, 
                  iCREATEDBY, 
                  iASSIGNEDTECHID,
                  siSTATUSID, 
                  siPRIORITY, 
                  vaREPORTEDFAULT, 
                  vaCALLERNAME,
                  vaCALLERPHONE,
                  dtCREATED
              )
              VALUES (
                  @lva_jobno, 
                  @ai_clientid, 
                  @ai_liftid, 
                  @ai_createdby, 
                  @ai_assignedtechid,
                  @asi_statusid, 
                  @asi_priority, 
                  @ava_reportedfault,
                  @ava_callername,
                  @ava_callerphone,
                  @ldt_now
              );
            
            IF @@ERROR <> 0 OR @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status = -2;
                SET @ava_message = N'Executed but 0 rows affected';
                RETURN;
            END;

            DECLARE @li_jobid INT = CAST(SCOPE_IDENTITY() AS INT);

            INSERT INTO dbo.JOB_STATUSLOG(
              iJOBID,
              siFROMSTATUS,
              siTOSTATUS,
              iACTIONBY,
              vaREMARKS,
              dtACTION
            )VALUES(
              @li_jobid,
              NULL,
              'OPEN',
              @ai_adminuserid,
              @ava_remarks,
              @ldt_now
            );
        COMMIT TRAN;
        SET @ai_status = 0; 
        SET @ava_message = N'Job created successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        SET @ai_status = -99;
        SET @ava_message = ERROR_MESSAGE();
    END CATCH;
END
GO