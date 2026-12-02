CREATE DATABASE Bankai;
USE Bankai;
-- 1. Branches
CREATE TABLE branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL
);

-- 2. customers
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(10) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    join_date DATE NOT NULL
);

-- 3. employe
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    designation VARCHAR(50) NOT NULL,
    branch_id INT NOT NULL,
    salary DECIMAL(12 , 2 ) NOT NULL,
    FOREIGN KEY (branch_id)
        REFERENCES branches (branch_id)
);

-- 4. accounts
CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_type VARCHAR(50) NOT NULL,
    open_date DATE NOT NULL,
    balance DECIMAL(15 , 2 ) NOT NULL,
    account_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id),
    FOREIGN KEY (branch_id)
        REFERENCES branches (branch_id)
);

-- 5. transations
CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    account_id INT NOT NULL,
    transaction_date DATE NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    amount DECIMAL(15 , 2 ) NOT NULL,
    description VARCHAR(100) NOT NULL,
    FOREIGN KEY (account_id)
        REFERENCES accounts (account_id)
);

-- 6. loans
CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    employee_id INT NOT NULL,
    loan_type VARCHAR(50) NOT NULL,
    loan_amount DECIMAL(15 , 2 ) NOT NULL,
    interest_rate DECIMAL(5 , 2 ) NOT NULL,
    issue_date DATE NOT NULL,
    tenure_months INT NOT NULL,
    loan_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id),
    FOREIGN KEY (branch_id)
        REFERENCES branches (branch_id),
    FOREIGN KEY (employee_id)
        REFERENCES employees (employee_id)
);

-- 7. loan_payment
CREATE TABLE loan_payments (
    payment_id INT PRIMARY KEY,
    loan_id INT NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(15 , 2 ) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (loan_id)
        REFERENCES loans (loan_id)
);

-- count of records in each table
SELECT 
    COUNT(*)
FROM
    accounts;
SELECT 
    COUNT(*)
FROM
    branches;
SELECT 
    COUNT(*)
FROM
    customers;
SELECT 
    COUNT(*)
FROM
    employees;
SELECT 
    COUNT(*)
FROM
    loans;
SELECT 
    COUNT(*)
FROM
    loan_payments;




-- Q1. Customer Analysis
-- Find the total number of customers in each city.

SELECT 
    city, COUNT(*) AS total_customers
FROM
    customers
GROUP BY city
ORDER BY total_customers DESC;

-- subquery 
SELECT * FROM (SELECT city, COUNT(*) AS total_customers
    FROM customers
    GROUP BY city) as total_customers ORDER BY total_customers DESC  ;

-- cte 
WITH city_data AS (
    SELECT city, COUNT(*) AS total_customers
    FROM customers
    GROUP BY city
)
SELECT *
FROM city_data
ORDER BY total_customers DESC;

-- view 
CREATE OR REPLACE VIEW vw_customers_by_city AS
    SELECT 
        city, COUNT(*) AS total_customers
    FROM
        customers
    GROUP BY city;

SELECT * FROM vw_customers_by_city ORDER BY total_customers DESC;

-- store procedure 
DELIMITER //

CREATE PROCEDURE sp_customers_by_city()
BEGIN
    SELECT city, COUNT(*) AS total_customers
    FROM customers
    GROUP BY city
    ORDER BY total_customers DESC;
END //

DELIMITER ;

CALL sp_customers_by_city();



-- Q2.Find each customer's total account balance and number of accounts. Display customers with the highest balances first.

SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance
FROM customers c LEFT JOIN accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id , c.customer_name
ORDER BY total_balance DESC;

-- sub query 
SELECT 
    c.customer_id,
    c.customer_name,
    (a.total_accounts) AS total_accounts,
    (a.total_balance) AS total_balance
FROM
    customers as c
        LEFT JOIN
    (SELECT 
        customer_id,
            COUNT(account_id) AS total_accounts,
            SUM(balance) AS total_balance
    FROM
        accounts
    GROUP BY customer_id) a ON c.customer_id = a.customer_id
ORDER BY total_balance DESC;

-- cte 
WITH account_data AS (
    SELECT
        customer_id,
        COUNT(account_id) AS total_accounts,
        SUM(balance) AS total_balance
    FROM accounts
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.customer_name,
    (a.total_accounts) AS total_accounts,
    (a.total_balance)  AS total_balance
FROM customers c
LEFT JOIN account_data a
    ON c.customer_id = a.customer_id
ORDER BY total_balance DESC;

-- view
CREATE OR REPLACE VIEW vw_customer_account_balance AS
    SELECT 
        c.customer_id,
        c.customer_name,
        COUNT(a.account_id) AS total_accounts,
        SUM(a.balance) AS total_balance
    FROM
        customers c
            LEFT JOIN
        accounts a ON c.customer_id = a.customer_id
    GROUP BY c.customer_id , c.customer_name;

SELECT 
    *
FROM
    vw_customer_account_balance ;

-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_customer_account_balance()
BEGIN
    SELECT
        c.customer_id,
        c.customer_name,
        COUNT(a.account_id) AS total_accounts,
        SUM(a.balance) AS total_balance
    FROM customers c
    LEFT JOIN accounts a
        ON c.customer_id = a.customer_id
    GROUP BY c.customer_id, c.customer_name
    ORDER BY total_balance DESC;
END //

DELIMITER ;

CALL sp_customer_account_balance();




-- Q3. Find the total number of accounts and total account balance in account type.

SELECT 
    b.branch_id,
    b.branch_name,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance
FROM
    branches as b
        LEFT JOIN
    accounts as a ON b.branch_id = a.branch_id
GROUP BY b.branch_id , b.branch_name
ORDER BY total_balance DESC;

-- sub query 
SELECT 
    b.branch_id,
    b.branch_name,
    a.total_accounts AS total_accounts,
    a.total_balance AS total_balance
FROM
    branches b
        LEFT JOIN
    (SELECT 
        branch_id,
            COUNT(account_id) AS total_accounts,
            SUM(balance) AS total_balance
    FROM
        accounts
    GROUP BY branch_id) a ON b.branch_id = a.branch_id
ORDER BY total_balance DESC;

-- cte 
WITH branch_data AS (
    SELECT
        branch_id,
        COUNT(account_id) AS total_accounts,
        SUM(balance) AS total_balance
    FROM accounts
    GROUP BY branch_id
)
SELECT
    b.branch_id,
    b.branch_name,
    a.total_accounts AS total_accounts,
    a.total_balance AS total_balance
FROM branches b
LEFT JOIN branch_data a
    ON b.branch_id = a.branch_id
ORDER BY total_balance DESC;

-- view 

CREATE OR REPLACE VIEW vw_branch_account_performance AS
    SELECT 
        b.branch_id,
        b.branch_name,
        COUNT(a.account_id) AS total_accounts,
        SUM(a.balance)AS total_balance
    FROM
        branches as  b
            LEFT JOIN
        accounts as a ON b.branch_id = a.branch_id
    GROUP BY b.branch_id , b.branch_name;

SELECT 
    *
FROM
    vw_branch_account_performance
ORDER BY total_balance DESC;

-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_branch_account_performance()
BEGIN
    SELECT
        b.branch_id,
        b.branch_name,
        COUNT(a.account_id) AS total_accounts,
        SUM(a.balance) AS total_balance
    FROM branches b
    LEFT JOIN accounts a
        ON b.branch_id = a.branch_id
    GROUP BY b.branch_id, b.branch_name
    ORDER BY total_balance DESC;
END //

DELIMITER ;

CALL sp_branch_account_performance();



-- Q4. Find the number of accounts, total balance and average balance for each account type.

SELECT 
    account_type,
    COUNT(*) AS total_accounts,
    SUM(balance) AS total_balance,
    AVG(balance) AS average_balance
FROM
    accounts
GROUP BY account_type
ORDER BY total_balance DESC;

-- sub query 

SELECT 
    *
FROM
    (SELECT 
        account_type,
            COUNT(*) AS total_accounts,
            SUM(balance) AS total_balance,
            AVG(balance) AS average_balance
    FROM
        accounts
    GROUP BY account_type) AS account_data
ORDER BY total_balance DESC;

-- cte

WITH account_data AS (
    SELECT
        account_type,
        COUNT(*) AS total_accounts,
        SUM(balance) AS total_balance,
        AVG(balance) AS average_balance
    FROM accounts
    GROUP BY account_type
)
SELECT *
FROM account_data
ORDER BY total_balance DESC;

-- view 
CREATE OR REPLACE VIEW vw_account_type_analysis AS
    SELECT 
        account_type,
        COUNT(*) AS total_accounts,
        SUM(balance) AS total_balance,
        AVG(balance) AS average_balance
    FROM
        accounts
    GROUP BY account_type;

SELECT 
    *
FROM
    vw_account_type_analysis
ORDER BY total_balance DESC;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_account_type_analysis()
BEGIN
    SELECT
        account_type,
        COUNT(*) AS total_accounts,
        SUM(balance) AS total_balance,
        AVG(balance) AS average_balance
    FROM accounts
    GROUP BY account_type
    ORDER BY total_balance DESC;
END //

DELIMITER ;

CALL sp_account_type_analysis();


-- Q5. 	Find the total number and total amount of credit and debit transactions for each month.

SELECT 
    YEAR(transaction_date) AS transaction_year,
    MONTH(transaction_date) AS transaction_month,
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM
    transactions
GROUP BY YEAR(transaction_date) , MONTH(transaction_date) , transaction_type
ORDER BY transaction_year , transaction_month , transaction_type;

-- sub query 

SELECT 
    *
FROM
    (SELECT 
        YEAR(transaction_date) AS transaction_year,
            MONTH(transaction_date) AS transaction_month,
            transaction_type,
            COUNT(*) AS total_transactions,
            SUM(amount) AS total_amount
    FROM
        transactions
    GROUP BY YEAR(transaction_date) , MONTH(transaction_date) , transaction_type) AS monthly_data
ORDER BY transaction_year , transaction_month , transaction_type;

-- cte
WITH monthly_data AS (
    SELECT
        YEAR(transaction_date) AS transaction_year,
        MONTH(transaction_date) AS transaction_month,
        transaction_type,
        COUNT(*) AS total_transactions,
        SUM(amount) AS total_amount
    FROM transactions
    GROUP BY
        YEAR(transaction_date),
        MONTH(transaction_date),
        transaction_type
)
SELECT *
FROM monthly_data
ORDER BY
    transaction_year,
    transaction_month,
    transaction_type;


-- view 
CREATE OR REPLACE VIEW vw_monthly_transactions AS
    SELECT 
        YEAR(transaction_date) AS transaction_year,
        MONTH(transaction_date) AS transaction_month,
        transaction_type,
        COUNT(*) AS total_transactions,
        SUM(amount) AS total_amount
    FROM
        transactions
    GROUP BY YEAR(transaction_date) , MONTH(transaction_date) , transaction_type;

SELECT 
    *
FROM
    vw_monthly_transactions
ORDER BY transaction_year , transaction_month , transaction_type;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_monthly_transactions()
BEGIN
    SELECT
        YEAR(transaction_date) AS transaction_year,
        MONTH(transaction_date) AS transaction_month,
        transaction_type,
        COUNT(*) AS total_transactions,
        SUM(amount) AS total_amount
    FROM transactions
    GROUP BY
        YEAR(transaction_date),
        MONTH(transaction_date),
        transaction_type
    ORDER BY
        transaction_year,
        transaction_month,
        transaction_type;
END //

DELIMITER ;

CALL sp_monthly_transactions();

-- Q6. Find customers whose total account balance is greater than the average customer balance. Also identify customers who have not opened any account.

SELECT c.customer_id, c.customer_name, SUM(a.balance) AS total_balance,
(SELECT AVG(customer_balance) FROM (SELECT 
                c2.customer_id,
                    SUM(a2.balance) AS customer_balance
            FROM
                customers c2
            LEFT JOIN accounts a2 ON c2.customer_id = a2.customer_id
            GROUP BY c2.customer_id) AS avg_data) AS average_customer_balance,
    CASE
        WHEN COUNT(a.account_id) = 0 THEN 'No Account'
        ELSE 'Has Account'
    END AS customer_status
FROM
    customers c
        LEFT JOIN
    accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id , c.customer_name
HAVING total_balance > (SELECT 
        AVG(customer_balance)
    FROM
        (SELECT 
            c2.customer_id,
                SUM(a2.balance) AS customer_balance
        FROM
            customers c2
        LEFT JOIN accounts a2 ON c2.customer_id = a2.customer_id
        GROUP BY c2.customer_id) AS avg_data)
    OR COUNT(a.account_id) = 0
ORDER BY total_balance DESC;


-- sub query 
SELECT 
    customer_id,
    customer_name,
    total_balance,
    average_customer_balance,
    customer_status
FROM
    (SELECT 
        c.customer_id,
            c.customer_name,
            a.total_balance AS total_balance,
            (SELECT 
                    AVG(a2.total_balance)
                FROM
                    customers c2
                LEFT JOIN (SELECT 
                    customer_id, SUM(balance) AS total_balance
                FROM
                    accounts
                GROUP BY customer_id) a2 ON c2.customer_id = a2.customer_id) AS average_customer_balance,
            CASE
                WHEN a.customer_id IS NULL THEN 'No Account'
                ELSE 'Has Account'
            END AS customer_status
    FROM
        customers c
    LEFT JOIN (SELECT 
        customer_id, SUM(balance) AS total_balance
    FROM
        accounts
    GROUP BY customer_id) a ON c.customer_id = a.customer_id) AS customer_data
WHERE
    total_balance > average_customer_balance
        OR customer_status = 'No Account'
ORDER BY total_balance DESC;


-- cte
WITH customer_data AS (
    SELECT
        c.customer_id,
        c.customer_name,
        COUNT(a.account_id) AS total_accounts,
        SUM(a.balance) AS total_balance
    FROM customers c
    LEFT JOIN accounts a
        ON c.customer_id = a.customer_id
    GROUP BY c.customer_id, c.customer_name
),
average_data AS (
    SELECT AVG(total_balance) AS average_customer_balance
    FROM customer_data
)
SELECT
    c.customer_id,
    c.customer_name,
    c.total_balance,
    av.average_customer_balance,
    CASE
        WHEN c.total_accounts = 0 THEN 'No Account'
        ELSE 'Has Account'
    END AS customer_status
FROM customer_data c
CROSS JOIN average_data av
WHERE
    c.total_balance > av.average_customer_balance
    OR c.total_accounts = 0
ORDER BY c.total_balance DESC;


-- view 
CREATE OR REPLACE VIEW vw_customer_balance_analysis AS
    SELECT 
        c.customer_id,
        c.customer_name,
        COUNT(a.account_id) AS total_accounts,
        SUM(a.balance) AS total_balance
    FROM
        customers c
            LEFT JOIN
        accounts a ON c.customer_id = a.customer_id
    GROUP BY c.customer_id , c.customer_name;

SELECT 
    customer_id,
    customer_name,
    total_balance,
    (SELECT 
            AVG(total_balance)
        FROM
            vw_customer_balance_analysis) AS average_customer_balance,
    CASE
        WHEN total_accounts = 0 THEN 'No Account'
        ELSE 'Has Account'
    END AS customer_status
FROM
    vw_customer_balance_analysis
WHERE
    total_balance > (SELECT 
            AVG(total_balance)
        FROM
            vw_customer_balance_analysis)
        OR total_accounts = 0
ORDER BY total_balance DESC;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_customer_balance_analysis()
BEGIN
    WITH customer_data AS (
        SELECT
            c.customer_id,
            c.customer_name,
            COUNT(a.account_id) AS total_accounts,
            SUM(a.balance) AS total_balance
        FROM customers c
        LEFT JOIN accounts a
            ON c.customer_id = a.customer_id
        GROUP BY c.customer_id, c.customer_name
    ),
    average_data AS (
        SELECT AVG(total_balance) AS average_customer_balance
        FROM customer_data
    )
    SELECT
        c.customer_id,
        c.customer_name,
        c.total_balance,
        av.average_customer_balance,
        CASE
            WHEN c.total_accounts = 0 THEN 'No Account'
            ELSE 'Has Account'
        END AS customer_status
    FROM customer_data c
    CROSS JOIN average_data av
    WHERE
        c.total_balance > av.average_customer_balance
        OR c.total_accounts = 0
    ORDER BY c.total_balance DESC;
END //

DELIMITER ;

CALL sp_customer_balance_analysis();

-- Q7. Find the total number of loans, total loan amount and average interest rate for each loan type.


SELECT 
    loan_type,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_loan_amount,
    AVG(interest_rate) AS average_interest_rate
FROM
    loans
GROUP BY loan_type
ORDER BY total_loan_amount DESC;



-- sub query 
SELECT 
    *
FROM
    (SELECT 
        loan_type,
            COUNT(*) AS total_loans,
            SUM(loan_amount) AS total_loan_amount,
            AVG(interest_rate) AS average_interest_rate
    FROM
        loans
    GROUP BY loan_type) AS loan_data
ORDER BY total_loan_amount DESC;


-- cte
WITH loan_data AS (
    SELECT
        loan_type,
        COUNT(*) AS total_loans,
        SUM(loan_amount) AS total_loan_amount,
        AVG(interest_rate) AS average_interest_rate
    FROM loans
    GROUP BY loan_type
)
SELECT *
FROM loan_data
ORDER BY total_loan_amount DESC;


-- view 
CREATE OR REPLACE VIEW vw_loan_type_analysis AS
    SELECT 
        loan_type,
        COUNT(*) AS total_loans,
        SUM(loan_amount) AS total_loan_amount,
        AVG(interest_rate) AS average_interest_rate
    FROM
        loans
    GROUP BY loan_type;

SELECT 
    *
FROM
    vw_loan_type_analysis
ORDER BY total_loan_amount DESC;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_loan_type_analysis()
BEGIN
    SELECT
        loan_type,
        COUNT(*) AS total_loans,
        SUM(loan_amount) AS total_loan_amount,
        AVG(interest_rate) AS average_interest_rate
    FROM loans
    GROUP BY loan_type
    ORDER BY total_loan_amount DESC;
END //

DELIMITER ;

CALL sp_loan_type_analysis();

-- 8 Find the total number of loans, total loan amount and average interest rate for each loan type.

SELECT 
    b.branch_id,
    b.branch_name,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_transaction_amount
FROM
    branches b
        LEFT JOIN
    accounts a ON b.branch_id = a.branch_id
        LEFT JOIN
    transactions t ON a.account_id = t.account_id
GROUP BY b.branch_id , b.branch_name
HAVING total_transaction_amount > (SELECT 
        AVG(branch_amount)
    FROM
        (SELECT 
            b2.branch_id, SUM(t2.amount) AS branch_amount
        FROM
            branches b2
        LEFT JOIN accounts a2 ON b2.branch_id = a2.branch_id
        LEFT JOIN transactions t2 ON a2.account_id = t2.account_id
        GROUP BY b2.branch_id) AS avg_data)
ORDER BY total_transaction_amount DESC;



-- sub query 
SELECT 
    *
FROM
    (SELECT 
        branch_id,
            branch_name,
            total_transactions,
            total_transaction_amount
    FROM
        (SELECT 
        b.branch_id,
            b.branch_name,
            COUNT(t.transaction_id) AS total_transactions,
            SUM(t.amount)AS total_transaction_amount
    FROM
        branches b
    LEFT JOIN accounts a ON b.branch_id = a.branch_id
    LEFT JOIN transactions t ON a.account_id = t.account_id
    GROUP BY b.branch_id , b.branch_name) AS branch_data) AS result_data
WHERE
    total_transaction_amount > (SELECT 
            AVG(branch_amount)
        FROM
            (SELECT 
                b2.branch_id, SUM(t2.amount) AS branch_amount
            FROM
                branches b2
            LEFT JOIN accounts a2 ON b2.branch_id = a2.branch_id
            LEFT JOIN transactions t2 ON a2.account_id = t2.account_id
            GROUP BY b2.branch_id) AS avg_data)
ORDER BY total_transaction_amount DESC;


-- cte
WITH branch_data AS (
    SELECT
        b.branch_id,
        b.branch_name,
        COUNT(t.transaction_id) AS total_transactions,
        SUM(t.amount) AS total_transaction_amount
    FROM branches b
    LEFT JOIN accounts a
        ON b.branch_id = a.branch_id
    LEFT JOIN transactions t
        ON a.account_id = t.account_id
    GROUP BY b.branch_id, b.branch_name
),
average_data AS (
    SELECT AVG(total_transaction_amount) AS average_branch_amount
    FROM branch_data
)
SELECT
    b.branch_id,
    b.branch_name,
    b.total_transactions,
    b.total_transaction_amount
FROM branch_data b
CROSS JOIN average_data av
WHERE b.total_transaction_amount > av.average_branch_amount
ORDER BY b.total_transaction_amount DESC;


-- view 
CREATE OR REPLACE VIEW vw_branch_transaction_analysis AS
    SELECT 
        b.branch_id,
        b.branch_name,
        COUNT(t.transaction_id) AS total_transactions,
        SUM(t.amount) AS total_transaction_amount
    FROM
        branches b
            LEFT JOIN
        accounts a ON b.branch_id = a.branch_id
            LEFT JOIN
        transactions t ON a.account_id = t.account_id
    GROUP BY b.branch_id , b.branch_name;

SELECT 
    *
FROM
    vw_branch_transaction_analysis
WHERE
    total_transaction_amount > (SELECT 
            AVG(total_transaction_amount)
        FROM
            vw_branch_transaction_analysis)
ORDER BY total_transaction_amount DESC;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_branch_transaction_analysis()
BEGIN
    WITH branch_data AS (
        SELECT
            b.branch_id,
            b.branch_name,
            COUNT(t.transaction_id) AS total_transactions,
            SUM(t.amount) AS total_transaction_amount
        FROM branches b
        LEFT JOIN accounts a
            ON b.branch_id = a.branch_id
        LEFT JOIN transactions t
            ON a.account_id = t.account_id
        GROUP BY b.branch_id, b.branch_name
    )
    SELECT *
    FROM branch_data
    WHERE total_transaction_amount > (
        SELECT AVG(total_transaction_amount)
        FROM branch_data
    )
    ORDER BY total_transaction_amount DESC;
END //

DELIMITER ;

CALL sp_branch_transaction_analysis();


-- Q9. Find each loan's original amount, total number of recorded payments and total amount collected. Include loans without payments.

SELECT 
    l.loan_id,
    l.loan_amount,
    COUNT(lp.payment_id) AS total_payments,
    SUM(lp.payment_amount) AS total_paid_amount
FROM
    loans l
        LEFT JOIN
    loan_payments lp ON l.loan_id = lp.loan_id
GROUP BY l.loan_id , l.loan_amount
ORDER BY l.loan_id;


-- sub query 
SELECT 
    l.loan_id,
    l.loan_amount,
    p.total_payments AS total_payments,
    p.total_paid_amount AS total_paid_amount
FROM
    loans l
        LEFT JOIN
    (SELECT 
        loan_id,
            COUNT(payment_id) AS total_payments,
            SUM(payment_amount) AS total_paid_amount
    FROM
        loan_payments
    GROUP BY loan_id) p ON l.loan_id = p.loan_id
ORDER BY l.loan_id;


-- cte
WITH payment_data AS (
    SELECT
        loan_id,
        COUNT(payment_id) AS total_payments,
        SUM(payment_amount) AS total_paid_amount
    FROM loan_payments
    GROUP BY loan_id
)
SELECT
    l.loan_id,
    l.loan_amount,
    p.total_payments AS total_payments,
    p.total_paid_amount AS total_paid_amount
FROM loans l
LEFT JOIN payment_data p
    ON l.loan_id = p.loan_id
ORDER BY l.loan_id;


-- view 
CREATE OR REPLACE VIEW vw_loan_repayment_analysis AS
    SELECT 
        l.loan_id,
        l.loan_amount,
        COUNT(lp.payment_id) AS total_payments,
        SUM(lp.payment_amount) AS total_paid_amount
    FROM
        loans l
            LEFT JOIN
        loan_payments lp ON l.loan_id = lp.loan_id
    GROUP BY l.loan_id , l.loan_amount;

SELECT 
    *
FROM
    vw_loan_repayment_analysis
ORDER BY loan_id;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_loan_repayment_analysis()
BEGIN
    SELECT
        l.loan_id,
        l.loan_amount,
        COUNT(lp.payment_id) AS total_payments,
        SUM(lp.payment_amount)AS total_paid_amount
    FROM loans l
    LEFT JOIN loan_payments lp
        ON l.loan_id = lp.loan_id
    GROUP BY l.loan_id, l.loan_amount
    ORDER BY l.loan_id;
END 
// DELIMITER ;

CALL sp_loan_repayment_analysis();


-- Q10. Find each employee's total number of loans and total loan amount handled. Also identify employees who have not handled any loans.

SELECT 
    e.employee_id,
    e.employee_name,
    COUNT(l.loan_id) AS total_loans,
    SUM(l.loan_amount) AS total_loan_amount,
    CASE
        WHEN COUNT(l.loan_id) = 0 THEN 'No Loans'
        ELSE 'Handled Loans'
    END AS employee_status
FROM
    employees e
        LEFT JOIN
    loans l ON e.employee_id = l.employee_id
GROUP BY e.employee_id , e.employee_name
ORDER BY total_loan_amount DESC;



-- sub query 
SELECT 
    e.employee_id,
    e.employee_name,
    l.total_loans AS total_loans,
    l.total_loan_amount AS total_loan_amount,
    CASE
        WHEN l.employee_id IS NULL THEN 'No Loans'
        ELSE 'Handled Loans'
    END AS employee_status
FROM
    employees e
        LEFT JOIN
    (SELECT 
        employee_id,
            COUNT(loan_id) AS total_loans,
            SUM(loan_amount) AS total_loan_amount
    FROM
        loans
    GROUP BY employee_id) l ON e.employee_id = l.employee_id
ORDER BY total_loan_amount DESC;


-- cte
WITH employee_data AS (
    SELECT
        e.employee_id,
        e.employee_name,
        COUNT(l.loan_id) AS total_loans,
        SUM(l.loan_amount) AS total_loan_amount
    FROM employees e
    LEFT JOIN loans l
        ON e.employee_id = l.employee_id
    GROUP BY e.employee_id, e.employee_name
)
SELECT
    employee_id,
    employee_name,
    total_loans,
    total_loan_amount,
    CASE
        WHEN total_loans = 0 THEN 'No Loans'
        ELSE 'Handled Loans'
    END AS employee_status
FROM employee_data
ORDER BY total_loan_amount DESC;


-- view 
CREATE OR REPLACE VIEW vw_employee_loan_performance AS
    SELECT 
        e.employee_id,
        e.employee_name,
        COUNT(l.loan_id) AS total_loans,
        SUM(l.loan_amount) AS total_loan_amount,
        CASE
            WHEN COUNT(l.loan_id) = 0 THEN 'No Loans'
            ELSE 'Handled Loans'
        END AS employee_status
    FROM
        employees e
            LEFT JOIN
        loans l ON e.employee_id = l.employee_id
    GROUP BY e.employee_id , e.employee_name;

SELECT 
    *
FROM
    vw_employee_loan_performance
ORDER BY total_loan_amount DESC;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_employee_loan_performance()
BEGIN
    SELECT
        e.employee_id,
        e.employee_name,
        COUNT(l.loan_id) AS total_loans,
        SUM(l.loan_amount) AS total_loan_amount,
        CASE
            WHEN COUNT(l.loan_id) = 0 THEN 'No Loans'
            ELSE 'Handled Loans'
        END AS employee_status
    FROM employees e
    LEFT JOIN loans l
        ON e.employee_id = l.employee_id
    GROUP BY e.employee_id, e.employee_name
    ORDER BY total_loan_amount DESC;
END //

DELIMITER ;

CALL sp_employee_loan_performance();



-- Q11. Rank employees within each branch based on the total loan amount they have handled. Compare employees working in the same branch.

-- basic query 
SELECT
    employee_data.branch_id,
    employee_data.branch_name,
    employee_data.employee_id,
    employee_data.employee_name,
    employee_data.total_loan_amount,
    DENSE_RANK() OVER (
        PARTITION BY employee_data.branch_id
        ORDER BY employee_data.total_loan_amount DESC
    ) AS employee_rank
FROM (
    SELECT
        b.branch_id,
        b.branch_name,
        e.employee_id,
        e.employee_name,
        SUM(l.loan_amount) AS total_loan_amount
    FROM employees e
    JOIN branches b
        ON e.branch_id = b.branch_id
    LEFT JOIN loans l
        ON e.employee_id = l.employee_id
    GROUP BY
        b.branch_id,
        b.branch_name,
        e.employee_id,
        e.employee_name
) AS employee_data
ORDER BY branch_id, employee_rank;



-- sub query 
SELECT 
    e1.branch_id,
    e1.branch_name,
    e1.employee_id,
    e1.employee_name,
    e1.total_loan_amount,
    1 +(SELECT 
            COUNT(DISTINCT e2.total_loan_amount)
        FROM
            (SELECT 
                employee_id,
                    branch_id,
                    SUM(loan_amount) AS total_loan_amount
            FROM
                loans
            GROUP BY employee_id , branch_id) e2
        WHERE
            e2.branch_id = e1.branch_id
                AND e2.total_loan_amount > e1.total_loan_amount) AS employee_rank
FROM
    (SELECT 
        b.branch_id,
            b.branch_name,
            e.employee_id,
            e.employee_name,
            SUM(l.loan_amount) AS total_loan_amount
    FROM
        employees e
    JOIN branches b ON e.branch_id = b.branch_id
    LEFT JOIN loans l ON e.employee_id = l.employee_id
    GROUP BY b.branch_id , b.branch_name , e.employee_id , e.employee_name) e1
ORDER BY e1.branch_id , employee_rank;


-- cte
WITH employee_data AS (
    SELECT
        b.branch_id,
        b.branch_name,
        e.employee_id,
        e.employee_name,
        SUM(l.loan_amount) AS total_loan_amount
    FROM employees e
    JOIN branches b
        ON e.branch_id = b.branch_id
    LEFT JOIN loans l
        ON e.employee_id = l.employee_id
    GROUP BY
        b.branch_id,
        b.branch_name,
        e.employee_id,
        e.employee_name
)
SELECT
    branch_id,
    branch_name,
    employee_id,
    employee_name,
    total_loan_amount,
    DENSE_RANK() OVER (
        PARTITION BY branch_id
        ORDER BY total_loan_amount DESC
    ) AS employee_rank
FROM employee_data
ORDER BY branch_id, employee_rank;


-- view 
CREATE OR REPLACE VIEW vw_employee_branch_ranking AS
SELECT
    employee_data.branch_id,
    employee_data.branch_name,
    employee_data.employee_id,
    employee_data.employee_name,
    employee_data.total_loan_amount,
    DENSE_RANK() OVER (
        PARTITION BY employee_data.branch_id
        ORDER BY employee_data.total_loan_amount DESC
    ) AS employee_rank
FROM (
    SELECT
        b.branch_id,
        b.branch_name,
        e.employee_id,
        e.employee_name,
        SUM(l.loan_amount) AS total_loan_amount
    FROM employees e
    JOIN branches b
        ON e.branch_id = b.branch_id
    LEFT JOIN loans l
        ON e.employee_id = l.employee_id
    GROUP BY
        b.branch_id,
        b.branch_name,
        e.employee_id,
        e.employee_name
) AS employee_data;

SELECT 
    *
FROM
    vw_employee_branch_ranking
ORDER BY branch_id , employee_rank;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_employee_branch_ranking()
BEGIN
    WITH employee_data AS (
        SELECT
            b.branch_id,
            b.branch_name,
            e.employee_id,
            e.employee_name,
            SUM(l.loan_amount) AS total_loan_amount
        FROM employees e
        JOIN branches b
            ON e.branch_id = b.branch_id
        LEFT JOIN loans l
            ON e.employee_id = l.employee_id
        GROUP BY
            b.branch_id,
            b.branch_name,
            e.employee_id,
            e.employee_name
    )
    SELECT
        branch_id,
        branch_name,
        employee_id,
        employee_name,
        total_loan_amount,
        DENSE_RANK() OVER (
            PARTITION BY branch_id
            ORDER BY total_loan_amount DESC
        ) AS employee_rank
    FROM employee_data
    ORDER BY branch_id, employee_rank;
END //

DELIMITER ;

CALL sp_employee_branch_ranking();


-- Q12. Identify high-value customers by combining their account balances and transaction activity. Rank customers based on their total account balances and transaction amounts.

-- basic query 
SELECT
    customer_data.customer_id,
    customer_data.customer_name,
    customer_data.total_account_balance,
    customer_data.total_transaction_amount,
    customer_data.total_account_balance
        + customer_data.total_transaction_amount AS combined_value,
    DENSE_RANK() OVER (
        ORDER BY
            customer_data.total_account_balance
            + customer_data.total_transaction_amount DESC
    ) AS customer_rank
FROM (
    SELECT
        c.customer_id,
        c.customer_name,
        a.total_account_balance AS total_account_balance,
        t.total_transaction_amount AS total_transaction_amount
    FROM customers c
    LEFT JOIN (
        SELECT
            customer_id,
            SUM(balance) AS total_account_balance
        FROM accounts
        GROUP BY customer_id
    ) a
        ON c.customer_id = a.customer_id
    LEFT JOIN (
        SELECT
            a.customer_id,
            SUM(t.amount) AS total_transaction_amount
        FROM accounts a
        JOIN transactions t
            ON a.account_id = t.account_id
        GROUP BY a.customer_id
    ) t
        ON c.customer_id = t.customer_id
) AS customer_data
ORDER BY customer_rank;



-- sub query 
SELECT
    customer_id,
    customer_name,
    total_account_balance,
    total_transaction_amount,
    combined_value,
    DENSE_RANK() OVER (
        ORDER BY combined_value DESC
    ) AS customer_rank
FROM (
    SELECT
        customer_id,
        customer_name,
        total_account_balance,
        total_transaction_amount,
        total_account_balance + total_transaction_amount AS combined_value
    FROM (
        SELECT
            c.customer_id,
            c.customer_name,
            a.total_account_balance AS total_account_balance,
            t.total_transaction_amount AS total_transaction_amount
        FROM customers c
        LEFT JOIN (
            SELECT
                customer_id,
                SUM(balance) AS total_account_balance
            FROM accounts
            GROUP BY customer_id
        ) a
            ON c.customer_id = a.customer_id
        LEFT JOIN (
            SELECT
                a.customer_id,
                SUM(t.amount) AS total_transaction_amount
            FROM accounts a
            JOIN transactions t
                ON a.account_id = t.account_id
            GROUP BY a.customer_id
        ) t
            ON c.customer_id = t.customer_id
    ) AS customer_data
) AS final_data
ORDER BY customer_rank;


-- cte
WITH account_data AS (
    SELECT
        customer_id,
        SUM(balance) AS total_account_balance
    FROM accounts
    GROUP BY customer_id
),
transaction_data AS (
    SELECT
        a.customer_id,
        SUM(t.amount) AS total_transaction_amount
    FROM accounts a
    JOIN transactions t
        ON a.account_id = t.account_id
    GROUP BY a.customer_id
),
customer_data AS (
    SELECT
        c.customer_id,
        c.customer_name,
        a.total_account_balance AS total_account_balance,
        t.total_transaction_amount AS total_transaction_amount
    FROM customers c
    LEFT JOIN account_data a
        ON c.customer_id = a.customer_id
    LEFT JOIN transaction_data t
        ON c.customer_id = t.customer_id
)
SELECT
    customer_id,
    customer_name,
    total_account_balance,
    total_transaction_amount,
    total_account_balance + total_transaction_amount AS combined_value,
    DENSE_RANK() OVER (
        ORDER BY total_account_balance + total_transaction_amount DESC
    ) AS customer_rank
FROM customer_data
ORDER BY customer_rank;


-- view 
CREATE OR REPLACE VIEW vw_customer_banking_activity AS
    SELECT 
        c.customer_id,
        c.customer_name,
        a.total_account_balance AS total_account_balance,
        t.total_transaction_amount AS total_transaction_amount
    FROM
        customers c
            LEFT JOIN
        (SELECT 
            customer_id, SUM(balance) AS total_account_balance
        FROM
            accounts
        GROUP BY customer_id) a ON c.customer_id = a.customer_id
            LEFT JOIN
        (SELECT 
            a.customer_id, SUM(t.amount) AS total_transaction_amount
        FROM
            accounts a
        JOIN transactions t ON a.account_id = t.account_id
        GROUP BY a.customer_id) t ON c.customer_id = t.customer_id;

SELECT
    customer_id,
    customer_name,
    total_account_balance,
    total_transaction_amount,
    total_account_balance + total_transaction_amount AS combined_value,
    DENSE_RANK() OVER (
        ORDER BY total_account_balance + total_transaction_amount DESC
    ) AS customer_rank
FROM vw_customer_banking_activity
ORDER BY customer_rank;


-- stored procedure 

DELIMITER //

CREATE PROCEDURE sp_customer_banking_activity()
BEGIN
    WITH account_data AS (
        SELECT
            customer_id,
            SUM(balance) AS total_account_balance
        FROM accounts
        GROUP BY customer_id
    ),
    transaction_data AS (
        SELECT
            a.customer_id,
            SUM(t.amount) AS total_transaction_amount
        FROM accounts a
        JOIN transactions t
            ON a.account_id = t.account_id
        GROUP BY a.customer_id
    ),
    customer_data AS (
        SELECT
            c.customer_id,
            c.customer_name,
            a.total_account_balance AS total_account_balance,
            t.total_transaction_amount AS total_transaction_amount
        FROM customers c
        LEFT JOIN account_data a
            ON c.customer_id = a.customer_id
        LEFT JOIN transaction_data t
            ON c.customer_id = t.customer_id
    )
    SELECT
        customer_id,
        customer_name,
        total_account_balance,
        total_transaction_amount,
        total_account_balance + total_transaction_amount AS combined_value,
        DENSE_RANK() OVER (
            ORDER BY total_account_balance + total_transaction_amount DESC
        ) AS customer_rank
    FROM customer_data
    ORDER BY customer_rank;
END //

DELIMITER ;

CALL sp_customer_banking_activity();

-- 13 Find the number of active and inactive accounts in each branch, along with their total balances.
-- basic
SELECT
    b.branch_name,
    a.account_status,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance
FROM accounts AS a
INNER JOIN branches AS b
    ON a.branch_id = b.branch_id
GROUP BY b.branch_name, a.account_status
ORDER BY b.branch_name, a.account_status;

-- sub - query 
SELECT *
FROM
(
    SELECT
        b.branch_name,
        a.account_status,
        COUNT(a.account_id) AS total_accounts,
        SUM(a.balance) AS total_balance
    FROM accounts AS a
    INNER JOIN branches AS b
        ON a.branch_id = b.branch_id
    GROUP BY b.branch_name, a.account_status
) AS account_summary
ORDER BY branch_name, account_status;

-- cte 
WITH account_summary AS
(
    SELECT
        b.branch_name,
        a.account_status,
        COUNT(a.account_id) AS total_accounts,
        SUM(a.balance) AS total_balance
    FROM accounts AS a
    INNER JOIN branches AS b
        ON a.branch_id = b.branch_id
    GROUP BY b.branch_name, a.account_status
)
SELECT *
FROM account_summary
ORDER BY branch_name, account_status;

-- view 
CREATE OR REPLACE VIEW vw_account_status AS
SELECT
    b.branch_name,
    a.account_status,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance
FROM accounts AS a
INNER JOIN branches AS b
    ON a.branch_id = b.branch_id
GROUP BY b.branch_name, a.account_status;

SELECT *
FROM vw_account_status
ORDER BY branch_name, account_status;

-- 14 Identify customers who maintain accounts in more than one account type. Display their names and the number of distinct account types.
-- basic
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT a.account_type) AS total_account_types
FROM customers AS c
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT a.account_type) > 1
ORDER BY total_account_types DESC;

-- sub - query 
SELECT *
FROM
(
    SELECT
        c.customer_id,
        c.customer_name,
        COUNT(DISTINCT a.account_type) AS total_account_types
    FROM customers AS c
    INNER JOIN accounts AS a
        ON c.customer_id = a.customer_id
    GROUP BY c.customer_id, c.customer_name
) AS customer_summary
WHERE total_account_types > 1
ORDER BY total_account_types DESC;

-- cte 
WITH customer_summary AS
(
    SELECT
        c.customer_id,
        c.customer_name,
        COUNT(DISTINCT a.account_type) AS total_account_types
    FROM customers AS c
    INNER JOIN accounts AS a
        ON c.customer_id = a.customer_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT *
FROM customer_summary
WHERE total_account_types > 1
ORDER BY total_account_types DESC;

-- view 
CREATE OR REPLACE VIEW vw_customer_account_types AS
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT a.account_type) AS total_account_types
FROM customers AS c
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT a.account_type) > 1;

SELECT *
FROM vw_customer_account_types
ORDER BY total_account_types DESC;
-- 15 Analyse monthly loan disbursements by calculating the number of loans issued and the total loan amount for each month.
-- basic
SELECT
    YEAR(issue_date) AS loan_year,
    MONTH(issue_date) AS loan_month,
    COUNT(loan_id) AS total_loans,
    SUM(loan_amount) AS total_loan_amount
FROM loans
GROUP BY YEAR(issue_date), MONTH(issue_date)
ORDER BY loan_year, loan_month;

-- sub - query 
SELECT *
FROM
(
    SELECT
        YEAR(issue_date) AS loan_year,
        MONTH(issue_date) AS loan_month,
        COUNT(loan_id) AS total_loans,
        SUM(loan_amount) AS total_loan_amount
    FROM loans
    GROUP BY YEAR(issue_date), MONTH(issue_date)
) AS monthly_loans
ORDER BY loan_year, loan_month;

-- cte 
WITH monthly_loans AS
(
    SELECT
        YEAR(issue_date) AS loan_year,
        MONTH(issue_date) AS loan_month,
        COUNT(loan_id) AS total_loans,
        SUM(loan_amount) AS total_loan_amount
    FROM loans
    GROUP BY YEAR(issue_date), MONTH(issue_date)
)
SELECT *
FROM monthly_loans
ORDER BY loan_year, loan_month;

-- view 
CREATE OR REPLACE VIEW vw_monthly_loan_analysis AS
SELECT
    YEAR(issue_date) AS loan_year,
    MONTH(issue_date) AS loan_month,
    COUNT(loan_id) AS total_loans,
    SUM(loan_amount) AS total_loan_amount
FROM loans
GROUP BY YEAR(issue_date), MONTH(issue_date);

SELECT *
FROM vw_monthly_loan_analysis
ORDER BY loan_year, loan_month;

-- 16 Find the number of successful and unsuccessful payment records for each loan type, along with the total payment amount.

-- basic
SELECT
    l.loan_type,
    p.payment_status,
    COUNT(p.payment_id) AS total_payment_records,
    SUM(p.payment_amount) AS total_payment_amount
FROM loans AS l
INNER JOIN loan_payments AS p
    ON l.loan_id = p.loan_id
GROUP BY l.loan_type, p.payment_status
ORDER BY l.loan_type, p.payment_status;


-- sub - query 
SELECT *
FROM
(
    SELECT
        l.loan_type,
        p.payment_status,
        COUNT(p.payment_id) AS total_payment_records,
        SUM(p.payment_amount) AS total_payment_amount
    FROM loans AS l
    INNER JOIN loan_payments AS p
        ON l.loan_id = p.loan_id
    GROUP BY l.loan_type, p.payment_status
) AS payment_summary
ORDER BY loan_type, payment_status;

-- cte 
WITH payment_summary AS
(
    SELECT
        l.loan_type,
        p.payment_status,
        COUNT(p.payment_id) AS total_payment_records,
        SUM(p.payment_amount) AS total_payment_amount
    FROM loans AS l
    INNER JOIN loan_payments AS p
        ON l.loan_id = p.loan_id
    GROUP BY l.loan_type, p.payment_status
)
SELECT *
FROM payment_summary
ORDER BY loan_type, payment_status;

-- view 
CREATE OR REPLACE VIEW vw_loan_payment_status AS
SELECT
    l.loan_type,
    p.payment_status,
    COUNT(p.payment_id) AS total_payment_records,
    SUM(p.payment_amount) AS total_payment_amount
FROM loans AS l
INNER JOIN loan_payments AS p
    ON l.loan_id = p.loan_id
GROUP BY l.loan_type, p.payment_status;

SELECT *
FROM vw_loan_payment_status
ORDER BY loan_type, payment_status;

-- 17 Identify employees whose salaries are greater than the average salary of employees in their respective branches.

-- basic
SELECT
    e.employee_id,
    e.employee_name,
    e.branch_id,
    e.salary,
    b.branch_avg_salary
FROM employees AS e
INNER JOIN
(SELECT branch_id, AVG(salary) AS branch_avg_salary
    FROM employees
    GROUP BY branch_id
) AS b
    ON e.branch_id = b.branch_id
WHERE e.salary > b.branch_avg_salary
ORDER BY e.branch_id, e.salary DESC;

-- sub - query 
SELECT
    e.employee_id,
    e.employee_name,
    e.branch_id,
    e.salary,
    (
        SELECT AVG(e2.salary)
        FROM employees AS e2
        WHERE e2.branch_id = e.branch_id
    ) AS branch_avg_salary
FROM employees AS e
WHERE e.salary >
(
    SELECT AVG(e2.salary)
    FROM employees AS e2
    WHERE e2.branch_id = e.branch_id
)
ORDER BY e.branch_id, e.salary DESC;

-- cte 
WITH branch_salary AS
(
    SELECT
        branch_id,
        AVG(salary) AS branch_avg_salary
    FROM employees
    GROUP BY branch_id
)
SELECT
    e.employee_id,
    e.employee_name,
    e.branch_id,
    e.salary,
    b.branch_avg_salary
FROM employees AS e
INNER JOIN branch_salary AS b
    ON e.branch_id = b.branch_id
WHERE e.salary > b.branch_avg_salary
ORDER BY e.branch_id, e.salary DESC;

-- view  
CREATE OR REPLACE VIEW vw_employee_salary_benchmark AS
SELECT
    e.employee_id,
    e.employee_name,
    e.branch_id,
    e.salary,
    b.branch_avg_salary
FROM employees AS e
INNER JOIN
(
    SELECT
        branch_id,
        AVG(salary) AS branch_avg_salary
    FROM employees
    GROUP BY branch_id
) AS b
    ON e.branch_id = b.branch_id
WHERE e.salary > b.branch_avg_salary;
SELECT *
FROM vw_employee_salary_benchmark
ORDER BY branch_id, salary DESC;


select * from employees;
desc employees;
alter table employees modify employee_name varchar(100);
alter table employees modify designation varchar(50) after employee_name;








