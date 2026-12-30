USE TotoDB_v1;
GO

/*
  Insert 
  1. 5 job status
  2. 5 job tickets
      - unassigned (high priority)
      - assigned (normal priority)
      - in prog, done check in, before photo uploaded
      - completed job, uploaded before, after, signed docs, Terminal: 1
      - cancelled job, Terminal: 0
*/

SET NOCOUNT ON;

BEGIN TRY
    BEGIN TRAN;

    /* ========================================================================
       1. Ensure JOB_STATUS Lookup Values Exist
       ======================================================================== */
    INSERT INTO dbo.JOB_STATUS (vaSTATUSCODE, vaSTATUSNAME, btTERMINAL)
    SELECT v.vaSTATUSCODE, v.vaSTATUSNAME, v.btTERMINAL
    FROM (VALUES
        (N'OPEN',     N'Open',        0),
        (N'ASSIGNED', N'Assigned',    0),
        (N'INPROG',   N'In Progress', 0),
        (N'DONE',     N'Completed',   1),
        (N'CANCEL',   N'Cancelled',   1)
    ) AS v(vaSTATUSCODE, vaSTATUSNAME, btTERMINAL)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.JOB_STATUS s WHERE s.vaSTATUSCODE = v.vaSTATUSCODE
    );

    /* ========================================================================
       2. Resolve Status IDs, Users, and Active Client/Lift Pairs Dynamically
       ======================================================================== */
    DECLARE
        @stOpen     SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'OPEN'),
        @stAssigned SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'ASSIGNED'),
        @stInProg   SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'INPROG'),
        @stDone     SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'DONE'),
        @stCancel   SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'CANCEL');

    DECLARE
        @adminUserId INT,
        @techUserId  INT,
        @clientId1   INT,
        @liftId1     INT,
        @clientId2   INT,
        @liftId2     INT;

    -- Pick first user as creator/dispatcher, second user (or fallback to first) as technician
    SELECT TOP (1) @adminUserId = iUSERID
    FROM dbo.USR_USER
    WHERE siROLEID = 2
    ORDER BY iUSERID ASC;

    SELECT TOP (1) @techUserId = iUSERID
    FROM dbo.USR_USER
    WHERE siROLEID = 3
    ORDER BY iUSERID ASC;

    IF @techUserId IS NULL SET @techUserId = @adminUserId;

    -- Pick up to two lifts with their matching iCLIENTID
    SELECT TOP (1) @liftId1 = iLIFTID, @clientId1 = iCLIENTID
    FROM dbo.AST_LIFT
    WHERE btACTIVE = 1
    ORDER BY iLIFTID ASC;

    SELECT TOP (1) @liftId2 = iLIFTID, @clientId2 = iCLIENTID
    FROM dbo.AST_LIFT
    WHERE btACTIVE = 1 AND iLIFTID <> @liftId1
    ORDER BY iLIFTID ASC;

    IF @liftId2 IS NULL
    BEGIN
        SET @liftId2   = @liftId1;
        SET @clientId2 = @clientId1;
    END;

    IF @adminUserId IS NULL OR @liftId1 IS NULL
    BEGIN
        THROW 50001, 'Seed aborted: Ensure at least one USR_USER and one active AST_LIFT exist before seeding job tables.', 1;
    END;

    DECLARE @now DATETIME2(0) = SYSUTCDATETIME();
    DECLARE @jobId INT;

    /* ========================================================================
       3. Seed dbo.JOB_TICKET + dbo.JOB_STATUSLOG + dbo.JOB_ATTACHMENT
       ======================================================================== */

    -- ------------------------------------------------------------------------
    -- Ticket 1: OPEN (Unassigned, High Priority)
    -- ------------------------------------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM dbo.JOB_TICKET WHERE vaJOBNO = N'JOB-2026-0001')
    BEGIN
        INSERT INTO dbo.JOB_TICKET (
            vaJOBNO, iCLIENTID, iLIFTID, iCREATEDBY, iASSIGNEDTECHID,
            siSTATUSID, siPRIORITY, vaREPORTEDFAULT, vaCALLERNAME, vaCALLERPHONE,
            dtCREATED
        )
        VALUES (
            N'JOB-2026-0001', @clientId1, @liftId1, @adminUserId, NULL,
            @stOpen, 3, N'Lift door fails to close at Level 4; sensor continuously beeping.',
            N'Aiman Hakim', N'012-3456789',
            DATEADD(HOUR, -2, @now)
        );

        SET @jobId = SCOPE_IDENTITY();

        INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
        VALUES (@jobId, NULL, @stOpen, @adminUserId, N'Ticket logged from client call.', DATEADD(HOUR, -2, @now));
    END;

    -- ------------------------------------------------------------------------
    -- Ticket 2: ASSIGNED (Normal Priority)
    -- ------------------------------------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM dbo.JOB_TICKET WHERE vaJOBNO = N'JOB-2026-0002')
    BEGIN
        INSERT INTO dbo.JOB_TICKET (
            vaJOBNO, iCLIENTID, iLIFTID, iCREATEDBY, iASSIGNEDTECHID,
            siSTATUSID, siPRIORITY, vaREPORTEDFAULT, vaCALLERNAME, vaCALLERPHONE,
            dtASSIGNED, dtCREATED, dtUPDATED
        )
        VALUES (
            N'JOB-2026-0002', @clientId2, @liftId2, @adminUserId, @techUserId,
            @stAssigned, 2, N'Intermittent rattling noise when ascending past Level 8.',
            N'Mei Ling Tan', N'016-7788990',
            DATEADD(HOUR, -4, @now), DATEADD(HOUR, -5, @now), DATEADD(HOUR, -4, @now)
        );

        SET @jobId = SCOPE_IDENTITY();

        INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
        VALUES
            (@jobId, NULL,    @stOpen,     @adminUserId, N'Ticket created.',             DATEADD(HOUR, -5, @now)),
            (@jobId, @stOpen, @stAssigned, @adminUserId, N'Assigned to field technician.', DATEADD(HOUR, -4, @now));
    END;

    -- ------------------------------------------------------------------------
    -- Ticket 3: INPROG (Checked-in, with BEFORE photo)
    -- ------------------------------------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM dbo.JOB_TICKET WHERE vaJOBNO = N'JOB-2026-0003')
    BEGIN
        INSERT INTO dbo.JOB_TICKET (
            vaJOBNO, iCLIENTID, iLIFTID, iCREATEDBY, iASSIGNEDTECHID,
            siSTATUSID, siPRIORITY, vaREPORTEDFAULT, vaCALLERNAME, vaCALLERPHONE,
            vaISSUE, vaREMARKS,
            dtASSIGNED, dtCHECKIN, dtCREATED, dtUPDATED
        )
        VALUES (
            N'JOB-2026-0003', @clientId1, @liftId1, @adminUserId, @techUserId,
            @stInProg, 3, N'Car stops 2 inches below lobby floor level.',
            N'Suresh Nair', N'019-2233445',
            N'Leveling magnet sensor misaligned on shaft rail.',
            N'Inspecting brake shoe clearance as well.',
            DATEADD(HOUR, -7, @now), DATEADD(HOUR, -1, @now), DATEADD(HOUR, -8, @now), DATEADD(HOUR, -1, @now)
        );

        SET @jobId = SCOPE_IDENTITY();

        INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
        VALUES
            (@jobId, NULL,        @stOpen,     @adminUserId, N'Urgent leveling issue reported.', DATEADD(HOUR, -8, @now)),
            (@jobId, @stOpen,     @stAssigned, @adminUserId, N'Dispatched technician.',          DATEADD(HOUR, -7, @now)),
            (@jobId, @stAssigned, @stInProg,   @techUserId,  N'Technician checked in on site.',  DATEADD(HOUR, -1, @now));

        IF NOT EXISTS (SELECT 1 FROM dbo.JOB_ATTACHMENT WHERE vaSTOREDNAME = N'job_2026_0003_before_01.jpg')
        BEGIN
            INSERT INTO dbo.JOB_ATTACHMENT (
                iJOBID, vaCATEGORY, vaORIGNAME, vaSTOREDNAME, vaMIMETYPE, iFILESIZE, iUPLOADEDBY, btACTIVE, dtUPLOADED
            )
            VALUES (
                @jobId, N'BEFORE', N'lobby_leveling_gap.jpg', N'job_2026_0003_before_01.jpg',
                N'image/jpeg', 248320, @techUserId, 1, DATEADD(MINUTE, -45, @now)
            );
        END;
    END;

    -- ------------------------------------------------------------------------
    -- Ticket 4: DONE (Terminal = 1, with BEFORE, AFTER, and SIGNED_DOC)
    -- ------------------------------------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM dbo.JOB_TICKET WHERE vaJOBNO = N'JOB-2026-0004')
    BEGIN
        INSERT INTO dbo.JOB_TICKET (
            vaJOBNO, iCLIENTID, iLIFTID, iCREATEDBY, iASSIGNEDTECHID,
            siSTATUSID, siPRIORITY, vaREPORTEDFAULT, vaCALLERNAME, vaCALLERPHONE,
            vaISSUE, vaSOLUTION, vaREMARKS,
            dtASSIGNED, dtCHECKIN, dtCOMPLETED, dtCREATED, dtUPDATED
        )
        VALUES (
            N'JOB-2026-0004', @clientId2, @liftId2, @adminUserId, @techUserId,
            @stDone, 2, N'Hall call button at Level 2 unresponsive and backlight out.',
            N'Farah Nadia', N'017-5566778',
            N'Faulty micro-switch and burnt LED module on Level 2 hall fixture.',
            N'Replaced hall call button assembly and tested 10 full cycles.',
            N'Signed off by building supervisor.',
            DATEADD(DAY, -2, @now), DATEADD(HOUR, -46, @now), DATEADD(HOUR, -44, @now),
            DATEADD(DAY, -2, @now), DATEADD(HOUR, -44, @now)
        );

        SET @jobId = SCOPE_IDENTITY();

        INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
        VALUES
            (@jobId, NULL,        @stOpen,     @adminUserId, N'Logged via service hotline.',       DATEADD(DAY, -2, @now)),
            (@jobId, @stOpen,     @stAssigned, @adminUserId, N'Assigned for next-day visit.',      DATEADD(DAY, -2, @now)),
            (@jobId, @stAssigned, @stInProg,   @techUserId,  N'Arrived on site and started work.', DATEADD(HOUR, -46, @now)),
            (@jobId, @stInProg,   @stDone,     @techUserId,  N'Button replaced and verified.',     DATEADD(HOUR, -44, @now));

        INSERT INTO dbo.JOB_ATTACHMENT (
            iJOBID, vaCATEGORY, vaORIGNAME, vaSTOREDNAME, vaMIMETYPE, iFILESIZE, iUPLOADEDBY, btACTIVE, dtUPLOADED
        )
        SELECT @jobId, v.vaCATEGORY, v.vaORIGNAME, v.vaSTOREDNAME, v.vaMIMETYPE, v.iFILESIZE, @techUserId, 1, v.dtUPLOADED
        FROM (VALUES
            (N'BEFORE',     N'lvl2_button_before.jpg', N'job_2026_0004_before_01.jpg', N'image/jpeg',      195400, DATEADD(HOUR, -46, @now)),
            (N'AFTER',      N'lvl2_button_after.jpg',  N'job_2026_0004_after_01.jpg',  N'image/jpeg',      212800, DATEADD(HOUR, -44, @now)),
            (N'SIGNED_DOC', N'service_report_0004.pdf',N'job_2026_0004_signed_01.pdf', N'application/pdf', 418900, DATEADD(HOUR, -44, @now))
        ) AS v(vaCATEGORY, vaORIGNAME, vaSTOREDNAME, vaMIMETYPE, iFILESIZE, dtUPLOADED)
        WHERE NOT EXISTS (
            SELECT 1 FROM dbo.JOB_ATTACHMENT a WHERE a.vaSTOREDNAME = v.vaSTOREDNAME
        );
    END;

    -- ------------------------------------------------------------------------
    -- Ticket 5: CANCEL (Terminal = 1)
    -- ------------------------------------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM dbo.JOB_TICKET WHERE vaJOBNO = N'JOB-2026-0005')
    BEGIN
        INSERT INTO dbo.JOB_TICKET (
            vaJOBNO, iCLIENTID, iLIFTID, iCREATEDBY, iASSIGNEDTECHID,
            siSTATUSID, siPRIORITY, vaREPORTEDFAULT, vaCALLERNAME, vaCALLERPHONE,
            vaREMARKS, dtCREATED, dtUPDATED
        )
        VALUES (
            N'JOB-2026-0005', @clientId1, @liftId1, @adminUserId, NULL,
            @stCancel, 1, N'Cabin light flickering reported by security guard.',
            N'Daniel Lim', N'013-8899001',
            N'Cancelled at client request — building maintenance reset breaker and issue resolved.',
            DATEADD(DAY, -1, @now), DATEADD(HOUR, -22, @now)
        );

        SET @jobId = SCOPE_IDENTITY();

        INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
        VALUES
            (@jobId, NULL,    @stOpen,   @adminUserId, N'Ticket created.',                      DATEADD(DAY, -1, @now)),
            (@jobId, @stOpen, @stCancel, @adminUserId, N'Client confirmed issue self-resolved.', DATEADD(HOUR, -22, @now));
    END;

    COMMIT TRAN;
    PRINT 'Job tables seeded successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    THROW;
END CATCH;
GO

USE TotoDB_v1;
GO

SET NOCOUNT ON;

BEGIN TRY
    BEGIN TRAN;

    DECLARE
        @stOpen     SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'OPEN'),
        @stAssigned SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'ASSIGNED'),
        @stInProg   SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'INPROG'),
        @stDone     SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'DONE'),
        @stCancel   SMALLINT = (SELECT siSTATUSID FROM dbo.JOB_STATUS WHERE vaSTATUSCODE = N'CANCEL');

    DECLARE
        @createdBy INT = 2,
        @techId    INT = 3,
        @now       DATETIME2(0) = SYSUTCDATETIME();

    -- 1. Stage the 10 tickets with exact iCLIENTID + iLIFTID pairs from AST_LIFT
    DECLARE @Seed TABLE (
        vaJOBNO         NVARCHAR(20)  NOT NULL,
        iCLIENTID       INT           NOT NULL,
        iLIFTID         INT           NOT NULL,
        siSTATUSID      SMALLINT      NOT NULL,
        siPRIORITY      SMALLINT      NOT NULL,
        iASSIGNEDTECHID INT           NULL,
        vaREPORTEDFAULT NVARCHAR(500) NOT NULL,
        vaCALLERNAME    NVARCHAR(200) NULL,
        vaCALLERPHONE   NVARCHAR(20)  NULL,
        vaISSUE         NVARCHAR(250) NULL,
        vaSOLUTION      NVARCHAR(500) NULL,
        vaREMARKS       NVARCHAR(250) NULL,
        dtCREATED       DATETIME2(0)  NOT NULL,
        dtASSIGNED      DATETIME2(0)  NULL,
        dtCHECKIN       DATETIME2(0)  NULL,
        dtCOMPLETED     DATETIME2(0)  NULL,
        dtUPDATED       DATETIME2(0)  NULL
    );

    INSERT INTO @Seed (
        vaJOBNO, iCLIENTID, iLIFTID, siSTATUSID, siPRIORITY, iASSIGNEDTECHID,
        vaREPORTEDFAULT, vaCALLERNAME, vaCALLERPHONE,
        vaISSUE, vaSOLUTION, vaREMARKS,
        dtCREATED, dtASSIGNED, dtCHECKIN, dtCOMPLETED, dtUPDATED
    )
    VALUES
        -- Client 2: Hospital Kuala Lumpur (Lifts: 1005, 1006, 1007)
        (N'JOB-2026-0006', 2, 1005, @stOpen,     3, NULL,
         N'Stretcher lift stuck at Ground Floor; doors reopening repeatedly.',
         N'Dr. Rizal Ahmad', N'03-2615 5510',
         NULL, NULL, NULL,
         DATEADD(HOUR, -3, @now), NULL, NULL, NULL, NULL),

        (N'JOB-2026-0007', 2, 1007, @stAssigned, 2, @techId,
         N'Intercom inside Maternity Wing lift produces static only.',
         N'Nurul Hidayah', N'012-8841203',
         NULL, NULL, N'Check emergency phone wiring at machine room.',
         DATEADD(HOUR, -10, @now), DATEADD(HOUR, -9, @now), NULL, NULL, DATEADD(HOUR, -9, @now)),

        -- Client 3: Hospital Sultanah Aminah (Lifts: 1008, 1009, 1010)
        (N'JOB-2026-0008', 3, 1008, @stInProg,   3, @techId,
         N'Unusual vibration and humming sound from traction motor.',
         N'Hafizuddin Ali', N'07-223 1602',
         N'Worn guide shoe liner on car side.', NULL, N'Replacement liner in progress.',
         DATEADD(HOUR, -18, @now), DATEADD(HOUR, -16, @now), DATEADD(HOUR, -2, @now), NULL, DATEADD(HOUR, -2, @now)),

        (N'JOB-2026-0009', 3, 1010, @stDone,     1, @techId,
         N'Floor indicator display at Level 5 dimmed.',
         N'Kavitha Devi', N'019-7712345',
         N'Loose ribbon cable on Level 5 COP/LOP board.',
         N'Reseated connector and secured mounting clip.',
         N'Tested OK across all floors.',
         DATEADD(DAY, -4, @now), DATEADD(DAY, -4, @now), DATEADD(HOUR, -92, @now), DATEADD(HOUR, -90, @now), DATEADD(HOUR, -90, @now)),

        -- Client 4: Hospital Pulau Pinang (Lifts: 1011, 1012, 1013)
        (N'JOB-2026-0010', 4, 1011, @stOpen,     2, NULL,
         N'Overload buzzer triggers with only 4 passengers inside.',
         N'Chong Wei Ming', N'04-222 5312',
         NULL, NULL, NULL,
         DATEADD(HOUR, -6, @now), NULL, NULL, NULL, NULL),

        (N'JOB-2026-0011', 4, 1013, @stCancel,   1, NULL,
         N'False alarm reported for air-conditioning failure inside lift car.',
         N'Siti Mariam', N'016-4459821',
         NULL, NULL, N'Cancelled — fan switch was turned off by cleaning crew.',
         DATEADD(DAY, -2, @now), NULL, NULL, NULL, DATEADD(HOUR, -44, @now)),

        -- Client 5: Hospital Tengku Ampuan Rahimah (Lifts: 1014, 1015, 1016)
        (N'JOB-2026-0012', 5, 1014, @stAssigned, 3, @techId,
         N'Lift skips Level 3 during peak morning hours.',
         N'Arvind Kumar', N'03-3375 7045',
         NULL, NULL, N'Verify hall call button and landing sensor.',
         DATEADD(HOUR, -14, @now), DATEADD(HOUR, -12, @now), NULL, NULL, DATEADD(HOUR, -12, @now)),

        -- Client 6: KPJ Selangor Specialist (Lift 1017 is currently btACTIVE = 0)
        (N'JOB-2026-0013', 6, 1017, @stCancel,   2, NULL,
         N'Door closing speed feels too slow on Main Building lift.',
         N'Zainal Abidin', N'03-5543 1188',
         NULL, NULL, N'Cancelled — lift P1 decommissioned/inactive for servicing.',
         DATEADD(DAY, -1, @now), NULL, NULL, NULL, DATEADD(HOUR, -20, @now)),

        -- Client 13: IOI City Mall (Lifts: 1019, 1020, 1021)
        (N'JOB-2026-0014', 13, 1019, @stDone,    2, @techId,
         N'Rattling aluminium trim on East Court scenic lift.',
         N'Syafiq Aniq', N'012-3455688',
         N'Loose decorative aluminium beading on rear panel.',
         N'Tightened fasteners and applied damping strip.',
         N'Verified quiet operation by mall ops.',
         DATEADD(DAY, -3, @now), DATEADD(DAY, -3, @now), DATEADD(HOUR, -68, @now), DATEADD(HOUR, -66, @now), DATEADD(HOUR, -66, @now)),

        (N'JOB-2026-0015', 13, 1021, @stOpen,    3, NULL,
         N'Service Core lift stuck with door half-open at Basement 2.',
         N'Syafiq Aniq', N'012-3455688',
         NULL, NULL, NULL,
         DATEADD(MINUTE, -50, @now), NULL, NULL, NULL, NULL);

    -- 2. Insert tickets that do not already exist
    INSERT INTO dbo.JOB_TICKET (
        vaJOBNO, iCLIENTID, iLIFTID, iCREATEDBY, iASSIGNEDTECHID,
        siSTATUSID, siPRIORITY, vaREPORTEDFAULT, vaCALLERNAME, vaCALLERPHONE,
        vaISSUE, vaSOLUTION, vaREMARKS,
        dtASSIGNED, dtCHECKIN, dtCOMPLETED, dtCREATED, dtUPDATED
    )
    SELECT
        s.vaJOBNO, s.iCLIENTID, s.iLIFTID, @createdBy, s.iASSIGNEDTECHID,
        s.siSTATUSID, s.siPRIORITY, s.vaREPORTEDFAULT, s.vaCALLERNAME, s.vaCALLERPHONE,
        s.vaISSUE, s.vaSOLUTION, s.vaREMARKS,
        s.dtASSIGNED, s.dtCHECKIN, s.dtCOMPLETED, s.dtCREATED, s.dtUPDATED
    FROM @Seed s
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.JOB_TICKET t WHERE t.vaJOBNO = s.vaJOBNO
    );

    -- 3. Insert initial OPEN status log for each newly seeded ticket
    INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
    SELECT t.iJOBID, NULL, @stOpen, @createdBy, N'Ticket created.', s.dtCREATED
    FROM @Seed s
    JOIN dbo.JOB_TICKET t ON t.vaJOBNO = s.vaJOBNO
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.JOB_STATUSLOG l
        WHERE l.iJOBID = t.iJOBID AND l.siFROMSTATUS IS NULL AND l.siTOSTATUS = @stOpen
    );

    -- 4. Insert progression logs (ASSIGNED -> INPROG -> DONE / CANCEL)
    INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
    SELECT t.iJOBID, @stOpen, @stAssigned, @createdBy, N'Assigned to technician.', s.dtASSIGNED
    FROM @Seed s
    JOIN dbo.JOB_TICKET t ON t.vaJOBNO = s.vaJOBNO
    WHERE s.siSTATUSID IN (@stAssigned, @stInProg, @stDone)
      AND NOT EXISTS (
          SELECT 1 FROM dbo.JOB_STATUSLOG l
          WHERE l.iJOBID = t.iJOBID AND l.siFROMSTATUS = @stOpen AND l.siTOSTATUS = @stAssigned
      );

    INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
    SELECT t.iJOBID, @stAssigned, @stInProg, @techId, N'Technician checked in on site.', s.dtCHECKIN
    FROM @Seed s
    JOIN dbo.JOB_TICKET t ON t.vaJOBNO = s.vaJOBNO
    WHERE s.siSTATUSID IN (@stInProg, @stDone)
      AND NOT EXISTS (
          SELECT 1 FROM dbo.JOB_STATUSLOG l
          WHERE l.iJOBID = t.iJOBID AND l.siFROMSTATUS = @stAssigned AND l.siTOSTATUS = @stInProg
      );

    INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
    SELECT t.iJOBID, @stInProg, @stDone, @techId, N'Job completed.', s.dtCOMPLETED
    FROM @Seed s
    JOIN dbo.JOB_TICKET t ON t.vaJOBNO = s.vaJOBNO
    WHERE s.siSTATUSID = @stDone
      AND NOT EXISTS (
          SELECT 1 FROM dbo.JOB_STATUSLOG l
          WHERE l.iJOBID = t.iJOBID AND l.siFROMSTATUS = @stInProg AND l.siTOSTATUS = @stDone
      );

    INSERT INTO dbo.JOB_STATUSLOG (iJOBID, siFROMSTATUS, siTOSTATUS, iACTIONBY, vaREMARKS, dtACTION)
    SELECT t.iJOBID, @stOpen, @stCancel, @createdBy, s.vaREMARKS, s.dtUPDATED
    FROM @Seed s
    JOIN dbo.JOB_TICKET t ON t.vaJOBNO = s.vaJOBNO
    WHERE s.siSTATUSID = @stCancel
      AND NOT EXISTS (
          SELECT 1 FROM dbo.JOB_STATUSLOG l
          WHERE l.iJOBID = t.iJOBID AND l.siFROMSTATUS = @stOpen AND l.siTOSTATUS = @stCancel
      );

    COMMIT TRAN;
    PRINT '10 additional job tickets and status logs seeded successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    THROW;
END CATCH;
GO