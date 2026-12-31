USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspJOBCheckIN
    @ai_jobid    INT,
    @ai_userid   INT,
    @ai_status   INT OUTPUT,
    @ava_message NVARCHAR(250) OUTPUT
AS
/*******************************************************************************
sspJOBCheckIN
----------------
Technician Check-In procedure:
1. Validate ticket exists, is assigned to @ai_userid, and is ready for check-in
2. Update JOB_TICKET (dtCHECKIN, siSTATUSID, dtUPDATED)
3. Insert JOB_STATUSLOG row
*******************************************************************************/
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @ldt_now            DATETIME2 = SYSUTCDATETIME(),
        @li_fromstatusid    SMALLINT = NULL,
        @li_assignedtechid  INT = NULL,
        @li_assignedstatid  SMALLINT = NULL,
        @li_inprogstatid    SMALLINT = NULL;

    SET @ai_status   = -1;
    SET @ava_message = N'Error trying to check in';

    SELECT @li_assignedstatid = siSTATUSID
    FROM dbo.JOB_STATUS WITH(NOLOCK)
    WHERE vaSTATUSCODE = N'ASSIGNED';

    SELECT @li_inprogstatid = siSTATUSID
    FROM dbo.JOB_STATUS WITH(NOLOCK)
    WHERE vaSTATUSCODE = N'INPROG';

    IF @li_inprogstatid IS NULL
    BEGIN
        SET @ai_status = -5;
        SET @ava_message = N'Status code INPROG not found';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRAN;

            -- Check if the job exist
            SELECT
                @li_fromstatusid   = siSTATUSID,
                @li_assignedtechid = iASSIGNEDTECHID
            FROM dbo.JOB_TICKET WITH(UPDLOCK, ROWLOCK)
            WHERE iJOBID = @ai_jobid;

            IF @li_fromstatusid IS NULL
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = -2;
                SET @ava_message = N'Job not found';
                RETURN;
            END;

            -- check if current job is assigned to the tech
            IF @li_assignedtechid IS NULL OR @li_assignedtechid <> @ai_userid
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = -6;
                SET @ava_message = N'You are not assigned to this job';
                RETURN;
            END;

            IF @li_fromstatusid <> @li_assignedstatid
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = -7;
                SET @ava_message = N'Job is not in ASSIGNED status';
                RETURN;
            END;

            UPDATE dbo.JOB_TICKET
            SET dtCHECKIN  = @ldt_now,
                siSTATUSID = @li_inprogstatid,
                dtUPDATED  = @ldt_now
            WHERE iJOBID = @ai_jobid;

            IF @@ROWCOUNT <> 1
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = -3;
                SET @ava_message = N'Error updating the job ticket table';
                RETURN;
            END;

            INSERT INTO dbo.JOB_STATUSLOG (
                iJOBID,
                siFROMSTATUS,
                siTOSTATUS,
                iACTIONBY,
                vaREMARKS,
                dtACTION
            )
            VALUES (
                @ai_jobid,
                @li_fromstatusid,
                @li_inprogstatid,
                @ai_userid,
                N'Technician checked in to the job',
                @ldt_now
            );

            IF @@ROWCOUNT <> 1
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status   = -4;
                SET @ava_message = N'Error logging the status change';
                RETURN;
            END;

        COMMIT TRAN;
        SET @ai_status   = 1;
        SET @ava_message = N'Check-in completed';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        SET @ai_status   = -99;
        SET @ava_message = ERROR_MESSAGE();
        RETURN;
    END CATCH;
END;
GO