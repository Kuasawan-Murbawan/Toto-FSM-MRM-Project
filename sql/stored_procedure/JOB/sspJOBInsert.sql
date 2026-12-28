USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspJOBInsert
    @ai_clientid        INT,
    @ai_liftid          INT,
    @ai_createdby       INT,
    @ai_assignedtechid  INT           = NULL,
    @asi_priority       SMALLINT      = NULL,
    @ava_jobtype        VARCHAR(2),
    @ava_reportedfault  NVARCHAR(500) = NULL,
    @ava_callername     NVARCHAR(200) = NULL,
    @ava_callerphone    NVARCHAR(20)  = NULL,
    @ava_issue          NVARCHAR(250) = NULL,
    @ava_solution       NVARCHAR(500) = NULL,
    @adt_assigned       DATETIME2(0)  = NULL,
    @adt_checkin        DATETIME2(0)  = NULL,
    @adt_completed      DATETIME2(0)  = NULL,

  -- Audit logs for JOB_STATUSLOG
  @ai_adminuserid     INT, -- separate because maybe in the future have different user id?
  @ava_remarks        NVARCHAR(250)   = NULL,   -- for logs (Ticket logged from client call)

  -- OUTPUT
  @ai_status          INT           OUTPUT,
  @ava_message        NVARCHAR(255) OUTPUT,
  @ava_newjobno       NVARCHAR(20)  OUTPUT
AS 
/*******************************************************************************
sspJOBSelect
----------------
Insert Job ticket
> How it works
    1. Fetch clientCode using clientID from CLI_CLIENT
    2. Fetch defaultPriority from job_type that specify each job_type and their priority
        - BD: Breakdown / Fault Call 2
        - EM: Emergency / Entrapment 3
        - IN: Inspection / Safety Audit 1
    3. Fetch 'OPEN' statusID from JOB_STATUS
    4. Fetch the latest value of last sequence from JOB_SEQ and +1 to it to get our currentSeq
    5. Update iLastSeq to currentSeq
    6. Create the vaJOBNO using CLIENT_CODE + JOB_TYPE + SEQ
    7. Insert Ticket
    8. Insert Log

Parameters:
            @ai_clientid          : user's prompt for client id
            @ava_search           : any searched inputs (vaJOBNO, vaREPORTEDFAULT, vaISSUE)

*******************************************************************************/
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON; --this will rollback all transaction if failed 
    
    SET @ai_status = -1;
    SET @ava_message = N'Failed to create job';
    SET @ava_newjobno = NULL;

    DECLARE 
        @ldt_now            DATETIME2(0) = SYSUTCDATETIME(),
        @lva_clientcode     NVARCHAR(15),
        @lsi_defaultpriority SMALLINT,
        @lsi_openstatusid   SMALLINT,
        @li_nextSeq         INT,
        @li_jobid           INT;

    BEGIN TRY
        BEGIN TRAN

            -- 1. Fetch Client Code
            SELECT @lva_clientcode = vaCLIENTCODE
            FROM dbo.CLI_CLIENT WITH(NOLOCK)
            WHERE iCLIENTID = @ai_clientid;

            IF @lva_clientcode IS NULL
                THROW 50010, 'Invalid or inactive client.', 1;

            -- 2. Fetch default priority (this is to replace if admin doesnt specify the priority)
            SELECT @lsi_defaultpriority = siDEFAULTPRIO
            FROM dbo.JOB_TYPE WITH (NOLOCK)
            WHERE vaJOBTYPE = @ava_jobtype;

            IF @lsi_defaultpriority IS NULL
                THROW 50011, 'Invalid job type. Allowed values: BD, EM, IN.', 1;

            -- Force EM to defeault priority if caller didn't explicitly override
            IF @asi_priority IS NULL
                SET @asi_priority = @lsi_defaultpriority;


            -- 3. Fetch 'OPEN' statusID
            SELECT @lsi_openstatusid = siSTATUSID
            FROM dbo.JOB_STATUS WITH (NOLOCK)
            WHERE vaSTATUSCODE = N'OPEN';


            -- 4. Fetch the latest sequence of the same client and jobtype
            SELECT @li_nextSeq = iLASTSEQ + 1
            FROM dbo.JOB_SEQ WITH (UPDLOCK, ROWLOCK)
            WHERE   iCLIENTID   = @ai_clientid
                AND vaJOBTYPE   = @ava_jobtype;

            -- If the data is not exist, create by starting from 1
            IF @li_nextSeq IS NULL
            BEGIN
                SET @li_nextSeq = 1;
                INSERT INTO dbo.JOB_SEQ(iCLIENTID, vaJOBTYPE, iLASTSEQ)
                VALUES (@ai_clientid, @ava_jobtype, @li_nextSeq);
            END;

            -- 5. If exist, update the iLASTSEQ, to be the current one
            ELSE
            BEGIN
                UPDATE dbo.JOB_SEQ
                SET iLASTSEQ = @li_nextSeq
                WHERE   iCLIENTID = @ai_clientid
                    AND vaJOBTYPE = @ava_jobtype;
            END;


            -- 6. Construct the JOB_NO using the format: {CLIENT}-{TYPE}-{SEQ}
            SET @ava_newjobno = CONCAT(
                REPLACE(@lva_clientcode, '_', ''),
                N'-',
                @ava_jobtype,
                N'-',
                -- add 000 in front of nextSeq, then only number 3 from the right
                RIGHT(N'000' + CAST(@li_nextSeq AS VARCHAR(10)), 3)
            )
                

            INSERT INTO dbo.JOB_TICKET (
                  vaJOBNO, 
                  iCLIENTID, 
                  iLIFTID, 
                  iCREATEDBY, 
                  iASSIGNEDTECHID,
                  siSTATUSID, 
                  siPRIORITY, 
                  vaJOBTYPE,
                  vaREPORTEDFAULT, 
                  vaCALLERNAME,
                  vaCALLERPHONE,
                  dtCREATED
              )
              VALUES (
                  @ava_newjobno, 
                  @ai_clientid, 
                  @ai_liftid, 
                  @ai_createdby, 
                  @ai_assignedtechid,
                  @lsi_openstatusid, 
                  @asi_priority, 
                  @ava_jobtype,
                  @ava_reportedfault,
                  @ava_callername,
                  @ava_callerphone,
                  @ldt_now
              );

            SET @li_jobid = CAST(SCOPE_IDENTITY() AS INT);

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
              @lsi_openstatusid, -- TODO: use status code for JOB_STATUSLOG to make it more readable
              @ai_adminuserid,
              COALESCE(NULLIF(@ava_remarks, N''), N'Ticket Created.'), -- COALESCE: if null, use the string provided, but dont check if empty, so use NULLIF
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
        SET @ava_newjobno = NULL;
    END CATCH;
END
GO