USE [LmsTrainingLab]
GO 


-- TASK 1

-- 1.1 + 1.2

DROP TABLE IF EXISTS #LateInvoices
DECLARE @Now DATETIME2(7) = SYSUTCDATETIME()

SELECT
    InvoiceNumber,
    StudentId,
    TotalAmount,
    PaidAmount,
    TotalAmount - PaidAmount AS Remaining,

    DATEDIFF(DAY, DueAtUtc, @Now) AS DaysLate,
    CASE
        WHEN DueAtUtc < DATEADD(MONTH, -2, @Now) OR TotalAmount - PaidAmount > 10000 THEN 'Urgent'
        WHEN DueAtUtc < DATEADD(MONTH, -1, @Now) THEN 'Medium'
        ELSE 'Low'
    END AS Priority
INTO #LateInvoices
FROM finance.Invoices
WHERE
    DueAtUtc < @Now AND PaidAmount < TotalAmount;
	GO
-- 1.3

SELECT
    InvoiceNumber,
    StudentId,
    TotalAmount,
    PaidAmount,
    Remaining,
    DaysLate,
    Priority
FROM #LateInvoices
ORDER BY
    CASE Priority
        WHEN 'Urgent' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'Low' THEN 3
    END,
    Remaining DESC;
	GO

