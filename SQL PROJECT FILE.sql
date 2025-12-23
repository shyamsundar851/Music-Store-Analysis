create database music_database;
-- [1.]We want to assign an senior employee to lead that project.
-- Who is the senior most employee based on job title
select first_name,last_name,title,email from music_database.employee
order by levels desc limit 1;


-- [2.] Which country has most number of invoices ?
SELECT billing_country,count(*) as 'total_billing' FROM music_database.invoice
group by billing_country order by 'total_billing' desc limit 1;


-- [3.] What is the value of top 3 invoices ?
SELECT * FROM music_database.invoice
order by total desc limit 3 ;


-- [4.] We would like to throw a promotional music festival in the city we made the most
-- money.Which city has the best customers ?
SELECT billing_city, sum(total) as total_value FROM music_database.invoice
group by billing_city order by total_value desc limit 1;


-- [[5.]] Who is the best customer ? The customer who has spent the most money will be
-- declared the best customer.                                                                                                                                                            26 minute pr ye hi dala hua h but here error h
SELECT customer.customer_id,first_name,last_name,sum(total) as Amount FROM music_database.customer
join invoice on customer.customer_id = invoice.customer_id
group by customer_id,first_name,last_name
order by Amount desc limit 1;


-- [6.]Details of customers who listens  Rock music
SELECT DISTINCT first_name, last_name,email
FROM customer
JOIN invoice ON customer.customer_id = invoice.customer_id
JOIN invoice_line ON invoice.invoice_id = invoice_line.invoice_id
WHERE track_id IN(
	SELECT track_id FROM track
	JOIN genre ON track.genre_id = genre.genre_id
	WHERE genre.name LIKE 'Rock')
ORDER BY email;


-- [7.]Let's invite the artists who have written the most rock music in our dataset. 
SELECT artist.artist_id, artist.name,COUNT(artist.artist_id) AS number_of_songs
FROM track
JOIN album ON album.album_id = track.album_id
JOIN artist ON artist.artist_id = album.artist_id
JOIN genre ON genre.genre_id = track.genre_id
WHERE genre.name LIKE 'Rock'
GROUP BY artist.artist_id,artist.name
ORDER BY number_of_songs DESC
LIMIT 10;


-- [8.] We want to find out the most popular music Genre for each country. 
select invoice.billing_country,count(invoice_line.quantity) as Quantity,genre.name as Genre,
row_number() over (partition by invoice.billing_country order by count(invoice_line.quantity))
From music_database.invoice_line
join invoice on invoice.invoice_id = invoice_line.invoice_id
join customer on customer.customer_id = invoice.customer_id
join track on track.track_id = invoice_line.track_id
join genre on track.genre_id = genre.genre_id
group by 1,3;


-- [9.] We want to give gifts to top customer so Determine which customer has spent 
-- the most on music for each country. 
WITH customer_spending AS (
SELECT c.customer_id,c.first_name,c.last_name,c.email,
i.billing_country AS country,SUM(i.total) AS total_spent
FROM music_database.customer c
JOIN invoice i
ON c.customer_id = i.customer_id
GROUP BY c.customer_id,c.first_name,c.last_name,c.email,i.billing_country),
ranked_customers AS (
SELECT *,ROW_NUMBER() OVER (PARTITION BY country ORDER BY total_spent DESC) AS rn
FROM customer_spending)
SELECT customer_id,first_name,last_name,email,country,total_spent
FROM ranked_customers
WHERE rn = 1;







