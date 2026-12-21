USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspCLIInsert
    @ava_clientcode    NVARCHAR(20),
    @ava_clientname    NVARCHAR(150),
    @ava_address       NVARCHAR(255) = NULL,
    @ava_contactname   NVARCHAR(100) = NULL,
    @ava_contactphone  NVARCHAR(30)  = NULL,
    @ai_userid         INT,
    @ava_fusebox       NVARCHAR(20)  = N'cli',
    @ava_fuseaction    NVARCHAR(50)  = N'act_save',
    @ai_new_clientid   INT OUTPUT,
    @ai_status         INT OUTPUT,
    @ava_message       NVARCHAR(255) OUTPUT
AS
/*******************************************************************************
sspCLIInsert
----------------
Insert client procedure.
Insert into CLI_CLIENT & call sspAUDActivityInsert

Parameters:
            @ava_clientcode   : centralized official code for each client
            @ava_clientname   : client's name 
            @ava_address      : client's address 
            @ava_contactname  : pic name
            @ava_contactphone : contact pic 
            @ava_fusebox      : take note of the fusebox for auditlog 
            @ava_fuseaction   : take note fuseaction for auditlog
*******************************************************************************/
BEGIN
    SET NOCOUNT ON;

    SET @ai_new_clientid = 0;
    SET @ai_status       = -1;
    SET @ava_message     = N'Failed to create client.';

    IF EXISTS (
        SELECT 1
        FROM dbo.CLI_CLIENT WITH (NOLOCK)
        WHERE vaCLIENTCODE = @ava_clientcode
    )
    BEGIN
        SET @ai_status   = -2;
        SET @ava_message = N'Client code already exists.';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRAN;

        INSERT INTO dbo.CLI_CLIENT (
            vaCLIENTCODE,
            vaCLIENTNAME,
            vaADDRESS,
            vaCONTACTNAME,
            vaCONTACTPHONE,
            btACTIVE,
            iCREATEDBY,
            iUPDATEDBY
        )
        VALUES (
            @ava_clientcode,
            @ava_clientname,
            @ava_address,
            @ava_contactname,
            @ava_contactphone,
            1,
            @ai_userid,
            @ai_userid
        );

        IF @@ERROR <> 0 OR @@ROWCOUNT = 0
        BEGIN
            ROLLBACK TRAN;
            SET @ai_status   = -3;
            SET @ava_message = N'Client insert did not affect any rows.';
            RETURN;
        END;

        SET @ai_new_clientid = CAST(SCOPE_IDENTITY() AS INT);

        DECLARE @summary NVARCHAR(255) = @ava_clientcode + N' - ' + @ava_clientname;

        EXEC dbo.sspAUDActivityInsert
            @ai_userid      = @ai_userid,
            @ava_entity     = N'CLIENT',
            @ai_entityid    = @ai_new_clientid,
            @ava_action     = N'INSERT',
            @ava_fusebox    = @ava_fusebox,
            @ava_fuseaction = @ava_fuseaction,
            @ava_summary    = @summary;

        COMMIT TRAN;

        SET @ai_status   = 0;
        SET @ava_message = N'Client created successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        SET @ai_status   = -99;
        SET @ava_message = ERROR_MESSAGE();
    END CATCH;
END;
GO