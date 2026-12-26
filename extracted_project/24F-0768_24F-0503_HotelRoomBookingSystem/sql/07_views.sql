-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 07_views.sql
-- Desc     : Phase 5 - CREATE VIEW statements (Oracle 11g XE)
-- ============================================================


-- ============================================================
-- VIEW 1: vw_available_rooms
-- Purpose : Summary/reporting view - all currently available
--           rooms with type details and amenity count.
--           Used by reception staff to check room availability.
-- ============================================================
CREATE OR REPLACE VIEW vw_available_rooms AS
SELECT
    r.room_id,
    h.hotel_name,
    r.room_number,
    rt.type_name         AS room_type,
    r.floor_no,
    rt.base_price        AS price_per_night,
    rt.max_occupancy,
    r.status,
    COUNT(ra.amenity_id) AS amenity_count
FROM room r
JOIN hotel     h  ON r.hotel_id     = h.hotel_id
JOIN room_type rt ON r.room_type_id = rt.room_type_id
LEFT JOIN room_amenity ra ON r.room_id = ra.room_id
WHERE r.status = 'AVAILABLE'
GROUP BY
    r.room_id,
    h.hotel_name,
    r.room_number,
    rt.type_name,
    r.floor_no,
    rt.base_price,
    rt.max_occupancy,
    r.status;


-- ============================================================
-- VIEW 2: vw_guest_booking_summary
-- Purpose : Role-specific view for guests - shows a guest's
--           own bookings without exposing payment or staff data.
--           Simulates what a logged-in guest portal would show.
-- ============================================================
CREATE OR REPLACE VIEW vw_guest_booking_summary AS
SELECT
    g.guest_id,
    g.first_name || ' ' || g.last_name  AS guest_name,
    g.email,
    b.booking_id,
    r.room_number,
    rt.type_name                         AS room_type,
    h.hotel_name,
    b.check_in,
    b.check_out,
    (b.check_out - b.check_in)           AS nights,
    b.total_amount,
    b.status                             AS booking_status
FROM guest   g
JOIN booking   b  ON g.guest_id      = b.guest_id
JOIN room      r  ON b.room_id       = r.room_id
JOIN room_type rt ON r.room_type_id  = rt.room_type_id
JOIN hotel     h  ON r.hotel_id      = h.hotel_id;


-- ============================================================
-- VIEW 3: vw_revenue_dashboard
-- Purpose : Complex management dashboard view joining 5+ tables.
--           Shows full booking revenue trail per hotel per month
--           including discount details and payment method.
--           Used by hotel managers for financial reporting.
-- ============================================================
CREATE OR REPLACE VIEW vw_revenue_dashboard AS
SELECT
    h.hotel_name,
    TO_CHAR(b.check_in, 'YYYY-MM')       AS booking_month,
    rt.type_name                          AS room_type,
    g.first_name || ' ' || g.last_name   AS guest_name,
    b.booking_id,
    b.check_in,
    b.check_out,
    (b.check_out - b.check_in)            AS nights_stayed,
    rt.base_price                         AS base_price_per_night,
    NVL(d.discount_code, 'NONE')          AS discount_code,
    NVL(d.discount_pct, 0)               AS discount_pct,
    b.total_amount                        AS final_amount,
    p.amount_paid,
    p.payment_method,
    b.status                              AS booking_status
FROM booking b
JOIN guest     g  ON b.guest_id      = g.guest_id
JOIN room      r  ON b.room_id       = r.room_id
JOIN room_type rt ON r.room_type_id  = rt.room_type_id
JOIN hotel     h  ON r.hotel_id      = h.hotel_id
LEFT JOIN payment  p ON b.booking_id    = p.booking_id
LEFT JOIN discount d ON b.discount_id   = d.discount_id;
