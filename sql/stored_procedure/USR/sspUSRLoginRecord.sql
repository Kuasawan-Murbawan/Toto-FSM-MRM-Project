CREATE OR ALTER PROCEDURE dbo.sspUSRLoginRecord
    @ai_userID     INT,
    @as_action     NVARCHAR(50),
    @as_fusebox    NVARCHAR(30),
    @as_fuseaction NVARCHAR(50),
    @as_remarks    NVARCHAR(500),
    @ab_success    BIT,
    @ab_updateLastLogin BIT,
    @ai_result     INT OUTPUT
AS
/*******************************************************************************
sspUSRLoginRecord
-----------------
Records a login audit entry in USR_AUDITLOG and optionally updates dtLASTLOGIN.
Parameters:
  @ai_userID        : Target user ID
  @as_action        : Audit action code (e.g., LOGIN)
  @as_fusebox       : Fusebox circuit name
  @as_fuseaction    : Fuseaction name
  @as_remarks       : Audit remarks
  @ab_success       : 1 for success, 0 for failure
  @ab_updateLastLogin : 1 to update USR_USER.dtLASTLOGIN, 0 otherwise
  @ai_result        : Output status code
Return Values:
   1 : Success
  -1 : Row count or audit insert validation failed
  -2 : Unexpected SQL error
*******************************************************************************/
BEGIN
    SET NOCOUNT ON;

    DECLARE @ldt_now    DATETIME = GETDATE();
    DECLARE @li_rowcnt  INT = 0;

    SET @ai_result = -2;

    BEGIN TRAN;
    SAVE TRAN SSP_USRLOGINRECORD;

    BEGIN TRY
        IF @ab_updateLastLogin = 1
        BEGIN
            UPDATE dbo.USR_USER
            SET dtLASTLOGIN = @ldt_now,
                dtUPDATED = @ldt_now
            WHERE iUSERID = @ai_userID;

            SET @li_rowcnt = @@ROWCOUNT;

            IF (@@ERROR <> 0 OR @li_rowcnt <> 1)
            BEGIN
                ROLLBACK TRAN SSP_USRLOGINRECORD;
                COMMIT TRAN;
                SET @ai_result = -1;
                RETURN -1;
            END;
        END;

        INSERT INTO dbo.USR_AUDITLOG (
            iUSERID,
            vaACTION,
            vaFUSEBOX,
            vaFUSEACTION,
            vaREMARKS,
            btSUCCESS,
            dtACTION
        )
        VALUES (
            @ai_userID,
            @as_action,
            @as_fusebox,
            @as_fuseaction,
            @as_remarks,
            @ab_success,
            @ldt_now
        );

        SET @li_rowcnt = @@ROWCOUNT;

        IF (@@ERROR <> 0 OR @li_rowcnt <> 1)
        BEGIN
            ROLLBACK TRAN SSP_USRLOGINRECORD;
            COMMIT TRAN;
            SET @ai_result = -1;
            RETURN -1;
        END;

        COMMIT TRAN;
        SET @ai_result = 1;
        RETURN 1;
    END TRY
    BEGIN CATCH
        IF (@@TRANCOUNT > 0)
        BEGIN
            ROLLBACK TRAN SSP_USRLOGINRECORD;
            COMMIT TRAN;
        END;

        SET @ai_result = -2;
        RETURN -2;
    END CATCH;
END;
GO