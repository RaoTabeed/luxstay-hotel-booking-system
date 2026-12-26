-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 02_constraints.sql
-- Desc     : Additional ALTER TABLE ADD CONSTRAINT statements
--            Run AFTER 01_create_tables.sql and 03_sequences.sql
-- ============================================================


-- ============================================================
-- ADDITIONAL CHECK CONSTRAINTS
-- ============================================================

ALTER TABLE hotel
    ADD CONSTRAINT chk_hotel_phone
    CHECK (LENGTH(phone) >= 7);

ALTER TABLE guest
    ADD CONSTRAINT chk_guest_phone
    CHECK (LENGTH(phone) >= 10);

ALTER TABLE guest
    ADD CONSTRAINT chk_guest_cnic
    CHECK (LENGTH(cnic) = 15);

ALTER TABLE staff
    ADD CONSTRAINT chk_staff_phone
    CHECK (LENGTH(phone) >= 10);

ALTER TABLE room
    ADD CONSTRAINT chk_floor_no
    CHECK (floor_no >= 1);

ALTER TABLE housekeeping
    ADD CONSTRAINT chk_assigned_floor
    CHECK (assigned_floor >= 1);

ALTER TABLE booking
    ADD CONSTRAINT chk_booked_on
    CHECK (booked_on <= check_in);


-- ============================================================
-- ADDITIONAL NOT NULL ENFORCEMENT VIA MODIFY
-- ============================================================

ALTER TABLE hotel   MODIFY (city        VARCHAR2(50)  NOT NULL);
ALTER TABLE hotel   MODIFY (phone       VARCHAR2(20)  NOT NULL);
ALTER TABLE staff   MODIFY (hire_date   DATE          NOT NULL);
ALTER TABLE booking MODIFY (booked_on   DATE          NOT NULL);


COMMIT;
