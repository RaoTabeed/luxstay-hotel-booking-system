-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 09_plsql.sql
-- Desc     : Phase 6 - PL/SQL Trigger (Oracle 11g XE)
-- ============================================================


-- ============================================================
-- TRIGGER 1: trg_update_room_status_on_checkin
-- Purpose  : Automatically set room status to OCCUPIED when
--            a booking status changes to CHECKED_IN.
--            Prevents manual update errors by reception staff.
-- Author   : Sumair Akram, Rao Tabeed
-- Date     : Spring 2026
-- ============================================================

CREATE OR REPLACE TRIGGER trg_update_room_status_on_checkin
    AFTER UPDATE OF status ON booking
    FOR EACH ROW
DECLARE
    v_room_id  booking.room_id%TYPE;
BEGIN
    IF :NEW.status = 'CHECKED_IN' AND :OLD.status != 'CHECKED_IN' THEN
        v_room_id := :NEW.room_id;

        UPDATE room
        SET    status = 'OCCUPIED'
        WHERE  room_id = v_room_id;

        DBMS_OUTPUT.PUT_LINE(
            'Room ' || v_room_id || ' status set to OCCUPIED for booking ' || :NEW.booking_id
        );
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in trg_update_room_status_on_checkin: ' || SQLERRM);
END trg_update_room_status_on_checkin;
/


-- ============================================================
-- TRIGGER 2: trg_restore_room_on_checkout
-- Purpose  : Automatically set room status back to AVAILABLE
--            when a booking is marked COMPLETED (checkout).
-- Author   : Sumair Akram, Rao Tabeed
-- Date     : Spring 2026
-- ============================================================

CREATE OR REPLACE TRIGGER trg_restore_room_on_checkout
    AFTER UPDATE OF status ON booking
    FOR EACH ROW
DECLARE
    v_room_id  booking.room_id%TYPE;
BEGIN
    IF :NEW.status = 'COMPLETED' AND :OLD.status = 'CHECKED_IN' THEN
        v_room_id := :NEW.room_id;

        UPDATE room
        SET    status = 'AVAILABLE'
        WHERE  room_id = v_room_id;

        DBMS_OUTPUT.PUT_LINE(
            'Room ' || v_room_id || ' status restored to AVAILABLE for booking ' || :NEW.booking_id
        );
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in trg_restore_room_on_checkout: ' || SQLERRM);
END trg_restore_room_on_checkout;
/


-- ============================================================
-- TEST: Trigger verification
-- Run these statements one by one and take screenshots
-- ============================================================

-- Step 1: Check current status of room used in booking 24
SELECT room_id, room_number, status
FROM   room
WHERE  room_id = (SELECT room_id FROM booking WHERE booking_id = 24);

-- Step 2: Trigger trg_update_room_status_on_checkin
UPDATE booking
SET    status = 'CHECKED_IN'
WHERE  booking_id = 24;

COMMIT;

-- Step 3: Verify room is now OCCUPIED
SELECT room_id, room_number, status
FROM   room
WHERE  room_id = (SELECT room_id FROM booking WHERE booking_id = 24);

-- Step 4: Trigger trg_restore_room_on_checkout
UPDATE booking
SET    status = 'COMPLETED'
WHERE  booking_id = 24;

COMMIT;

-- Step 5: Verify room is now AVAILABLE again
SELECT room_id, room_number, status
FROM   room
WHERE  room_id = (SELECT room_id FROM booking WHERE booking_id = 24);
