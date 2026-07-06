# Library Management System SQL Project

## Project Overview

**Project Title**: Library Management System
**Level**: Intermediate
**Database**: Library Management Database
**Main Tables**: `books`, `branch`, `employees`, `issued_status`, `members`, `return_status`

This project uses SQL to manage and analyze a library system. The project includes basic table exploration, CRUD operations, CTAS queries, joins, overdue book tracking, branch performance analysis, and stored procedures for issuing and returning books.

The goal of this project was to practice SQL skills that are used in real database work. This includes inserting records, updating records, deleting records, joining tables, creating summary tables, and using stored procedures to automate common library actions.

## Tables Used

The project uses the following tables:

| Table Name      | Purpose                                                                |
| --------------- | ---------------------------------------------------------------------- |
| `books`         | Stores book details, rental price, status, author, and publisher       |
| `branch`        | Stores branch details and manager information                          |
| `employees`     | Stores employee details and branch assignment                          |
| `issued_status` | Tracks which books were issued, by which employee, and to which member |
| `members`       | Stores member details and registration dates                           |
| `return_status` | Tracks returned books, return dates, and book quality                  |

## Initial Table Checks

The project starts by checking the data in each table.

```sql
SELECT * FROM books;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM issued_status;
SELECT * FROM members;
SELECT * FROM return_status;
```

## Project Tasks

### 1. Create a New Book Record

This query inserts a new book into the `books` table.

```sql
INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
VALUES
('978-1-60129', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B Lippincott and Co0');
```

The publisher value was then corrected.

```sql
UPDATE books
SET publisher = 'J.B Lippincott and Co'
WHERE isbn = '978-1-60129';
```

### 2. Update an Existing Member Address

This query updates the address for member `C119`.

```sql
UPDATE members
SET member_adress = '111 Columbus St'
WHERE member_id = 'C119';
```

### 3. Delete a Record from the Issued Status Table

This query deletes the issued record with `issued_id = 'IS121'`.

```sql
DELETE FROM issued_status
WHERE issued_id = 'IS121';
```

This query checks whether the record still exists.

```sql
SELECT *
FROM issued_status
WHERE issued_id = 'IS121';
```

### 4. Retrieve All Books Issued by a Specific Employee

This query retrieves all books issued by employee `E101`.

```sql
SELECT *
FROM issued_status
WHERE issued_emp_id = 'E101';
```

### 5. Rank Employees by Number of Books Issued

This query lists employees based on how many book issue records they processed.

```sql
SELECT 
    issued_emp_id,
    COUNT(issued_id) AS total_book_issued
FROM issued_status
GROUP BY issued_emp_id
ORDER BY total_book_issued DESC;
```

### 6. List Employees Who Issued More Than One Book

This query shows employees who processed more than one issued book record.

```sql
SELECT issued_emp_id
FROM issued_status
GROUP BY issued_emp_id
HAVING COUNT(issued_id) > 1;
```

## CTAS Queries

### 7. Create a Book Count Summary Table

This query creates a new table called `book_count` that shows each book and how many times it was issued.

```sql
CREATE TABLE book_count
AS
SELECT 
    b.isbn,
    b.book_title,
    COUNT(i.issued_id) AS n_issued
FROM books AS b
JOIN issued_status AS i
    ON i.issued_book_isbn = b.isbn
GROUP BY 1, 2;
```

```sql
SELECT *
FROM book_count;
```

### 8. Create a Table for Books Over $7

This query creates a new table that stores books with a rental price greater than `$7`.

```sql
CREATE TABLE book_over_seven_dollars
AS 
SELECT *
FROM books
WHERE rental_price > 7;
```

```sql
SELECT *
FROM book_over_seven_dollars;
```

### 9. Create a Table of Active Members

This query creates a table of members who issued at least one book within the last 3 years.

```sql
CREATE TABLE active_members
AS
SELECT *
FROM members
WHERE member_id IN (
    SELECT DISTINCT issued_member_id
    FROM issued_status
    WHERE issued_date >= CURRENT_DATE - INTERVAL '3 years'
);
```

```sql
SELECT *
FROM active_members;
```

## Data Analysis Queries

### 10. Retrieve All Books in the Classic Category

```sql
SELECT *
FROM books
WHERE category = 'Classic';
```

### 11. Find Total Rental Income by Category

This query calculates total rental income and total issue count by book category.

```sql
SELECT 
    b.category,
    SUM(b.rental_price),
    COUNT(*)
FROM books AS b
JOIN issued_status AS i
    ON i.issued_book_isbn = b.isbn
GROUP BY 1;
```

### 12. List Members Registered in the Last 180 Days

Two new members were inserted for testing.

```sql
INSERT INTO members(member_id, member_name, member_adress, reg_date)
VALUES
('C117', 'David', '145 Main St', '2026-06-01'),
('C190', 'John', '111 Car St', '2026-05-01');
```

This query lists members who registered in the last 180 days.

```sql
SELECT *
FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';
```

### 13. List Employees with Their Branch Manager and Branch Details

This query joins employees with their branch information and manager details.

```sql
SELECT 
    e1.*,
    e1.emp_name AS manager,
    b1.manager_id
FROM employees AS e1
JOIN branch AS b1
    ON b1.branch_id = e1.branch_id
JOIN employees AS e2
    ON b1.manager_id = e2.emp_id;
```

### 14. Create a List of Books That Are Not Returned Yet

This query finds issued books that do not have a matching return record.

```sql
SELECT 
    DISTINCT isd.issued_book
FROM issued_status AS isd
LEFT JOIN return_status AS rs
    ON isd.issued_id = rs.issued_id
WHERE rs.return_id IS NULL;
```

### 15. Add Book Quality to Return Status

This query adds a new column called `book_quality` to the `return_status` table.

```sql
ALTER TABLE return_status
ADD COLUMN book_quality VARCHAR(15) DEFAULT('Great');
```

This query marks specific returned books as damaged.

```sql
UPDATE return_status
SET book_quality = 'Damaged'
WHERE issued_id IN ('IS112', 'IS117', 'IS118');
```

```sql
SELECT *
FROM return_status;
```

### 16. Identify Members with Overdue Books

This query finds members who have books that are not returned after more than 30 days.

```sql
SELECT 
    i.issued_member_id,
    m.member_name,
    b.book_title,
    i.issued_date,
    CURRENT_DATE - i.issued_date AS over_due
FROM issued_status AS i
JOIN members AS m
    ON m.member_id = i.issued_member_id
JOIN books AS b
    ON b.isbn = i.issued_book_isbn
LEFT JOIN return_status AS rs
    ON rs.issued_id = i.issued_id
WHERE 
    rs.return_date IS NULL
    AND (CURRENT_DATE - i.issued_date) > 30
ORDER BY 2;
```

## Book Return Process

### 17. Manually Update Book Status on Return

This part tests how book status changes when a book is returned.

First, the book status is set to unavailable.

```sql
UPDATE books
SET status = 'no'
WHERE isbn = '978-0-330-25864-8';
```

Then a return record is inserted.

```sql
INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
VALUES
('RS177', 'IS106', CURRENT_DATE, 'Good');
```

After the return is recorded, the book status is updated back to available.

```sql
UPDATE books
SET status = 'yes'
WHERE isbn = '978-0-330-25864-8';
```

## Stored Procedures

### 18. Stored Procedure to Add Return Records

This procedure inserts a return record, gets the book and member information, updates the book status to available, and prints a return message.

```sql
CREATE OR REPLACE PROCEDURE add_return_records (
    person_return_id VARCHAR(10),
    person_issued_id VARCHAR(10),
    person_book_quality VARCHAR(15)
)
LANGUAGE plpgsql
AS $$

DECLARE
    v_isbn VARCHAR(50);
    v_book_name VARCHAR(50);
    v_member_name VARCHAR(50);

BEGIN
    INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
    VALUES
    (person_return_id, person_issued_id, CURRENT_DATE, person_book_quality);

    SELECT
        issued_book_isbn,
        issued_book,
        member_name
        INTO
        v_isbn,
        v_book_name,
        v_member_name
    FROM issued_status AS ist
    JOIN members AS m
        ON ist.issued_member_id = m.member_id
    WHERE issued_id = person_issued_id;
    
    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    RAISE NOTICE 'Thank you % for returning %', v_member_name, v_book_name; 

END;
$$;
```

Example procedure calls:

```sql
CALL add_return_records('RS138', 'IS106', 'Good');

CALL add_return_records('RS199', 'IS140', 'Bad');
```

### 19. Stored Procedure to Issue a Book

This procedure checks if a book is available. If the book is available, it adds a new issued record and updates the book status to unavailable. If the book is not available, it prints a message saying the book cannot be issued.

```sql
CREATE OR REPLACE PROCEDURE issue_book(
    person_issued_id VARCHAR(10),
    person_issued_member_id VARCHAR(30),
    person_issued_book_isbn VARCHAR(30),
    person_issued_emp_id VARCHAR(10)
)
LANGUAGE plpgsql
AS $$

DECLARE
    v_status VARCHAR(10);

BEGIN
    SELECT 
        status
        INTO
        v_status
    FROM books
    WHERE isbn = person_issued_book_isbn;

    IF v_status = 'yes' THEN 

        INSERT INTO issued_status(
            issued_id,
            issued_member_id,
            issued_date,
            issued_book_isbn,
            issued_emp_id
        )
        VALUES
        (
            person_issued_id,
            person_issued_member_id,
            CURRENT_DATE,
            person_issued_book_isbn,
            person_issued_emp_id
        );

        UPDATE books
        SET status = 'no'
        WHERE isbn = person_issued_book_isbn;
    
        RAISE NOTICE 'Book records added successfully for book isbn : %', person_issued_book_isbn;
    
    ELSE
        RAISE NOTICE 'Sorry to inform you the book you have requested is unavailable book_isbn: %', person_issued_book_isbn;
    END IF;

END;
$$;
```

Example procedure calls:

```sql
CALL issue_book('IS192', 'C108', '978-0-553-29698-2', 'E104');

CALL issue_book('IS156', 'C108', '978-0-375-41398-8', 'E104');
```

## Branch Performance Report

### 20. Create a Branch Report Table

This query creates a branch performance report showing the number of books issued, number of books returned, and total revenue by branch.

```sql
DROP TABLE IF EXISTS branch_report;

CREATE TABLE branch_report
AS
SELECT 
    b.branch_id,
    b.manager_id,
    COUNT(ist.issued_id) AS number_book_issued,
    COUNT(rs.return_id) AS number_of_book_return,
    SUM(bk.rental_price) AS total_revenue
FROM issued_status AS ist
JOIN employees AS e
    ON e.emp_id = ist.issued_emp_id
JOIN branch AS b
    ON e.branch_id = b.branch_id
LEFT JOIN return_status AS rs
    ON rs.issued_id = ist.issued_id
JOIN books AS bk
    ON ist.issued_book_isbn = bk.isbn
GROUP BY 1, 2;
```

```sql
SELECT *
FROM branch_report;
```

## Employee Performance

### 21. Find Employees with the Most Book Issues Processed

This query shows employees and how many book issue records they processed, along with their branch information.

```sql
SELECT  
    e.emp_name,
    b.*,
    COUNT(ist.issued_id) AS no_book_issued
FROM issued_status AS ist
JOIN employees AS e
    ON e.emp_id = ist.issued_emp_id
JOIN branch AS b 
    ON e.branch_id = b.branch_id
GROUP BY 1, 2;
```

## Skills Used

* `SELECT`
* `INSERT INTO`
* `UPDATE`
* `DELETE`
* `WHERE`
* `GROUP BY`
* `HAVING`
* `ORDER BY`
* `JOIN`
* `LEFT JOIN`
* `COUNT`
* `SUM`
* `DISTINCT`
* `CURRENT_DATE`
* `INTERVAL`
* `CTAS`
* `ALTER TABLE`
* Stored procedures
* `IF` statements in PL/pgSQL
* `RAISE NOTICE`

## Project Summary

In this project, I worked with a library management database and used SQL to complete different database tasks. I inserted and updated book and member records, deleted issued records, created summary tables, found overdue books, tracked returned books, and created reports for branch and employee performance.

I also created stored procedures to handle two common library actions: returning books and issuing books. These procedures update the correct tables and help automate the library workflow.

This project helped me practice SQL beyond basic queries by using joins, CTAS, stored procedures, table updates, and business-style analysis.

Thank you for your interest in this project!
