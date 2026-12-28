USE TotoDB_v1;
GO

-- 1. Add JOB_TYPE lookup (optional but clean)
IF OBJECT_ID('dbo.JOB_TYPE', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JOB_TYPE (
        vaJOBTYPE     VARCHAR(2)    NOT NULL,
        vaTYPENAME    NVARCHAR(50)  NOT NULL,
        siDEFAULTPRIO SMALLINT      NOT NULL,
        CONSTRAINT PK_JOB_TYPE PRIMARY KEY CLUSTERED (vaJOBTYPE)
    );

    INSERT INTO dbo.JOB_TYPE (vaJOBTYPE, vaTYPENAME, siDEFAULTPRIO)
    VALUES
        (N'BD', N'Breakdown / Fault Call',     2),
        (N'EM', N'Emergency / Entrapment',     3),
        (N'IN', N'Inspection / Safety Audit',  1);
END;
GO

-- 2. Add vaJOBTYPE to JOB_TICKET
IF COL_LENGTH('dbo.JOB_TICKET', 'vaJOBTYPE') IS NULL
BEGIN
    ALTER TABLE dbo.JOB_TICKET
        ADD vaJOBTYPE VARCHAR(2) NOT NULL
            CONSTRAINT DF_JOB_TICKET_vaJOBTYPE DEFAULT ('BD'),
        CONSTRAINT CK_JOB_TICKET_vaJOBTYPE CHECK (vaJOBTYPE IN ('BD', 'EM', 'IN')),
        CONSTRAINT FK_JOB_TICKET_TYPE FOREIGN KEY (vaJOBTYPE) REFERENCES dbo.JOB_TYPE (vaJOBTYPE);
END;
GO

-- 3. Backfill types & rewrite existing 15 job numbers to {CLIENT}-{TYPE}-{SEQ}
WITH Mapped AS (
    SELECT
        t.iJOBID,
        c.vaCLIENTCODE,
        CASE
            WHEN t.vaREPORTEDFAULT LIKE N'%stuck%' OR t.vaREPORTEDFAULT LIKE N'%trapped%' OR t.siPRIORITY = 3 THEN 'EM'
            WHEN t.vaREPORTEDFAULT LIKE N'%flickering%' OR t.vaREPORTEDFAULT LIKE N'%dimmed%' OR t.vaREPORTEDFAULT LIKE N'%trim%' THEN 'IN'
            ELSE 'BD'
        END AS JobType
    FROM dbo.JOB_TICKET t
    JOIN dbo.CLI_CLIENT c ON c.iCLIENTID = t.iCLIENTID
)
UPDATE t
SET
    t.vaJOBTYPE = m.JobType,
    t.vaJOBNO   = CONCAT(m.vaCLIENTCODE, '-', m.JobType, '-', RIGHT('000' + CAST(t.iJOBID AS VARCHAR(10)), 3))
FROM dbo.JOB_TICKET t
JOIN Mapped m ON m.iJOBID = t.iJOBID;
GO