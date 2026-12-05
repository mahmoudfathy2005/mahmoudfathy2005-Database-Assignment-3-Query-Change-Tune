USE LmsTrainingLab;
GO

-- 1. Locate the Summer 2027 TermId (created in Task 2.3)
DECLARE @Summer2027TermId INT = (
    SELECT Id
    FROM delivery.AcademicTerms
    WHERE AcademicYear = 2027
      AND TermCode = 'SUMMER'
);

-- 2. Locate the most recent term prior to Summer 2027 (excluding Summer 2027 itself)
DECLARE @MostRecentTermId INT = (
    SELECT TOP (1) Id
    FROM delivery.AcademicTerms
    WHERE Id <> @Summer2027TermId
    ORDER BY StartDate DESC, Id DESC
);

-- 3. Copy all sections from the most recent term into Summer 2027 in a single set-based INSERT
INSERT INTO delivery.Sections (
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    CreatedAtUtc,
    DeliveryMode,
    Status
)
SELECT 
    CourseId,
    @Summer2027TermId,
    SectionCode,
    Capacity,
    Location,
    SYSUTCDATETIME(),
    DeliveryMode,
    1 -- 1 = Planned 
FROM delivery.Sections
WHERE TermId = @MostRecentTermId;

-- 4. Show the newly created sections for Summer 2027
SELECT 
    Id,
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    DeliveryMode,
    Status,
    CreatedAtUtc
FROM delivery.Sections
WHERE TermId = @Summer2027TermId
ORDER BY CourseId ASC, SectionCode ASC;
GO