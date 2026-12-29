USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspJOBStatusLogInsert
    @ai_jobid         INT,
    @asi_fromstatus   SMALLINT      = NULL,
    @asi_tostatus     SMALLINT,
    @ai_actionby      INT,
    @ava_remarks      NVARCHAR(250) = NULL,
    @adt_action       DATETIME2(0)  = NULL,

    -- OUTPUT
    @ai_status        INT           OUTPUT,
    @ava_message      NVARCHAR(255) OUTPUT,
    @ai_newlogid      INT           OUTPUT
AS
/*******************************************************************************
dbo.sspJOBStatusLogInsert
-------------------------
Inserts a transition audit into JOB_STATUSLOG.

*******************************************************************************/
BEGIN
    SET NOCOUNT ON;

    SET @ai_status   = -1;
    SET @ava_message = N'Failed to insert status log.';
    SET @ai_newlogid = NULL;

    BEGIN TRY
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
            @asi_fromstatus,
            @asi_tostatus,
            @ai_actionby,
            COALESCE(NULLIF(@ava_remarks, N''), N'Status updated.'),
            COALESCE(@adt_action, SYSUTCDATETIME())
        );

        SET @ai_newlogid = CAST(SCOPE_IDENTITY() AS INT);
        SET @ai_status   = 0;
        SET @ava_message = N'Status log inserted.';
    END TRY
    BEGIN CATCH
        SET @ai_status   = -99;
        SET @ava_message = ERROR_MESSAGE();
        SET @ai_newlogid = NULL;
    END CATCH;
END;
GO