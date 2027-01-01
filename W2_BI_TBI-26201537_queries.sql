-- Query 1: List customers from Germany
SELECT FirstName, LastName, City, Email
FROM Customer
WHERE Country = 'Germany';

-- Query 2: Tracks over 5 minutes priced 0.99 or more
SELECT TrackId, Name, Milliseconds, UnitPrice
FROM Track
WHERE Milliseconds > 300000 AND UnitPrice >= 0.99;

-- Query 3: Top 10 longest tracks (ORDER BY)
SELECT TrackId, Name, Milliseconds
FROM Track
ORDER BY Milliseconds DESC
LIMIT 10;

-- Query 4: Track count and average length by media type
SELECT MediaTypeId,
       COUNT(*) AS total_tracks,
       AVG(Milliseconds) AS avg_duration_ms
FROM Track
GROUP BY MediaTypeId;

-- Query 5: Total revenue by billing country
SELECT BillingCountry,
       SUM(Total) AS total_revenue
FROM Invoice
GROUP BY BillingCountry;

-- Query 6: Countries with revenue over 100 (HAVING)
SELECT BillingCountry,
       COUNT(InvoiceId) AS invoice_count,
       SUM(Total) AS total_revenue
FROM Invoice
GROUP BY BillingCountry
HAVING SUM(Total) > 100
ORDER BY total_revenue DESC;

-- Query 7: Invoices with customer name and country (INNER JOIN)
SELECT i.InvoiceId,
       i.InvoiceDate,
       c.FirstName || ' ' || c.LastName AS customer_name,
       c.Country,
       i.Total
FROM Invoice i
INNER JOIN Customer c ON i.CustomerId = c.CustomerId;

-- Query 8: Tracks with album and genre (INNER JOIN)
SELECT t.Name AS track_name,
       a.Title AS album_title,
       g.Name AS genre_name
FROM Track t
INNER JOIN Album a ON t.AlbumId = a.AlbumId
INNER JOIN Genre g ON t.GenreId = g.GenreId;

-- Query 9: Invoice count for every customer (LEFT JOIN)
SELECT c.CustomerId,
       c.FirstName || ' ' || c.LastName AS customer_name,
       COUNT(i.InvoiceId) AS invoices_count
FROM Customer c
LEFT JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId, customer_name;

-- Query 10: Tracks priced above the average (subquery)
SELECT TrackId, Name, UnitPrice
FROM Track
WHERE UnitPrice > (
    SELECT AVG(UnitPrice)
    FROM Track
);

-- =====================================================
-- SQL Murder Mystery Investigation
-- Run on the Murder Mystery database, not Chinook
-- =====================================================

-- Step 1: View the tables in the database
SELECT name
FROM sqlite_master
WHERE type = 'table';

-- Step 2: Read the crime scene report
SELECT *
FROM crime_scene_report
WHERE type = 'murder'
  AND city = 'SQL City'
  AND date = 20180115;

-- Step 3: Find witness 1 (last house on Northwestern Dr)
SELECT *
FROM person
WHERE address_street_name = 'Northwestern Dr'
ORDER BY address_number DESC
LIMIT 1;

-- Step 4: Find witness 2 (Annabel on Franklin Ave)
SELECT *
FROM person
WHERE name LIKE 'Annabel%'
  AND address_street_name = 'Franklin Ave';

-- Step 5: Read both witness interviews
SELECT p.name, i.transcript
FROM interview AS i
JOIN person AS p ON p.id = i.person_id
WHERE p.id IN (14887, 16371);

-- SQL Murder Mystery Solution
-- Step 6: Combine the gym, date and number plate clues
SELECT p.id, p.name, m.id AS membership_id, m.membership_status, dl.plate_number
FROM get_fit_now_member AS m
JOIN get_fit_now_check_in AS ci ON m.id = ci.membership_id
JOIN person AS p ON m.person_id = p.id
JOIN drivers_license AS dl ON p.license_id = dl.id
WHERE m.id LIKE '48Z%'
  AND m.membership_status = 'gold'
  AND ci.check_in_date = 20180109
  AND dl.plate_number LIKE '%H42W%';

-- Step 7: Check the answer (result: Jeremy Bowers is the murderer)
INSERT INTO solution VALUES (1, 'Jeremy Bowers');
SELECT value FROM solution;
