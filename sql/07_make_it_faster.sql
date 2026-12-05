USE LmsTrainingLab


CREATE INDEX IX_Users_Email        ON [identity].[Users] (Email)        INCLUDE (FirstName, LastName)
CREATE INDEX IX_Users_LastName     ON [identity].[Users] (LastName)     INCLUDE (FirstName, Email)
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].[Users] (CreatedAtUtc) INCLUDE (Email)
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount)
CREATE INDEX IX_Invoices_Number    ON finance.Invoices (InvoiceNumber)






SET STATISTICS IO ON
SET STATISTICS TIME ON

-- 7.1 users who registered in March 2026
-- Slow (Index Scan)
SELECT Id, Email
FROM [identity].[Users]
WHERE YEAR(CreatedAtUtc) = 2026
AND MONTH(CreatedAtUtc) = 3

-- Fast (Index Seek on IX_Users_CreatedAtUtc)
SELECT Id, Email
FROM [identity].[Users]
WHERE CreatedAtUtc >= '2026-03-01T00:00:00' AND CreatedAtUtc <  '2026-04-01T00:00:00'


-- 7.2  payments of the last 30 days

-- Slow (Index Scan)
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc, SYSUTCDATETIME()) <= 30;

-- Fast (Index Seek on IX_Payments_PaidAtUtc)

declare @lastdate DATETIME2(2) = DATEADD(DAY ,-30 ,SYSUTCDATETIME()) 
SELECT @lastdate

SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= @lastdate



--7.3 last names starting with "Abd"
-- Slow (Index Scan)
SELECT Id, FirstName, LastName
FROM [identity].[Users]
WHERE LEFT(LastName, 3) = N'Abd';

-- Fast (Index Seek on IX_Users_LastName)
SELECT Id, FirstName, LastName
FROM [identity].[Users]
WHERE LastName LIKE N'Abd%';

-- 7.4
-- Slow (Clustered Index Scan)
SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;

-- Fast (Clustered Index Seek on PK_AuditLogs)
SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

--7.5


-- Slow (Index Scan + Implicit Conversion Warning)
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = N'LAB-INV-2026-000001';

-- Fast (Index Seek on IX_Invoices_Number, No Warning)
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';

--7.6
-- Slow (Index Scan)
DECLARE @Email NVARCHAR(320) = N'admin@lmstraininglab.com';
SELECT Id, FirstName, LastName
FROM [identity].[Users]
WHERE UPPER(Email) = UPPER(@Email);

-- Fast (Index Seek on IX_Users_Email)
DECLARE @Email2 NVARCHAR(320) = N'admin@lmstraininglab.com';
SELECT Id, FirstName, LastName
FROM [identity].[Users]
WHERE Email = @Email2;

--7.7
-- Slow (Always Index Scan due to Catch-All OR)
DECLARE @LastName NVARCHAR(100) = N'Hassan';
SELECT Id, FirstName, Email
FROM [identity].[Users]
WHERE (@LastName IS NULL OR LastName = @LastName);

-- Fast (Index Seek when @LastName is provided, Scan only when NULL)
DECLARE @LastName2 NVARCHAR(100) = N'Hassan';
SELECT Id, FirstName, Email
FROM [identity].[Users]
WHERE (@LastName2 IS NULL OR LastName = @LastName2)
OPTION (RECOMPILE);

SET STATISTICS IO OFF
SET STATISTICS TIME OFF