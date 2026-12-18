USE TotoDB_v1;
GO

CREATE OR ALTER PROCEDURE dbo.sspAUDActivityInsert
  @ai_userid      INT,
  @ava_entity     NVARCHAR(20),
  @ai_entityid    INT,
  @ava_action     NVARCHAR(20),
  @ava_fusebox    NVARCHAR(20),
  @ava_fuseaction NVARCHAR(20),
  @ava_summary    NVARCHAR(255) = NULL
AS 
/*******************************************************************************
sspAUDActivityInsert
----------------
Helper SP to insert audit log.

Parameters:
            @as_loginId : Submitted username or email address

*******************************************************************************/
BEGIN
  SET NOCOUNT ON

  INSERT INTO dbo.AUD_ACTIVITYLOG(
    iUSERID, vaENTITY, iENTITYID, vaACTION, vaFUSEBOX, vaFUSEACTION, vaSUMMARY
  )VALUES(
    @ai_userid, @ava_entity, @ai_entityid, @ava_action, @ava_fusebox, @ava_fuseaction, @ava_summary
  );
END;
GO