USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspJOBHardDelete
    @ai_jobid INT
AS
/*******************************************************************************
sspJOBHardDelete
----------------
Hard-delete a job ticket and its status logs.

==== ONLY FOR DEV =======
*******************************************************************************/
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

            DELETE FROM dbo.JOB_STATUSLOG
            WHERE iJOBID = @ai_jobid;

            DELETE FROM dbo.JOB_TICKET
            WHERE iJOBID = @ai_jobid;

            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRAN;
                RETURN;
            END;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO