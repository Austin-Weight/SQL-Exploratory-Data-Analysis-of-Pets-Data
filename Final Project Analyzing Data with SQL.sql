-- 1. What is the distribution of owners over zip codes?
SELECT o.ZipCode, COUNT(*) AS ZipCount, 
	SUM(COUNT(*)) OVER(ORDER BY COUNT(*) DESC) AS RunningTotal
FROM owners o 
GROUP BY o.ZipCode
ORDER BY ZipCount DESC; 

-- 21 owners come from the top two zip codes while the other 68 come from the other 44.
-- 23.6% of the owners come from 4.3% of the zip codes.
------------------------------
------------------------------

-- 2. Does pet age correlate with sum of procedure costs?

-- A. Only joined by ProcedureType between ph and pd results in a correlation coefficient of 0.107 
WITH TotalCosts AS (
	SELECT p.PetID, p.Age, SUM(pd.ProcedureCost) AS TotalPrice 
	FROM pets p 
		JOIN procedures_history ph 
			ON p.PetID = ph.PetID 
		JOIN procedures_details pd 
			ON ph.ProcedureType = pd.ProcedureType 
	GROUP BY p.PetID, p.Age
)	
SELECT (AVG(Age * TotalPrice) - AVG(Age) * AVG(TotalPrice))  -- Correlation function obtained from AI
       / (SQRT(AVG(Age * Age) - AVG(Age) * AVG(Age))
        * SQRT(AVG(TotalPrice * TotalPrice) - AVG(TotalPrice) * AVG(TotalPrice)))
       AS AgeCostCorrel 
FROM TotalCosts;

-- B. Joined by ProcedureType and ProcedureSubCode between ph and pd results in a correlation coefficient of 0.164
WITH TotalCosts AS (
    SELECT p.PetID,
           p.Age,
           SUM(pd.ProcedureCost) AS TotalPrice
    FROM pets p
        JOIN procedures_history ph
            ON p.PetID = ph.PetID
        JOIN procedures_details pd
            ON ph.ProcedureType = pd.ProcedureType
           AND ph.ProcedureSubCode = pd.ProcedureSubCode
    GROUP BY p.PetID, p.Age
)
SELECT (AVG(Age * TotalPrice) - AVG(Age) * AVG(TotalPrice))
       / (SQRT(AVG(Age * Age) - AVG(Age) * AVG(Age))
        * SQRT(AVG(TotalPrice * TotalPrice) - AVG(TotalPrice) * AVG(TotalPrice)))
       AS AgeCostCorrel
FROM TotalCosts;

-- C. Only joined by ProcedureSubCode between ph and pd results in a correlation coefficient of -0.016
WITH TotalCosts AS (
    SELECT p.PetID,
           p.Age,
           SUM(pd.ProcedureCost) AS TotalPrice   
    FROM pets p
        JOIN procedures_history ph
            ON p.PetID = ph.PetID
        JOIN procedures_details pd
            ON ph.ProcedureSubCode = pd.ProcedureSubCode
    GROUP BY p.PetID, p.Age
)
SELECT (AVG(Age * TotalPrice) - AVG(Age) * AVG(TotalPrice))
       / (SQRT(AVG(Age * Age) - AVG(Age) * AVG(Age))
        * SQRT(AVG(TotalPrice * TotalPrice) - AVG(TotalPrice) * AVG(TotalPrice)))
       AS AgeCostCorrel
FROM TotalCosts;

/* Even at the highest absolue value of the correlation coefficients obtained (which is 0.164)
 there is little to no correlation between pet age and total cost of proceedures for each pet */
----------------------
----------------------

-- 3. Which kind of pet has cost the most on average to do procedures on?
SELECT p.Kind, AVG(pd.ProcedureCost) AS AvgPCost
FROM pets p 
	JOIN procedures_history ph 
		ON p.PetID = ph.PetID 
	JOIN procedures_details pd 
		ON ph.ProcedureType = pd.ProcedureType 
		AND ph.ProcedureSubCode = pd.ProcedureSubCode 
GROUP BY p.Kind 
ORDER BY AvgPCost DESC 
LIMIT 1;

-- Dogs cost the most on average to do procedures on. 

--------------------
--------------------

-- 4. Which three procedure types had the most expensive procedures?
SELECT pd.ProcedureType, MAX(pd.ProcedureCost)
FROM procedures_details pd 
GROUP BY pd.ProcedureType
ORDER BY MAX(pd.ProcedureCost) DESC 
LIMIT 3;

--General surgeries, orthopedic, and office fees had the most expensive procedures.

-------------------
-------------------

-- 5. How many procedures happened on 2016-01-12?
SELECT COUNT(*)
FROM procedures_history ph 
WHERE ph.ProcedureDate = '2016-01-12';

-- Seven procedures occurred on 2016-01-12.
