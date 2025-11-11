-- 1. Number of screens in INOX Movies
USE movies;
SELECT No_of_Screens 
FROM Theatre 
WHERE Name_of_Theatre = 'INOX Movies';

-- 2. All the 9:00 AM shows playing on 4th April 2018
SELECT DISTINCT Movie.Movie_Name 
FROM Movie_Show
JOIN Movie ON Movie_Show.Movie_id = Movie.Movie_id
WHERE Movie_Show.Show_time = '09:00:00' 
AND Movie_Show.Show_Date = '2018-04-04';

-- 3. Show timings for the movie 'Hichki'
SELECT DISTINCT Movie_Show.Show_time, Movie_Show.Show_Date
FROM Movie_Show
JOIN Movie ON Movie_Show.Movie_id = Movie.Movie_id
WHERE Movie.Movie_Name = 'Hichki';

-- 4. Total seats in PVR Cinemas per screen
SELECT Screen.Screen_id, 
       Screen.No_of_seats_gold, 
       Screen.No_of_seats_silver, 
       (Screen.No_of_seats_gold + Screen.No_of_seats_silver) AS Total_Seats
FROM Screen
JOIN Theatre ON Screen.Theatre_id = Theatre.Theatre_id
WHERE Theatre.Name_of_Theatre = 'PVR Cinemas';

-- 5. All English movies
SELECT Movie_Name 
FROM Movie 
WHERE Language = 'English';
