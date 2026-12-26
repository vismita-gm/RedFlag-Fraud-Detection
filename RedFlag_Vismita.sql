-- =====================================
-- RedFlag - FraudDetection Submisiion
-- VISMITA
-- BATCH- DA-DS-1
USE redflag;

-- ====================================
-- PATTERN1 - VELOCITY FRAUD
-- DESCRIPTION
-- DETECTING USERS MAKING 30 OR MORE TRANSACTIONS IN A SINGE DAY
SELECT 
   user_id,
   DATE(txn_time) AS transcation_date,
   COUNT(*) AS total_transactions
FROM transactions
GROUP BY user_id,DATE(txn_time)
HAVING COUNT(*) >= 30
ORDER BY total_transactions DESC;

-- FINDINGS 
-- 52 SUSPECTS USER-DAYS WERE FLAGGED
-- TOP EXAMPLE INCLUDE USER 14523 (45 TRANSACTIONS ON 2024-04-12)
-- USER 14508 (44 TRANSACTIONS ON 2024-02-28)
-- AND USER 14515 (43 TRANSACTIONS ON 2024-05-19).

-- ====================================
-- PATTERN2 - ROUND-AMOUNT CLUSTERING
-- DESCRIPTION
-- DETECTING USERS WHO REPEATEDLY MAKE TRANSACTIONS USING COMMON ROUND AMOUNTS.
SELECT
  user_id,
  COUNT(*) AS round_transactions
FROM transactions
WHERE amount IN (100,200,500,1000,2000,5000,10000)
GROUP BY user_id
HAVING COUNT(*) >= 15
ORDER BY round_transactions DESC;

-- FINDINGS
-- THE QUERY IDENTIFIES USERS REPEATEDLY MAKING TRANSACTIONS IN COMMON ROUND AMOUNTS

-- ============================
--  PATTERN3 - CARD TESTING
-- DESCRIPTION
-- DETECTING USERS MAKING 30 OR MORE SMALL-VALUE TRANSACTIONS(BELOW 10/-) IN A SINGLE DAY

SELECT
  user_id,
  DATE(txn_time) AS transaction_date,
  COUNT(*) AS small_transactions
FROM transactions
WHERE amount <10
GROUP BY user_id,DATE(txn_time)
HAVING COUNT(*) >= 30
ORDER BY small_transactions DESC;

-- FINDINGS
-- THE QUERY IDENTIFIES USERS REPEATEDLY MAKING VERY SMALL TRANSACTIONS,WHIICH MAY INDICATE CARD TESTING ACTIVITY

-- ============================================
--  PATTERN4 - FAILED - THEN - SUCCEDED
-- DESCRIPTION
-- DETECTING USERS WITH REPEATED FAILED TRANSACTIONS WHICH MAY INDICATE SUSPICIOUS PAYMENT ATTEMPTS
SELECT 
  user_id,
  COUNT(*) AS failed_transactions
FROM transactions
WHERE status = 'FAILED'
GROUP BY user_id
HAVING COUNT(*) >=20
ORDER BY failed_transactions DESC;
-- FINDINGS
-- THE QUERY IDENTIFIES USERS WITH 200 OR MORE FAILED TRANSACTIONS FOR FURTER INVESTIGATION



-- ===================================
--  PATTERN5 - ODD-HOUR CONCENTRATION 
-- DESCRIPTION
-- DETECTING USERS WHO PRERFORM 80% OR MORE OF THIER TRANSACTIONS BTW 2AM AND 4AM WITH ATLEAST 30 TOTAL TRANSACTIONS
SELECT
 user_id,
 COUNT(*) AS total_transactions,
 SUM(
     CASE 
         WHEN HOUR(txn_time) BETWEEN 2 AND 4
         THEN 1
         ELSE 0
	 END
     )AS odd_hour_transactions
FROM transactions
GROUP BY user_id
HAVING COUNT(*) >= 30
AND
  SUM(
      CASE
         WHEN HOUR(txn_time) BETWEEN 2 AND 4
         THEN 1
         ELSE 0
	  END
      ) / COUNT(*) >= 0.80
ORDER BY odd_hour_transactions DESC;
-- FINDINGS
-- IDENTIFIES USERS WITH UNUSALLY HIGH TRANSACTION ACTIVITY DURIG LATE-NIGHT AND EARLY MORN HRS



-- =================================
--  PATTER6 - MULE ACCOUNTS
-- DESCRIPTION
-- DETECTING USERS WHO RECIEVE MONEY AND TRANSFER ATLEAST 705 OF IT OUT WITHIN 30 MINUTES
SELECT 
    c.user_id,
    COUNT(*) AS matched_transactions
FROM transactions c
WHERE c.txn_type = 'CREDIT'
AND EXISTS (
    SELECT 1
    FROM transactions d
    WHERE d.user_id=c.user_id
    AND d.txn_type ='DEBIT'
    AND d.txn_time > c.txn_time
    AND d.txn_time <= DATE_ADD(C.txn_time,INTERVAL 30 MINUTE)
    AND d.amount >= c.amount * 0.70
)
GROUP BY c.user_id 
HAVING COUNT(*) >= 5
ORDER BY matched_transactions DESC;



-- FINDINGS
-- IDENTIFIES USERS WHO REPEATEDLY TRANSFER OUT A LARGE PORTION OF THEIR INCOMING FUNDS QUICKLY


-- =============================
-- PATTERN7 - REFUND ABUSE
-- DESCRIPTION 
-- DETECTING USERS WHOSE REFUNDS MAKE UP MORE THAN 40% OF ATLEAST 20 TRANSACTIONS
SELECT 
   user_id,
   COUNT(*) AS total_transactions,
   SUM(
       CASE
           WHEN txn_type = 'REFUND' THEN 1
           ELSE 0
	   END
	) AS refund_transactions 
FROM transactions
GROUP BY user_id 
HAVING COUNT(*) >= 20
AND SUM(
        CASE
            WHEN txn_type = 'REFUND' THEN 1
            ELSE 0
		END
	) / COUNT(*) >0.40
ORDER BY refund_transactions DESC;
-- FINDINGS
-- IDENTIFIES USERS WITH UNUSUALLY HIGH PROPORTION OF REFUND TRANSACTIONS


-- =============================
--  PATTERN8 - MERCHANT COLLISION
-- DESCRIPTION 
-- DETECTING MERCHANTS WHERE THE TOP 5 USERS CONTRIBUTE MORE THAN 60% OF TOTAL TRANSACTION VALUE

WITH merchant_user_totals AS (
  SELECT 
     merchant_id,
     user_id,
     SUM(amount) AS user_volume
  FROM transactions
  GROUP BY merchant_id,user_id
),
ranked_users AS(
   SELECT 
      merchant_id,
      user_id,
      user_volume,
      ROW_NUMBER() OVER (
            PARTITION BY merchant_id
            ORDER BY user_volume DESC
            ) AS user_rank
		FROM merchant_user_totals
),
merchant_totals AS (
   SELECT
       merchant_id,
       SUM(amount) AS merchant_total
	FROM transactions
    GROUP BY merchant_id
),
top5_totals AS (
   SELECT
      merchant_id,
      SUM(user_volume) AS top5_volume
   FROM ranked_users
   WHERE user_rank <= 5
   GROUP BY merchant_id
)
SELECT
   m.merchant_id,
   m.merchant_total,
   t.top5_volume,
   ROUND(
      (t.top5_volume / m.merchant_total) * 100,
      2
      ) AS top5_percentage
FROM merchant_totals m
JOIN top5_totals t
   ON m.merchant_id = t.merchant_id
WHERE (t.top5_volume / m.merchant_total) > 0.60
ORDER BY top5_percentage DESC;
-- FINDINGS
-- IDENTIFIES MERCHANTS WHERE A SMALL GROUP OF USERS CCOUNTS FOR MOST OF THE TRANSACTION VALUE.
--

-- ==============================================
--  PATTERN9 - JUST-UNDER-THRESHOLD
-- DESCRIPTION 
-- DETECTING USERS WHO REPEATEDLY MAKE TRANSACTIONS JUST BELOW THE 10,000 REPORTING THRESHOLD
SELECT
     user_id,
     COUNT(*) AS threshold_transactions
FROM transactions
WHERE amount = 9999.0
GROUP BY  user_id
HAVING COUNT(*) >= 10
ORDER BY threshold_transactionS DESC;
-- FINDINGS
-- IDENTIFIES USERS REPEADTEDLY MAKING TRANSACTIONS OG 9999 POTENTIALLY TO AVOID REPORTING LIMITS

-- ================================================
--  PATTERN10 - DORMANT THEN ACTIVE
-- DESCRIPTION 
-- DETECTING ACCOUNTS THOSE WERE INACTIVE ATLEAST 90 DAYS AND BECAME ACTIVE WITH 15 OR MORE TRANSACTIONS

WITH  ordered_transactions AS (
    SELECT
       user_id,
       txn_time,
       LAG(txn_time) OVER (
           PARTITION BY user_id
           ORDER BY txn_time
		) AS previous_txn_time
	FROM transactions
    ),
    gap_starts AS (
       SELECT
         user_id,
         txn_time AS resumed_at
	  FROM ordered_transactions
      WHERE previous_txn_time IS NOT NULL
       AND DATEDIFF(
          txn_time,
          previous_txn_time
          
		) >= 90
),
post_gap_counts AS (
    SELECT
      g.user_id,
      g.resumed_at,
      COUNT(t.txn_id) AS post_gap_transactions
	FROM gap_starts AS g
     JOIN transactions AS t
       ON t.user_id = g.user_id
       AND t.txn_time >= g.resumed_at
       GROUP BY
             g.user_id,
			 g.resumed_at
)
SELECT
   user_id,
   MAX(post_gap_transactions) AS post_gap_transactions
FROM post_gap_counts
GROUP BY user_id
HAVING MAX(post_gap_transactions) >= 15
ORDER BY 2  DESC;

-- FINDINGS
-- IDENTIFIES WHO RESUMED ACTIVITY AFTER 90 DAY GAP AND MADE ATLEAST 15 TRANSACTIONS

-- =============================================
--  PATTERN11 - VELOCITY SPIKE
-- DESCRIPTION 
-- DETECTING  USERS WHOSEPEAK MONTHLY TRANSACTION COUNT IS ATLEAST 5 TIMES THEIR MONTHLY AVERAGE
WITH months AS (
    SELECT '2024-01-01' AS month_start
    UNION ALL SELECT '2024-02-01'
    UNION ALL SELECT '2024-03-01'
    UNION ALL SELECT '2024-04-01'
    UNION ALL SELECT '2024-05-01'
    UNION ALL SELECT '2024-06-01'
),

monthly_counts AS (
    SELECT
        u.user_id,
        m.month_start,
        COUNT(t.txn_id) AS monthly_transactions
    FROM (
        SELECT DISTINCT user_id
        FROM transactions
    ) u
    CROSS JOIN months m
    LEFT JOIN transactions t
        ON t.user_id = u.user_id
       AND t.txn_time >= m.month_start
       AND t.txn_time < DATE_ADD(
           m.month_start,
           INTERVAL 1 MONTH
       )
    GROUP BY
        u.user_id,
        m.month_start
)

SELECT
    user_id,
    ROUND(AVG(monthly_transactions), 2) AS average_monthly,
    MAX(monthly_transactions) AS peak_monthly
FROM monthly_counts
GROUP BY user_id
HAVING MAX(monthly_transactions) >= AVG(monthly_transactions) * 5
   AND MAX(monthly_transactions) >= 20
ORDER BY 3 DESC;
-- FINDINGS
-- IDENTIFIES USERS WHO MONTHLY TRANSACTION
-- ACTIVITY SUDDENLY INCREASES SIGNIFICANTLY

-- ==============================================
-- PATTERN12 - GEOGRAPHIC IMPOSSIBILITY
-- DESCRIPTION 
-- DETECTING USERS MAKING TRANSACTIONS IN DIFFERENT CITIES WITHIN 60 MIN
WITH location_check AS (
    SELECT
        user_id,
        city,
        txn_time,
        LAG(city) OVER (
            PARTITION BY user_id
            ORDER BY txn_time
        ) AS previous_city,
        LAG(txn_time) OVER (
            PARTITION BY user_id
            ORDER BY txn_time
        ) AS previous_time
    FROM transactions
)

SELECT
    COUNT(DISTINCT user_id) AS total_suspects
FROM location_check
WHERE previous_city IS NOT NULL
  AND city <> previous_city
  AND TIMESTAMPDIFF(MINUTE, previous_time, txn_time)
      BETWEEN 0 AND 60;
-- FINDINGS
-- 80 SUSPICIOUS TRANSACTIONS PAIRS INVOLVING
-- 15 UNIQUE USERS WERE IDENTIFIED

