-- Seed Hospital Serdang + 2 Sample Lifts
IF NOT EXISTS (SELECT 1 FROM dbo.CLI_CLIENT WHERE vaCLIENTCODE = 'HSER-01')
BEGIN
    INSERT INTO dbo.CLI_CLIENT (vaCLIENTCODE, vaCLIENTNAME, vaADDRESS, vaCONTACTNAME, vaCONTACTPHONE, btACTIVE)
    VALUES ('HSER-01', N'Hospital Serdang', N'Jalan Puchong-Sg Besi, 43000 Kajang, Selangor', N'Facilities Desk', N'03-8947 5555', 1);
END;

DECLARE @ClientID INT = (SELECT iCLIENTID FROM dbo.CLI_CLIENT WHERE vaCLIENTCODE = 'HSER-01');

IF @ClientID IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.AST_LIFT WHERE iCLIENTID = @ClientID AND vaBUILDINGBLOCK = N'Block A' AND vaLIFTLABEL = N'Lift A1')
        INSERT INTO dbo.AST_LIFT (iCLIENTID, vaBUILDINGBLOCK, vaLIFTLABEL, btACTIVE)
        VALUES (@ClientID, N'Block A', N'Lift A1', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.AST_LIFT WHERE iCLIENTID = @ClientID AND vaBUILDINGBLOCK = N'Block B' AND vaLIFTLABEL = N'Lift B2')
        INSERT INTO dbo.AST_LIFT (iCLIENTID, vaBUILDINGBLOCK, vaLIFTLABEL, btACTIVE)
        VALUES (@ClientID, N'Block B', N'Lift B2', 1);
END;
GO

-- INSERT 5 MORE CLIENTS
USE TotoDB_v1;
GO

DECLARE @UserID     INT = 1;
DECLARE @NewID      INT;
DECLARE @Status     INT;
DECLARE @Message    NVARCHAR(255);

-- Table variable to hold 5 sample clients
DECLARE @Clients TABLE (
    ClientCode   NVARCHAR(20),
    ClientName   NVARCHAR(150),
    Address      NVARCHAR(255),
    ContactName  NVARCHAR(100),
    ContactPhone NVARCHAR(30)
);

INSERT INTO @Clients (ClientCode, ClientName, Address, ContactName, ContactPhone)
VALUES
    (N'HKL-01',  N'Hospital Kuala Lumpur',     N'Jalan Pahang, 50586 Kuala Lumpur',              N'Engineering Unit',   N'03-2615 5555'),
    (N'HSJ-01',  N'Hospital Sultanah Aminah',  N'Jalan Persiaran Abu Bakar, 80100 Johor Bahru',  N'Facilities Desk',    N'07-223 1666'),
    (N'HPP-01',  N'Hospital Pulau Pinang',     N'Jalan Residensi, 10990 George Town, Penang',    N'Maintenance Office', N'04-222 5333'),
    (N'HTAR-01', N'Hospital Tengku Ampuan Rahimah', N'Jalan Langat, 41200 Klang, Selangor',        N'Admin Desk',         N'03-3375 7000'),
    (N'KPJ-SJ',  N'KPJ Selangor Specialist',   N'Lot 1, Jalan Singa 20/1, 40300 Shah Alam',      N'Building Ops',       N'03-5543 1111');

DECLARE
    @Code    NVARCHAR(20),
    @Name    NVARCHAR(150),
    @Addr    NVARCHAR(255),
    @Contact NVARCHAR(100),
    @Phone   NVARCHAR(30);

DECLARE curClients CURSOR LOCAL FAST_FORWARD FOR
    SELECT ClientCode, ClientName, Address, ContactName, ContactPhone
    FROM @Clients;

OPEN curClients;
FETCH NEXT FROM curClients INTO @Code, @Name, @Addr, @Contact, @Phone;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @NewID = 0;
    SET @Status = -1;
    SET @Message = NULL;

    EXEC dbo.sspCLIInsert
        @ava_clientcode   = @Code,
        @ava_clientname   = @Name,
        @ava_address      = @Addr,
        @ava_contactname  = @Contact,
        @ava_contactphone = @Phone,
        @ai_userid        = @UserID,
        @ava_entity       = N'CLIENT',
        @ai_entityid      = 0,
        @ava_action       = N'INSERT',
        @ava_fusebox      = N'cli',
        @ava_fuseaction   = N'act_save',
        @ai_new_clientid  = @NewID OUTPUT,
        @ai_status        = @Status OUTPUT,
        @ava_message      = @Message OUTPUT;

    SELECT
        @Code    AS vaCLIENTCODE,
        @NewID   AS iNewClientID,
        @Status  AS iStatus,
        @Message AS vaMessage;

    FETCH NEXT FROM curClients INTO @Code, @Name, @Addr, @Contact, @Phone;
END;

CLOSE curClients;
DEALLOCATE curClients;
GO

-- Verify inserted clients & activity log entries
SELECT iCLIENTID, vaCLIENTCODE, vaCLIENTNAME, btACTIVE, iCREATEDBY, dtCREATED
FROM dbo.CLI_CLIENT WITH (NOLOCK)
ORDER BY iCLIENTID DESC;

SELECT TOP 10 iACTIVITYID, iUSERID, vaENTITY, iENTITYID, vaACTION, vaSUMMARY, dtACTION
FROM dbo.AUD_ACTIVITYLOG WITH (NOLOCK)
WHERE vaENTITY = N'CLIENT'
ORDER BY iACTIVITYID DESC;
GO

-- SEED 20 LIFTS DISTRIBUTED AMONG THE CLIENTS
DECLARE @UserID  INT = 1;
DECLARE @Status  INT;
DECLARE @Message NVARCHAR(255);

DECLARE @Lifts TABLE (
    iCLIENTID       INT,
    vaCLIENTCODE    NVARCHAR(20),
    vaBUILDINGBLOCK NVARCHAR(50),
    vaLIFTLABEL     NVARCHAR(50),
    btACTIVE        BIT
);

INSERT INTO @Lifts (iCLIENTID, vaCLIENTCODE, vaBUILDINGBLOCK, vaLIFTLABEL, btACTIVE)
VALUES
    -- 1: Hospital Serdang (3 lifts)
    (1,  N'HSER-01',  N'Block A',          N'Lift A2',  1),
    (1,  N'HSER-01',  N'Block B',          N'Lift B1',  1),
    (1,  N'HSER-01',  N'Block C',          N'Lift C1',  1),

    -- 2: Hospital Kuala Lumpur (3 lifts)
    (2,  N'HKL-01',   N'Main Block',       N'Lift M1',  1),
    (2,  N'HKL-01',   N'Main Block',       N'Lift M2',  1),
    (2,  N'HKL-01',   N'Maternity Wing',   N'Lift MW1', 1),

    -- 3: Hospital Sultanah Aminah (3 lifts)
    (3,  N'HSJ-01',   N'East Wing',        N'Lift E1',  1),
    (3,  N'HSJ-01',   N'East Wing',        N'Lift E2',  1),
    (3,  N'HSJ-01',   N'West Wing',        N'Lift W1',  1),

    -- 4: Hospital Pulau Pinang (3 lifts)
    (4,  N'HPP-01',   N'Block A',          N'Lift A1',  1),
    (4,  N'HPP-01',   N'Block B',          N'Lift B1',  1),
    (4,  N'HPP-01',   N'Outpatient Block', N'Lift OP1', 1),

    -- 5: Hospital Tengku Ampuan Rahimah (3 lifts)
    (5,  N'HTAR-01',  N'Tower 1',          N'Lift T1',  1),
    (5,  N'HTAR-01',  N'Tower 1',          N'Lift T2',  1),
    (5,  N'HTAR-01',  N'Emergency Block',  N'Lift ER1', 1),

    -- 6: KPJ Selangor Specialist (2 lifts - inactive client)
    (6,  N'KPJ-SJ',   N'Main Building',    N'Lift P1',  0),
    (6,  N'KPJ-SJ',   N'Main Building',    N'Lift S1',  0),

    -- 13: IOI City Mall (3 lifts)
    (13, N'IOI_CM01', N'East Court',       N'Lift EC1', 1),
    (13, N'IOI_CM01', N'West Court',       N'Lift WC1', 1),
    (13, N'IOI_CM01', N'Service Core',     N'Lift SC1', 1);

DECLARE
    @ClientID   INT,
    @ClientCode NVARCHAR(20),
    @Block      NVARCHAR(50),
    @Label      NVARCHAR(50),
    @Active     BIT;

DECLARE curLifts CURSOR LOCAL FAST_FORWARD FOR
    SELECT iCLIENTID, vaCLIENTCODE, vaBUILDINGBLOCK, vaLIFTLABEL, btACTIVE
    FROM @Lifts;

OPEN curLifts;
FETCH NEXT FROM curLifts INTO @ClientID, @ClientCode, @Block, @Label, @Active;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @Status  = -1;
    SET @Message = NULL;

    EXEC dbo.sspASTLiftInsert
        @ai_clientid       = @ClientID,
        @ava_buildingblock = @Block,
        @ava_liftlabel     = @Label,
        @abt_active        = @Active,
        @ava_clientcode    = @ClientCode,
        @ai_userid         = @UserID,
        @ava_fusebox       = N'cli',
        @ava_fuseaction    = N'act_save_asset',
        @ai_status         = @Status OUTPUT,
        @ava_message       = @Message OUTPUT;

    FETCH NEXT FROM curLifts INTO @ClientID, @ClientCode, @Block, @Label, @Active;
END;

CLOSE curLifts;
DEALLOCATE curLifts;
GO

-- Verify inserted lifts & audit logs
SELECT iLIFTID, iCLIENTID, vaCLIENTCODE, vaBUILDINGBLOCK, vaLIFTLABEL, btACTIVE, dtCREATED
FROM dbo.AST_LIFT WITH (NOLOCK)
ORDER BY iCLIENTID, vaBUILDINGBLOCK, vaLIFTLABEL;

SELECT TOP 20 iACTIVITYID, iUSERID, vaENTITY, iENTITYID, vaACTION, vaSUMMARY, dtACTION
FROM dbo.AUD_ACTIVITYLOG WITH (NOLOCK)
WHERE vaENTITY = N'LIFT'
ORDER BY iACTIVITYID DESC;
GO