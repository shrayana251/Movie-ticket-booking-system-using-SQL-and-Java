-- Drop and recreate database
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
    Movie_Name VARCHAR(30) NOT NULL,
    Language VARCHAR(10),
    Genre VARCHAR(20),
    Target_Audience VARCHAR(5)
);

-- Show table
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
    Name_on_Card VARCHAR(21),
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
