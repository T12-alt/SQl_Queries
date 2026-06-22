-- HackerRank SQL Solutions (Completed So Far)

-- 1. Select all American cities with population > 100000
SELECT * FROM CITY WHERE COUNTRYCODE = 'USA' AND POPULATION > 100000;

-- 2. Select NAME of American cities with population > 120000
SELECT NAME FROM CITY WHERE COUNTRYCODE = 'USA' AND POPULATION > 120000;

-- 3. Select all rows and columns from CITY
SELECT * FROM CITY;

-- 4. Select city with ID 1661
SELECT * FROM CITY WHERE ID = 1661;
