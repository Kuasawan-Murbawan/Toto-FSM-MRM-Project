USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspJOBAssign
    @ai_jobid        INT,
    @ai_assigntechid INT,
    @ai_userid       INT,

    @ai_status       INT           OUTPUT,
    @ava_message     NVARCHAR(250) OUTPUT
AS
/*******************************************************************************
sspJOBAssign
----------------
1. Assign a technician to an existing job ticket, 
2. update status to ASSIGNED,
3. write an audit entry via sspJOBStatusLogInsert.
*******************************************************************************/
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @lva_jobno            NVARCHAR(30)  = NULL,
        @ldt_now              DATETIME2(0)  = SYSUTCDATETIME(),
        @lva_techusername     NVARCHAR(100) = NULL,
        @lsi_prevstatusid     SMALLINT      = NULL,
        @lsi_openstatusid     SMALLINT      = NULL,
        @lsi_assignedstatusid SMALLINT      = NULL,
        @li_log_status        INT           = -1,
        @lva_log_message      NVARCHAR(255) = NULL,
        @li_new_log_id        INT           = NULL;

    SET @ai_status   = -1;
    SET @ava_message = N'Failed to assign technician.';

    IF @ai_jobid IS NULL OR @ai_assigntechid IS NULL
    BEGIN
        SET @ai_status   = -2;
        SET @ava_message = N'Job ID and Technician ID are required.';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRAN;

            -- Lock and fetch existing job
            SELECT
                @lva_jobno        = vaJOBNO,
                @lsi_prevstatusid = siSTATUSID
            FROM dbo.JOB_TICKET WITH (UPDLOCK, ROWLOCK)
            WHERE iJOBID = @ai_jobid;

            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = -2;
                SET @ava_message = N'Job ticket not found.';
                RETURN;
            END;

            -- Verify active technician exists
            SELECT @lva_techusername = vaUSERNAME
            FROM dbo.USR_USER WITH (NOLOCK)
            WHERE iUSERID  = @ai_assigntechid
              AND btACTIVE = 1;

            IF @lva_techusername IS NULL
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = -3;
                SET @ava_message = N'Active technician not found.';
                RETURN;
            END;

            -- Lookup status IDs
            SELECT @lsi_openstatusid = siSTATUSID
            FROM dbo.JOB_STATUS WITH (NOLOCK)
            WHERE vaSTATUSCODE = N'OPEN';

            SELECT @lsi_assignedstatusid = siSTATUSID
            FROM dbo.JOB_STATUS WITH (NOLOCK)
            WHERE vaSTATUSCODE = N'ASSIGNED';

            IF @lsi_assignedstatusid IS NULL
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = -4;
                SET @ava_message = N'ASSIGNED status configuration missing.';
                RETURN;
            END;

            -- Update assignment and status
            UPDATE dbo.JOB_TICKET
            SET iASSIGNEDTECHID = @ai_assigntechid,
                siSTATUSID      = @lsi_assignedstatusid,
                dtASSIGNED      = COALESCE(dtASSIGNED, @ldt_now),
                dtUPDATED       = @ldt_now
            WHERE iJOBID = @ai_jobid;

            -- Log status change
            DECLARE @lsi_fromstatus SMALLINT = COALESCE(@lsi_prevstatusid, @lsi_openstatusid);

            EXEC dbo.sspJOBStatusLogInsert
                @ai_jobid       = @ai_jobid,
                @asi_fromstatus = @lsi_fromstatus,
                @asi_tostatus   = @lsi_assignedstatusid,
                @ai_actionby    = @ai_userid,
                @ava_remarks    = N'Assigned technician to job.',
                @adt_action     = @ldt_now,
                @ai_status      = @li_log_status   OUTPUT,
                @ava_message    = @lva_log_message OUTPUT,
                @ai_newlogid    = @li_new_log_id    OUTPUT;

            IF @li_log_status <> 0
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = @li_log_status;
                SET @ava_message = COALESCE(@lva_log_message, N'Failed to log status change.');
                RETURN;
            END;

            COMMIT TRAN;
            SET @ai_status   = 0;
            SET @ava_message = N'Technician assigned to job ' + COALESCE(@lva_jobno, N'') + N'.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        SET @ai_status   = -99;
        SET @ava_message = ERROR_MESSAGE();
    END CATCH;
END;
GO