create database if not exists zomato;
use zomato;
create table zomato_sales(
RestaurantID int , RestaurantName varchar(255),CountryCode int ,City varchar(255),Address varchar(255),locality varchar(255),
locality_verbose varchar(255),longitude decimal(10,8),latitude decimal(10,8),cuisines varchar(255),currency varchar(255),Has_Table_Booking varchar(255),
Has_Online_Deliver varchar(255),Is_Delivering_Now varchar(255),Switch_To_Order_Menu varchar(255),price_range int,votes int,
Average_cost_for_two int,Rating decimal(2,1),DATEKEY_OPENING DATE);
select * from zomato_sales;
SHOW VARIABLES LIKE 'secure_file_priv';
ALTER TABLE zomato_sales
MODIFY Longitude DECIMAL(12,8),
MODIFY Latitude DECIMAL(12,8);
ALTER TABLE zomato_sales
MODIFY Longitude DOUBLE,
MODIFY Latitude DOUBLE;
TRUNCATE TABLE zomato_sales;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Zomato Dataset.csv'
INTO TABLE zomato_sales
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
select count(restaurantid) from zomato_sales;
select * from zomato_sales;

-- #Q1. join two tables
select * from zomato_sales;
select * from countrycode;
SELECT
z.RestaurantName,
z.City,
c.Country
FROM zomato_sales z
JOIN countrycode c
ON z.CountryCode = c.CountryCode;

-- # add country column in zomato_sales table
set sql_safe_updates=0;
ALTER TABLE zomato_sales
ADD Country VARCHAR(100);
UPDATE zomato_sales z
JOIN countrycode c
ON z.CountryCode = c.CountryCode
SET z.Country = c.Country;
SELECT CountryCode, Country FROM zomato_sales;

-- #Q2. CalendarTable
select * from zomato_sales;
drop table if exists calendar_table ;
CREATE TABLE calendar_table (
    DateKey_Opening DATE,
    Year INT,
    MonthNo INT,
    MonthFullName VARCHAR(20),
    QuarterName VARCHAR(5),
    YearMonth VARCHAR(20),
    WeekdayNo INT,
    WeekdayName VARCHAR(20),
    FinancialMonth VARCHAR(10),
    FinancialQuarter VARCHAR(10)
);
INSERT INTO calendar_table
SELECT DISTINCT DateKey_Opening,

YEAR(DateKey_Opening) AS Year,

MONTH(DateKey_Opening) AS MonthNo,

MONTHNAME(DateKey_Opening) AS MonthFullName,

CONCAT('Q', QUARTER(DateKey_Opening)) AS QuarterName,

DATE_FORMAT(DateKey_Opening,'%Y-%b') AS YearMonth,

DAYOFWEEK(DateKey_Opening) AS WeekdayNo,

DAYNAME(DateKey_Opening) AS WeekdayName,

CASE
    WHEN MONTH(DateKey_Opening)=4 THEN 'FM1'
    WHEN MONTH(DateKey_Opening)=5 THEN 'FM2'
    WHEN MONTH(DateKey_Opening)=6 THEN 'FM3'
    WHEN MONTH(DateKey_Opening)=7 THEN 'FM4'
    WHEN MONTH(DateKey_Opening)=8 THEN 'FM5'
    WHEN MONTH(DateKey_Opening)=9 THEN 'FM6'
    WHEN MONTH(DateKey_Opening)=10 THEN 'FM7'
    WHEN MONTH(DateKey_Opening)=11 THEN 'FM8'
    WHEN MONTH(DateKey_Opening)=12 THEN 'FM9'
    WHEN MONTH(DateKey_Opening)=1 THEN 'FM10'
    WHEN MONTH(DateKey_Opening)=2 THEN 'FM11'
    WHEN MONTH(DateKey_Opening)=3 THEN 'FM12'
END AS FinancialMonth,

CASE
    WHEN MONTH(DateKey_Opening) IN (4,5,6) THEN 'FQ1'
    WHEN MONTH(DateKey_Opening) IN (7,8,9) THEN 'FQ2'
    WHEN MONTH(DateKey_Opening) IN (10,11,12) THEN 'FQ3'
    WHEN MONTH(DateKey_Opening) IN (1,2,3) THEN 'FQ4'
END AS FinancialQuarter
FROM zomato_sales;
select * from calendar_table;

--	#Q3. Numbers of Resturants based on City and Country 
SELECT Country, City, COUNT(*) AS TotalRestaurants
FROM zomato_sales
GROUP BY Country, City;

-- # Q4.Numbers of Resturants opening based on Year , Quarter , Month 

SELECT
YEAR(DateKey_Opening) AS Year,
MONTH(DateKey_Opening) AS MonthNo,
MONTHNAME(DateKey_Opening) AS Month,
COUNT(*) AS Openings
FROM zomato_sales
GROUP BY YEAR(DateKey_Opening),MONTH(Datekey_Opening), MONTHNAME(DateKey_Opening)
ORDER BY
Year,
MonthNo;


-- #Q5. Count of Resturants based on Average Ratings
SELECT 
CASE
WHEN Rating BETWEEN 0 AND 1 THEN '0-1'
WHEN Rating > 1 AND Rating <= 2 THEN '1.1-2'
WHEN Rating > 2 AND Rating <= 3 THEN '2.1-3'
WHEN Rating > 3 AND Rating <= 4 THEN '3.1-4'
WHEN Rating > 4 AND Rating <= 5 THEN '4.1-5'
END AS Rating_Range,
COUNT(RestaurantID) AS Number_of_Restaurants
FROM zomato_sales
GROUP BY Rating_Range
ORDER BY Rating_Range;

-- # Q6.Create buckets based on Average Price of reasonable size and find out how many resturants falls in each buckets
select
CASE
WHEN Average_Cost_for_two < 500 THEN 'Low'
WHEN Average_Cost_for_two BETWEEN 500 AND 1500 THEN 'Medium'
ELSE 'High'
END AS PriceBucket,
COUNT(*) AS TotalRestaurants FROM zomato_sales
GROUP BY PriceBucket
ORDER BY TotalRestaurants DESC;

-- #Q7. Percentage of Resturants based on "Has_Table_booking"
SELECT
Has_Table_booking,
Round(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM zomato_sales),2) AS Percentage
FROM zomato_sales
GROUP BY Has_Table_booking;

-- #Q8.Percentage of Resturants based on "Has_Online_delivery"
SELECT
Has_Online_delivery,
ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM zomato_sales),2) AS Percentage
FROM zomato_sales
GROUP BY Has_Online_delivery;


---- KPI 9 highest rated restaurants
SELECT 
RestaurantName,City,Rating
FROM zomato_sales
ORDER BY Rating DESC
LIMIT 10;

---- KPI 10 total cities covered
SELECT COUNT(DISTINCT City) AS Total_Cities
FROM zomato_sales;

---- KPI 11 total countries covered
SELECT COUNT(DISTINCT Country) AS Total_Countries
FROM zomato_sales;

---- KPI 12 most expensive restaurants
SELECT 
RestaurantName,City,Average_Cost_for_two
FROM zomato_sales
ORDER BY Average_Cost_for_two DESC
LIMIT 10;

---- KPI 13 most popular cuisines
SELECT 
Cuisines,
COUNT(*) AS Restaurant_Count
FROM zomato_sales
GROUP BY Cuisines
ORDER BY Restaurant_Count DESC
LIMIT 10;

---- KPI 14 no.of restaurants delivering now
SELECT COUNT(*) AS Delivering_Now
FROM zomato_sales
WHERE Is_delivering_now = 'Yes';
