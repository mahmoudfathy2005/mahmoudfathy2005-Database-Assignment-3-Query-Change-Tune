## Task 6 — Reading the Plan

### 1. Pre-Execution Guess (Prediction)

Before running the query, I expected:

- **Clustered Index Scan** on `finance.Invoices` because there is no index on `DueAtUtc` or `PaidAmount`, so SQL Server may need to scan many invoices.
- **Nested Loops Join** with **Clustered Index Seek** on `identity.StudentProfiles` because `StudentId` references the Primary Key `Id`.
- **Compute Scalar** to calculate `Remaining` and `Urgency`.
- **Top N Sort** to sort by `Remaining DESC` and return only the top 15 rows.

### 2. Where My Guess Was Wrong

After checking the Actual Execution Plan, I found some differences:

1. **Adaptive Join instead of Nested Loops:** SQL Server estimated around 205,331 rows but actually processed 401,643 rows. Because the number of rows was high, it switched to the Hash Match branch instead of using Nested Loops.

2. **Nonclustered Index Scan:** SQL Server scanned `UQ_StudentProfiles_StudentNumber` instead of the Clustered Index. This index is smaller and already contains the `Id` because it is the Clustered Key.

3. **Parallelism:** SQL Server used 12 threads (DOP = 12) to process the data faster.

4. **Two Compute Scalar Operators:** The first calculated `Remaining` before sorting, while the second calculated `Urgency` after Top, so it only needed to calculate it for the final 15 rows.

### 3. Execution Statistics (STATISTICS IO, TIME)

**Invoices:**
- Logical Reads = 11,007 pages (around 86 MB).
- Scan Count = 13 because the query used parallel execution.
- Physical Reads = 2.
- Read-Ahead Reads = 10,449.

**StudentProfiles:**
- Logical Reads = 2,328 pages (around 18.2 MB).
- Scan Count = 13.
- Physical Reads = 3.
- Read-Ahead Reads = 2,221.

**Worktable:**
- Logical Reads = 0, which means the Top N Sort did not need to spill data to TempDB.

**Execution Time:**
- CPU Time = 1,609 ms.
- Elapsed Time = 1,410 ms.

CPU Time was higher than Elapsed Time because multiple threads were working at the same time.

### 4. Operator-by-Operator Breakdown

1. **Clustered Index Scan (Invoices) — 78%**
   - SQL Server scanned the Invoices table to find unpaid and overdue invoices.
   - It processed 401,643 rows instead of the estimated 205,331 rows.
   - There is no suitable index on the filtering columns.

2. **Compute Scalar — 0%**
   - Calculated `Remaining = TotalAmount - PaidAmount` for the invoices.

3. **Nonclustered Index Scan (StudentProfiles) — 17%**
   - SQL Server scanned the `UQ_StudentProfiles_StudentNumber` index.
   - It used this index because it is smaller than the clustered index and contains the required `Id`.

4. **Clustered Index Seek — Inactive Branch**
   - This was the alternative branch for the Adaptive Join if the number of rows was small.
   - It was not executed because the actual number of rows was high.

5. **Adaptive Join — 0%**
   - SQL Server selected the Hash Match branch because it received a large number of rows.
   - The Nested Loops branch was skipped.

6. **Top N Sort — 3%**
   - Sorted the results by `Remaining DESC`.
   - Kept only the top 15 candidates from each parallel thread.

7. **Gather Streams — 0%**
   - Combined the results from the parallel threads into one result stream.

8. **Top — 0%**
   - Returned only the final 15 rows.

9. **Compute Scalar — 0%**
   - Calculated the `Urgency` value using the CASE expression.
   - It was evaluated only for the final 15 rows.

10. **SELECT**
    - The final operator that returns the query results.

### 5. Final Observation

The main difference between my prediction and the actual plan was the Join algorithm. I expected Nested Loops, but SQL Server used an Adaptive Join and selected Hash Match because the actual number of rows was much larger than expected.

The query also used parallel execution with 12 threads to handle the large amount of data.