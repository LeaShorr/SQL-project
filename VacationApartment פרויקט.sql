
--------------יצירת DATABASE----------------------
CREATE DATABASE VacationApartmentDB
USE VacationApartmentDB

--------------יצירת טבלאות------------------------
CREATE TABLE Lessors
(
     LesdId SMALLINT  PRIMARY KEY IDENTITY(1, 1) ,
	 LesFirstName VARCHAR(10),
	 LesLastName VARCHAR(10),
	 LesPhone  VARCHAR(10),
	 LesFax VARCHAR(10),
)
GO

CREATE TABLE City
(
     CityId SMALLINT  PRIMARY KEY IDENTITY(100, 1) ,
	 CityName VARCHAR(10) NOT NULL,
	 )
GO

CREATE TABLE Apartments
(
         ApartId SMALLINT  PRIMARY KEY IDENTITY(50, 2),
         CityId SMALLINT REFERENCES City,
		 LesId SMALLINT REFERENCES Lessors NOT NULL,
		 Street VARCHAR(10),
		 ApartmentNum SMALLINT,
		 Rooms TINYINT,
		 Beds TINYINT,
		 AC VARCHAR(2) DEFAULT 'כן' ,
		 PricePerDay SMALLINT,
		 SimApartNum SMALLINT REFERENCES Apartments,
)
GO

CREATE TABLE Renters
(
    RentId SMALLINT  PRIMARY KEY IDENTITY(10, 2),
	RentFirstName VARCHAR(10),
	RentLastName VARCHAR(10),
	RentPhone  VARCHAR(10) CHECK(LEN(RentPhone)=10 OR LEN(RentPhone)=9),
	People TINYINT,
)
GO

CREATE TABLE Orders
(
         OrderNum SMALLINT  PRIMARY KEY IDENTITY(1, 1) ,
         ApartId SMALLINT REFERENCES Apartments, 
		 RentId SMALLINT  REFERENCES Renters,
		 StartDate DATE NOT NULL,
		 EndDate  DATE NOT NULL,
)
GO
-----------הכנת פרוצדורות להכנסת נתונים----------

--Lessors--------
CREATE PROCEDURE pLessors (@LesdId SMALLINT,@LesFirstName VARCHAR(10),@LesLastName VARCHAR(10),@LesPhone VARCHAR(10),@LesFax VARCHAR(10))
 AS
	INSERT INTO Lessors
	VALUES (@LesFirstName,@LesLastName,@LesPhone,@LesFax)
 GO
 ---City-----------
 CREATE PROCEDURE pCity(@CityId SMALLINT,@CityName VARCHAR(10))
 AS
	INSERT INTO City
	VALUES (@CityName)
 GO
 ---Apartments------------
 CREATE PROCEDURE pApartments(@ApartId SMALLINT,@CityId SMALLINT,@LesId SMALLINT,@Street VARCHAR(10),@ApartmentNum SMALLINT,@Rooms TINYINT,
 @Beds TINYINT,@AC VARCHAR(2),@PricePerDay SMALLINT,@SimApartNum SMALLINT)
 AS
	INSERT INTO Apartments
	VALUES (@CityId,@LesId,@Street,@ApartmentNum,@Rooms,@Beds,@AC,@PricePerDay,@SimApartNum)
 GO

 -----Renters------
 CREATE PROCEDURE pRenters(@RentId SMALLINT,@RentFirstName VARCHAR(10),@RentLastName VARCHAR(10),@RentPhone VARCHAR(10),@People TINYINT)
 AS
	INSERT INTO Renters
	VALUES (@RentFirstName,@RentLastName,@RentPhone,@People)
 GO
------Orders----
CREATE PROCEDURE porders(@OrderNum SMALLINT, @ApartId SMALLINT, @RentID SMALLINT, @StartDate DATE, @EndDate DATE)
AS
	INSERT INTO Orders
	VALUES (@ApartId, @RentID, @StartDate, @EndDate)
GO

---------------------------הכנסת נתונים---------------------------------
--1. leseors table

EXEC pLessors 1, 'יוסי', 'רוזנבאום', 0534153740, 025386733
EXEC pLessors 2, 'אהרון', 'דויטש', 0548544962, null
EXEC pLessors 3, 'שמעון', 'פראנד', 0527677363, null
EXEC pLessors 4, 'יחיאל', 'לוי', 0504172603, 025807846
EXEC pLessors 5, 'חיים', 'כהן', 0533187838, null

--2. city table

EXEC pcity 100, 'מירון'
EXEC pcity 101, 'אור הגנוז'
EXEC pcity 102, 'יסודות'
EXEC pcity 103, 'טבריה'
EXEC pcity 104, 'בר יוחאי'

--3. apartments table

EXEC papartments 50, 100, 1, 'שזיפרון', 3310, 9, 27, 'כן', 4500, null
EXEC papartments 52, 103, 5, 'דוד המלך', 1254, 4, 15, 'כן', 3000, null 
EXEC papartments 54, 100, 4, 'שזיפרון', 3549, 8, 24, 'כן', 3900, null
EXEC papartments 56, 104, 2, 'אור יהודה', 2987, 3, 8, 'כן', 2800, null
EXEC papartments 58, 102, 3, 'אברבנאל', 2458, 5, 18, 'לא', 3400, null
EXEC papartments 60, 101, 1, 'אור הגנוז', 3519, 8, 23, 'כן', 4200, null
EXEC papartments 62, 103, 3, 'בר יוחאי', 4581, 4, 12, 'כן', 3700, null

--------------SimApartNum עדכון--------------

UPDATE Apartments
SET SimApartNum = 54
WHERE ApartId = 50

UPDATE Apartments
SET SimApartNum = 62
WHERE ApartId = 52

UPDATE Apartments
SET SimApartNum = 50
WHERE ApartId = 54

UPDATE Apartments
SET SimApartNum = 58
WHERE ApartId = 60

--4. Renters table 
EXEC Prenters 10, 'ישראל', 'כהן', 0548544967, 13
EXEC Prenters 12, 'דוד', 'פזנר', 0548572079, 6 
EXEC Prenters 14, 'לוי', 'לוי', 0583207847, 9 
EXEC Prenters 16, 'עזרא', 'ורדי', 0533186733, 15 
EXEC Prenters 18, 'זליג', 'ישראל', 0527698512, 7 

--5. Orderd table

EXEC Porders 1, 52, 10, '2024-10-05', '2024-10-09'
EXEC Porders 2, 60, 16, '2019-08-15', '2019-08-22'
EXEC Porders 3, 58, 12, '2022-04-06', '2022-04-08'
EXEC Porders 4, 54, 14, '2020-03-29', '2020-04-04'
EXEC Porders 5, 60, 18, '2023-09-04', '2023-09-07'
EXEC Porders 6, 56, 16, '2024-02-28', '2024-03-04'


----------------------VIEW------------------------------------
----------הצגת הסטטוס של הדירה--------------

CREATE VIEW AvailableApartments 
AS
	SELECT a.*, o.StartDate, o.EndDate,
		CASE
			WHEN GETDATE() NOT BETWEEN StartDate AND EndDate THEN 'פנוי'
			ELSE 'תפוס'
		END ApartStatus
	FROM Orders o JOIN Apartments a
	ON a.ApartId = o.ApartId
GO

------------------קריאה ל VIEW-------
SELECT * FROM AvailableApartments 

------אם יש לשוכר יותר משתי הזמנות הוא זכאי לקבל הנחה מההזמנה השלישית ואילך--------

CREATE VIEW Discount
AS
SELECT *,
	CASE 
		WHEN NumOfOrders>2 THEN 'הינך זכאי לקבל הנחה'
		ELSE 'אינך זכאי להנחה'
	END 'מקבל הנחה??'
FROM 
	(SELECT RentID, ROW_NUMBER() OVER(PARTITION BY RentID ORDER BY StartDate) AS NumOfOrders 
	FROM Orders) AS OrderCount 
GO	
------------------קריאה ל VIEW-------
SELECT * FROM Discount

-------הצגת הדירות שיש להם דירה נוספת באותה עיר--------------
CREATE VIEW MoreThenOne 
AS
	SELECT a1.*,a2.ApartmentNum AS 'עוד דירה בעיר זו'
	FROM Apartments AS a1 JOIN Apartments AS a2
	ON a1.CityID=a2.CityID  AND a1.ApartId!=A2.ApartId
GO
------------------קריאה ל VIEW-------
SELECT * FROM MoreThenOne

------------------פרוצדורת עדכון---------------------
---------של הדירה ID עדכון מחיר לדירה לפי ה-------------

CREATE PROCEDURE NewPrice (@Nprice money, @Aid smallint)
AS
	UPDATE Apartments
	SET PricePerDay = @Nprice
	WHERE ApartId = @Aid
GO
-------------הפעלת הפרוצדורה------------

--EXEC NewPrice 3250,52
--GO

-----------------פונקציה סקלרית---------------------------
--------כמה דירות יש בעיר מסויימת-------------
CREATE FUNCTION	AmountOfApa(@city varchar(10))
RETURNS TINYINT
AS
	BEGIN
		DECLARE @amount TINYINT
		
		SELECT @amount = COUNT(*)
		FROM Apartments a JOIN City c
		ON a.CityId = c.CityId
		WHERE c.CityName = @City
		
		RETURN @amount
	END
	GO
-------------הפעלת הפונקציה-----------

--PRINT dbo.AmountOfApa(101)

--------------------פונקצית טבלה-------------------
--------הצגת הדירה הכי זולה בעיר המבוקשת--------------

CREATE FUNCTION Minimum(@city smallint)
RETURNS TABLE
AS
	RETURN
	(SELECT *  
	FROM Apartments
	WHERE CityID = @city AND priceperday = (SELECT MIN(PricePerDay)
											FROM Apartments
											GROUP BY CityId))
GO									
------------הפעלת הפונקציה-----------

--SELECT * FROM Minimum(102)

---------------------טריגר------------------------
-------אם מעדכן ילדים וזה יותר ממספר המיטות לא יתאפשר העידכון--------------

CREATE TRIGGER CheckAvailable ON Renters
FOR UPDATE
AS
	BEGIN
		IF UPDATE (People)
		BEGIN 
			DECLARE @beds tinyint
			DECLARE @People tinyint
			SELECT @beds = a.Beds FROM deleted d JOIN Apartments a ON d.People = a.Beds
			SELECT @People = People FROM inserted
			IF @People > @beds
				BEGIN
					PRINT 'אי אפשר לבצע הזמנה! אין מספיק מיטות'
					ROLLBACK
				END
			ELSE
				PRINT 'ההזמנה בוצעה בהצלחה'
		END
END
GO
	

