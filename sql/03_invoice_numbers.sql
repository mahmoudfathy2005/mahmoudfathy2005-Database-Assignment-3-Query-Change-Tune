USE LmsTrainingLab;
GO

-- task 3
DROP SEQUENCE IF EXISTS finance.SeqInvoiceNumber;
GO

-- 3.1 Create sequence 
CREATE SEQUENCE finance.SeqInvoiceNumber
    AS BIGINT
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    NO CYCLE;
GO

-- 3.2 Create one new invoice for an existing student: 4,500 EGP, due in 30 days, nothing paid yet
DECLARE @Now DATETIME2(0) = SYSUTCDATETIME();
DECLARE @NextSeq BIGINT = NEXT VALUE FOR finance.SeqInvoiceNumber;
DECLARE @InvoiceNumber VARCHAR(30) = CONCAT(
    'LAB-INV-',
    YEAR(@Now),
    '-',
    RIGHT('000000' + CAST(@NextSeq AS VARCHAR(10)), 6)
);

DECLARE @StudentId BIGINT = (
    SELECT TOP (1) Id 
    FROM [identity].[StudentProfiles] 
    ORDER BY Id ASC
);

DECLARE @TermId INT = (
    SELECT TOP (1) Id 
    FROM delivery.AcademicTerms 
    ORDER BY Id DESC
);

INSERT INTO finance.Invoices (
    InvoiceNumber,
    StudentId,
    TermId,
    CurrencyCode,
    IssuedAtUtc,
    DueAtUtc,
    TotalAmount,
    PaidAmount,
    CreatedAtUtc,
    Status
)
VALUES (
    @InvoiceNumber,
    @StudentId,
    @TermId,
    'EGP',
    @Now,
    DATEADD(DAY, 30, @Now),
    4500.00,
    0.00,
    @Now,
    2 -- 2 = Issued
);

-- Verify the newly created invoice
SELECT Id, InvoiceNumber, StudentId, TermId, CurrencyCode, TotalAmount, PaidAmount, DueAtUtc, Status
FROM finance.Invoices
WHERE InvoiceNumber = @InvoiceNumber;
GO

-- 3.3 Demonstrate what happens to a sequence number when a transaction is rolled back => gap
BEGIN TRANSACTION;
    DECLARE @RolledBackSeq BIGINT = NEXT VALUE FOR finance.SeqInvoiceNumber;
    SELECT @RolledBackSeq AS NumberTakenInsideTransaction;
ROLLBACK TRANSACTION;

-- Fetch the next sequence value after ROLLBACK to show the gap
SELECT NEXT VALUE FOR finance.SeqInvoiceNumber AS NextNumberAfterRollback;
GO