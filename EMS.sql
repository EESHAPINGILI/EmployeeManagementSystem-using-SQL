-- creation of Database 
create database ems;
Use ems;
-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
Select * from JobDepartment;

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
select * from SalaryBonus;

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
    COUNT(e.emp_ID) AS employee_count
FROM Employee e
JOIN JobDepartment jd 
    ON e.Job_ID = jd.Job_ID
GROUP BY jd.jobdept
ORDER BY employee_count DESC;

-- What is the average salary per department?
SELECT 
    jd.jobdept,
    AVG(sb.annual) AS avg_annual_salary
FROM JobDepartment jd
JOIN SalaryBonus sb 
    ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY avg_annual_salary DESC;

-- Who are the top 5 highest-paid employees?
SELECT 
    e.emp_ID,
    e.firstname,
    e.lastname,
    jd.jobdept,
    sb.annual AS annual_salary
FROM Employee e
JOIN SalaryBonus sb 
    ON e.Job_ID = sb.Job_ID
JOIN JobDepartment jd 
    ON e.Job_ID = jd.Job_ID
ORDER BY sb.annual DESC
LIMIT 5;

-- What is the total salary expenditure across the company?
SELECT 
    SUM(sb.annual) AS total_annual_expenditure
FROM Employee e
JOIN SalaryBonus sb 
    ON e.Job_ID = sb.Job_ID;
    
-- 2. JOB ROLE AND DEPARTMENT ANALYSIS
-- How many different job roles exist in each department?
SELECT 
    jobdept,
    COUNT(Job_ID) AS total_job_roles
FROM JobDepartment
GROUP BY jobdept
ORDER BY total_job_roles DESC;

-- What is the average salary range per department?
SELECT 
    jobdept AS department,
    AVG(
        (CAST(SUBSTRING_INDEX(salaryrange, '-', 1) AS DECIMAL(10,2)) +
         CAST(SUBSTRING_INDEX(salaryrange, '-', -1) AS DECIMAL(10,2))) / 2
    ) AS avg_salary_range
FROM JobDepartment
GROUP BY jobdept
ORDER BY avg_salary_range DESC;

-- Which job roles offer the highest salary?
SELECT 
    jd.name AS job_role,
    jd.jobdept AS department,
    sb.annual AS annual_salary
FROM JobDepartment jd
JOIN SalaryBonus sb 
    ON jd.Job_ID = sb.Job_ID
ORDER BY sb.annual DESC
LIMIT 5;

-- Which departments have the highest total salary allocation?
SELECT 
    jd.jobdept AS department,
    SUM(p.total_amount) AS total_salary_allocation
FROM Payroll p
JOIN JobDepartment jd 
    ON p.job_ID = jd.Job_ID
GROUP BY jd.jobdept
ORDER BY total_salary_allocation DESC;

-- 3. QUALIFICATION AND SKILLS ANALYSIS
-- How many employees have at least one qualification listed?
SELECT 
    COUNT(DISTINCT e.emp_ID) AS employees_with_qualification
FROM Employee e
JOIN Qualification q 
    ON e.emp_ID = q.Emp_ID;

-- Which positions require the most qualifications?
SELECT 
    Position,
    COUNT(*) AS total_qualifications
FROM Qualification
GROUP BY Position
ORDER BY total_qualifications DESC;

-- Which employees have the highest number of qualifications?
SELECT 
    e.emp_ID,
    e.firstname,
    e.lastname,
    COUNT(q.QualID) AS total_qualifications
FROM Employee e
JOIN Qualification q 
    ON e.emp_ID = q.Emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY total_qualifications DESC;

-- 4. LEAVE AND ABSENCE PATTERNS

-- Which year had the most employees taking leaves?
SELECT 
    YEAR(date) AS leave_year,
    COUNT(DISTINCT emp_ID) AS employees_on_leave
FROM Leaves
GROUP BY YEAR(date)
ORDER BY employees_on_leave DESC;

-- What is the average number of leave days taken by its employees per department?
SELECT 
    jd.jobdept AS department,
    AVG(emp_leave_count.total_leaves) AS avg_leave_days
FROM (
        SELECT 
            e.emp_ID,
            e.Job_ID,
            COUNT(l.leave_ID) AS total_leaves
        FROM Employee e
        LEFT JOIN Leaves l 
            ON e.emp_ID = l.emp_ID
        GROUP BY e.emp_ID, e.Job_ID
     ) AS emp_leave_count
JOIN JobDepartment jd 
    ON emp_leave_count.Job_ID = jd.Job_ID
GROUP BY jd.jobdept
ORDER BY avg_leave_days DESC;

-- Which employees have taken the most leaves?
SELECT 
    e.emp_ID,
    e.firstname,
    e.lastname,
    COUNT(l.leave_ID) AS total_leave_days
FROM Employee e
JOIN Leaves l 
    ON e.emp_ID = l.emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY total_leave_days DESC;

-- What is the total number of leave days taken company-wide?
SELECT 
    COUNT(*) AS total_leave_days_companywide
FROM Leaves;

-- How do leave days correlate with payroll amounts?
SELECT 
    e.emp_ID,
    e.firstname,
    e.lastname,
    COUNT(l.leave_ID) AS total_leave_days,
    SUM(p.total_amount) AS total_payroll_amount
FROM Employee e
LEFT JOIN Leaves l 
    ON e.emp_ID = l.emp_ID
LEFT JOIN Payroll p 
    ON e.emp_ID = p.emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY total_leave_days DESC;

-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
SELECT 
    YEAR(date) AS payroll_year,
    MONTH(date) AS payroll_month,
    SUM(total_amount) AS total_monthly_payroll
FROM Payroll
GROUP BY YEAR(date), MONTH(date)
ORDER BY payroll_year, payroll_month;

-- What is the average bonus given per department?
SELECT 
    jd.jobdept AS department,
    AVG(sb.bonus) AS avg_bonus
FROM Employee e
JOIN JobDepartment jd 
    ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb 
    ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY avg_bonus DESC;

-- Which department receives the highest total bonuses?
SELECT 
    jd.jobdept AS department,
    SUM(sb.bonus) AS total_bonus_paid
FROM Payroll p
JOIN JobDepartment jd 
    ON p.job_ID = jd.Job_ID
JOIN SalaryBonus sb 
    ON p.salary_ID = sb.salary_ID
GROUP BY jd.jobdept
ORDER BY total_bonus_paid DESC;

-- What is the average value of total_amount after considering leave deductions?
SELECT 
    AVG(total_amount) AS avg_payroll_after_leave
FROM Payroll
WHERE leave_ID IS NOT NULL;







   


