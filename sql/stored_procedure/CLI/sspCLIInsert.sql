USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspCLIInsert
    @ava_clientcode    NVARCHAR(20)  ,
    @ava_clientname    NVARCHAR(150) ,
    @ava_address       NVARCHAR(255) ,
    @ava_contactname   NVARCHAR(100) ,
    @ava_contactphone  NVARCHAR(30)  ,
    -- AUDIT ssp vars
    @ai_userid        INT,
    @ava_entity       NVARCHAR(20),
    @ai_entityid      INT,
    @ava_action       NVARCHAR(20),
    @ava_fusebox      NVARCHAR(20) = N'cli',
    @ava_fuseaction   NVARCHAR(20) = N'act_save',
    -- OUTPUT vars
    @ai_new_clientid    INT OUTPUT,
    @ai_status          INT OUTPUT,
    @ava_message        NVARCHAR(255) OUTPUT
AS
/*******************************************************************************
sspCLIInsert
----------------
Insert client procedure.
Insert into CLI_CLIENT & call sspAUDActivityInsert

Parameters:
            @as_loginId : Submitted username or email address

*******************************************************************************/

BEGIN
  SET NOCOUNT ON
  SET @ai_new_clientid = 0;
  SET @ai_status = -1;
  SET @ava_message = N'Failed to create client.';

  IF EXISTS(SELECT 1 FROM dbo.CLI_CLIENT WITH (NOLOCK) WHERE vaCLIENTCODE = @ava_clientcode)
  BEGIN
    SET @ai_status = -2;
    SET @ava_message = N'Client code already exists.'
  END;

  BEGIN TRY

    BEGIN TRAN
      INSERT INTO dbo.CLI_CLIENT(
        vaCLIENTCODE, vaCLIENTNAME, vaADDRESS, vaCONTACTNAME, vaCONTACTPHONE,
            btACTIVE, iCREATEDBY, iUPDATEDBY
      )VALUES(
        @ava_clientcode, @ava_clientname, @ava_address, @ava_contactname, @ava_contactphone,
        1, @ai_userid, @ai_userid
      );

      --  TODO: WHAT IS SCOPE_IDENTITY
      SET @ai_new_clientid = SCOPE_IDENTITY();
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
    SET @ai_status = 0;
    SET @ava_message = N'Client created successfully.'
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 
      ROLLBACK TRAN;
      SET @ai_status = -99;
      SET @ava_message = ERROR_MESSAGE();   
  END CATCH;
END;
GO