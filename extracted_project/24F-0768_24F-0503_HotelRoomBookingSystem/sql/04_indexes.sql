-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 04_indexes.sql
-- Desc     : CREATE INDEX statements (Oracle 11g XE)
-- ============================================================


-- Non-unique index on booking.guest_id (frequent JOIN in booking queries)
CREATE INDEX idx_booking_guest_id
    ON booking(guest_id);

-- Non-unique index on booking.room_id (frequent JOIN in availability checks)
CREATE INDEX idx_booking_room_id
    ON booking(room_id);

-- Non-unique index on room.hotel_id (frequent filter by hotel)
CREATE INDEX idx_room_hotel_id
    ON room(hotel_id);

-- Non-unique index on booking.check_in (date range queries)
CREATE INDEX idx_booking_checkin
    ON booking(check_in);

-- Non-unique index on staff.hotel_id (filter staff by hotel)
CREATE INDEX idx_staff_hotel_id
    ON staff(hotel_id);

-- Non-unique index on payment.booking_id (frequent JOIN in payment lookups)
CREATE INDEX idx_payment_booking_id
    ON payment(booking_id);

-- Unique index on booking.booking_id is covered by PK.
-- Additional unique index on discount.discount_code for fast promo lookups
CREATE UNIQUE INDEX idx_discount_code
    ON discount(discount_code);
