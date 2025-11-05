use hw4;

-- Pk
ALTER TABLE actor ADD PRIMARY KEY (actor_id);
ALTER TABLE address ADD PRIMARY KEY (address_id);
ALTER TABLE category ADD PRIMARY KEY (category_id);
ALTER TABLE city ADD PRIMARY KEY (city_id);
ALTER TABLE country ADD PRIMARY KEY (country_id);
ALTER TABLE customer ADD PRIMARY KEY (customer_id);
ALTER TABLE film ADD PRIMARY KEY (film_id);
ALTER TABLE film_category ADD PRIMARY KEY (film_id, category_id);
ALTER TABLE inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE language ADD PRIMARY KEY (language_id);
ALTER TABLE payment ADD PRIMARY KEY (payment_id);
ALTER TABLE rental ADD PRIMARY KEY (rental_id);
ALTER TABLE staff ADD PRIMARY KEY (staff_id);
ALTER TABLE store ADD PRIMARY KEY (store_id);

-- Fk
ALTER TABLE city 
ADD FOREIGN KEY (country_id) REFERENCES country(country_id);

ALTER TABLE address 
ADD FOREIGN KEY (city_id) REFERENCES city(city_id);

ALTER TABLE store 
ADD FOREIGN KEY (address_id) REFERENCES address(address_id);

ALTER TABLE staff 
ADD FOREIGN KEY (address_id) REFERENCES address(address_id),
ADD FOREIGN KEY (store_id) REFERENCES store(store_id);

ALTER TABLE film
ADD FOREIGN KEY (language_id) REFERENCES language(language_id);

ALTER TABLE film_actor 
ADD FOREIGN KEY (film_id) REFERENCES film(film_id),
ADD FOREIGN KEY (actor_id) REFERENCES actor(actor_id);

ALTER TABLE film_category 
ADD FOREIGN KEY (film_id) REFERENCES film(film_id),
ADD FOREIGN KEY (category_id) REFERENCES category(category_id);

ALTER TABLE inventory 
ADD FOREIGN KEY (film_id) REFERENCES film(film_id),
ADD FOREIGN KEY (store_id) REFERENCES store(store_id);

ALTER TABLE customer 
ADD FOREIGN KEY (store_id) REFERENCES store(store_id),
ADD FOREIGN KEY (address_id) REFERENCES address(address_id);

ALTER TABLE rental 
ADD FOREIGN KEY (inventory_id) REFERENCES inventory(inventory_id),
ADD FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
ADD FOREIGN KEY (staff_id) REFERENCES staff(staff_id);

ALTER TABLE payment 
ADD FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
ADD FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
ADD FOREIGN KEY (rental_id) REFERENCES rental(rental_id);

-- Constraints
ALTER TABLE category 
ADD CONSTRAINT chk_category_name 
CHECK (name IN (
  'Animation','Comedy','Family','Foreign','Sci-Fi','Travel',
  'Children','Drama','Horror','Action','Classics','Games',
  'New','Documentary','Sports','Music'
));

ALTER TABLE film
ADD CONSTRAINT chk_rental_duration CHECK (rental_duration BETWEEN 2 AND 8),
ADD CONSTRAINT chk_rental_rate CHECK (rental_rate BETWEEN 0.99 AND 6.99),
ADD CONSTRAINT chk_length CHECK (length BETWEEN 30 AND 200),
ADD CONSTRAINT chk_replacement_cost CHECK (replacement_cost BETWEEN 5.00 AND 100.00),
ADD CONSTRAINT chk_rating CHECK (rating IN ('PG','G','NC-17','PG-13','R')),
ADD CONSTRAINT chk_special_features CHECK (
  special_features IN ('Behind the Scenes','Commentaries','Deleted Scenes','Trailers')
);

ALTER TABLE customer ADD CONSTRAINT chk_active_customer CHECK (active IN (0,1));

ALTER TABLE staff ADD CONSTRAINT chk_active_staff CHECK (active IN (0,1));

ALTER TABLE rental ADD CONSTRAINT chk_rental_dates CHECK (return_date >= rental_date);

ALTER TABLE payment ADD CONSTRAINT chk_amount CHECK (amount >= 0);

-- What is the average length of films in each category? 
SELECT c.name AS category, AVG(f.length) AS avg_length
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY c.name;

-- Which categories have the longest and shortest average film lengths?
SELECT c.name AS category, AVG(f.length) AS avg_length
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY avg_length DESC;

-- Which customers have rented action but not comedy or classic movies?
SELECT DISTINCT cu.first_name, cu.last_name
FROM customer cu
JOIN rental r ON cu.customer_id = r.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film_category fc ON i.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
WHERE c.name = 'Action'
AND cu.customer_id NOT IN (
    SELECT DISTINCT cu2.customer_id
    FROM customer cu2
    JOIN rental r2 ON cu2.customer_id = r2.customer_id
    JOIN inventory i2 ON r2.inventory_id = i2.inventory_id
    JOIN film_category fc2 ON i2.film_id = fc2.film_id
    JOIN category c2 ON fc2.category_id = c2.category_id
    WHERE c2.name IN ('Comedy', 'Classics')
);

-- Which actor has appeared in the most English-language movies?
SELECT a.first_name, a.last_name, COUNT(*) AS english_films
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN film f ON fa.film_id = f.film_id
JOIN language l ON f.language_id = l.language_id
WHERE l.name = 'English'
GROUP BY a.actor_id
ORDER BY english_films DESC
LIMIT 1;

-- How many distinct movies were rented for exactly 10 days from the store where Mike works?
SELECT COUNT(DISTINCT f.film_id) AS movies_rented_10_days
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN store s ON i.store_id = s.store_id
JOIN staff st ON s.store_id = st.store_id
JOIN film f ON i.film_id = f.film_id
WHERE st.first_name = 'Mike' AND DATEDIFF(r.return_date, r.rental_date) = 10;

-- Alphabetically list actors who appeared in the movie with the largest cast of actors.
SELECT a.first_name, a.last_name
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
WHERE fa.film_id = (
    SELECT film_id
    FROM film_actor
    GROUP BY film_id
    ORDER BY COUNT(actor_id) DESC
    LIMIT 1
)
ORDER BY a.last_name, a.first_name;














