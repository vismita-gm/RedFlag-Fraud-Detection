# RedFlag – The Fraud Files
### SQL-Based Fraud Detection and Transaction Risk Analysis

**Project Classification:** Academic Minor Project  
**Domain:** Financial Technology (FinTech) | Fraud Analytics  
**Database Management System:** MySQL  
**Query Language:** SQL  
**Dataset:** 200,000 Simulated Transactions  
**Author:** Vismita Moger

---

## 1. Project Overview

RedFlag is a database-driven fraud detection and transaction analysis project developed to investigate suspicious financial activities within a simulated Indian payment transaction dataset.

The project is based on a fictional payment aggregator, PayFast, with a transaction history comprising approximately 200,000 records across six months.

The primary objective is to develop a collection of SQL queries capable of identifying unusual transaction patterns, behavioural anomalies and potential indicators of financial fraud.

Rather than relying on machine learning models or external analytical tools, the project uses SQL-based investigation techniques to examine transaction frequency, account behaviour, payment patterns, merchant activity and geographical inconsistencies.

The implementation demonstrates how relational database querying can support preliminary fraud monitoring and risk analysis.

## 2. Project Objectives

- Analyse large-scale transactional data using MySQL.
- Identify suspicious transaction patterns through rule-based SQL queries.
- Investigate unusual account and payment behaviour.
- Apply advanced SQL concepts to real-world analytical scenarios.
- Generate structured query results to support further investigation.
- Develop practical experience in database management and financial data analysis.

## 3. Fraud Detection Patterns

The project implements 12 analytical queries organised into three difficulty tiers.

### Tier 1 – Foundational SQL Analysis

**P1. Velocity Fraud**

Identifies users performing 30 or more transactions within a single calendar day, which may indicate automated or abnormal transaction activity.

**P2. Round-Amount Clustering**

Examines repeated transactions involving predefined round-number amounts to identify potentially unusual payment patterns.

**P3. Card Testing**

Identifies users making 30 or more low-value transactions below ₹10 within a single day, a pattern associated with attempts to validate stolen payment credentials.

**P4. Failed-Then-Succeeded Transactions**

Investigates repeated failed payment attempts followed by successful transactions, which may indicate repeated payment credential testing.

**P5. Odd-Hour Concentration**

Identifies accounts where at least 80% of transactions occur during the 2 AM to 4 AM window, subject to a minimum transaction count of 30.

### Tier 2 – Joins and Subquery-Based Analysis

**P6. Mule Account Activity**

Investigates incoming credit transactions followed by rapid outgoing debit transactions, potentially indicating suspicious fund movement.

**P7. Refund Abuse**

Identifies users with at least 20 transactions and a refund proportion exceeding 40% of their total transaction activity.

**P8. Merchant Collusion**

Examines merchants where the five highest-volume users contribute more than 60% of the merchant's total transaction value.

**P9. Just-Under-Threshold Transactions (Structuring)**

Identifies users performing ten or more transactions of exactly ₹9,999, potentially indicating attempts to avoid enhanced transaction scrutiny.

**P10. Dormant-Then-Active Accounts**

Identifies accounts with a period of at least 90 days between consecutive transactions, followed by a sudden increase in transaction activity.

### Tier 3 – Advanced SQL and Window Functions

**P11. Velocity Spike**

Identifies users whose peak monthly transaction count is at least five times their average monthly transaction count, with a minimum peak of 20 transactions.

**P12. Geographic Impossibility**

Identifies consecutive transactions made by the same user in different cities within a period of 60 minutes, indicating potentially inconsistent geographical activity.

These patterns represent potential fraud indicators and require further investigation. A flagged transaction or account does not, by itself, establish fraudulent activity.

## 4. Technical Implementation

The project is implemented using MySQL and structured SQL queries.

The following SQL concepts and techniques are applied:

- Aggregate Functions – COUNT(), SUM() and AVG().
- Grouping and Filtering – GROUP BY and HAVING.
- Conditional Logic – CASE WHEN expressions.
- Common Table Expressions (CTEs) – For structuring multi-stage analytical queries.
- Window Functions – LAG(), ROW_NUMBER() and OVER (PARTITION BY).
- Subqueries and Correlated Subqueries.
- EXISTS and NOT EXISTS.
- Self-Joins and Analytical Joins.
- Date and Time Functions.
- Conditional Aggregation.

These techniques enable the examination of transaction activity across users, merchants, time periods and geographical locations.

## 5. Dataset Description

The project uses a simulated transaction dataset representing six months of activity from January 2024 to June 2024.

The dataset contains approximately 200,000 records stored in a single MySQL table named `transactions`.

The table includes the following attributes:

- `txn_id` – Unique transaction identifier.
- `user_id` – Account associated with the transaction.
- `merchant_id` – Merchant receiving the transaction.
- `amount` – Transaction amount in Indian Rupees.
- `txn_time` – Transaction date and timestamp.
- `status` – Transaction status (SUCCESS or FAILED).
- `payment_mode` – Payment method used.
- `city` – Geographical location of the transaction.
- `txn_type` – Transaction type (DEBIT, CREDIT or REFUND).

The dataset is simulated and intended exclusively for academic analysis.

## 6. Repository Structure

The repository is organised as follows:

- `README.md` – Project overview, technical documentation and execution instructions.
- `RedFlag_Vismita.sql` – SQL submission containing the twelve fraud detection queries.
- The following image presents selected outputs generated by the SQL-based fraud detection queries.

![RedFlag SQL Query Results](screenshots/RedFlag_Query_Results_Portfolio.png)



## 7. Execution Instructions

### Prerequisites

- MySQL Server.
- MySQL Workbench.
- MySQL 8.0 or a compatible version supporting the required window functions.

### Setup and Execution

1. Obtain the original `redflag_transactions.sql` dataset file.
2. Import the dataset into MySQL Workbench.
3. Verify that the `redflag` database and `transactions` table have been created.
4. Open `RedFlag_Vismita.sql`.
5. Execute the SQL queries to reproduce the corresponding fraud pattern analyses.
6. Review the result grids and identified transaction patterns.

**Note:** The original transaction dataset is not included in this repository because of its file size. It can be shared separately through an appropriate file-sharing link or made available upon request.

## 8. Project Scope and Limitations

RedFlag demonstrates the application of SQL-based rules for identifying potentially suspicious transaction behaviour.

The detection criteria use predefined thresholds and analytical conditions specific to the supplied dataset.

The project is an academic implementation and is not intended to function as a production-ready fraud prevention platform. Detection results require contextual verification before any operational or financial decision is made.

## 9. Learning Outcomes

Through this project, practical experience was developed in:

- Writing structured SQL queries for analytical applications.
- Working with large transactional datasets.
- Applying aggregation, joins, subqueries and window functions.
- Investigating unusual transaction and account behaviour.
- Translating financial risk scenarios into database queries.
- Organising and documenting a technical SQL project.

## 10. Project Information

**Project:** RedFlag – The Fraud Files  
**Project Type:** Academic Minor Project  
**Area:** Financial Technology and Fraud Analytics  
**Primary Tools:** MySQL and SQL  
**Number of Detection Patterns:** 12

---

*Developed as an academic exploration of SQL-driven transaction monitoring, suspicious activity analysis and database-based fraud detection.*
