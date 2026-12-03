USE  [LmsTrainingLab]

-- 2.1
INSERT INTO academic.Departments (Code, Name, Description, IsActive, CreatedAtUtc)
VALUES (
    'DSAI',
    N'Data Science & Artificial Intelligence',
    N'Department of Data Science and Artificial Intelligence',
    1,
    SYSUTCDATETIME()
);

DECLARE @DeptId INT = SCOPE_IDENTITY();

-- 2.2
INSERT INTO academic.Courses (DepartmentId, Code, Title, Description, CreditHours, PassingScore, IsActive, CreatedAtUtc)
VALUES (
    @DeptId,
    'DSAI-101',
    N'Introduction to Data Analysis',
    N'Core concepts of data cleaning, exploratory analysis, and visualization.',
    3.00,
    60.00,
    1,
    SYSUTCDATETIME()
);

-- 2.3
INSERT INTO [delivery].[AcademicTerms] (AcademicYear, TermCode, Name, StartDate, EndDate, RegistrationStartDate, RegistrationEndDate, Status)
VALUES (
    2027,
    'SUMMER',
    N'Summer 2027',
    '2027-06-15',
    '2027-08-31',
    '2027-05-01',
    '2027-06-10',
    1
);


-- 2.4
DECLARE @AdminUserId BIGINT = (
    SELECT TOP (1) Id 
    FROM [identity].[Users] 
    WHERE Status = 1 
    ORDER BY Id ASC
);


INSERT INTO communication.Announcements (SectionId, Title, Body, PublishedAtUtc, ExpiresAtUtc, CreatedByUserId, CreatedAtUtc, UpdatedAtUtc, Status)
VALUES (
    NULL,
    N'Summer 2027 Registration Opens on 1 May',
    N'Registration for the Summer 2027 term will open on May 1, 2027 and close on June 10, 2027.',
    SYSUTCDATETIME(),
    '2027-06-11 00:00:00',
    @AdminUserId,
    SYSUTCDATETIME(),
    SYSUTCDATETIME(),
    2
);

-- 2.5
INSERT INTO [identity].[Roles](Code, Name, Description, IsSystem)
VALUES (
    'TEACHING_ASSISTANT',
    N'Teaching Assistant',
    N'Assists instructors in labs, tutorials, and grading.',
    0
);