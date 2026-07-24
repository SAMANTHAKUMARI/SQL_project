CREATE DATABASE Employee_management_system;
USE Employee_management_system;


-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
select * from Jobdepartment;

-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
select * from Salarybonus;

-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);
select * from Employee;

-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
select * from Qualification;

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
select * from Leaves;

-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);
select * from Payroll;


-- Analysis Questions
-- 1. EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
SELECT COUNT(DISTINCT emp_ID) AS Total_Employees
FROM Employee;

-- Which departments have the highest number of employees?
SELECT
    jd.jobdept,
    COUNT(e.emp_ID) AS Employee_Count
FROM Employee e
JOIN JobDepartment jd
ON e.Job_ID = jd.Job_ID
GROUP BY jd.Jobdept
ORDER BY Employee_Count DESC;

-- What is the average salary per department?
SELECT
    jd.Jobdept,
    ROUND(AVG(sb.Amount),2) AS Avg_Salary
FROM JobDepartment jd
JOIN SalaryBonus sb
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.Jobdept;

-- Who are the top 5 highest-paid employees?
SELECT
    e.Emp_ID,
    CONCAT(e.FirstName,' ',e.LastName) AS Employee_Name,
    jd.JobDept,
    sb.Amount AS Salary
FROM Employee e
JOIN JobDepartment jd
ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb
ON jd.Job_ID = sb.Job_ID
ORDER BY sb.Amount DESC
LIMIT 5;

-- What is the total salary expenditure across the company?
SELECT
SUM(sb.Amount) AS Total_Salary_Expenditure
FROM Employee e
JOIN SalaryBonus sb
ON e.Job_ID = sb.Job_ID;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS
-- How many different job roles exist in each department?
SELECT
    Jobdept,
    COUNT(DISTINCT Name) AS Total_Job_Roles
FROM JobDepartment
GROUP BY JobDept;

-- What is the average salary range per department?
SELECT
    jd.JobDept,
    ROUND(AVG(sb.Amount),2) AS Average_Salary
FROM JobDepartment jd
JOIN SalaryBonus sb
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.JobDept;

-- Which job roles offer the highest salary?
SELECT
    jd.Name AS Job_Role,
    sb.Amount
FROM JobDepartment jd
JOIN SalaryBonus sb
ON jd.Job_ID = sb.Job_ID
ORDER BY sb.Amount DESC;

-- Which departments have the highest total salary allocation?
SELECT
    jd.JobDept,
    SUM(sb.Amount) AS Total_Salary
FROM Employee e
JOIN JobDepartment jd
ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.JobDept
ORDER BY Total_Salary DESC;

-- 3. QUALIFICATION AND SKILLS ANALYSIS
-- How many employees have at least one qualification listed?
SELECT
COUNT(DISTINCT Emp_ID) AS Qualified_Employees
FROM Qualification;

-- Which positions require the most qualifications?
SELECT
    Position,
    COUNT(Requirements) AS Total_Requirements
FROM Qualification
GROUP BY Position
ORDER BY Total_Requirements DESC;

-- Which employees have the highest number of qualifications?
SELECT
    e.Emp_ID,
    CONCAT(e.FirstName,' ',e.LastName) AS Employee_Name,
    COUNT(q.QualID) AS Qualification_Count
FROM Employee e
JOIN Qualification q
ON e.Emp_ID = q.Emp_ID
GROUP BY e.Emp_ID, Employee_Name
ORDER BY Qualification_Count DESC;

-- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
SELECT
    YEAR(Date) AS Leave_Year,
    COUNT(DISTINCT Emp_ID) AS Employees
FROM Leaves
GROUP BY YEAR(Date)
ORDER BY Employees DESC;

-- What is the average number of leave days taken by its employees per department?
SELECT
    jd.JobDept,
    ROUND(COUNT(l.Leave_ID) / COUNT(DISTINCT e.Emp_ID),2) AS Avg_Leave_Days
FROM Employee e
JOIN JobDepartment jd
ON e.Job_ID = jd.Job_ID
LEFT JOIN Leaves l
ON e.Emp_ID = l.Emp_ID
GROUP BY jd.JobDept;

-- Which employees have taken the most leaves?
SELECT
    e.Emp_ID,
    CONCAT(e.FirstName,' ',e.LastName) AS Employee_Name,
    COUNT(l.Leave_ID) AS Total_Leaves
FROM Employee e
JOIN Leaves l
ON e.Emp_ID = l.Emp_ID
GROUP BY e.Emp_ID, Employee_Name
ORDER BY Total_Leaves DESC;

-- What is the total number of leave days taken company-wide?
SELECT
COUNT(*) AS Total_Leave_Days
FROM Leaves;

-- How do leave days correlate with payroll amounts?
SELECT
    e.Emp_ID,
    CONCAT(e.FirstName,' ',e.LastName) AS Employee_Name,
    COUNT(l.Leave_ID) AS Leave_Days,
    AVG(p.Total_Amount) AS Payroll_Amount
FROM Employee e
LEFT JOIN Leaves l
ON e.Emp_ID = l.Emp_ID
LEFT JOIN Payroll p
ON e.Emp_ID = p.Emp_ID
GROUP BY e.Emp_ID, Employee_Name
ORDER BY Leave_Days DESC;

-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
SELECT
    YEAR(Date) AS Year,
    MONTH(Date) AS Month,
    SUM(Total_Amount) AS Monthly_Payroll
FROM Payroll
GROUP BY YEAR(Date), MONTH(Date)
ORDER BY Year, Month;

-- What is the average bonus given per department?
SELECT
    jd.JobDept,
    ROUND(AVG(sb.Bonus),2) AS Avg_Bonus
FROM JobDepartment jd
JOIN SalaryBonus sb
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.JobDept;

-- Which department receives the highest total bonuses?
SELECT
    jd.JobDept,
    SUM(sb.Bonus) AS Total_Bonus
FROM Employee e
JOIN JobDepartment jd
ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.JobDept
ORDER BY Total_Bonus DESC;

-- What is the average value of total_amount after considering leave deductions?
SELECT
ROUND(AVG(Total_Amount),2) AS Average_Payroll
FROM Payroll;







