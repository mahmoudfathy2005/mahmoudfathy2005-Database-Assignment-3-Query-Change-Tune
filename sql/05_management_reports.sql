USE LmsTrainingLab;
GO

-- 5.1
SELECT 
    Code AS [Course Code],
    Title AS [Course Title],
    CreditHours AS [Credit Hours]
FROM academic.Courses
ORDER BY CreditHours DESC, Title ASC;

-- 5.2
SELECT TOp(5) *
FROM [identity].[StudentProfiles]
ORDER BY NEWID()

-- 5.3
SELECT 
		Id,
		Email,
		DATALENGTH(Email) AS RawBytes,
		DATALENGTH(TRIM(Email)) AS TrimmedBytes
	FROM [identity].[Users]
	WHERE DATALENGTH(Email) <> DATALENGTH(TRIM(Email));

-- 5.4
SELECT 
    Id,
    Email
FROM [identity].[Users]
WHERE Email <> LOWER(Email) COLLATE Latin1_General_CS_AS

-- 5.5
SELECT 
    Id,
    Email
FROM [identity].[Users]
WHERE Email IS NULL
   OR CHARINDEX('@', Email) <= 1
   OR CHARINDEX('.', Email, CHARINDEX('@', Email) + 1) = 0;

-- 5.6
SELECT DISTINCT
    LOWER(TRIM(SUBSTRING(Email, CHARINDEX('@', Email) + 1, LEN(Email)))) AS EmailProvider
FROM [identity].[Users]
WHERE CHARINDEX('@', Email) > 1
ORDER BY EmailProvider ASC;

-- 5.7
SELECT 
    Id,
    Email,
    FirstName + ' '+LastName,
    LastLoginAtUtc
FROM [identity].[Users]
ORDER BY 
    CASE WHEN LastLoginAtUtc IS NULL THEN 1 ELSE 0 END ASC,
    LastLoginAtUtc DESC;

-- 5.8
SELECT 
    Id,
    InvoiceId,
    Amount,
    CurrencyCode,
    PaidAtUtc,
    Status
FROM finance.Payments
WHERE PaidAtUtc >= '2026-10-01T00:00:00'
  AND PaidAtUtc <  '2026-11-01T00:00:00';


-- 5.9
SELECT 
    Id,
    InvoiceId,
    Amount,
    PaidAtUtc,
    (PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time') AS PaidAtCairo
FROM finance.Payments
WHERE PaidAtUtc IS NOT NULL
  AND CAST((PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time') AS TIME) >= '00:00:00'
  AND CAST((PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time') AS TIME) <  '05:00:00'

-- 5.10
SELECT 
    Id,
    SectionId,
    StartsAtUtc,
    EndsAtUtc,
    Topic
FROM attendance.AttendanceSessions
WHERE DateName(WEEKDAY,sessiondate)='friday'

-- 5.11
-- 5.11
SELECT 
    Id,
    FirstName,
    PhoneNumber
FROM [identity].[Users]
WHERE PhoneNumber IS NOT NULL
  AND (
        (LEN(REPLACE(REPLACE(TRIM(PhoneNumber), ' ', ''), '-', '')) = 11
         AND REPLACE(REPLACE(TRIM(PhoneNumber), ' ', ''), '-', '') LIKE '01[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
        OR
        (LEN(REPLACE(REPLACE(TRIM(PhoneNumber), ' ', ''), '-', '')) = 13
         AND REPLACE(REPLACE(TRIM(PhoneNumber), ' ', ''), '-', '') LIKE '+201[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
      );

-- 5.12
SELECT 
    Id,
    FirstName,
    CASE 
        WHEN LEN(TRIM(PhoneNumber)) > 5 THEN
            CONCAT(
                LEFT(TRIM(PhoneNumber), 3),
                REPLICATE('*', LEN(TRIM(PhoneNumber)) - 5),
                RIGHT(TRIM(PhoneNumber), 2)
            )
        ELSE TRIM(PhoneNumber)
    END AS MaskedPhone
FROM [identity].[Users]
WHERE PhoneNumber IS NOT NULL

-- 5.13
SELECT 
    Id,
    InvoiceNumber,
    TRY_CAST(
        REVERSE(LEFT(REVERSE(InvoiceNumber), CHARINDEX('-', REVERSE(InvoiceNumber)) - 1))
        AS BIGINT
    ) AS RunningNumber
FROM finance.Invoices
WHERE CHARINDEX('-', InvoiceNumber) > 0
ORDER BY RunningNumber ASC

-- 5.14
SELECT 
    Id,
    Title,
    CASE 
        WHEN EstimatedMinutes IS NULL THEN 'Not set'
        ELSE CONCAT(EstimatedMinutes / 60, ' h ', EstimatedMinutes % 60, ' min')
    END AS LessonLength
FROM content.Lessons

-- 5.15
SELECT 
    Id,
    Title,
    Body,
    Status
FROM communication.Announcements
WHERE Title LIKE '%[0-9][%]%'
   OR Body  LIKE '%[0-9][%]%'

   -- 5.16
SELECT TOP (5) WITH TIES
    Id,
    InvoiceNumber,
    StudentId,
    TotalAmount,
    CurrencyCode
FROM finance.Invoices
ORDER BY TotalAmount DESC

-- 5.17
SELECT TOP (10) PERCENT
    Id,
    InvoiceId,
    Amount,
    CurrencyCode,
    PaidAtUtc
FROM finance.Payments
ORDER BY Amount DESC

-- 5.18
SELECT 
    Id,
    CourseId,
    TermId,
    SectionCode,
    Location
FROM delivery.Sections
WHERE Location <> N'Hall A'
   OR Location IS NULL;


 -- 5.19
SELECT 
    Id,
    InvoiceNumber,
    TotalAmount,
    PaidAmount,
    (TotalAmount - PaidAmount) AS AmountOwed,
    CASE 
        WHEN PaidAmount > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END AS PaymentState,
    CASE 
        WHEN Status = 6 OR (DueAtUtc IS NOT NULL AND DueAtUtc < SYSUTCDATETIME()) THEN 'Overdue'
        ELSE 'Not Overdue'
    END AS OverdueState,
    ISNULL(CAST((PaidAmount * 100.0) / NULLIF(TotalAmount, 0) AS DECIMAL(5, 1)), 0.0) AS PercentagePaid
FROM finance.Invoices
WHERE TotalAmount > PaidAmount
ORDER BY AmountOwed DESC;

-- 5.20
SELECT 
    Id,
    Email,
    FirstName,
    CreatedAtUtc
FROM [identity].[Users]
ORDER BY CreatedAtUtc DESC, Id DESC
OFFSET 40 ROWS
FETCH NEXT 20 ROWS ONLY;


-- 5.21
DECLARE @LastSeenId BIGINT = 500000; 
SELECT TOP (50)
    Id,
    ActorUserId,
    ActionCode,
    EntityName,
    EntityKey,
    OccurredAtUtc
FROM operations.AuditLogs
WHERE Id > @LastSeenId
ORDER BY Id ASC;

-- 5.22
-- Colleague's query is INCORRECT because TOP without ORDER BY returns arbitrary rows, not the latest ones.
SELECT TOP (10)
    Id,
    InvoiceId,
    Amount,
    CurrencyCode,
    PaidAtUtc,
    Status
FROM finance.Payments
WHERE PaidAtUtc IS NOT NULL
ORDER BY PaidAtUtc DESC, Id DESC;

-- 5.23
SELECT DISTINCT TOP (10)
    UPPER(TRIM(Title)) AS CleanTitle,
    LEN(TRIM(Title)) AS TitleLength,
    CASE 
        WHEN EstimatedMinutes IS NULL THEN 'Not set'
        WHEN EstimatedMinutes <= 15   THEN 'Quick'
        WHEN EstimatedMinutes <= 45   THEN 'Standard'
        ELSE 'Long'
    END AS DurationCategory
FROM content.Lessons
WHERE IsPublished = 1
  AND LEN(TRIM(Title)) > 40
ORDER BY TitleLength DESC;

-- 5.24
SELECT TOP (12)
    CONVERT(CHAR(7), DueAtUtc, 120) AS DueMonth,
    CurrencyCode,
    CASE 
        WHEN PaidAmount > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END AS PaymentState,
    COUNT(*) AS InvoiceCount,
    SUM(TotalAmount - PaidAmount) AS TotalOwed
FROM finance.Invoices
WHERE TotalAmount > PaidAmount
  AND DueAtUtc IS NOT NULL
  AND (Status = 6 OR DueAtUtc < SYSUTCDATETIME())
GROUP BY 
    CONVERT(CHAR(7), DueAtUtc, 120),
    CurrencyCode,
    CASE 
        WHEN PaidAmount > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END
ORDER BY DueMonth DESC, CurrencyCode ASC;