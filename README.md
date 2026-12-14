# Employee Payroll Management System

A small MySQL database for storing employees, departments and their monthly salary details, and working out gross and net pay with plain SQL.

Doing payroll by hand in a spreadsheet gets slow and it's easy to make mistakes. The idea here is to keep the raw numbers (basic, allowance, deduction) in one place and let the queries do the maths, so the totals are always consistent.

## Tech

- MySQL 8.0 or newer (the bonus query uses `RANK()`, and `CHECK` constraints are only enforced from 8.0.16 onwards)
- A single script: `payroll_system.sql`

## Schema

```
department                employee                     salary
-----------               ------------                 ------------
dept_id   (PK)  <----+    emp_id      (PK)  <----+     salary_id  (PK)
dept_name (UQ)       +--- dept_id     (FK)       +---- emp_id     (FK)
                          name                         pay_month
                          designation                  basic
                          join_date                    allowance
                                                       deduction
```

One department has many employees, and one employee has one salary row per month.

| Table | Column | Notes |
|---|---|---|
| department | dept_id | primary key |
| | dept_name | not null, unique |
| employee | emp_id | primary key |
| | dept_id | foreign key to department |
| | name, designation, join_date | not null |
| salary | salary_id | primary key, auto increment |
| | emp_id | foreign key to employee |
| | pay_month | stored as the 1st of the month, e.g. `2026-11-01` |
| | basic | `CHECK (basic > 0)` |
| | allowance, deduction | `CHECK (>= 0)` |
| | (emp_id, pay_month) | unique, so nobody gets paid twice for the same month |

Gross and net pay aren't stored. They're calculated when needed:

```
gross = basic + allowance
net   = gross - deduction
```

## Sample data

- 4 departments: Engineering, Finance, Human Resources, Sales
- 12 employees
- Salary records for September, October and November 2026
- Two employees (Farhan Shaikh and Kavya Bhat) have no November record yet, which is what query 6 picks up

## Queries

| # | What it does | SQL used |
|---|---|---|
| Q1 | Employees of a given department, sorted by name | `JOIN`, `ORDER BY` |
| Q2 | Gross and net salary of every employee for one month | expressions |
| Q3 | Total net salary paid per department | `GROUP BY`, `SUM` |
| Q4 | Departments with average net salary above an amount | `HAVING` |
| Q5 | Employee name, department and net salary | 3-table `INNER JOIN` |
| Q6 | Employees with no salary record for a month | `LEFT JOIN ... IS NULL` |
| Q7 | Highest paid employee | subquery with `MAX` |
| Q8 | Employees earning above the average net salary | subquery with `AVG` |
| Q9 | Employees who joined in the last 2 years | date filter |
| Q10 | `vw_monthly_payslip` view | `CREATE VIEW` |
| Bonus | Rank employees by net salary within each department | `RANK() OVER (PARTITION BY ...)` |

The department, month and minimum average used by the reports are set once near the top of the reports section:

```sql
SET @dept_name = 'Engineering';
SET @month     = '2026-11-01';
SET @min_avg   = 80000;
```

Change them and re-run to get the reports for something else.

## How to run

From the command line:

```bash
mysql -u root -p < payroll_system.sql
```

Or open the file in MySQL Workbench and run the whole script. It creates a fresh `payroll_db` database every time (it drops the old one first), so it's safe to run again.

If you just want to try it without installing MySQL:

```bash
docker run -d --name payroll -e MYSQL_ROOT_PASSWORD=pw mysql:8.0
docker exec -i payroll mysql -uroot -ppw -t < payroll_system.sql
```

## Sample output (November 2026)

**Q2: gross and net pay** (first few rows)

```
+--------+----------------+-----------+-----------+-----------+-----------+-----------+
| emp_id | name           | basic     | allowance | gross     | deduction | net       |
+--------+----------------+-----------+-----------+-----------+-----------+-----------+
|    101 | Arjun Mehta    | 125000.00 |  30000.00 | 155000.00 |  19000.00 | 136000.00 |
|    102 | Priya Nair     |  75000.00 |  15000.00 |  90000.00 |   9000.00 |  81000.00 |
|    103 | Rohit Sharma   |  55000.00 |  10000.00 |  65000.00 |   7500.00 |  57500.00 |
|    104 | Sneha Kulkarni |  45000.00 |   8000.00 |  53000.00 |   5000.00 |  48000.00 |
+--------+----------------+-----------+-----------+-----------+-----------+-----------+
```

**Q3: total net salary per department**

```
+-----------------+----------------+-----------+
| dept_name       | headcount_paid | total_net |
+-----------------+----------------+-----------+
| Engineering     |              4 | 322500.00 |
| Finance         |              3 | 223500.00 |
| Sales           |              2 | 157500.00 |
| Human Resources |              1 |  98000.00 |
+-----------------+----------------+-----------+
```

**Q4: departments with average net above 80,000**

```
+-----------------+----------+
| dept_name       | avg_net  |
+-----------------+----------+
| Human Resources | 98000.00 |
| Engineering     | 80625.00 |
+-----------------+----------+
```

**Q6: no salary record for the month**

```
+--------+---------------+-----------------+
| emp_id | name          | dept_name       |
+--------+---------------+-----------------+
|    109 | Farhan Shaikh | Human Resources |
|    112 | Kavya Bhat    | Sales           |
+--------+---------------+-----------------+
```

**Bonus: rank within department**

```
+-----------------+----------------+-----------+-----------+
| dept_name       | name           | net       | dept_rank |
+-----------------+----------------+-----------+-----------+
| Engineering     | Arjun Mehta    | 136000.00 |         1 |
| Engineering     | Priya Nair     |  81000.00 |         2 |
| Engineering     | Rohit Sharma   |  57500.00 |         3 |
| Engineering     | Sneha Kulkarni |  48000.00 |         4 |
| Finance         | Vikram Iyer    | 119000.00 |         1 |
| Finance         | Ananya Reddy   |  64800.00 |         2 |
| Finance         | Karthik Rao    |  39700.00 |         3 |
| Human Resources | Meera Joshi    |  98000.00 |         1 |
| Sales           | Deepa Pillai   | 108000.00 |         1 |
| Sales           | Suresh Patel   |  49500.00 |         2 |
+-----------------+----------------+-----------+-----------+
```

## Constraints in action

These inserts are rejected, which is the point:

```sql
-- same employee, same month
INSERT INTO salary (emp_id, pay_month, basic) VALUES (101, '2026-11-01', 50000);
-- ERROR 1062: Duplicate entry '101-2026-11-01' for key 'salary.uq_emp_month'

-- basic has to be more than 0
INSERT INTO salary (emp_id, pay_month, basic) VALUES (102, '2026-12-01', 0);
-- ERROR 3819: Check constraint 'chk_basic' is violated.

-- deductions can't be negative
INSERT INTO salary (emp_id, pay_month, basic, deduction) VALUES (103, '2026-12-01', 50000, -100);
-- ERROR 3819: Check constraint 'chk_deduct' is violated.
```

## Notes

- Q9 uses `CURDATE()`, so its output depends on the day you run it.
- Q6 puts the month condition in the `ON` clause rather than `WHERE`. If it goes in `WHERE`, the left join behaves like an inner join and returns nothing.
- Q7 returns every employee who ties for the top salary, not just one.
