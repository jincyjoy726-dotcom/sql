-- Create a database CompanyDB.
CREATE DATABASE CompanyDB;
USE CompanyDB;

-- Department(DeptID PK, DeptName UNIQUE)
CREATE TABLE Department (DeptID INT PRIMARY KEY,DeptName VARCHAR(50) UNIQUE);

-- Employee(EmpID PK, EmpName, Salary, DeptID FK references Department)
CREATE TABLE Employee (EmpID INT PRIMARY KEY,EmpName VARCHAR(50) NOT NULL,Salary DECIMAL(10,2) NOT NULL,DeptID INT,FOREIGN KEY (DeptID) REFERENCES Department(DeptID));

-- Insert at least 5 departments and 10 employees.

INSERT INTO Department (DeptID, DeptName) VALUES
(1, 'HR'),
(2, 'Finance'),
(3, 'IT'),
(4, 'Marketing'),
(5, 'Sales');

INSERT INTO Employee (EmpID, EmpName, Salary, DeptID) VALUES
(101, 'Jincy', 50000, 1),
(102, 'Amala', 55000, 2),
(103, 'Ruksana', 60000, 3),
(104, 'Arjun', 52000, 1),
(105, 'Anandhu', 58000, 4),
(106, 'Madhav', 61000, 3),
(107, 'Hari', 53000, 2),
(108, 'Vaishnavi', 57000, 5),
(109, 'Jessy', 59000, 4),
(110, 'Jibin', 60000, 5);

-- Update salary of one employee.
UPDATE Employee
SET Salary = 5000
WHERE EmpID = '110';

-- Delete one employee.
DELETE FROM Employee WHERE EmpID='109';

-- Show all employees in a department.
SELECT EmpID,EmpName FROM Employee WHERE DeptID = (SELECT DeptID FROM Department WHERE DeptName ='HR');

-- Find employees with salary > 50000.
SELECT * FROM Employee WHERE Salary >50000;

-- Show employees whose names start with "A".
SELECT EmpName FROM Employee WHERE EmpName LIKE 'A%';

-- Get top 3 highest salaries
SELECT EmpName , Salary FROM Employee ORDER BY Salary DESC LIMIT 3;

-- Count employees per department.
SELECT DeptID, COUNT(*) AS EmployeeCount
FROM Employee
GROUP BY DeptID;
select * from Employee;
-- Find average salary per department.
SELECT d.DeptName ,AVG(e.Salary) AS AverageSalary FROM Employee e JOIN Department d ON e.DeptID=d.DeptID GROUP BY d.DeptName;  

-- Show departments with more than 2 employees.
SELECT d.DeptName, COUNT(e.EmpID) AS EmployeeCount
FROM Department d
JOIN Employee e ON d.DeptID = e.DeptID
GROUP BY d.DeptName
HAVING COUNT(e.EmpID) > 1;

-- Show employees with their department names
SELECT e.EmpID, e.EmpName, e.Salary, d.DeptName
FROM Employee e
JOIN Department d ON e.DeptID = d.DeptID;

-- Show all departments even if no employees exist (LEFT JOIN).

SELECT d.DeptName, e.EmpID, e.EmpName
FROM Department d
LEFT JOIN Employee e ON d.DeptID = e.DeptID;

-- Find employees earning more than average salary.
SELECT EmpID, EmpName, Salary
FROM Employee
WHERE Salary > (SELECT AVG(Salary) FROM Employee);
-- Get employees in DeptID 1 or DeptID 2 (UNION).

SELECT EmpID, EmpName, DeptID
FROM Employee
WHERE DeptID = 1 UNION
SELECT EmpID, EmpName, DeptID
FROM Employee
WHERE DeptID = 2;

-- Get employees common to DeptID 1 and DeptID 2 (INTERSECT).

SELECT EmpID, EmpName, DeptID
FROM Employee
WHERE DeptID = 1 INTERSECT
SELECT EmpID, EmpName, DeptID
FROM Employee
WHERE DeptID = 2;

-- Create an index on Salary.

CREATE INDEX index_salary
ON Employee (Salary);
 SELECT * FROM Employee WHERE Salary > '60000';

-- Create a view showing employees with salary > 60000.

CREATE VIEW HighESTSalary AS
SELECT *
FROM Employee
WHERE Salary > 60000;
 SELECT * FROM HighESTSalary;
-- Create a stored procedure to get employees by department.
DELIMITER //

CREATE PROCEDURE GetEmployeesByDepartment(IN dept_id INT)
BEGIN
    SELECT EmpID, EmpName, Salary, DeptID
    FROM Employee
    WHERE DeptID = dept_id;
END //

DELIMITER ;
CALL GetEmployeesByDepartment(3);

DELIMITER //

CREATE FUNCTION YearlySalary(monthly_salary DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE yearly_salary DECIMAL(10,2);
    SET yearly_salary = monthly_salary * 12;
    RETURN yearly_salary;
END //

DELIMITER ;

SELECT YearlySalary(100);

-- Transfer money between two employees (use COMMIT/ROLLBACK).

START TRANSACTION;
UPDATE Employee
SET Salary = Salary - 5000
WHERE EmpID = 101;
UPDATE Employee
SET Salary = Salary + 5000
WHERE EmpID = 102;
COMMIT;

SELECT * FROM Employee WHERE EmpID ='101';
SELECT * FROM Employee WHERE EmpID ='102';

START TRANSACTION;
UPDATE Employee
SET Salary = Salary - 5000
WHERE EmpID = 101;
ROLLBACK;

-- Use ROW_NUMBER to rank employees by salary.
SELECT EmpID,EmpName,Salary,
  ROW_NUMBER() OVER (ORDER BY Salary DESC) AS SalaryRank
FROM Employee;

-- Create a trigger to log whenever salary is updated.

CREATE TABLE SalaryLog (
  LogID INT AUTO_INCREMENT PRIMARY KEY,
  EmpID INT,
  OldSalary DECIMAL(10,2),
  NewSalary DECIMAL(10,2),
  ChangeDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER LogSalaryUpdate
AFTER UPDATE ON Employee
FOR EACH ROW
BEGIN
  IF OLD.Salary <> NEW.Salary THEN
    INSERT INTO SalaryLog (EmpID, OldSalary, NewSalary)
    VALUES (OLD.EmpID, OLD.Salary, NEW.Salary);
  END IF;
END //

DELIMITER ;

SELECT * FROM SalaryLog;

UPDATE Employee
SET Salary = Salary + 1000
WHERE EmpID = 101;
