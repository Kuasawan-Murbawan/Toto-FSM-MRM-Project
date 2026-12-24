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