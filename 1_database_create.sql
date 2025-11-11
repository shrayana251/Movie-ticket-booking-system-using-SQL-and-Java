-- Drop and recreate the database
DROP DATABASE IF EXISTS movies;
CREATE DATABASE movies;
USE movies;

-- Web_user table
CREATE TABLE Web_user(
    Web_User_ID VARCHAR(5) PRIMARY KEY,
    First_Name VARCHAR(15),
    Last_Name VARCHAR(20),
    Email_ID VARCHAR(30),
    Age INT,
    Phone_Number VARCHAR(10) NOT NULL
);

-- Theatre table
CREATE TABLE Theatre(
    Theatre_ID VARCHAR(5) PRIMARY KEY,
    Name_of_Theatre VARCHAR(30) NOT NULL,
    No_of_Screens INT,
    Area VARCHAR(30)
);

-- Screen table
CREATE TABLE Screen(
    Screen_ID VARCHAR(5) PRIMARY KEY,
    No_of_Seats_Gold INT NOT NULL,
    No_of_Seats_Silver INT NOT NULL,
    Theatre_ID VARCHAR(5),
    FOREIGN KEY (Theatre_ID) REFERENCES Theatre(Theatre_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Movie table
CREATE TABLE Movie(
    Movie_ID VARCHAR(5) PRIMARY KEY,
    Name VARCHAR(30) NOT NULL,
    Language VARCHAR(10),
    Genre VARCHAR(20),
    Target_Audience VARCHAR(5)
);

-- Movie_Show table (renamed from Show)
CREATE TABLE Movie_Show(
    Show_ID VARCHAR(10) PRIMARY KEY,
    Show_Time TIME NOT NULL,
    Show_Date DATE NOT NULL,
    Seats_Remaining_Gold INT NOT NULL,
    Seats_Remaining_Silver INT NOT NULL,
    Class_Cost_Gold INT NOT NULL,
    Class_Cost_Silver INT NOT NULL,
    Screen_ID VARCHAR(5) NOT NULL,
    Movie_ID VARCHAR(5) NOT NULL,
    FOREIGN KEY (Screen_ID) REFERENCES Screen(Screen_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Movie_ID) REFERENCES Movie(Movie_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Booking table
CREATE TABLE Booking(
    Booking_ID VARCHAR(10) PRIMARY KEY,
    No_of_Tickets INT NOT NULL,
    Total_Cost INT NOT NULL,
    Card_Number VARCHAR(19),
    Name_on_card VARCHAR(21),
    User_ID VARCHAR(5),
    Show_ID VARCHAR(10),
    FOREIGN KEY (User_ID) REFERENCES Web_user(Web_User_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Show_ID) REFERENCES Movie_Show(Show_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Ticket table
CREATE TABLE Ticket(
    Ticket_ID VARCHAR(20) PRIMARY KEY,
    Booking_ID VARCHAR(10),
    Class VARCHAR(3) NOT NULL,
    Price INT NOT NULL,
    FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID)
        ON DELETE CASCADE
);

-------------------------------
-- Trigger to reduce seats when ticket is booked
DELIMITER $$

CREATE TRIGGER Seats_Reduce
BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE gold_remaining INT;
    DECLARE silver_remaining INT;

    SELECT Seats_Remaining_Gold, Seats_Remaining_Silver
    INTO gold_remaining, silver_remaining
    FROM Movie_Show
    WHERE Show_ID = (SELECT Show_ID FROM Booking WHERE Booking_ID = NEW.Booking_ID);

    IF NEW.Class = 'GLD' THEN
        IF gold_remaining <= 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No More GOLD Seats Available. Try a different Class';
        ELSE
            UPDATE Movie_Show
            SET Seats_Remaining_Gold = Seats_Remaining_Gold - 1
            WHERE Show_ID = (SELECT Show_ID FROM Booking WHERE Booking_ID = NEW.Booking_ID);
        END IF;
    ELSE
        IF silver_remaining <= 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No More SILVER Seats Available. Try a different Class';
        ELSE
            UPDATE Movie_Show
            SET Seats_Remaining_Silver = Seats_Remaining_Silver - 1
            WHERE Show_ID = (SELECT Show_ID FROM Booking WHERE Booking_ID = NEW.Booking_ID);
        END IF;
    END IF;
END $$

DELIMITER ;

-------------------------------
-- Trigger to restore seats if a booking is deleted
DELIMITER $$

CREATE TRIGGER Booking_Delete
BEFORE DELETE ON Booking
FOR EACH ROW
BEGIN
    DECLARE gold_count INT;
    DECLARE silver_count INT;

    SELECT COUNT(*) INTO gold_count FROM Ticket WHERE Booking_ID = OLD.Booking_ID AND Class = 'GLD';
    SELECT COUNT(*) INTO silver_count FROM Ticket WHERE Booking_ID = OLD.Booking_ID AND Class = 'SLV';

    UPDATE Movie_Show
    SET Seats_Remaining_Gold = Seats_Remaining_Gold + gold_count,
        Seats_Remaining_Silver = Seats_Remaining_Silver + silver_count
    WHERE Show_ID = OLD.Show_ID;
END $$

DELIMITER ;

-------------------------------
-- Trigger to check total seats before booking
DELIMITER $$

CREATE TRIGGER House_Full
BEFORE INSERT ON Booking
FOR EACH ROW
BEGIN
    DECLARE gold_remaining INT;
    DECLARE silver_remaining INT;
    DECLARE msg VARCHAR(255);

    SELECT Seats_Remaining_Gold, Seats_Remaining_Silver
    INTO gold_remaining, silver_remaining
    FROM Movie_Show
    WHERE Show_ID = NEW.Show_ID;

    IF NEW.No_of_Tickets > gold_remaining + silver_remaining THEN
        SET msg = CONCAT(NEW.No_of_Tickets, ' seats not available. BOOKING FAILED.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = msg;
    END IF;
END $$

DELIMITER ;
