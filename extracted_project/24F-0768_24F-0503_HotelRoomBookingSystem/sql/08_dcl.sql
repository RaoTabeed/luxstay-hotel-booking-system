-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 08_dcl.sql
-- Desc     : Phase 5 - DCL: Users, Roles, Grants, Revokes
--            Run as SYSTEM or DBA user in Oracle 11g XE
-- ============================================================


-- ============================================================
-- STEP 1: CREATE ORACLE USERS
-- ============================================================

CREATE USER receptionist_user IDENTIFIED BY recep2026;
CREATE USER manager_user      IDENTIFIED BY manager2026;


-- ============================================================
-- STEP 2: GRANT CONNECT AND RESOURCE ROLES
-- ============================================================

GRANT CONNECT, RESOURCE TO receptionist_user;
GRANT CONNECT, RESOURCE TO manager_user;


-- ============================================================
-- STEP 3: GRANT OBJECT-LEVEL PRIVILEGES
--         receptionist_user: front desk operations only
--         Note: No DELETE granted - receptionists cannot erase records
-- ============================================================

GRANT SELECT, INSERT, UPDATE ON hotel          TO receptionist_user;
GRANT SELECT                 ON room_type      TO receptionist_user;
GRANT SELECT, UPDATE         ON room           TO receptionist_user;
GRANT SELECT, INSERT, UPDATE ON guest          TO receptionist_user;
GRANT SELECT, INSERT, UPDATE ON booking        TO receptionist_user;
GRANT SELECT, INSERT         ON payment        TO receptionist_user;
GRANT SELECT                 ON discount       TO receptionist_user;
GRANT SELECT                 ON amenity        TO receptionist_user;
GRANT SELECT                 ON room_amenity   TO receptionist_user;
-- receptionist_user has NO access to staff, receptionist, or housekeeping tables
-- (salary and HR data is restricted to management only)


-- ============================================================
-- STEP 4: GRANT OBJECT-LEVEL PRIVILEGES
--         manager_user: full operational access across all tables
-- ============================================================

GRANT SELECT, INSERT, UPDATE, DELETE ON hotel          TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON room_type      TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON room           TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON guest          TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON booking        TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON payment        TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON discount       TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON amenity        TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON room_amenity   TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON staff          TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON receptionist   TO manager_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON housekeeping   TO manager_user;


-- ============================================================
-- STEP 5: GRANT VIEW ACCESS TO USERS
-- ============================================================

GRANT SELECT ON vw_available_rooms       TO receptionist_user;
GRANT SELECT ON vw_guest_booking_summary TO receptionist_user;

GRANT SELECT ON vw_available_rooms       TO manager_user;
GRANT SELECT ON vw_guest_booking_summary TO manager_user;
GRANT SELECT ON vw_revenue_dashboard     TO manager_user;


-- ============================================================
-- STEP 6: REVOKE - demonstrate privilege removal
--         Revoke UPDATE on booking from receptionist (read+insert only)
--         Receptionist should not be able to modify confirmed bookings
-- ============================================================

REVOKE UPDATE ON booking FROM receptionist_user;

-- Demonstrate: receptionist_user can still INSERT new bookings
-- but cannot UPDATE existing booking records (status changes go through manager)

-- Test access verification queries:
-- Connect as receptionist_user and run:
--   SELECT * FROM vw_available_rooms;           -- should succeed
--   UPDATE booking SET status='CANCELLED' WHERE booking_id=1; -- should FAIL (ORA-01031)
--   SELECT salary FROM staff;                    -- should FAIL (ORA-00942)
--
-- Connect as manager_user and run:
--   SELECT * FROM vw_revenue_dashboard;          -- should succeed
--   UPDATE booking SET status='CONFIRMED' WHERE booking_id=19; -- should succeed
