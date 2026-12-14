DROP DATABASE IF EXISTS payroll_db;
CREATE DATABASE payroll_db;
USE payroll_db;

CREATE TABLE department (
    dept_id    INT          PRIMARY KEY,
    dept_name  VARCHAR(50)  NOT NULL UNIQUE
);

CREATE TABLE employee (
    emp_id       INT          PRIMARY KEY,
    name         VARCHAR(80)  NOT NULL,
    dept_id      INT          NOT NULL,
    designation  VARCHAR(50)  NOT NULL,
    join_date    DATE         NOT NULL,
    CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id)
        REFERENCES department (dept_id)
);

CREATE TABLE salary (
    salary_id  INT            AUTO_INCREMENT PRIMARY KEY,
    emp_id     INT            NOT NULL,
    pay_month  DATE           NOT NULL,
    basic      DECIMAL(10,2)  NOT NULL,
    allowance  DECIMAL(10,2)  NOT NULL DEFAULT 0,
    deduction  DECIMAL(10,2)  NOT NULL DEFAULT 0,
    CONSTRAINT fk_sal_emp   FOREIGN KEY (emp_id) REFERENCES employee (emp_id),
    CONSTRAINT uq_emp_month UNIQUE (emp_id, pay_month),
    CONSTRAINT chk_basic    CHECK (basic > 0),
    CONSTRAINT chk_allow    CHECK (allowance >= 0),
    CONSTRAINT chk_deduct   CHECK (deduction >= 0)
);

INSERT INTO department VALUES
(10, 'Engineering'),
(20, 'Finance'),
(30, 'Human Resources'),
(40, 'Sales');

INSERT INTO employee VALUES
(101, 'Arjun Mehta',      10, 'Tech Lead',          '2019-06-03'),
(102, 'Priya Nair',       10, 'Software Engineer',  '2023-02-15'),
(103, 'Rohit Sharma',     10, 'Software Engineer',  '2025-07-01'),
(104, 'Sneha Kulkarni',   10, 'QA Engineer',        '2026-01-12'),
(105, 'Vikram Iyer',      20, 'Finance Manager',    '2018-11-20'),
(106, 'Ananya Reddy',     20, 'Accountant',         '2022-04-04'),
(107, 'Karthik Rao',      20, 'Accounts Executive', '2025-03-10'),
(108, 'Meera Joshi',      30, 'HR Manager',         '2020-08-17'),
(109, 'Farhan Shaikh',    30, 'HR Executive',       '2024-12-02'),
(110, 'Deepa Pillai',     40, 'Sales Manager',      '2021-01-25'),
(111, 'Suresh Patel',     40, 'Sales Executive',    '2023-09-18'),
(112, 'Kavya Bhat',       40, 'Sales Executive',    '2026-05-04');

INSERT INTO salary (emp_id, pay_month, basic, allowance, deduction) VALUES
(101, '2026-09-01', 120000, 30000, 18000),
(102, '2026-09-01',  75000, 15000,  9000),
(103, '2026-09-01',  55000, 10000,  6500),
(104, '2026-09-01',  45000,  8000,  5000),
(105, '2026-09-01', 110000, 25000, 16000),
(106, '2026-09-01',  60000, 12000,  7200),
(107, '2026-09-01',  38000,  6000,  3800),
(108, '2026-09-01',  90000, 20000, 12000),
(109, '2026-09-01',  35000,  5000,  3500),
(110, '2026-09-01',  95000, 28000, 13000),
(111, '2026-09-01',  40000, 15000,  4500),
(112, '2026-09-01',  32000, 12000,  3000),
(101, '2026-10-01', 120000, 30000, 18000),
(102, '2026-10-01',  75000, 15000,  9500),
(103, '2026-10-01',  55000, 10000,  6500),
(104, '2026-10-01',  45000,  8000,  5000),
(105, '2026-10-01', 110000, 25000, 16000),
(106, '2026-10-01',  60000, 12000,  7200),
(107, '2026-10-01',  38000,  6000,  3800),
(108, '2026-10-01',  90000, 20000, 12000),
(109, '2026-10-01',  35000,  5000,  3500),
(110, '2026-10-01',  95000, 32000, 13500),
(111, '2026-10-01',  40000, 18000,  4800),
(112, '2026-10-01',  32000, 14000,  3200),
(101, '2026-11-01', 125000, 30000, 19000),
(102, '2026-11-01',  75000, 15000,  9000),
(103, '2026-11-01',  55000, 10000,  7500),
(104, '2026-11-01',  45000,  8000,  5000),
(105, '2026-11-01', 110000, 25000, 16000),
(106, '2026-11-01',  60000, 12000,  7200),
(107, '2026-11-01',  38000,  6000,  4300),
(108, '2026-11-01',  90000, 20000, 12000),
(110, '2026-11-01',  95000, 26000, 13000),
(111, '2026-11-01',  40000, 14000,  4500);

SET @dept_name = 'Engineering';
SET @month     = '2026-11-01';
SET @min_avg   = 80000;

-- Q1
SELECT e.emp_id, e.name, e.designation, e.join_date
FROM employee e
JOIN department d ON d.dept_id = e.dept_id
WHERE d.dept_name = @dept_name
ORDER BY e.name;

-- Q2
SELECT e.emp_id,
       e.name,
       s.basic,
       s.allowance,
       s.basic + s.allowance               AS gross,
       s.deduction,
       s.basic + s.allowance - s.deduction AS net
FROM salary s
JOIN employee e ON e.emp_id = s.emp_id
WHERE s.pay_month = @month
ORDER BY e.emp_id;

-- Q3
SELECT d.dept_name,
       COUNT(*)                                     AS headcount_paid,
       SUM(s.basic + s.allowance - s.deduction)     AS total_net
FROM salary s
JOIN employee e   ON e.emp_id  = s.emp_id
JOIN department d ON d.dept_id = e.dept_id
WHERE s.pay_month = @month
GROUP BY d.dept_name
ORDER BY total_net DESC;

-- Q4
SELECT d.dept_name,
       ROUND(AVG(s.basic + s.allowance - s.deduction), 2) AS avg_net
FROM salary s
JOIN employee e   ON e.emp_id  = s.emp_id
JOIN department d ON d.dept_id = e.dept_id
WHERE s.pay_month = @month
GROUP BY d.dept_name
HAVING AVG(s.basic + s.allowance - s.deduction) > @min_avg
ORDER BY avg_net DESC;

-- Q5
SELECT e.name,
       d.dept_name,
       DATE_FORMAT(s.pay_month, '%b %Y')     AS month,
       s.basic + s.allowance - s.deduction   AS net
FROM employee e
INNER JOIN department d ON d.dept_id = e.dept_id
INNER JOIN salary s     ON s.emp_id  = e.emp_id
WHERE s.pay_month = @month
ORDER BY d.dept_name, e.name;

-- Q6
SELECT e.emp_id, e.name, d.dept_name
FROM employee e
JOIN department d ON d.dept_id = e.dept_id
LEFT JOIN salary s
       ON s.emp_id = e.emp_id
      AND s.pay_month = @month
WHERE s.salary_id IS NULL;

-- Q7
SELECT e.name, d.dept_name,
       s.basic + s.allowance - s.deduction AS net
FROM salary s
JOIN employee e   ON e.emp_id  = s.emp_id
JOIN department d ON d.dept_id = e.dept_id
WHERE s.pay_month = @month
  AND s.basic + s.allowance - s.deduction = (
        SELECT MAX(basic + allowance - deduction)
        FROM salary
        WHERE pay_month = @month
  );

-- Q8
SELECT e.name,
       s.basic + s.allowance - s.deduction AS net
FROM salary s
JOIN employee e ON e.emp_id = s.emp_id
WHERE s.pay_month = @month
  AND s.basic + s.allowance - s.deduction > (
        SELECT AVG(basic + allowance - deduction)
        FROM salary
        WHERE pay_month = @month
  )
ORDER BY net DESC;

-- Q9
SELECT e.name, e.designation, e.join_date
FROM employee e
WHERE e.join_date >= CURDATE() - INTERVAL 2 YEAR
ORDER BY e.join_date;

-- Q10
CREATE OR REPLACE VIEW vw_monthly_payslip AS
SELECT s.salary_id,
       s.pay_month,
       e.emp_id,
       e.name,
       d.dept_name,
       e.designation,
       s.basic,
       s.allowance,
       s.basic + s.allowance               AS gross,
       s.deduction,
       s.basic + s.allowance - s.deduction AS net
FROM salary s
JOIN employee e   ON e.emp_id  = s.emp_id
JOIN department d ON d.dept_id = e.dept_id;

SELECT * FROM vw_monthly_payslip
WHERE pay_month = @month
ORDER BY dept_name, net DESC;

-- Bonus
SELECT dept_name,
       name,
       net,
       RANK() OVER (PARTITION BY dept_name ORDER BY net DESC) AS dept_rank
FROM vw_monthly_payslip
WHERE pay_month = @month
ORDER BY dept_name, dept_rank;
