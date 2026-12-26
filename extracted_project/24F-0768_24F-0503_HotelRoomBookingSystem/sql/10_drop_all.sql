-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 10_drop_all.sql
-- Desc     : DROP all objects for a clean re-run
--            Run this BEFORE re-executing 01 through 06
-- ============================================================


-- Drop child tables first (respect FK order)
DROP TABLE housekeeping   CASCADE CONSTRAINTS PURGE;
DROP TABLE receptionist   CASCADE CONSTRAINTS PURGE;
DROP TABLE room_amenity   CASCADE CONSTRAINTS PURGE;
DROP TABLE payment        CASCADE CONSTRAINTS PURGE;
DROP TABLE booking        CASCADE CONSTRAINTS PURGE;
DROP TABLE staff          CASCADE CONSTRAINTS PURGE;
DROP TABLE room           CASCADE CONSTRAINTS PURGE;
DROP TABLE guest          CASCADE CONSTRAINTS PURGE;
DROP TABLE discount       CASCADE CONSTRAINTS PURGE;
DROP TABLE amenity        CASCADE CONSTRAINTS PURGE;
DROP TABLE room_type      CASCADE CONSTRAINTS PURGE;
DROP TABLE hotel          CASCADE CONSTRAINTS PURGE;

-- Drop sequences
DROP SEQUENCE seq_hotel;
DROP SEQUENCE seq_room_type;
DROP SEQUENCE seq_room;
DROP SEQUENCE seq_amenity;
DROP SEQUENCE seq_guest;
DROP SEQUENCE seq_discount;
DROP SEQUENCE seq_booking;
DROP SEQUENCE seq_payment;
DROP SEQUENCE seq_staff;

COMMIT;
