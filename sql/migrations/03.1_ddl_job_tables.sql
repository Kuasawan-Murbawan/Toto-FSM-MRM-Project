USE TotoDB_v1;
GO

/* ============================================================================
   1. dbo.JOB_STATUS (Lookup Table)
   ============================================================================ */
IF OBJECT_ID('dbo.JOB_STATUS', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JOB_STATUS (
        siSTATUSID    SMALLINT      IDENTITY(1,1) NOT NULL,
        vaSTATUSCODE  NVARCHAR(20)  NOT NULL,
        vaSTATUSNAME  NVARCHAR(50)  NOT NULL,
        btTERMINAL    BIT           NOT NULL CONSTRAINT DF_JOB_STATUS_btTERMINAL DEFAULT (0),

        CONSTRAINT PK_JOB_STATUS      PRIMARY KEY CLUSTERED (siSTATUSID),
        CONSTRAINT UQ_JOB_STATUS_CODE UNIQUE (vaSTATUSCODE)
    );
END;
GO

/* ============================================================================
   2. dbo.JOB_TICKET
   ============================================================================ */
IF OBJECT_ID('dbo.JOB_TICKET', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JOB_TICKET (
        iJOBID           INT            IDENTITY(1,1) NOT NULL,
        vaJOBNO          NVARCHAR(20)   NOT NULL,
        iCLIENTID        INT            NOT NULL,
        iLIFTID          INT            NOT NULL,
        iCREATEDBY       INT            NOT NULL,
        iASSIGNEDTECHID  INT            NULL,
        siSTATUSID       SMALLINT       NOT NULL,
        siPRIORITY       SMALLINT       NOT NULL CONSTRAINT DF_JOB_TICKET_siPRIORITY DEFAULT (2),
        vaREPORTEDFAULT  NVARCHAR(500)  NOT NULL,
        vaCALLERNAME     NVARCHAR(200)  NULL,
        vaCALLERPHONE    NVARCHAR(20)   NULL,
        vaISSUE          NVARCHAR(250)  NULL,
        vaSOLUTION       NVARCHAR(500)  NULL,
        vaREMARKS        NVARCHAR(250)  NULL,
        dtASSIGNED       DATETIME2(0)   NULL,
        dtCHECKIN        DATETIME2(0)   NULL,
        dtCOMPLETED      DATETIME2(0)   NULL,
        dtCREATED        DATETIME2(0)   NOT NULL CONSTRAINT DF_JOB_TICKET_dtCREATED DEFAULT (SYSUTCDATETIME()),
        dtUPDATED        DATETIME2(0)   NULL,

        CONSTRAINT PK_JOB_TICKET         PRIMARY KEY CLUSTERED (iJOBID),
        CONSTRAINT UQ_JOB_TICKET_NO      UNIQUE (vaJOBNO),
        CONSTRAINT FK_JOB_CLIENT         FOREIGN KEY (iCLIENTID)       REFERENCES dbo.CLI_CLIENT (iCLIENTID),
        CONSTRAINT FK_JOB_LIFT           FOREIGN KEY (iLIFTID)         REFERENCES dbo.AST_LIFT (iLIFTID),
        CONSTRAINT FK_JOB_CREATED_USER   FOREIGN KEY (iCREATEDBY)      REFERENCES dbo.USR_USER (iUSERID),
        CONSTRAINT FK_JOB_ASSIGNED_USER  FOREIGN KEY (iASSIGNEDTECHID) REFERENCES dbo.USR_USER (iUSERID),
        CONSTRAINT FK_JOB_STATUS         FOREIGN KEY (siSTATUSID)      REFERENCES dbo.JOB_STATUS (siSTATUSID),
        CONSTRAINT CK_JOB_TICKET_PRIORITY CHECK (siPRIORITY IN (1, 2, 3)) -- 1=Low, 2=Normal, 3=High/Urgent
    );

    -- Filter status and sort by newest first (for dashboard)
    CREATE NONCLUSTERED INDEX IX_JOB_TICKET_STATUS
        ON dbo.JOB_TICKET (siSTATUSID, dtCREATED DESC);

    -- Find assets lift of a client
    CREATE NONCLUSTERED INDEX IX_JOB_TICKET_CLIENT_LIFT
        ON dbo.JOB_TICKET (iCLIENTID, iLIFTID);

    -- find jobs with different status for each technician (my job dashboard)
    CREATE NONCLUSTERED INDEX IX_JOB_TICKET_TECH
        ON dbo.JOB_TICKET (iASSIGNEDTECHID, siSTATUSID)
        WHERE iASSIGNEDTECHID IS NOT NULL;
END;
GO

/* ============================================================================
   3. dbo.JOB_ATTACHMENT
   ============================================================================ */
IF OBJECT_ID('dbo.JOB_ATTACHMENT', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JOB_ATTACHMENT (
        iATTACHID     INT            IDENTITY(1,1) NOT NULL,
        iJOBID        INT            NOT NULL,
        vaCATEGORY    NVARCHAR(20)   NOT NULL,
        vaORIGNAME    NVARCHAR(255)  NOT NULL,
        vaSTOREDNAME  NVARCHAR(255)  NOT NULL,
        vaMIMETYPE    NVARCHAR(100)  NOT NULL,
        iFILESIZE     INT            NOT NULL,
        iUPLOADEDBY   INT            NOT NULL,
        btACTIVE      BIT            NOT NULL CONSTRAINT DF_JOB_ATTACH_btACTIVE   DEFAULT (1),
        dtUPLOADED    DATETIME2(0)   NOT NULL CONSTRAINT DF_JOB_ATTACH_dtUPLOADED DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_JOB_ATTACHMENT        PRIMARY KEY CLUSTERED (iATTACHID),
        CONSTRAINT UQ_JOB_ATTACH_STOREDNAME UNIQUE (vaSTOREDNAME),
        CONSTRAINT FK_JOB_ATTACH_JOB        FOREIGN KEY (iJOBID)      REFERENCES dbo.JOB_TICKET (iJOBID),
        CONSTRAINT FK_JOB_ATTACH_USER       FOREIGN KEY (iUPLOADEDBY) REFERENCES dbo.USR_USER (iUSERID),
        CONSTRAINT CK_JOB_ATTACH_CATEGORY   CHECK (vaCATEGORY IN (N'BEFORE', N'AFTER', N'SIGNED_DOC')),
        CONSTRAINT CK_JOB_ATTACH_FILESIZE   CHECK (iFILESIZE > 0)
    );

    -- active jobs documents
    CREATE NONCLUSTERED INDEX IX_JOB_ATTACHMENT_JOB
        ON dbo.JOB_ATTACHMENT (iJOBID, btACTIVE);
END;
GO

/* ============================================================================
   4. dbo.JOB_STATUSLOG
   ============================================================================ */
IF OBJECT_ID('dbo.JOB_STATUSLOG', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JOB_STATUSLOG (
        iLOGID        INT            IDENTITY(1,1) NOT NULL,
        iJOBID        INT            NOT NULL,
        siFROMSTATUS  SMALLINT       NULL, -- NULL on initial ticket creation
        siTOSTATUS    SMALLINT       NOT NULL,
        iACTIONBY     INT            NOT NULL,
        vaREMARKS     NVARCHAR(255)  NULL,
        dtACTION      DATETIME2(0)   NOT NULL CONSTRAINT DF_JOB_STATUSLOG_dtACTION DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_JOB_STATUSLOG      PRIMARY KEY CLUSTERED (iLOGID),
        CONSTRAINT FK_JOB_LOG_JOB        FOREIGN KEY (iJOBID)       REFERENCES dbo.JOB_TICKET (iJOBID),
        CONSTRAINT FK_JOB_LOG_FROMSTATUS FOREIGN KEY (siFROMSTATUS) REFERENCES dbo.JOB_STATUS (siSTATUSID),
        CONSTRAINT FK_JOB_LOG_TOSTATUS   FOREIGN KEY (siTOSTATUS)   REFERENCES dbo.JOB_STATUS (siSTATUSID),
        CONSTRAINT FK_JOB_LOG_USER       FOREIGN KEY (iACTIONBY)    REFERENCES dbo.USR_USER (iUSERID)
    );

    -- latest logs
    CREATE NONCLUSTERED INDEX IX_JOB_STATUSLOG_JOB
        ON dbo.JOB_STATUSLOG (iJOBID, dtACTION DESC);
END;
GO