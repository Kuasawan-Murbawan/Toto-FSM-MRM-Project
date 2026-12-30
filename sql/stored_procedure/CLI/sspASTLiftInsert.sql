USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspASTLiftInsert
    @ai_clientid      INT,
    @ava_buildingblock NVARCHAR(50),
    @ava_liftlabel    NVARCHAR(50),
    @abt_active       BIT,
    @ava_clientcode   NVARCHAR(20),

    @ai_userid         INT,
    @ava_fusebox       NVARCHAR(20)  = N'cli',
    @ava_fuseaction    NVARCHAR(50)  = N'act_save',
    @ai_status         INT OUTPUT,
    @ava_message       NVARCHAR(255) OUTPUT
AS
/*******************************************************************************
sspASTLiftInsert
----------------
Insert new asset lift.
Insert into AST_LIFT & call sspAUDActivityInsert

Parameters:
            @ai_clientid
            @ava_buildingblock
            @ava_liftlabel
            @abt_active
            @ava_clientcode   : centralized official code for each client

            @ava_fusebox      : take note of the fusebox for auditlog 
            @ava_fuseaction   : take note fuseaction for auditlog
*******************************************************************************/
BEGIN
    SET NOCOUNT ON;

    SET @ai_status = -1;
    SET @ava_message = N'Failed to create asset';

    IF EXISTS (
      SELECT 1 
      FROM dbo.AST_LIFT WITH(NOLOCK)
      WHERE iCLIENTID = @ai_clientid
        AND vaBUILDINGBLOCK = @ava_buildingblock
        AND vaLIFTLABEL = @ava_liftlabel
    )
    BEGIN
        SET @ai_status = -2;
        SET @ava_message = N'Duplicated Lift detected';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRAN
            
            INSERT INTO dbo.AST_LIFT(
              iCLIENTID,
              vaBUILDINGBLOCK,
              vaLIFTLABEL,
              btACTIVE,
              iCREATEDBY,
              vaCLIENTCODE
            )
            VALUES (
              @ai_clientid,
              @ava_buildingblock,
              @ava_liftlabel,
              @abt_active,
              @ai_userid,
              @ava_clientcode
            );

            IF @@ERROR <> 0 OR @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRAN;
                SET @ai_status = -3;
                SET @ava_message = N'Executed but 0 rows affected';
                RETURN;
            END;
          
            DECLARE @ai_new_liftid INT = CAST(SCOPE_IDENTITY() AS INT);
            DECLARE @summary NVARCHAR(255) = N'Client: ' + CAST(@ai_clientid AS NVARCHAR(10)) + N' - ' + @ava_clientcode;

            EXEC dbo.sspAUDActivityInsert
                @ai_userid  = @ai_userid,
                @ava_entity     = N'LIFT',
                @ai_entityid    = @ai_new_liftid,
                @ava_action     = N'INSERT',
                @ava_fusebox    = @ava_fusebox,
                @ava_fuseaction = @ava_fuseaction,
                @ava_summary    = @summary;
            
        COMMIT TRAN;
        SET @ai_status   = 0;
        SET @ava_message = N'Lift created successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        SET @ai_status   = -99;
        SET @ava_message = ERROR_MESSAGE();
    END CATCH;
END;
GO