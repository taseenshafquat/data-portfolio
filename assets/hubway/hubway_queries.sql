-- Hubway bike-share SQL analysis (SQLite)
-- Tables: trips, stations

-- Q1. What was the duration of the longest trip? What was the average trip duration? What was the smallest trip duration?
SELECT MAX(duration) AS longest_trip,
       AVG(duration) AS average_trip,
       MIN(duration) AS smallest_trip
FROM trips;

-- Q2. How many trips were taken by 'Registered' users?
SELECT COUNT(*) AS registered_trips
FROM trips
WHERE sub_type = 'Registered';

-- Q3. How many trips were taken by male users in comparison to female users, for registered users only?
SELECT gender, COUNT(*) AS total_trips
FROM trips
WHERE sub_type = 'Registered'
GROUP BY gender
ORDER BY total_trips DESC;

-- Q4. Do registered or casual users take longer trips?
SELECT sub_type, AVG(duration) AS avg_duration
FROM trips
GROUP BY sub_type
ORDER BY avg_duration DESC;

-- Q5. Which bike was used for the most trips?
SELECT bike_number, COUNT(*) AS total_trips
FROM trips
GROUP BY bike_number
ORDER BY total_trips DESC
LIMIT 1;

-- Q6. What is the average duration of trips by users over the age of 30?
-- birth_date is a birth year; age = trip year minus birth year
SELECT AVG(duration) AS avg_duration_over_30
FROM trips
WHERE (CAST(strftime('%Y', start_date) AS INTEGER) - birth_date) > 30;

-- Q7. Which stations are most frequently used for round trips?
SELECT s.station AS station_name, COUNT(*) AS round_trips_total
FROM trips t
LEFT JOIN stations s ON t.start_station = s.id
WHERE t.start_station = t.end_station
GROUP BY s.station
ORDER BY round_trips_total DESC
LIMIT 5;

-- Q8. How many trips start and end in different municipalities?
SELECT COUNT(*) AS cross_municipality_trips
FROM trips t
JOIN stations ss ON t.start_station = ss.id
JOIN stations es ON t.end_station = es.id
WHERE ss.municipality <> es.municipality;

-- Q9. How many trips incurred additional fees (lasted longer than 30 minutes)?
SELECT COUNT(*) AS trips_over_30_min
FROM trips
WHERE duration / 60.0 > 30;

-- Q10. Which bike was used for the longest total time? Provide the answer in hours.
SELECT bike_number, SUM(duration) / 3600.0 AS total_hours
FROM trips
GROUP BY bike_number
ORDER BY total_hours DESC
LIMIT 1;

-- Q11. Did registered or casual users take more round trips? A round trip has the same start and end station.
SELECT sub_type, COUNT(*) AS round_trips
FROM trips
WHERE start_station = end_station
GROUP BY sub_type
ORDER BY round_trips DESC;

-- Q12. Which municipality had the most frequent station end?
SELECT s.municipality, COUNT(*) AS total_ending_trips
FROM trips t
JOIN stations s ON t.end_station = s.id
GROUP BY s.municipality
ORDER BY total_ending_trips DESC
LIMIT 1;

-- Q13. Which from and to routes are frequent, by municipality?
SELECT ss.municipality AS from_municipality,
       es.municipality AS to_municipality,
       COUNT(*) AS route_popularity
FROM trips t
LEFT JOIN stations ss ON t.start_station = ss.id
LEFT JOIN stations es ON t.end_station = es.id
GROUP BY ss.municipality, es.municipality
ORDER BY route_popularity DESC
LIMIT 5;

-- Q14. Which age band among registered users has the most rides? Use 10-year bands, with 70 and above as the final band.
SELECT
    CASE
        WHEN (CAST(strftime('%Y', start_date) AS INTEGER) - birth_date) < 20 THEN 'Under 20'
        WHEN (CAST(strftime('%Y', start_date) AS INTEGER) - birth_date) BETWEEN 20 AND 29 THEN '20-29'
        WHEN (CAST(strftime('%Y', start_date) AS INTEGER) - birth_date) BETWEEN 30 AND 39 THEN '30-39'
        WHEN (CAST(strftime('%Y', start_date) AS INTEGER) - birth_date) BETWEEN 40 AND 49 THEN '40-49'
        WHEN (CAST(strftime('%Y', start_date) AS INTEGER) - birth_date) BETWEEN 50 AND 59 THEN '50-59'
        WHEN (CAST(strftime('%Y', start_date) AS INTEGER) - birth_date) BETWEEN 60 AND 69 THEN '60-69'
        ELSE '70 or above'
    END AS age_band,
    COUNT(*) AS ride_count
FROM trips
WHERE sub_type = 'Registered' AND birth_date IS NOT NULL
GROUP BY age_band
ORDER BY ride_count DESC;

-- Q15. What day of the week is most popular for rides, and what hour (24-hour format) is popular on that day?
-- Part A: busiest weekday (0 = Sunday)
SELECT CASE strftime('%w', start_date)
         WHEN '0' THEN 'Sunday' WHEN '1' THEN 'Monday' WHEN '2' THEN 'Tuesday'
         WHEN '3' THEN 'Wednesday' WHEN '4' THEN 'Thursday' WHEN '5' THEN 'Friday'
         ELSE 'Saturday' END AS busiest_day,
       strftime('%w', start_date) AS weekday_num,
       COUNT(*) AS ride_count
FROM trips
GROUP BY weekday_num
ORDER BY ride_count DESC
LIMIT 1;

-- Part B: busiest hour overall
SELECT strftime('%H', start_date) AS overall_peak_hour,
       COUNT(*) AS overall_rides
FROM trips
GROUP BY overall_peak_hour
ORDER BY overall_rides DESC
LIMIT 1;

-- Part C: busiest hour on the busiest weekday (subquery)
SELECT strftime('%w', start_date) AS week_number,
       strftime('%H', start_date) AS peak_hour,
       COUNT(*) AS total_rides
FROM trips
WHERE strftime('%w', start_date) = (
    SELECT strftime('%w', start_date)
    FROM trips
    GROUP BY strftime('%w', start_date)
    ORDER BY COUNT(*) DESC
    LIMIT 1)
GROUP BY week_number, peak_hour
ORDER BY total_rides DESC
LIMIT 1;

