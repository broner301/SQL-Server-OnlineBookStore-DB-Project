/*
Disclaimer:
This project, including the database structure, queries, and procedures, was developed and revised in 2024 
as part of the Basic + Advanced SQL Server Module in the BI Developer Course 
at the Hi-Tech School in Bar Ilan University. The questions and exercises within this project 
were written by Mr. Oded Naftaly, and all solutions and implementations were created by Nadav Broner.

Note:
This project is shared publicly for learning and demonstration purposes. The content, queries, 
and solutions may not reflect best practices for production environments and should be adapted 
accordingly.
*/


--1.1 Create the main DB (adding COLLATE command to enable the DB working with special chars)
CREATE DATABASE OnlineBookStoreDB_New
COLLATE Latin1_General_100_CI_AS_SC_UTF8;

USE OnlineBookStoreDB_New;

--1.2.1 Create table 1: Authors
CREATE TABLE dbo.Authors 
(AuthorID INT IDENTITY (1, 1) CONSTRAINT authors_authorid_pk PRIMARY KEY,
Name VARCHAR(50) CONSTRAINT authors_name_nn NOT NULL,
Email VARCHAR(50) CONSTRAINT authors_email_nn_check CHECK(Email LIKE '%@%') NOT NULL,
Phone VARCHAR(15) CONSTRAINT authors_phone_unique_nn UNIQUE NOT NULL
);

--1.2.2 Crate table 2: Publishers
CREATE TABLE dbo.Publishers
(PublisherID INT IDENTITY (1, 1) CONSTRAINT publishers_pubid_pk PRIMARY KEY,
Name VARCHAR(50) CONSTRAINT publishers_name_nn NOT NULL,
Email VARCHAR(50) CONSTRAINT publishers_email_nn_check CHECK (Email LIKE '%@%') NOT NULL,
Phone VARCHAR(15) CONSTRAINT publishers_phone_unique_nn UNIQUE NOT NULL
);

--1.2.3 Create table 3: Books
CREATE TABLE dbo.Books
(BookID INT IDENTITY (1, 1) CONSTRAINT books_bookid_pk PRIMARY KEY,
Title VARCHAR(100),
AuthorID INT CONSTRAINT AuthorID FOREIGN KEY (AuthorID) REFERENCES dbo.Authors(AuthorID),
PublisherID INT CONSTRAINT PublisherID FOREIGN KEY (PublisherID) REFERENCES dbo.Publishers(PublisherID),
ISBN VARCHAR(17) CONSTRAINT books_isbn_unique_nn UNIQUE NOT NULL,
Price DECIMAL(10,2),
Format VARCHAR(10) CONSTRAINT books_format_check CHECK(Format IN ('Paperback', 'Hardcover', 'E-book')),
Publication_Date DATE NOT NULL
);

--1.2.4 Create table 4: Customers
CREATE TABLE dbo.Customers
(CustomerID INT IDENTITY (1, 1) CONSTRAINT customers_customerid_pk PRIMARY KEY,
FullName VARCHAR(100),
FirstName AS SUBSTRING(FullName, 1, CHARINDEX(' ', FullName) - 1) PERSISTED,
LastName AS SUBSTRING(FullName, CHARINDEX(' ', FullName) + 1, LEN(FullName)) PERSISTED,
Email VARCHAR(255) CONSTRAINT customer_email_nn_check CHECK(Email LIKE '%@%') UNIQUE NOT NULL,
PhoneNumber VARCHAR(20) CONSTRAINT customers_phone_unique_nn UNIQUE NOT NULL,
StreetAddress VARCHAR(255) DEFAULT 'Unknown',
City VARCHAR(50) DEFAULT 'Unknown',
State VARCHAR(50) DEFAULT 'Unknown',
ZipCode VARCHAR(10) DEFAULT 'Unknown'
);

-- 1.2.5 Create table 5: Orders
CREATE TABLE dbo.Orders
(OrderID INT IDENTITY (1, 1) CONSTRAINT orders_orderid_pk PRIMARY KEY,
CustomerID INT CONSTRAINT orders_customerid_fk FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
OrderDate DATE,
TotalAmount DECIMAL(10,2)
);

-- 1.2.6 Create table 6: OrderDetails
CREATE TABLE dbo.OrderDetails
(OrderID INT CONSTRAINT ods_orderid_fk FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
BookID INT CONSTRAINT ods_bookid_fk FOREIGN KEY (BookID) REFERENCES dbo.Books(BookID),
Quantity INT
);

-- 1.2.7 Create table 7: Payments
CREATE TABLE dbo.Payments
(PaymentID INT IDENTITY (1, 1) CONSTRAINT payments_paymentid_pk PRIMARY KEY,
OrderID INT CONSTRAINT  fk_payments_orderid FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID), --this better syntax using foreign key cons.
PaymentDate DATE,
Amount DECIMAL(10,2)
);

-- (Temporal) Schematic ERD for the OnlineBookStoreDB_New DB:
/*
+----------------+   +-----------------+   +--------------------+
|   dbo.Authors  |   |  dbo.Publishers |   |      dbo.Books     |
+----------------+   +-----------------+   +--------------------+
|  AuthorID [PK] |   | PublisherID [PK]|   |    BookID [PK]     |
|     Name       |   |      Name       |   |        Title       |
|     Email      |   |      Email      |   |   AuthorID [FK]    |
|     Phone      |   |      Phone      |   |  PublisherID [FK]  |
+----------------+   +-----------------+   |        ISBN        |
                                           |        Price       |
                                           |       Format       |
                                           |  Publication_Date  |
                                           +--------------------+

+------------------+   +----------------------+   +----------------+
|    dbo.Orders    |   |   dbo.OrderDetails   |   |  dbo.Payments  |
+------------------+   +----------------------+   +----------------+
|    OrderID [PK]  |   |     OrderID [FK][PK] |   | PaymentID [PK] |
|  CustomerID [FK] |   |      BookID [FK][PK] |   |  OrderID [FK]  |
|    OrderDate     |   |      Quantity        |   |  PaymentDate   |
|   TotalAmount    |   +----------------------+   |     Amount     |
+------------------+                              +----------------+
*/

-- 2.1 Insert records into Authors table
INSERT INTO dbo.Authors
(Name, Email, Phone)
VALUES
('J.K. Rowling', 'jkrowling@gmail.com', '555-1234'),
('George Orwell', 'george.orwell@hotmail.com', '555-5678'),
('Harper Lee', 'harper.lee@yahoo.com', '555-4321'),
('Ernest Hemingway', 'ernest.hemingway@gmail.com', '555-8765'),
('F. Scott Fitzgerald', 'fscottfitzgerald@yahoo.com', '555-5432'),
('William Shakespeare', 'william.shakespeare@hotmail.com', '555-1357'), 
('Jane Austen', 'jane.austen@gmail.com', '555-8642'), 
('Mark Twain', 'mark.twain@yahoo.com', '555-2468'), 
('Charles Dickens', 'charles.dickens@hotmail.com', '555-9753'), 
('Virginia Woolf', 'virginia.woolf@gmail.com', '555-3104'), 
('Etgar Kert', 'Edgar.Kert@WallaShops.co.il', '972-9565'),
('J. D. Salinger', 'jd.salinger@gmail.com', '555-4322'),
('J. R. R. Tolkien', 'jrr.tolkien@gmail.com', '555-7843'),
('Herman Melville.', 'her.melville@gmail.com', '555-0201'),
('Oscar Wilde', 'osker.wilde@gmail.com', '555-4591'),
('Bram Stoker', 'b.stoker@gmail.com', '555-1932'),
('Mary Shelley', 'mshelley@gmail.com', '555-0051'),
('Emily Brontë', 'ebronte@gmail.com', '555-5743'),
('Homer', 'homereus.@gmail.com', '555-8097'),
('Miguel de Cervantes', 'mdcervantes@gmail.com', '555-3331'),
('Gabriel García Márquez', 'gabgmarx@gmail.com', '555-1003'),
('Paulo Coelho', 'pauco@gmail.com', '555-1988'),
('Dan Brown', 'dbrown.@gmail.com', '555-6565'),
('Aldous Huxley', 'al.huxley@gmail.com', '555-3004'),
('Umberto Eco', 'ueco@gmail.com', '555-1980'),
('Stephen King', 'richard.bachman@gmail.com', '555-1231'),
('H. G. Wells', '.wellshg@gmail.com', '555-2154'),
('Joseph Conrad', 'jconrad.@gmail.com', '555-7345'),
('Alexandre Dumas', 'dumasa.@gmail.com', '555-1870'),
('Lewis Carroll', 'l.carroll@gmail.com', '555-4001'),
('Arthur Conan Doyle', 'watsonthebest@gmail.com', '555-2109'),
('Victor Hugo', 'vhugo.@gmail.com', '555-1133'),
('Fyodor Dostoevsky', 'f.dostoevsky@gmail.com', '555-4176'),
('Joseph Heller', 'jheller@gmail.com', '555-1986'),
('Suzanne Collins', 'scollins.@gmail.com', '555-2020'),
(' Douglas Adams', 'dadams.@gmail.com', '555-2525'),
('Leo Tolstoy', 'tolstoyl@gmail.com', '555-8645'),
('Charlotte Brontë', 'cbronte@gmail.com', '555-7979');

-- 2.2 Insert records into Publishers table
INSERT INTO dbo.Publishers
(Name, Email, Phone)
VALUES
('Bloomsbury', 'info@bloomsbury.com', '555-2468'), 
('Penguin Random House', 'info@penguinrandomhouse.com', '555-1357'), 
('HarperCollins', 'info@harpercollins.com', '555-8642'), 
('Simon & Schuster', 'info@simonandschuster.com', '555-9753'), 
('Macmillan Publishers', 'info@macmillanpublishers.com', '555-3104'), 
('Oxford University Press', 'info@oup.com', '555-5432'), 
('Random House', 'info@randomhouse.com', '555-1234'), 
('Hachette Livre', 'info@hachette.com', '555-5678'), 
('Pearson Education', 'info@pearson.com', '555-4321'), 
('Scholastic Corporation', 'info@scholastic.com', '555-8765');

-- 2.3 Insert records into Books table
INSERT INTO dbo.Books
(Title, AuthorID, PublisherID, ISBN, Price,Format, Publication_Date)
VALUES
('The Great Gatsby',5,1,'978-1-23456-789-0',12.99,'Paperback','5/1/2018'), 
('To Kill a Mockingbird',3,1,'978-1-23456-790-6',10.99,'Hardcover','2/15/2019'), 
('1984',2,2,'978-1-23456-791-3',8.99,'E-book','8/23/2017'), 
('Animal Farm',2,2,'978-1-23456-792-0',7.99,'Paperback','10/1/2015'), 
('The Catcher in the Rye',12,3,'978-1-23456-793-7',9.99,'Paperback','3/15/2016'), 
('The Hobbit',13,4,'978-1-23456-794-4',14.99,'Hardcover','7/1/2019'), 
('The Lord of the Rings',13,4,'978-1-23456-795-1',29.99,'Hardcover','12/1/2019'), 
('Pride and Prejudice',7,5,'978-1-23456-796-8',6.99,'E-book','6/15/2016'), 
('Sense and Sensibility',7,5,'978-1-23456-797-5',7.99,'Paperback','11/1/2014'), 
('Emma',7,5,'978-1-23456-798-2',8.99,'Hardcover','3/15/2017'), 
('Moby Dick',14,6,'978-1-23456-799-9',12.99,'Paperback','2/1/2015'), 
('The Adventures of Tom Sawyer',8,6,'978-1-23456-800-2',9.99,'Hardcover','8/15/2016'), 
('Adventures of Huckleberry Finn',8,6,'978-1-23456-801-9',8.99,'E-book','11/1/2017'), 
('The Picture of Dorian Gray',15,7,'978-1-23456-802-6',11.99,'Paperback','1/15/2019'), 
('Dracula',16,7,'978-1-23456-803-3',10.99,'Paperback','7/1/2018'), 
('Frankenstein',17,8,'978-1-23456-805-7',8.99,'E-book','5/1/2015'), 
('Heights',5,8,'978-1-23456-806-4',7.99,'Paperback','10/15/2013'), 
('The Odyssey',19,9,'978-1-23456-807-1',13.99,'Hardcover','9/1/2018'), 
('The Iliad',19,9,'978-1-23456-808-8',12.99,'Paperback','4/15/2017'), 
('Don Quixote',20,10,'978-1-23456-809-5',11.99,'E-book','1/1/2016'), 
('One Hundred Years of Solitude',21,10,'978-1-23456-810-1',14.99,'Hardcover','3/1/2019'), 
('The Alchemist',22,2,'978-0-06112-241-5',15.99,'Paperback','4/25/1988'), 
('The Da Vinci Code',23,3,'978-0-30747-427-8',9.99,'Paperback','7/11/1960'), 
('Brave New World',24,7,'978-0-06085-052-4',12.99,'E-book','1/1/1932'), 
('The Name of the Rose',25,8,'978-0-15600-131-1',11.99,'E-book','9/8/1980'), 
('The Shining',26,3,'978-0-30774-365-7',9.99,'Paperback','1/28/1977'), 
('The Stand',26,3,'978-0-30774-368-8',8.99,'E-book','10/3/1978'), 
('Misery',26,3,'978-0-45116-952-5',7.99,'Paperback','6/8/1987'), 
('The War of the Worlds',27,2,'978-1-23456-822-4',13.99,'Hardcover','9/1/2017'), 
('The Time Machine',27,4,'978-1-23456-821-7',9.99,'Paperback','4/15/2016'), 
('Lord Jim',28,4,'978-1-23456-824-8',12.99,'Hardcover','10/15/2020'), 
('The Count of Monte Cristo',29,6,'978-1-23456-816-3',11.99,'E-book','11/1/2018'), 
('Alice in Wonderland',30,6,'978-1-23456-817-0',9.99,'Paperback','8/15/2015'), 
('Through the Looking Glass',30,10,'978-1-23456-818-7',8.99,'E-book','12/1/2016'), 
('The Adventures of Sherlock Holmes',31,9,'978-1-23456-819-4',7.99,'Hardcover','5/15/2019'), 
('The Hound of the Baskervilles',31,4,'978-1-23456-820-0',13.99,'Paperback','10/1/2018'), 
('Heart of Darkness',28,7,'978-1-23456-823-1',7.99,'Paperback','2/15/2014'), 
('Les Misérables',32,7,'978-1-23456-815-6',13.99,'E-book','6/15/2017'), 
('The Brothers Karamazov',33,6,'978-1-23456-814-9',11.99,'E-book','1/1/2018'), 
('Catch-22',34,3,'978-0-68483-339-2',10.99,'E-book','11/10/1961'), 
('The Hunger Games',35,2,'978-0-43902-352-8',8.99,'Hardcover','9/14/2008'), 
('The Hitchhiker’s Guide to the Galaxy',36,4,'978-4-24242-424-2',7.99,'E-book','10/12/1979'), 
('Crime and Punishment',33,1,'978-1-23456-811-8',13.99,'Paperback','5/15/2016'), 
('War and Peace',37,8,'978-1-23456-813-2',12.99,'Paperback','4/15/2017'), 
('Anna Karenina',37,7,'978-1-23456-812-5',12.99,'Hardcover','10/1/2014'), 
('Jane Eyre',38,2,'978-1-23456-806-7',11.99,'Paperback','5/1/2015'),
('Harry Potter and the Philosophers Stone',1,2,'978-1-23434-806-7',11.99,'Paperback','5/1/2015'),
('Harry Potter and the Chamber of Secrets',1,1,'978-1-23435-806-7',11.99,'Paperback','5/1/2016'),
('Harry Potter and the Prisoner of Azkaban',1,1,'978-1-23436-806-7',11.99,'Paperback','5/1/2017'),
('Harry Potter and the Goblet of Fire',1,1,'978-1-23437-806-7',11.99,'Paperback','5/1/2018'),
('Harry Potter and the Order of the Phoenix',1,1,'978-1-23438-806-7',11.99,'Paperback','5/1/2019'),
('Harry Potter and the Half-Blood Prince',1,6,'978-1-23439-806-7',11.99,'Paperback','5/1/2020'),
('Harry Potter and the Deathly Hallows',1,1,'978-1-23440-806-7',11.99,'Paperback','5/1/2021');

-- UPDATE publisherID in specific BookID's.
UPDATE dbo.Books
SET PublisherID = 1
WHERE BookID IN (48, 53);

-- UPDATE AuthorID and book title for book.
UPDATE dbo.Books
SET AuthorID = 18, Title = 'Wuthering Heights'
WHERE BookID = 17;

-- 2.4 Insert records into Customers table
INSERT INTO dbo.Customers
(FullName, Email, PhoneNumber)
VALUES
('John Doe', 'johndoe@gmail.com', '555-1234'), 
('Jane Doe', 'janedoe@gmail.com', '555-5678'), 
('Alice Smith', 'alice.smith@yahoo.com', '555-2468'), 
('Bob Johnson', 'bob.johnson@hotmail.com', '555-3690'), 
('Carol Lee', 'c.lee@gmail.com', '555-7899'), 
('David Brown', 'david.brown@yahoo.com', '555-9012'), 
('Elizabeth Black', 'eliz_black@gmail.com', '555-3456'), 
('Frank White', 'f_white@yahoo.com', '555-7891'), 
('Grace Lee', 'g.lee@hotmail.com', '555-2469'), 
('Henry Ford', 'hford@gmail.com', '555-5679'), 
('Isabella Davis', 'isabella.davis@yahoo.com', '555-1239'), 
('Jackie Chan', 'jchan@hotmail.com', '555-7897'), 
('Kate Smith', 'kate.smith@gmail.com', '555-3691'), 
('Larry Johnson', 'larry.johnson@yahoo.com', '555-1237'), 
('Mary Brown', 'marybrown@hotmail.com', '555-7851'), 
('Nick Black', 'nick_black@gmail.com', '555-6012'), 
('Oliver White', 'oliver_white@yahoo.com', '555-5578'), 
('Peter Lee', 'p.lee@gmail.com', '555-7894'), 
('Quentin Ford', 'quentin.ford@hotmail.com', '555-1231'), 
('Rachel Davis', 'rachel_davis@yahoo.com', '555-7691');

-- 2.5 Insert records into Orders table
INSERT INTO dbo.Orders
(CustomerID, OrderDate, TotalAmount)
VALUES
(1, '2023-04-01', 29.99), 
(2, '2023-04-03', 49.99), 
(3, '2023-04-05', 19.99), 
(4, '2023-04-06', 79.99), 
(5, '2023-04-08', 59.99), 
(6, '2023-04-10', 39.99), 
(7, '2023-04-11', 69.99), 
(8, '2023-04-12', 99.99),
(9, '2023-04-13', 24.99), 
(10, '2023-04-15', 89.99), 
(11, '2023-04-16', 14.99), 
(12, '2023-04-17', 54.99), 
(13, '2023-04-18', 44.99), 
(14, '2023-04-19', 34.99), 
(15, '2023-04-20', 84.99), 
(16, '2023-04-21', 74.99), 
(17, '2023-04-22', 64.99), 
(18, '2023-04-23', 49.99), 
(19, '2023-04-24', 29.99), 
(20, '2023-04-25', 99.99);

-- 2.6 Insert records into OrderDetails table
INSERT INTO dbo.OrderDetails
(OrderID, BookID, Quantity)
VALUES
(1, 3, 2),
(1, 4, 1),
(1, 8, 3),
(1, 9, 1),
(2, 5, 2), 
(2, 6, 1),
(2, 7, 3), 
(3, 8, 1), 
(3, 9, 1),
(4, 10, 2), 
(4, 11, 1),
(4, 12, 1), 
(5, 13, 2),
(5, 14, 1), 
(5, 15, 3), 
(6, 16, 1),
(6, 17, 1), 
(6, 18, 2), 
(7, 19, 1), 
(7, 20, 1),
(7, 21, 2),
(8, 22, 1),
(8, 23, 2), 
(9, 24, 1),
(9, 25, 1), 
(9, 26, 1),
(10, 27, 1),
(10, 28, 2), 
(10, 29, 2),
(11, 30, 1), 
(11, 31, 1),
(12, 32, 2), 
(12, 33, 1),
(12, 34, 1), 
(13, 35, 1), 
(13, 36, 2), 
(13, 37, 2), 
(14, 38, 1), 
(14, 39, 1), 
(14, 40, 3),
(14, 41, 5), 
(14, 42, 3), 
(15, 22, 5), 
(15, 15, 2), 
(15, 18, 3), 
(15, 5, 3),
(17, 23, 2), 
(17, 20, 6), 
(17, 8, 15), 
(17, 17, 7), 
(19, 17, 9), 
(19, 5, 4), 
(19, 3, 5);

-- 3.1 Show top 5 publishers with the biggest amount of books related to them.
SELECT TOP 5 p.PublisherID, 
	p.Name, p.Email, 
	COUNT(DISTINCT b.BookID) AS 'Total Books'
FROM Books AS b
INNER JOIN Publishers AS p
ON b.PublisherID = p.PublisherID
GROUP BY p.PublisherID, p.Name, p.Email
ORDER BY 'Total Books' DESC;

-- 3.2 Display author name, book id and book title for all authors.
SELECT a.Name, 
	b.BookID, 
	b.Title
FROM Authors AS a
INNER JOIN Books AS b
ON a.AuthorID = b.AuthorID;

-- 3.3 Show the top 5 authors with the biggest amount of books.
SELECT  TOP 5 a.Name, 
	COUNT(DISTINCT b.BookID) AS 'Books Amount'
FROM Authors AS a
LEFT JOIN Books AS b
ON a.AuthorID = b.AuthorID
GROUP BY a.Name
ORDER BY 'Books Amount' DESC;

-- 3.4 Show the bottom 1 author with the smallest amount of books. Display Author Name and amount of books using CTE.
WITH CTE1 AS (
	SELECT a.Name, 
	COUNT(DISTINCT b.BookID) AS BooksAmount
	FROM Authors AS a
	LEFT JOIN Books AS b
	ON a.AuthorID = b.AuthorID
	GROUP BY a.Name
)
SELECT Name, BooksAmount
FROM CTE1
WHERE BooksAmount = (SELECT MIN(BooksAmount) FROM CTE1)
ORDER BY BooksAmount;

-- 3.5 Rank (no spaces) the authors by the amount of books ascending order, and display only the name of the authors ranked 4th and 5th . Display his name (Using CTE once again).
WITH CTE2 AS (
	SELECT a.Name, 
	COUNT(DISTINCT b.BookID) AS BooksAmount,
	DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT b.BookID) DESC) AS Rank
	FROM Authors AS a
	LEFT JOIN Books AS b
	ON a.AuthorID = b.AuthorID
	GROUP BY a.Name
)
SELECT Name, Rank
FROM CTE2
WHERE Rank IN (4, 5)
ORDER BY Rank;

-- 3.6 Show 3 top books best sellers. display their Titles on the screen and the amount sold
SELECT TOP 3
	b.BookID,
	b.Title,
	CASE
		WHEN SUM(od.Quantity) IS NULL THEN 0
		ELSE SUM(od.Quantity)
	END AS Sold
FROM Books AS b
LEFT JOIN OrderDetails AS od
ON b.BookID = od.BookID
GROUP BY b.BookID, b.Title
ORDER BY Sold DESC;

-- 3.7 Show the authors with no books. Display their name, email and phone number.
SELECT * FROM Authors
SELECT * FROM Books

SELECT a.Name, a.Email, a.Phone, COUNT(DISTINCT b.BookID) AS BooksAmount
FROM Authors AS a
LEFT JOIN Books AS b
ON a.AuthorID = b.AuthorID
GROUP BY a.Name, a.Email, a.Phone
HAVING COUNT(DISTINCT b.BookID) = 0

-- 3.8 Calculate the total amount for each order using orderdetails and compare it to the total amount in Orders. Display Orders table and the calculated column named TotalAmount_nw.
SELECT od.OrderID, 
	o.TotalAmount,
	SUM(b.Price * od.Quantity) AS TotalAmount_nw,
	SUM(b.Price * od.Quantity) - o.TotalAmount AS BillDifference 
FROM OrderDetails AS od
INNER JOIN Books AS b
ON od.BookID = b.BookID
INNER JOIN Orders AS o
ON od.OrderID = o.OrderID
GROUP BY od.OrderID, o.TotalAmount;

-- 3.9 Add to previous query another calculated colum that shows 1 if the total amounts are equal or 0 if they are not. Call the new column [Valid_Ind].
SELECT od.OrderID, 
	o.TotalAmount,
	SUM(b.Price * od.Quantity) AS TotalAmount_nw,
	SUM(b.Price * od.Quantity) - o.TotalAmount AS BillDifference,
	CASE 
		WHEN SUM(b.Price * od.Quantity) = o.TotalAmount THEN 1
		ELSE 0
	END AS Valid_Ind
FROM OrderDetails AS od
INNER JOIN Books AS b
ON od.BookID = b.BookID
INNER JOIN Orders AS o
ON od.OrderID = o.OrderID
GROUP BY od.OrderID, o.TotalAmount;

-- 3.10 Show all orders placed by the biggest customer (most expensive orders by him based on a valid total amount)
SELECT o1.OrderID
FROM Orders AS o1
INNER JOIN (SELECT TOP 1 CustomerID, SUM(TotalAmount) AS CustomerPaid
			FROM Orders
			GROUP BY CustomerID
			ORDER BY CustomerPaid DESC) AS o2
ON o1.CustomerID = o2.CustomerID;

-- Insert a new record to dbo.Orders to validate 3.10
INSERT INTO dbo.Orders
VALUES 
(8, '2023-04-28', 11.99)

-- Insert new payments to Payments table
INSERT INTO Payments
VALUES (1, '2023-04-23', 111.93),
	(2, '2023-04-24', 98.45),
	(3, '2023-04-24', 15.50),
	(4, '2023-04-25', 37.04),
	(5, '2023-04-27', 35.12),
	(6, '2023-04-28', 51.23),
	(7, '2023-04-29', 34.88),
	(8, '2023-04-29', 55.10),
	(9, '2023-04-29', 28.95),
	(10, '2023-04-30', 51.43),
	(11, '2023-05-01', 19.97),
	(12, '2023-05-02', 44.20),
	(13, '2023-05-03', 23.15),
	(14, '2023-05-03', 101.65),
	(15, '2023-05-04', 167.34),
	(17, '2023-05-04', 154.22),
	(18, '2023-05-04', 11.54),
	(19, '2023-05-05', 158.00),
	(16, '2023-06-23', 31.67)

-- 3.11 Show the name and email of customers who ordered the best seller book and the name of the book.
SELECT c.FirstName, c.LastName, o.OrderID, c.Email, od.Quantity, b.Title
FROM Customers AS c
INNER JOIN Orders AS o
ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails AS od
ON o.OrderID = od.OrderID
INNER JOIN Books AS b
ON od.BookID = b.BookID
WHERE b.BookID IN (SELECT TOP 1 BookID
					FROM OrderDetails
					GROUP BY BookID
					ORDER BY SUM(Quantity) DESC)

-- 3.12 Show the order details of the oldest order that have not been paid yet in full, with the number of month not paid.
SELECT TOP 1 o.OrderID, 
	o.OrderDate, 
	p.PaymentDate , 
	o.TotalAmount - p.Amount AS Balance,
	DATEDIFF(MONTH, o.OrderDate, GETDATE()) AS MonthsOfDelay
FROM Orders AS o
LEFT JOIN Payments AS p
ON o.OrderID = p.OrderID
WHERE o.TotalAmount - p.Amount > 0
ORDER BY OrderDate;

-- 4.1 Create a table Orders_org that is a duplicate of Orders
CREATE TABLE dbo.Orders_Org
(OrderID INT CONSTRAINT ordersorg_orderid_pk PRIMARY KEY,
CustomerID INT CONSTRAINT ordersorg_customerid_fk FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
OrderDate DATE,
TotalAmount DECIMAL(10,2)
);

INSERT INTO dbo.Orders_Org
(OrderID,CustomerID, OrderDate, TotalAmount)
SELECT OrderID,CustomerID, OrderDate, TotalAmount
FROM Orders;

SELECT * FROM Orders_Org;

TRUNCATE TABLE Orders_Org;

-- 4.2 Write a Select statement that checks if the total amount column in Order table is correct, and show a result of all the orders that have an error.
SELECT o.orderID, 
	o.CustomerID,
	o.OrderDate,
	o.TotalAmount AS Original_Total_Amt,
	SUM(b.Price * od.Quantity) AS Calculated_Total_Amt,
	CASE 
		WHEN o.TotalAmount = SUM(b.Price * od.Quantity) THEN 1
		WHEN o.TotalAmount <> SUM(b.Price * od.Quantity) THEN 0
		ELSE 2
	END AS Valid_Ind
FROM Orders AS o
LEFT JOIN OrderDetails AS od
ON o.OrderID = od.OrderID
LEFT JOIN Books AS b
ON od.BookID = b.BookID
GROUP BY o.orderID, o.CustomerID, o.OrderDate, o.TotalAmount;

-- 4.3 Write an Update statement that will update the column Total_amount in table Orders, that will be the sum of the price of the books in the order multiply by the amount of books (from order details).
UPDATE o
SET o.TotalAmount = o1.Calculated_Total_Amt
FROM dbo.Orders AS o
INNER JOIN (SELECT o2.orderID, 
			SUM(b.Price * od.Quantity) AS Calculated_Total_Amt
			FROM Orders AS o2
			LEFT JOIN OrderDetails AS od
			ON o2.OrderID = od.OrderID
			INNER JOIN Books AS b
			ON od.BookID = b.BookID
			GROUP BY o2.orderID) AS o1
ON o.OrderID = o1.OrderID;

-- 4.4 Write a statement that shows the orders that do not have any details in order details.
SELECT *
FROM Orders
WHERE OrderID NOT IN (SELECT OrderID FROM OrderDetails GROUP BY OrderID);

-- 4.5 Delete the orders with no orderDetails from orders (also delete from Payments due to some records attached to it as a foreign key).
DELETE FROM Payments
WHERE OrderID NOT IN (SELECT OrderID FROM OrderDetails);

DELETE FROM Orders
WHERE OrderID NOT IN (SELECT OrderID FROM OrderDetails);

-- 4.6 Display all the orders that havn’t been payed for in full.
SELECT o.OrderID,
		o.CustomerID,
		o.OrderDate,
		o.TotalAmount,
		SUM(p.Amount) AS TotalPaid,
		(o.TotalAmount - SUM(p.Amount)) AS Diff
FROM Orders AS o
INNER JOIN Payments AS p
ON o.OrderID = p.OrderID
GROUP BY o.OrderID, o.CustomerID, o.OrderDate, o.TotalAmount
HAVING o.TotalAmount - SUM(p.Amount) > 0;

--5.1 Write a Function Called FN_OpenOrders(). The Function will return a result set (table) of all the open orders that have not been paid in full
CREATE FUNCTION FN_OpenOrders()
RETURNS TABLE
AS
RETURN (
SELECT o.OrderID,
		o.CustomerID,
		o.OrderDate,
		o.TotalAmount,
		SUM(p.Amount) AS TotalPaid,
		(o.TotalAmount - SUM(p.Amount)) AS Diff
FROM Orders AS o
INNER JOIN Payments AS p
ON o.OrderID = p.OrderID
GROUP BY o.OrderID, o.CustomerID, o.OrderDate, o.TotalAmount
HAVING (o.TotalAmount - SUM(p.Amount)) > 0
);

SELECT * 
FROM FN_OpenOrders()

-- 5.2 Write a store procedure called SP_PayOrder(P_orderid int,P_amt int). The Store Procedure receives an orderID and an amount to be paid. The result of the function will be a massage on the screen.
CREATE PROCEDURE SP_PayOrder 
@P_orderid INT,
@P_amt DECIMAL (10,2)
AS
BEGIN
    DECLARE @To_Pay DECIMAL(10,2) = 0;
    DECLARE @Paid DECIMAL(10,2) = 0;
    DECLARE @Balance DECIMAL(10,2) = 0;

    -- Calculate payment details
    SELECT @To_Pay = o.TotalAmount,
           @Paid = ISNULL(SUM(p.Amount), 0), --Ensures that if no payments are recorded (SUM(p.Amount) is NULL), it substitutes 0 to prevent calculation errors.
           @Balance = o.TotalAmount - ISNULL(SUM(p.Amount), 0)
    FROM Orders AS o
    LEFT JOIN Payments AS p
    ON o.OrderID = p.OrderID
    WHERE o.OrderID = @P_orderid
    GROUP BY o.OrderID, o.TotalAmount;

    -- Check if the order exists.
    IF @To_Pay IS NULL
    BEGIN
        PRINT 'Order ID ' + CAST(@P_orderid AS VARCHAR) + ' does not exist.';
        RETURN;
    END;

    -- Check if the order is already fully paid.
    IF @Balance <= 0
    BEGIN
        PRINT 'Order ' + CAST(@P_orderid AS NVARCHAR(10)) + ' has already been fully paid.';
        RETURN;
    END;

    -- Insert the payment.
    INSERT INTO dbo.Payments (OrderID, PaymentDate, Amount)
    VALUES (@P_orderid, GETDATE(), @P_amt);

    -- Recalculate the balance after the payment. This approach more safer than using (@Balance - @P_amt) within the conditions.
    SET @Balance = @Balance - @P_amt;

    -- Determine payment status.
    IF @Balance > 0
    BEGIN
        PRINT 'Order ' + CAST(@P_orderid AS NVARCHAR(10)) + 
              ' was partially paid. Remaining balance: ' + CAST(@Balance AS NVARCHAR(10)) + '.';
    END
    ELSE IF @Balance = 0
    BEGIN
        PRINT 'Order ' + CAST(@P_orderid AS NVARCHAR(10)) + 
              ' was paid successfully and is now fully settled.';
    END
    ELSE -- If overpayment occurs.
    BEGIN
        PRINT 'Order ' + CAST(@P_orderid AS NVARCHAR(10)) + 
              ' was paid successfully. Overpayment: ' + CAST((@Balance * -1) AS NVARCHAR(10)) + '.';
    END;
END;

-- 5.3 Create a suitable INDEX to improve the query execution of books title, price and publication date.
CREATE NONCLUSTERED INDEX ncix_ttl_price_date ON
dbo.Books(Title) INCLUDE (Price, Publication_Date)

-- 5.4 Create a store procedure named SP_CustomerOrders that for each customer shows his orders, all her details, and in the end the total amount spent by this customer in the store.
CREATE PROCEDURE SP_CustomerOrders
AS
BEGIN
	DECLARE @custid INT;
	DECLARE @fullname NVARCHAR(50);
	DECLARE @orderid INT;
	DECLARE @ordate DATE;
	DECLARE @totaltopay DECIMAL(10, 2);
	DECLARE @bookid INT;
	DECLARE @btitle NVARCHAR(100);
	DECLARE @bookamnt DECIMAL(10, 2);

	DECLARE customer_cursor CURSOR
	FOR (SELECT c.CustomerID, c.FullName FROM Customers AS c)
	OPEN customer_cursor
	FETCH NEXT FROM customer_cursor INTO @custid, @fullname
	WHILE @@FETCH_STATUS = 0
		BEGIN
			PRINT 'CustomerID: ' + CAST(@custid AS NVARCHAR(20)) +', Name: ' + @fullname

			DECLARE order_cursor CURSOR
			FOR (SELECT o.OrderID, o.OrderDate, o.TotalAmount FROM Orders AS o WHERE o.CustomerID = @custid)
			OPEN order_cursor
			FETCH NEXT FROM order_cursor INTO @orderid, @ordate, @totaltopay
			WHILE @@FETCH_STATUS = 0
				BEGIN
					PRINT 'OrderID: ' + CAST(@orderid AS NVARCHAR(20)) +', Date: ' + CAST(@ordate AS NVARCHAR(20)) + ', Total: ' + CAST(@totaltopay AS NVARCHAR(20))
					
					DECLARE books_cursor CURSOR
					FOR (SELECT b.BookID, b.Title, b.Price * od.Quantity FROM Books AS b INNER JOIN OrderDetails AS od ON b.BookID = od.BookID WHERE od.OrderID = @orderid)
					OPEN books_cursor
					FETCH NEXT FROM books_cursor INTO @bookid, @btitle, @bookamnt
					WHILE @@FETCH_STATUS = 0
						BEGIN
							PRINT 'BookIID: ' + CAST(@bookid AS NVARCHAR(20)) + ', Title: ' + @btitle + ', total: ' + CAST(@bookamnt AS NVARCHAR(20))
							FETCH NEXT FROM books_cursor INTO @bookid, @btitle, @bookamnt
						END
						CLOSE books_cursor 
						DEALLOCATE books_cursor
					PRINT 'Total Spent: ' + CAST(@totaltopay AS NVARCHAR(20))
					FETCH NEXT FROM order_cursor INTO @orderid, @ordate, @totaltopay
				END
				CLOSE order_cursor 
				DEALLOCATE order_cursor
				FETCH NEXT FROM customer_cursor INTO @custid, @fullname
		END
		CLOSE customer_cursor 
		DEALLOCATE customer_cursor
END

EXEC SP_CustomerOrders;

-- 6. Drop the DataBase.
DROP DATABASE OnlineBookStoreDB_New;