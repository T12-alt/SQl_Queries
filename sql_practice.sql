/*
  Start by selecting a question by pressing 'Start' or 'View All Questions'.
  Use the resources and information about the database from the left panel to help.
  Press the run button to execute the query.
  Question is automatically validated every time you execute the query.
  Make your output match the expected output.
 
 
  Keybinds:
    [ctrl + enter]: Execute the SQL
    [ctrl + q]: Auto-format the SQL
*/
-- Q1
SELECT first_name, last_name, gender
FROM patients
WHERE gender = 'M';

-- Q2
SELECT first_name, last_name
FROM patients
WHERE allergies IS NULL;

-- Q3
SELECT first_name
FROM patients
WHERE first_name LIKE 'C%';

-- Q4
SELECT first_name, last_name
FROM patients
WHERE weight BETWEEN 100 AND 120;

-- Q5
UPDATE patients
SET allergies = 'NKA'
WHERE allergies IS NULL;

-- Q6
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM patients;

-- Q7
SELECT first_name,
       last_name,
       province_name
FROM patients
JOIN province_names
ON patients.province_id = province_names.province_id;

-- Q8
SELECT COUNT(*)
FROM patients
WHERE birth_date LIKE '2010%';

-- Q9
SELECT first_name,
       last_name,
       height
FROM patients
WHERE height = (
    SELECT MAX(height)
    FROM patients
);

-- Q10
SELECT *
FROM patients
WHERE patient_id IN (1,45,534,879,1000);

-- Q11
SELECT COUNT(*)
FROM admissions;

-- Q12
SELECT *
FROM admissions
WHERE admission_date = discharge_date;

-- Q13
SELECT patient_id,
       COUNT(*) AS total_admissions
FROM admissions
WHERE patient_id = 579
GROUP BY patient_id;

-- Q14
SELECT DISTINCT city
FROM patients
WHERE province_id = 'NS';

-- Q15
SELECT first_name,
       last_name,
       birth_date
FROM patients
WHERE height > 160
AND weight > 70;

-- Q16
SELECT first_name,
       last_name
       allergies
FROM patients
WHERE city = 'Hamilton'
AND allergies IS NOT NULL;
