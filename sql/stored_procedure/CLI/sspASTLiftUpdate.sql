CREATE OR ALTER PROCEDURE dbo.sspASTLiftUpdate
    @ai_liftid      INT,
    @ai_clientid    INT,
    @ai_userid      INT,
    @ava_fusebox    NVARCHAR(20)  = N'cli',
    @ava_fuseaction NVARCHAR(50)  = N'act_toggle_lift',
    @ai_status      INT OUTPUT,
    @ava_message    NVARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ai_status = -1;
    SET @ava_message = N'Failed to toggle lift status.';

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @oldActive BIT, 
                @newActive BIT, 
                @block NVARCHAR(50), 
                @label NVARCHAR(50), 
                @code NVARCHAR(20);
    
        SELECT
            @oldActive = btACTIVE,
            @block     = vaBUILDINGBLOCK,
            @label     = vaLIFTLABEL,
            @code      = vaCLIENTCODE
        FROM dbo.AST_LIFT WITH (UPDLOCK, ROWLOCK)
        WHERE iLIFTID = @ai_liftid AND iCLIENTID = @ai_clientid;

        IF @oldActive IS NULL
        BEGIN
            ROLLBACK TRAN;
            SET @ai_status = -2;
            SET @ava_message = N'Lift not found.';
            RETURN;
        END;

        SET @newActive = CASE WHEN @oldActive = 1 THEN 0 ELSE 1 END;

        UPDATE dbo.AST_LIFT
        SET btACTIVE   = @newActive,
            dtUPDATED  = SYSUTCDATETIME(),
            iUPDATEDBY = @ai_userid
        WHERE iLIFTID = @ai_liftid AND iCLIENTID = @ai_clientid;

        DECLARE @action NVARCHAR(20) = CASE WHEN @newActive = 0 THEN N'DEACTIVATE' ELSE N'ACTIVATE' END;
        DECLARE @summary NVARCHAR(255) = @code + N' - ' + @block + N' / ' + @label + N' -> ' + @action;

        EXEC dbo.sspAUDActivityInsert
            @ai_userid      = @ai_userid,
            @ava_entity     = N'LIFT',
            @ai_entityid    = @ai_liftid,
            @ava_action     = @action,
            @ava_fusebox    = @ava_fusebox,
            @ava_fuseaction = @ava_fuseaction,
            @ava_summary    = @summary;

        COMMIT TRAN;
        SET @ai_status = 0;
        SET @ava_message = N'Lift ' + LOWER(@action) + N'd.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        SET @ai_status = -99;
        SET @ava_message = ERROR_MESSAGE();
    END CATCH;
END;
GO