USE Totodb_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspCLIUpdate
  @ai_clientid      INT,
  @ava_clientcode   NVARCHAR(20),
  @ava_clientname   NVARCHAR(150),  
  @ava_address      NVARCHAR(255) = NULL,
  @ava_contactname  NVARCHAR(100) = NULL,
  @ava_contactphone NVARCHAR(30) = NULL,
  @abt_active       BIT,

  -- Audit Log
  @ai_userid        INT,
  @ava_fusebox      NVARCHAR(20)  = N'cli',
  @ava_fuseaction   NVARCHAR(50)  = N'act_update',

  -- OUtput
  @ai_status        INT OUTPUT,
  @ava_message      NVARCHAR(255) OUTPUT

AS
/*******************************************************************************
sspCLIUpdate
----------------
Update client.
Update values from CLI_CLIENT & call sspAUDActivityInsert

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
  SET @ai_status = -1;
  SET @ava_message  = N'Failed to update client';

  IF NOT EXISTS(
    SELECT 1
    FROM dbo.CLI_CLIENT WITH(NOLOCK)
    WHERE iCLIENTID = @ai_clientid
  )
  BEGIN
    SET @ai_status = -2;
    SET @ava_message = N'Client not found';
    RETURN;
  END;

  BEGIN TRY
    BEGIN TRAN;

      UPDATE dbo.CLI_CLIENT
      SET vaCLIENTNAME    = @ava_clientname,
          vaADDRESS       = @ava_address,
          vaCONTACTNAME   = @ava_contactname,
          vaCONTACTPHONE  = @ava_contactphone,
          btACTIVE        = @abt_active
      WHERE
        iCLIENTID = @ai_clientid;

      IF @@ERROR <> 0 OR @@ROWCOUNT = 0
      BEGIN
        ROLLBACK TRAN;
        SET @ai_status = -3;
        SET @ava_message = N'Client update did not affect any rows';
        RETURN;
      END;

      DECLARE @summary NVARCHAR(255) =  N'entityID: clientID - ' + @ava_clientname;

      EXEC dbo.sspAUDActivityInsert
          @ai_userid      = @ai_userid,
          @ava_entity     = N'CLIENT',
          @ai_entityid    = @ai_clientid,
          @ava_action     = N'UPDATE',
          @ava_fusebox    = @ava_fusebox,
          @ava_fuseaction = @ava_fuseaction,
          @ava_summary    = @summary;

    COMMIT TRAN;

    SET @ai_status = 0;
    SET @ava_message = N'Client Updated successfully';
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0
      ROLLBACK TRAN;

    set @ai_status = -99;
    set @ava_message = ERROR_MESSAGE();
  END CATCH;
END;
GO