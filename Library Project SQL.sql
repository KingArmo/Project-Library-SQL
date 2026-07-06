SELECT * FROM books;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM issued_status;
SELECT * FROM members;
SELECT * FROM return_status;

-- Project Task

-- Create a new record -- 978-1-60129, To Kill a Mockingbird, classic, 6.00, yes, Harper Lee, J.B Lippincott and Co

INSERT INTO books(isbn,book_title, category, rental_price, status, author, publisher)
VALUES
('978-1-60129', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B Lippincott and Co0');

UPDATE books
SET publisher = 'J.B Lippincott and Co'
WHERE isbn = '978-1-60129';

-- Update an Existing Members adress
UPDATE members
SET member_adress = '111 Columbus St'
WHERE member_id = 'C119';

-- Delete a record from the issued status table, the objective is to delete teh record with issued_id = 'IS121' from the issued_status table.
DELETE FROM issued_status
WHERE issued_id = 'IS121';

SELECT * FROM issued_status
WHERE issued_id = 'IS121';

--Retrive all books issued by specific employee, the objective is to select all the books issued by the employee wtih emp_id = 'E101'
SELECT * FROM issued_status
WHERE issued_emp_id = 'E101';

-- List the members who have issued the books, rank them from most to least issued

SELECT 
	issued_emp_id,
	COUNT (issued_id) as total_book_issued
FROM issued_status
GROUP BY issued_emp_id
ORDER BY total_book_issued DESC
;

-- List members who have issued more than one book, the objective is to group by to find members who have issued more than on book

SELECT issued_emp_id
FROM issued_status
GROUP BY issued_emp_id
HAVING COUNT (issued_id) > 1
;

-- CTAS
-- Create Summary Tables using CTAs to generate new tables based on query results with each book and total book_issued_cnt
CREATE TABLE book_count
AS
SELECT 
	b.isbn,
	b.book_title,
	COUNT(i.issued_id) as n_issued
FROM books as b
JOIN
issued_status as i
ON i.issued_book_isbn = b.isbn
GROUP BY 1,2
;

SELECT * FROM book_count;

-- Retrieve all books in a specific category
SELECT * FROM books
WHERE category = 'Classic';

-- Find the total Rental Income by Category
SELECT 
	b.category,
	SUM(b.rental_price),
	COUNT(*)
FROM books as b
JOIN
issued_status as i
ON i.issued_book_isbn = b.isbn
GROUP BY 1
;

-- List the members who registered in the Last 180 Days
INSERT INTO members(member_id, member_name, member_adress, reg_date)
VALUES
('C117', 'David', '145 Main St', '2026-06-01'),
('C190', 'John', '111 Car St', '2026-05-01');

SELECT * FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';

-- List Employees wtih thier branch managers name and their branch dettails
SELECT 
	e1.*,
	e1.emp_name as manager,
	b1.manager_id
FROM employees as e1
JOIN
branch as b1
ON b1.branch_id = e1.branch_id
JOIN
employees as e2
ON b1.manager_id = e2.emp_id
;

-- Create a Table of Books wtih Rental Price Above a Certain Threshold of $7
CREATE TABLE book_over_seven_dollars
AS 
SELECT * FROM Books
WHERE rental_price > 7
;

SELECT * FROM book_over_seven_dollars;

-- Create a list of books that are not returned yet

SELECT * FROM issued_status;
SELECT * FROM return_status;

SELECT 
	DISTINCT isd.issued_book
FROM issued_status as isd
LEFT JOIN
return_status as rs
ON isd.issued_id = rs.issued_id
WHERE rs.return_id IS NULL
;

--- Adding some records as damaged and great
ALTER TABLE return_status
ADD COLUMN book_quality VARCHAR (15) DEFAULT('Great')
;

UPDATE return_status
SET book_quality = 'Damaged'
WHERE issued_id 
	IN('IS112', 'IS117', 'IS118');
	
SELECT * FROM return_status;

-- Identify Members with Overdue books (30 day period)

SELECT 
	i.issued_member_id,
	m.member_name,
	b.book_title,
	i.issued_date,
	CURRENT_DATE - i.issued_date as over_due
FROM issued_status as i
JOIN
members as m
	ON m.member_id = i.issued_member_id
JOIN
books as b
	ON b.isbn = i.issued_book_isbn
LEFT JOIN
return_status as rs
	ON rs.issued_id = i.issued_id
WHERE 
	rs.return_date IS NULL
	AND
	(CURRENT_DATE - i.issued_date) > 30
ORDER BY 2
;

-- Update book status on return

-- Manual adding on record
UPDATE books
SET status = 'no'
WHERE isbn = '978-0-330-25864-8'
;

SELECT * FROM books
WHERE isbn = '978-0-330-25864-8'

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-330-25864-8'
;

SELECT * FROM return_status
WHERE return_book_isbn = '978-0-330-25864-8'
;

INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
VALUES
('RS177', 'IS106', CURRENT_DATE, 'Good')
;

SELECT * FROM return_status
WHERE issued_id = 'IS106'
;

UPDATE books
SET status = 'yes'
WHERE isbn = '978-0-330-25864-8'
;

SELECT * FROM members
WHERE member_id = 'C106'
;

--Store procedures 
CREATE OR REPLACE PROCEDURE add_return_records (person_return_id VARCHAR(10), person_issued_id VARCHAR(10), person_book_quality VARCHAR (15))
LANGUAGE plpgsql
AS $$

DECLARE
	v_isbn VARCHAR(50);
	v_book_name VARCHAR (50);
	v_member_name VARCHAR (50);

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
$$


-- Testing the functions add_return_records
'IS106' '978-0-330-25864-8' 'Animal Farm'
SELECT * FROM issued_status;


UPDATE return_status
SET 
	return_date = NULL, 
	book_quality = NULL
WHERE issued_id = 'IS106'
;


SELECT * FROM books
WHERE isbn = '978-0-330-25864-8'
;

SELECT * FROM return_status
WHERE issued_id = 'IS106'
;

SELECT * FROM books
WHERE isbn = '978-0-330-25864-8'

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-330-25864-8'

SELECT * FROM return_status
WHERE issued_id = 'IS106'

SELECT * FROM return_status
WHERE issued_id = 'IS140'

SELECT * FROM members

SELECT * FROM books
WHERE isbn = '978-0-330-25864-8';

UPDATE books
SET status = 'no'
WHERE isbn = '978-0-330-25864-8'

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-330-25864-8'

-- Calling the function
CALL add_return_records ('RS138', 'IS106', 'Good');

CALL add_return_records ('RS199', 'IS140', 'Bad');

-- Branch Performance Report
SELECT * FROM branch;
SELECT * FROM issued_status;
SELECT * FROM employees;
SELECT * FROM books;
SELECT * FROM return_status;

DROP TABLE IF EXISTS branch_report;
CREATE TABLE branch_report
AS
SELECT 
	b.branch_id,
	b.manager_id,
	COUNT(ist.issued_id) as number_book_issued,
	COUNT(rs.return_id) as number_of_book_return,
	SUM(bk.rental_price) as total_revenue
FROM issued_status as ist
JOIN
employees as e
ON e.emp_id = ist.issued_emp_id
JOIN
branch as b
ON e.branch_id = b.branch_id
LEFT JOIN
return_status as rs
ON rs.issued_id = ist.issued_id
JOIN
books as bk
ON ist.issued_book_isbn = bk.isbn
GROUP BY 1, 2
;

SELECT * FROM branch_report;

-- Create an table of Active Members (CTAS)

CREATE TABLE active_members
AS
SELECT * FROM members
WHERE member_id IN (SELECT 
						DISTINCT issued_member_id
					FROM issued_status
					WHERE 
						issued_date >= CURRENT_DATE - INTERVAL '3 years'
					)
;
SELECT * FROM active_members;

-- Find employees with the most book issues processed

SELECT  
	e.emp_name,
	b.*,
	COUNT(ist.issued_id) as no_book_issued
FROM issued_status as ist
JOIN
employees as e
ON e.emp_id = ist.issued_emp_id
JOIN
branch as b 
ON e.branch_id = b.branch_id
GROUP BY 1, 2
;

-- Stored Procedure Objective to manage the status of books in a library system

SELECT * FROM books;
SELECT * FROM issued_status;

CREATE OR REPLACE PROCEDURE issue_book(person_issued_id VARCHAR(10), person_issued_member_id VARCHAR (30), person_issued_book_isbn VARCHAR(30), person_issued_emp_id VARCHAR(10))
LANGUAGE plpgsql
AS $$

DECLARE
v_status VARCHAR (10);


BEGIN

	SELECT 
		status
		INTO
		v_status
	FROM books
	WHERE isbn = person_issued_book_isbn;

	IF v_status = 'yes' THEN 

		INSERT INTO issued_status(issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
			VALUES
			(person_issued_id, person_issued_member_id, CURRENT_DATE, person_issued_book_isbn, person_issued_emp_id);

		UPDATE books
			SET status = 'no'
			WHERE isbn = person_issued_book_isbn;
	
		RAISE NOTICE 'Book records added successfully for book isbn : %', person_issued_book_isbn;
	
	ELSE
		RAISE NOTICE 'Sorry to inform you the book you have requested is unavailable book_isbn: %', person_issued_book_isbn;
	END IF;

END;
$$
SELECT * FROM books
978-0-553-29698-2
978-0-375-41398-8

CALL issue_book ('IS192', 'C108', '978-0-553-29698-2', 'E104');

SELECT * FROM books
WHERE isbn = '978-0-553-29698-2';

CALL issue_book ('IS156', 'C108', '978-0-375-41398-8', 'E104');

SELECT * FROM books
WHERE isbn = '978-0-375-41398-8'

