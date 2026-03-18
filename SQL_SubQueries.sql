-- =====================================================
-- SQL Subqueries Lab Manual - Sample Database Setup
-- Database: company_db (MySQL / MariaDB syntax)
-- =====================================================

-- Create and switch to the database
DROP DATABASE IF EXISTS company_db;
CREATE DATABASE company_db;
USE company_db;

-- -----------------------------------------------------
-- Table: departments
-- -----------------------------------------------------
CREATE TABLE departments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    budget DECIMAL(12,2),
    created_date DATE
);

-- -----------------------------------------------------
-- Table: employees
-- -----------------------------------------------------
CREATE TABLE employees (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2),
    hire_date DATE,
    dept_id INT,
    manager_id INT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(id),
    FOREIGN KEY (manager_id) REFERENCES employees(id)
);

-- -----------------------------------------------------
-- Table: projects
-- -----------------------------------------------------
CREATE TABLE projects (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    budget DECIMAL(12,2),
    employee_id INT,
    hours_worked DECIMAL(8,2),
    FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- -----------------------------------------------------
-- Insert data into departments
-- -----------------------------------------------------
INSERT INTO departments (name, location, budget, created_date) VALUES
('Engineering', 'New York', 1000000, '2020-01-15'),
('Marketing', 'Los Angeles', 500000, '2020-02-20'),
('Sales', 'Chicago', 750000, '2020-03-10'),
('HR', 'New York', 300000, '2020-04-05'),
('IT', 'Seattle', 800000, '2020-06-18');

-- -----------------------------------------------------
-- Insert data into employees
-- -----------------------------------------------------
INSERT INTO employees (name, salary, hire_date, dept_id, manager_id) VALUES
('John Smith', 85000, '2021-01-10', 1, NULL),
('Sarah Johnson', 72000, '2021-02-15', 1, 1),
('Michael Brown', 65000, '2021-03-20', 2, NULL),
('Emily Davis', 58000, '2021-04-25', 2, 3),
('David Wilson', 92000, '2021-05-30', 3, NULL),
('Lisa Martinez', 67000, '2021-06-05', 3, 5),
('James Taylor', 54000, '2021-07-10', 4, NULL),
('Maria Anderson', 61000, '2021-08-15', 4, 7),
('Robert Thomas', 78000, '2021-09-20', 5, NULL),
('Patricia Jackson', 69000, '2021-10-25', 5, 9);

-- -----------------------------------------------------
-- Insert data into projects
-- -----------------------------------------------------
INSERT INTO projects (name, budget, employee_id, hours_worked) VALUES
('Project Alpha', 200000, 1, 120),
('Project Beta', 150000, 2, 80),
('Project Gamma', 100000, 3, 100),
('Project Delta', 180000, 5, 110),
('Project Epsilon', 120000, 7, 95),
('Project Zeta', 90000, 9, 105);

-- -----------------------------------------------------
-- Optional: Verify the data
-- -----------------------------------------------------
-- SELECT * FROM departments;
-- SELECT * FROM employees;
-- SELECT * FROM projects;

-- Task 1

SELECT name, salary, dept_id
FROM employees e1
WHERE salary < (
    SELECT AVG(salary)
    FROM employees e2
    WHERE e1.dept_id = e2.dept_id
);

-- Task 2

SELECT *
FROM projects
WHERE budget > (
    SELECT AVG(budget) FROM projects
);

-- Task 3

SELECT name, hire_date, dept_id
FROM employees e1
WHERE hire_date > (
    SELECT DATEADD(DAY, AVG(DATEDIFF(DAY, 0, hire_date)), 0)
    FROM employees e2
    WHERE e1.dept_id = e2.dept_id
);

-- Task 4

SELECT dept_id, COUNT(*) AS total_emp
FROM employees
GROUP BY dept_id
HAVING COUNT(*) > (
    SELECT AVG(emp_count)
    FROM (
        SELECT COUNT(*) AS emp_count
        FROM employees
        GROUP BY dept_id
    ) t
);

-- Task 5

SELECT e1.name, e1.salary, e1.dept_id,
       MAX(e2.salary) AS max_dept_salary
FROM employees e1
JOIN employees e2
ON e1.dept_id = e2.dept_id
GROUP BY e1.name, e1.salary, e1.dept_id;

-- Task 6

SELECT employee_id
FROM projects p1
WHERE hours_worked > (
    SELECT AVG(hours_worked)
    FROM projects p2
    WHERE p1.employee_id = p2.employee_id
);

-- Task 7

SELECT name, salary, dept_id
FROM employees e1
WHERE salary >= (
    SELECT MAX(salary) * 0.90
    FROM employees e2
    WHERE e1.dept_id = e2.dept_id
);

--Task 8

SELECT employee_id, dept_id
FROM (
    SELECT e.employee_id, e.dept_id,
           COUNT(p.id) AS project_count,
           RANK() OVER (PARTITION BY e.dept_id ORDER BY COUNT(p.id) DESC) AS rnk
    FROM employees e
    JOIN projects p ON e.employee_id = p.employee_id
    GROUP BY e.employee_id, e.dept_id
) t
WHERE rnk = 1;

--Task 9

SELECT dept_id, SUM(salary) AS total_salary
FROM employees
Group BY dept_id
HAVING SUM(salary) > ( 
	SELECT AVG(dept_total)
	FROM (
		SELECT SUM(salary) AS dept_total
		FROM employees
		GROUP BY dept_id)t);

-- Task 10

SELECT e.name AS employee_name,
       e.salary AS employee_salary,
       m.name AS manager_name,
       m.salary AS manager_salary
FROM employees e
JOIN (
    SELECT id, name, salary
    FROM employees
) m
ON e.manager_id = m.id
WHERE e.salary > m.salary
ORDER BY e.name;

-- TASK 11

SELECT e.name, e.id
FROM employees e
WHERE NOT EXISTS (
    SELECT 1 
    FROM projects p
    WHERE p.employee_id = e.id
);

-- TASK 12

SELECT d.id, d.name
FROM departments d
WHERE NOT EXISTS (
    SELECT 1
    FROM employees e
    WHERE e.dept_id = d.id
);

-- TASK 13

SELECT e.id, e.name, e.dept_id
FROM employees e
WHERE (
    SELECT COUNT(DISTINCT p.id)
    FROM projects p
    WHERE p.employee_id = e.id
) = (
    SELECT COUNT(DISTINCT p2.id)
    FROM projects p2
    JOIN employees e2 ON e2.id = p2.employee_id
    WHERE e2.dept_id = e.dept_id
);

-- TASK 14

SELECT p.id, p.name
FROM projects p
WHERE NOT EXISTS (
    SELECT 1
    FROM employees e
    WHERE e.id = p.employee_id
);

-- TASK 15

SELECT m.id AS manager_id, m.name AS manager_name, COUNT(e.id) AS direct_reports
FROM employees m
JOIN employees e ON e.manager_id = m.id
GROUP BY m.id, m.name
HAVING COUNT(e.id) >= 3;

-- TASK 16

SELECT e.name, e.salary
FROM employees e
WHERE e.salary > ANY (
    SELECT salary
    FROM employees
    WHERE dept_id = (
        SELECT id FROM departments WHERE name = 'IT'
    )
);

-- TASK 17

SELECT e.name, e.salary
FROM employees e
WHERE e.salary < ALL (
    SELECT salary
    FROM employees
    WHERE dept_id = (
        SELECT id FROM departments WHERE name = 'Sales'
    )
);

-- TASK 18

SELECT d.id, d.name, d.budget
FROM departments d
WHERE d.budget > ALL (
    SELECT AVG(budget) AS avg_budget
    FROM departments
    GROUP BY id
);

-- TASK 19

SELECT e1.name, e1.salary, e1.dept_id
FROM employees e1
WHERE EXISTS (
    SELECT 1
    FROM employees e2
    WHERE e2.salary = e1.salary
      AND e2.dept_id <> e1.dept_id
);

-- TASK 20

SELECT p.name, p.budget
FROM projects p
WHERE p.budget > ANY (
    SELECT p2.budget
    FROM projects p2
    JOIN employees e ON e.id = p2.employee_id
    WHERE e.dept_id = (
        SELECT id FROM departments WHERE name = 'Engineering'
    )
);

-- TASK 21

SELECT t.dept_id, t.avg_salary
FROM (
    SELECT dept_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY dept_id
) t
WHERE t.avg_salary = (
    SELECT MAX(avg_salary)
    FROM (
        SELECT dept_id, AVG(salary) AS avg_salary
        FROM employees
        GROUP BY dept_id
    ) t2
);

-- TASK 22

SELECT e.name, e.salary, e.manager_id
FROM employees e
WHERE e.salary > (
    SELECT AVG(salary)
    FROM employees
    WHERE manager_id = e.manager_id
);

-- TASK 23

SELECT p.name, p.budget, e.dept_id
FROM projects p
JOIN employees e ON e.id = p.employee_id
WHERE p.budget > (
    SELECT AVG(p2.budget)
    FROM projects p2
    JOIN employees e2 ON e2.id = p2.employee_id
    WHERE e2.dept_id = e.dept_id
);

-- TASK 24

SELECT DISTINCT e.name, e.id AS employee_id
FROM employees e
JOIN projects p ON p.employee_id = e.id
WHERE p.budget > ANY (
    SELECT p2.budget
    FROM projects p2
    JOIN employees e2 ON e2.id = p2.employee_id
    JOIN departments d ON d.id = e2.dept_id
    WHERE d.name = 'Marketing'
);

-- TASK 25

SELECT e.name, e.id AS employee_id, COUNT(p.id) AS project_count
FROM employees e
JOIN projects p ON p.employee_id = e.id
GROUP BY e.id, e.name
HAVING COUNT(p.id) > (
    SELECT AVG(emp_proj_count)
    FROM (
        SELECT COUNT(p2.id) AS emp_proj_count
        FROM employees e2
        JOIN projects p2 ON p2.employee_id = e2.id
        GROUP BY e2.id
    ) t
);

