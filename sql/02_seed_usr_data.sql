USE TotoDB_v1;
GO

SET NOCOUNT ON;

------------------------------------------------------------
-- 1. Seed dbo.USR_ROLE
------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.USR_ROLE WHERE vaROLECODE = N'ADMIN')
BEGIN
    INSERT INTO dbo.USR_ROLE (vaROLECODE, vaROLENAME, iPERMMASK, btACTIVE)
    VALUES (N'ADMIN', N'System Administrator', 15, 1);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.USR_ROLE WHERE vaROLECODE = N'MGR')
BEGIN
    INSERT INTO dbo.USR_ROLE (vaROLECODE, vaROLENAME, iPERMMASK, btACTIVE)
    VALUES (N'MGR', N'Operations Manager', 7, 1);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.USR_ROLE WHERE vaROLECODE = N'USER')
BEGIN
    INSERT INTO dbo.USR_ROLE (vaROLECODE, vaROLENAME, iPERMMASK, btACTIVE)
    VALUES (N'USER', N'Standard User', 1, 1);
END;
GO

------------------------------------------------------------
-- 2. Seed dbo.USR_USER (test password: test123)
-- Uses SHA-256 of 'test123' -> ecd71870d1963316a97e3ac3408c9835ad8cf0f3c1bc703527c30265534f75ae
------------------------------------------------------------
DECLARE @AdminRoleID SMALLINT = (SELECT siROLEID FROM dbo.USR_ROLE WHERE vaROLECODE = N'ADMIN');
DECLARE @MgrRoleID   SMALLINT = (SELECT siROLEID FROM dbo.USR_ROLE WHERE vaROLECODE = N'MGR');
DECLARE @UserRoleID  SMALLINT = (SELECT siROLEID FROM dbo.USR_ROLE WHERE vaROLECODE = N'USER');

DECLARE @TestSalt NVARCHAR(64)  = N'sample_salt_test_01';
DECLARE @TestHash NVARCHAR(128) = N'ecd71870d1963316a97e3ac3408c9835ad8cf0f3c1bc703527c30265534f75ae';

IF @AdminRoleID IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.USR_USER WHERE vaUSERNAME = N'admin' OR vaEMAIL = N'admin@example.local')
BEGIN
    INSERT INTO dbo.USR_USER (
        siROLEID, iCLIENTID, vaUSERNAME, vaFULLNAME, vaEMAIL, vaPHONE,
        vaPASSHASH, vaPASSSALT, iCONTACTMASK, btACTIVE, dtLASTLOGIN
    )
    VALUES (
        @AdminRoleID, 1, N'admin', N'System Admin', N'admin@example.local', N'+60123456789',
        @TestHash, @TestSalt, 5, 1, GETDATE()
    );
END;

IF @MgrRoleID IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.USR_USER WHERE vaUSERNAME = N'manager1' OR vaEMAIL = N'manager1@example.local')
BEGIN
    INSERT INTO dbo.USR_USER (
        siROLEID, iCLIENTID, vaUSERNAME, vaFULLNAME, vaEMAIL, vaPHONE,
        vaPASSHASH, vaPASSSALT, iCONTACTMASK, btACTIVE, dtLASTLOGIN
    )
    VALUES (
        @MgrRoleID, 1, N'manager1', N'Alex Tan', N'manager1@example.local', N'+60198765432',
        @TestHash, @TestSalt, 3, 1, NULL
    );
END;

IF @UserRoleID IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.USR_USER WHERE vaUSERNAME = N'user1' OR vaEMAIL = N'user1@example.local')
BEGIN
    INSERT INTO dbo.USR_USER (
        siROLEID, iCLIENTID, vaUSERNAME, vaFULLNAME, vaEMAIL, vaPHONE,
        vaPASSHASH, vaPASSSALT, iCONTACTMASK, btACTIVE, dtLASTLOGIN
    )
    VALUES (
        @UserRoleID, 1, N'user1', N'Nurul Aisyah', N'user1@example.local', NULL,
        @TestHash, @TestSalt, 1, 1, NULL
    );
END;
GO

------------------------------------------------------------
-- 3. Seed dbo.USR_AUDITLOG
------------------------------------------------------------
DECLARE @AdminUserID INT = (SELECT iUSERID FROM dbo.USR_USER WHERE vaUSERNAME = N'admin');
DECLARE @User1ID     INT = (SELECT iUSERID FROM dbo.USR_USER WHERE vaUSERNAME = N'user1');

IF @AdminUserID IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.USR_AUDITLOG WHERE iUSERID = @AdminUserID AND vaACTION = N'SEED_ROLE')
BEGIN
    INSERT INTO dbo.USR_AUDITLOG (
        iUSERID, vaACTION, vaFUSEBOX, vaFUSEACTION, vaREMARKS, btSUCCESS
    )
    VALUES (
        @AdminUserID, N'SEED_ROLE', N'admin', N'initRoles', N'Seeded initial roles and sample users (test password: test123)', 1
    );
END;

IF @User1ID IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.USR_AUDITLOG WHERE iUSERID = @User1ID AND vaACTION = N'REGISTER')
BEGIN
    INSERT INTO dbo.USR_AUDITLOG (
        iUSERID, vaACTION, vaFUSEBOX, vaFUSEACTION, vaREMARKS, btSUCCESS
    )
    VALUES (
        @User1ID, N'REGISTER', N'user', N'saveRegister', N'Seeded initial user registration audit entry', 1
    );
END;
GO