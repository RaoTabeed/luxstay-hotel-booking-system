-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 06_queries.sql
-- Desc     : Phase 4 - All required SELECT query categories
-- ============================================================


-- ============================================================
-- Q1: BASIC SELECT WITH WHERE
-- Business: Retrieve all rooms on floor 3 in the hotel
-- ============================================================
SELECT
    r.room_id,
    r.room_number,
    rt.type_name,
    r.floor_no,
    r.status,
    rt.base_price
FROM room r
JOIN room_type rt ON r.room_type_id = rt.room_type_id
WHERE r.floor_no = 3
ORDER BY r.room_number;


-- ============================================================
-- Q2: AGGREGATE FUNCTIONS
-- Business: Find total revenue collected per payment method
-- ============================================================
SELECT
    payment_method,
    COUNT(*)            AS total_transactions,
    SUM(amount_paid)    AS total_revenue,
    ROUND(AVG(amount_paid), 2) AS avg_transaction
FROM payment
GROUP BY payment_method
ORDER BY total_revenue DESC;


-- ============================================================
-- Q3: GROUP BY + HAVING
-- Business: Find room types that have been booked more than 3 times
-- ============================================================
SELECT
    rt.type_name,
    COUNT(b.booking_id) AS total_bookings
FROM booking b
JOIN room r    ON b.room_id      = r.room_id
JOIN room_type rt ON r.room_type_id = rt.room_type_id
GROUP BY rt.type_name
HAVING COUNT(b.booking_id) > 3
ORDER BY total_bookings DESC;


-- ============================================================
-- Q4: INNER JOIN (2+ tables)
-- Business: List all bookings with guest full name and room number
-- ============================================================
SELECT
    b.booking_id,
    g.first_name || ' ' || g.last_name  AS guest_name,
    r.room_number,
    rt.type_name                         AS room_type,
    b.check_in,
    b.check_out,
    b.total_amount,
    b.status
FROM booking b
JOIN guest     g  ON b.guest_id      = g.guest_id
JOIN room      r  ON b.room_id       = r.room_id
JOIN room_type rt ON r.room_type_id  = rt.room_type_id
ORDER BY b.check_in DESC;


-- ============================================================
-- Q5: OUTER JOIN
-- Business: Show all rooms including those with no bookings ever
-- ============================================================
SELECT
    r.room_id,
    r.room_number,
    rt.type_name,
    r.status,
    COUNT(b.booking_id) AS total_bookings
FROM room r
JOIN room_type rt        ON r.room_type_id  = rt.room_type_id
LEFT OUTER JOIN booking b ON r.room_id       = b.room_id
GROUP BY r.room_id, r.room_number, rt.type_name, r.status
ORDER BY total_bookings ASC;


-- ============================================================
-- Q6: SUBQUERY (non-correlated)
-- Business: Find all rooms priced above the overall average room price
-- ============================================================
SELECT
    r.room_number,
    rt.type_name,
    rt.base_price,
    h.hotel_name
FROM room r
JOIN room_type rt ON r.room_type_id = rt.room_type_id
JOIN hotel     h  ON r.hotel_id     = h.hotel_id
WHERE rt.base_price > (
    SELECT AVG(base_price)
    FROM room_type
)
ORDER BY rt.base_price DESC;


-- ============================================================
-- Q7: CORRELATED SUBQUERY
-- Business: Find guests whose total bookings exceed the average
--           total booking amount across all guests
-- ============================================================
SELECT
    g.guest_id,
    g.first_name || ' ' || g.last_name AS guest_name,
    g.email,
    (
        SELECT SUM(b2.total_amount)
        FROM booking b2
        WHERE b2.guest_id = g.guest_id
    ) AS guest_total_spend
FROM guest g
WHERE (
    SELECT SUM(b.total_amount)
    FROM booking b
    WHERE b.guest_id = g.guest_id
) > (
    SELECT AVG(guest_sum)
    FROM (
        SELECT SUM(total_amount) AS guest_sum
        FROM booking
        GROUP BY guest_id
    )
)
ORDER BY guest_total_spend DESC;


-- ============================================================
-- Q8: MULTI-TABLE JOIN (3+ tables)
-- Business: Full booking trail - Guest -> Booking -> Room ->
--           Room Type -> Payment -> Discount (if any)
-- ============================================================
SELECT
    b.booking_id,
    g.first_name || ' ' || g.last_name   AS guest_name,
    g.phone                               AS guest_phone,
    r.room_number,
    rt.type_name                          AS room_type,
    h.hotel_name,
    b.check_in,
    b.check_out,
    (b.check_out - b.check_in)            AS nights_stayed,
    b.total_amount,
    p.amount_paid,
    p.payment_method,
    NVL(d.discount_code, 'NO DISCOUNT')   AS discount_applied,
    NVL(d.discount_pct, 0)               AS discount_pct
FROM booking b
JOIN guest     g  ON b.guest_id      = g.guest_id
JOIN room      r  ON b.room_id       = r.room_id
JOIN room_type rt ON r.room_type_id  = rt.room_type_id
JOIN hotel     h  ON r.hotel_id      = h.hotel_id
LEFT JOIN payment  p ON b.booking_id     = p.booking_id
LEFT JOIN discount d ON b.discount_id    = d.discount_id
ORDER BY b.check_in DESC;


-- ============================================================
-- Q9: DATE RANGE QUERY
-- Business: List all bookings with check-in in a specific month
--           (e.g., November 2025)
-- ============================================================
SELECT
    b.booking_id,
    g.first_name || ' ' || g.last_name  AS guest_name,
    r.room_number,
    rt.type_name                         AS room_type,
    b.check_in,
    b.check_out,
    b.total_amount,
    b.status
FROM booking b
JOIN guest     g  ON b.guest_id      = g.guest_id
JOIN room      r  ON b.room_id       = r.room_id
JOIN room_type rt ON r.room_type_id  = rt.room_type_id
WHERE TO_CHAR(b.check_in, 'YYYY-MM') = '2025-11'
ORDER BY b.check_in;


-- ============================================================
-- Q10: COUNT & GROUPING
-- Business: Count total bookings per guest, sorted highest to lowest
-- ============================================================
SELECT
    g.guest_id,
    g.first_name || ' ' || g.last_name  AS guest_name,
    g.email,
    COUNT(b.booking_id)                  AS total_bookings,
    NVL(SUM(b.total_amount), 0)          AS total_spend
FROM guest   g
LEFT JOIN booking b ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.first_name, g.last_name, g.email
ORDER BY total_bookings DESC, total_spend DESC;
