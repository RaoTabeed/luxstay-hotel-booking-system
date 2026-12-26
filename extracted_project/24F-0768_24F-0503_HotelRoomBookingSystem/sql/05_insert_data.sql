-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 05_insert_data.sql
-- Desc     : DML - Sample data population (Oracle 11g XE)
-- ============================================================


-- ============================================================
-- HOTEL
-- ============================================================
INSERT INTO hotel VALUES (seq_hotel.NEXTVAL, 'Pearl Continental Hotel', 'Shahrah-e-Quaid-e-Azam', 'Lahore',     '04235761234', 'info@pclahore.com.pk');
INSERT INTO hotel VALUES (seq_hotel.NEXTVAL, 'Serena Hotel',            'Club Road',              'Islamabad',  '05111111600', 'info@serena.com.pk');
INSERT INTO hotel VALUES (seq_hotel.NEXTVAL, 'Avari Towers',            'Fatima Jinnah Road',     'Karachi',    '02135660100', 'reservations@avari.com');


-- ============================================================
-- ROOM TYPE
-- ============================================================
INSERT INTO room_type VALUES (seq_room_type.NEXTVAL, 'Standard Single', 5000,  1);
INSERT INTO room_type VALUES (seq_room_type.NEXTVAL, 'Standard Double', 8000,  2);
INSERT INTO room_type VALUES (seq_room_type.NEXTVAL, 'Deluxe Double',   12000, 2);
INSERT INTO room_type VALUES (seq_room_type.NEXTVAL, 'Executive Suite', 20000, 3);
INSERT INTO room_type VALUES (seq_room_type.NEXTVAL, 'Presidential Suite',35000,4);


-- ============================================================
-- AMENITY
-- ============================================================
INSERT INTO amenity VALUES (seq_amenity.NEXTVAL, 'Free WiFi',      'High-speed wireless internet');
INSERT INTO amenity VALUES (seq_amenity.NEXTVAL, 'Air Conditioning','Central AC with individual control');
INSERT INTO amenity VALUES (seq_amenity.NEXTVAL, 'Mini Bar',        'Stocked mini fridge and bar');
INSERT INTO amenity VALUES (seq_amenity.NEXTVAL, 'Flat Screen TV',  '55-inch smart LED television');
INSERT INTO amenity VALUES (seq_amenity.NEXTVAL, 'Jacuzzi',         'Private in-room jacuzzi');
INSERT INTO amenity VALUES (seq_amenity.NEXTVAL, 'Safe Locker',     'In-room digital safe');
INSERT INTO amenity VALUES (seq_amenity.NEXTVAL, 'Balcony',         'Private balcony with city view');


-- ============================================================
-- ROOM (hotel_id 1 = Pearl Continental)
-- ============================================================
INSERT INTO room VALUES (seq_room.NEXTVAL, 1, 1, '101', 1, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 1, 1, '102', 1, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 1, 2, '201', 2, 'OCCUPIED');
INSERT INTO room VALUES (seq_room.NEXTVAL, 1, 2, '202', 2, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 1, 3, '301', 3, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 1, 3, '302', 3, 'MAINTENANCE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 1, 4, '401', 4, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 1, 5, '501', 5, 'AVAILABLE');

-- (hotel_id 2 = Serena Hotel)
INSERT INTO room VALUES (seq_room.NEXTVAL, 2, 1, '101', 1, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 2, 2, '201', 2, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 2, 3, '301', 3, 'OCCUPIED');
INSERT INTO room VALUES (seq_room.NEXTVAL, 2, 4, '401', 4, 'AVAILABLE');

-- (hotel_id 3 = Avari Towers)
INSERT INTO room VALUES (seq_room.NEXTVAL, 3, 2, '101', 1, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 3, 3, '201', 2, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 3, 4, '301', 3, 'AVAILABLE');
INSERT INTO room VALUES (seq_room.NEXTVAL, 3, 5, '401', 4, 'AVAILABLE');


-- ============================================================
-- ROOM_AMENITY
-- ============================================================
-- Room 1 (Standard Single)
INSERT INTO room_amenity VALUES (1, 1);
INSERT INTO room_amenity VALUES (1, 2);
INSERT INTO room_amenity VALUES (1, 4);

-- Room 2 (Standard Single)
INSERT INTO room_amenity VALUES (2, 1);
INSERT INTO room_amenity VALUES (2, 2);
INSERT INTO room_amenity VALUES (2, 4);
INSERT INTO room_amenity VALUES (2, 6);

-- Room 3 (Standard Double)
INSERT INTO room_amenity VALUES (3, 1);
INSERT INTO room_amenity VALUES (3, 2);
INSERT INTO room_amenity VALUES (3, 3);
INSERT INTO room_amenity VALUES (3, 4);

-- Room 4 (Standard Double)
INSERT INTO room_amenity VALUES (4, 1);
INSERT INTO room_amenity VALUES (4, 2);
INSERT INTO room_amenity VALUES (4, 4);
INSERT INTO room_amenity VALUES (4, 6);

-- Room 5 (Deluxe Double)
INSERT INTO room_amenity VALUES (5, 1);
INSERT INTO room_amenity VALUES (5, 2);
INSERT INTO room_amenity VALUES (5, 3);
INSERT INTO room_amenity VALUES (5, 4);
INSERT INTO room_amenity VALUES (5, 6);
INSERT INTO room_amenity VALUES (5, 7);

-- Room 7 (Executive Suite)
INSERT INTO room_amenity VALUES (7, 1);
INSERT INTO room_amenity VALUES (7, 2);
INSERT INTO room_amenity VALUES (7, 3);
INSERT INTO room_amenity VALUES (7, 4);
INSERT INTO room_amenity VALUES (7, 5);
INSERT INTO room_amenity VALUES (7, 6);
INSERT INTO room_amenity VALUES (7, 7);

-- Room 8 (Presidential Suite)
INSERT INTO room_amenity VALUES (8, 1);
INSERT INTO room_amenity VALUES (8, 2);
INSERT INTO room_amenity VALUES (8, 3);
INSERT INTO room_amenity VALUES (8, 4);
INSERT INTO room_amenity VALUES (8, 5);
INSERT INTO room_amenity VALUES (8, 6);
INSERT INTO room_amenity VALUES (8, 7);


-- ============================================================
-- GUEST
-- ============================================================
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Ali',     'Hassan',   'ali.hassan@gmail.com',      '03001234567', '35202-1234567-1', 'Lahore');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Sara',    'Khan',     'sara.khan@hotmail.com',     '03111234567', '35202-2345678-2', 'Islamabad');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Usman',   'Tariq',    'usman.tariq@yahoo.com',     '03211234567', '35202-3456789-3', 'Karachi');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Ayesha',  'Malik',    'ayesha.malik@gmail.com',    '03331234567', '35202-4567890-4', 'Lahore');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Bilal',   'Ahmed',    'bilal.ahmed@gmail.com',     '03451234567', '35202-5678901-5', 'Faisalabad');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Hina',    'Siddiqui', 'hina.siddiqui@gmail.com',   '03551234567', '35202-6789012-6', 'Islamabad');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Zain',    'Nawaz',    'zain.nawaz@outlook.com',    '03661234567', '35202-7890123-7', 'Peshawar');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Nadia',   'Iqbal',    'nadia.iqbal@gmail.com',     '03771234567', '35202-8901234-8', 'Lahore');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Hamza',   'Raza',     'hamza.raza@gmail.com',      '03881234567', '35202-9012345-9', 'Quetta');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Fatima',  'Sheikh',   'fatima.sheikh@gmail.com',   '03991234567', '35202-0123456-0', 'Karachi');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Omar',    'Farooq',   'omar.farooq@gmail.com',     '03001234568', '35201-1234567-1', 'Multan');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Mariam',  'Butt',     'mariam.butt@yahoo.com',     '03111234568', '35201-2345678-2', 'Lahore');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Kamran',  'Hussain',  'kamran.hussain@gmail.com',  '03211234568', '35201-3456789-3', 'Sialkot');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Sana',    'Jamil',    'sana.jamil@gmail.com',      '03331234568', '35201-4567890-4', 'Islamabad');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Tariq',   'Mehmood',  'tariq.mehmood@hotmail.com', '03451234568', '35201-5678901-5', 'Lahore');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Rabia',   'Aslam',    'rabia.aslam@gmail.com',     '03551234568', '35201-6789012-6', 'Karachi');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Faisal',  'Chaudhry', 'faisal.chaudhry@gmail.com', '03661234568', '35201-7890123-7', 'Lahore');
INSERT INTO guest VALUES (seq_guest.NEXTVAL, 'Amna',    'Yousaf',   'amna.yousaf@gmail.com',     '03771234568', '35201-8901234-8', 'Rawalpindi');


-- ============================================================
-- DISCOUNT
-- ============================================================
INSERT INTO discount VALUES (seq_discount.NEXTVAL, 'EID25',   25, TO_DATE('2025-03-28','YYYY-MM-DD'), TO_DATE('2025-04-05','YYYY-MM-DD'));
INSERT INTO discount VALUES (seq_discount.NEXTVAL, 'SUMMER10', 10, TO_DATE('2025-06-01','YYYY-MM-DD'), TO_DATE('2025-08-31','YYYY-MM-DD'));
INSERT INTO discount VALUES (seq_discount.NEXTVAL, 'CORP15',   15, TO_DATE('2025-01-01','YYYY-MM-DD'), TO_DATE('2025-12-31','YYYY-MM-DD'));
INSERT INTO discount VALUES (seq_discount.NEXTVAL, 'NEWYEAR20',20, TO_DATE('2025-12-28','YYYY-MM-DD'), TO_DATE('2026-01-03','YYYY-MM-DD'));
INSERT INTO discount VALUES (seq_discount.NEXTVAL, 'LOYAL5',    5, TO_DATE('2025-01-01','YYYY-MM-DD'), TO_DATE('2025-12-31','YYYY-MM-DD'));


-- ============================================================
-- BOOKING
-- ============================================================
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  1,  1, NULL, TO_DATE('2025-01-10','YYYY-MM-DD'), TO_DATE('2025-01-13','YYYY-MM-DD'), 15000, 'COMPLETED',  TO_DATE('2025-01-08','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  2,  3, NULL, TO_DATE('2025-01-15','YYYY-MM-DD'), TO_DATE('2025-01-18','YYYY-MM-DD'), 24000, 'COMPLETED',  TO_DATE('2025-01-12','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  3,  5, 2,    TO_DATE('2025-06-20','YYYY-MM-DD'), TO_DATE('2025-06-24','YYYY-MM-DD'), 43200, 'COMPLETED',  TO_DATE('2025-06-17','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  4,  7, NULL, TO_DATE('2025-02-01','YYYY-MM-DD'), TO_DATE('2025-02-04','YYYY-MM-DD'), 60000, 'COMPLETED',  TO_DATE('2025-01-29','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  5,  2, 5,    TO_DATE('2025-03-05','YYYY-MM-DD'), TO_DATE('2025-03-07','YYYY-MM-DD'), 7600,  'COMPLETED',  TO_DATE('2025-03-03','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  6,  4, NULL, TO_DATE('2025-03-20','YYYY-MM-DD'), TO_DATE('2025-03-23','YYYY-MM-DD'), 24000, 'COMPLETED',  TO_DATE('2025-03-18','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  7,  9, NULL, TO_DATE('2025-04-10','YYYY-MM-DD'), TO_DATE('2025-04-14','YYYY-MM-DD'), 20000, 'COMPLETED',  TO_DATE('2025-04-08','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  8, 10, 3,    TO_DATE('2025-04-22','YYYY-MM-DD'), TO_DATE('2025-04-25','YYYY-MM-DD'), 30600, 'COMPLETED',  TO_DATE('2025-04-20','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  9, 11, NULL, TO_DATE('2025-05-01','YYYY-MM-DD'), TO_DATE('2025-05-05','YYYY-MM-DD'), 48000, 'COMPLETED',  TO_DATE('2025-04-29','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 10,  6, NULL, TO_DATE('2025-05-10','YYYY-MM-DD'), TO_DATE('2025-05-13','YYYY-MM-DD'), 36000, 'COMPLETED',  TO_DATE('2025-05-08','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 11,  1, NULL, TO_DATE('2025-07-01','YYYY-MM-DD'), TO_DATE('2025-07-03','YYYY-MM-DD'), 10000, 'COMPLETED',  TO_DATE('2025-06-29','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 12,  3, 1,    TO_DATE('2025-03-29','YYYY-MM-DD'), TO_DATE('2025-04-02','YYYY-MM-DD'), 24000, 'COMPLETED',  TO_DATE('2025-03-26','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 13,  8, NULL, TO_DATE('2025-08-15','YYYY-MM-DD'), TO_DATE('2025-08-20','YYYY-MM-DD'), 60000, 'COMPLETED',  TO_DATE('2025-08-12','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 14, 12, NULL, TO_DATE('2025-09-01','YYYY-MM-DD'), TO_DATE('2025-09-04','YYYY-MM-DD'), 24000, 'COMPLETED',  TO_DATE('2025-08-29','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 15, 13, 2,    TO_DATE('2025-07-10','YYYY-MM-DD'), TO_DATE('2025-07-14','YYYY-MM-DD'), 43200, 'COMPLETED',  TO_DATE('2025-07-07','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  1,  2, NULL, TO_DATE('2025-09-10','YYYY-MM-DD'), TO_DATE('2025-09-13','YYYY-MM-DD'), 24000, 'COMPLETED',  TO_DATE('2025-09-08','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 16,  5, NULL, TO_DATE('2025-10-01','YYYY-MM-DD'), TO_DATE('2025-10-05','YYYY-MM-DD'), 48000, 'COMPLETED',  TO_DATE('2025-09-28','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  4,  7, 3,    TO_DATE('2025-10-15','YYYY-MM-DD'), TO_DATE('2025-10-18','YYYY-MM-DD'), 51000, 'COMPLETED',  TO_DATE('2025-10-12','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 17,  4, NULL, TO_DATE('2025-11-05','YYYY-MM-DD'), TO_DATE('2025-11-08','YYYY-MM-DD'), 24000, 'CONFIRMED',  TO_DATE('2025-11-02','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 18,  9, NULL, TO_DATE('2025-11-10','YYYY-MM-DD'), TO_DATE('2025-11-13','YYYY-MM-DD'), 15000, 'CONFIRMED',  TO_DATE('2025-11-07','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  2, 11, 5,    TO_DATE('2025-11-20','YYYY-MM-DD'), TO_DATE('2025-11-23','YYYY-MM-DD'), 34200, 'PENDING',    TO_DATE('2025-11-15','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  7, 14, NULL, TO_DATE('2025-12-01','YYYY-MM-DD'), TO_DATE('2025-12-05','YYYY-MM-DD'), 48000, 'PENDING',    TO_DATE('2025-11-25','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  9,  6, NULL, TO_DATE('2025-12-10','YYYY-MM-DD'), TO_DATE('2025-12-14','YYYY-MM-DD'), 32000, 'CONFIRMED',  TO_DATE('2025-12-05','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  5,  3, NULL, TO_DATE('2025-12-15','YYYY-MM-DD'), TO_DATE('2025-12-18','YYYY-MM-DD'), 24000, 'CHECKED_IN', TO_DATE('2025-12-14','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  3,  8, 4,    TO_DATE('2025-12-28','YYYY-MM-DD'), TO_DATE('2026-01-01','YYYY-MM-DD'), 112000,'CONFIRMED',  TO_DATE('2025-12-20','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL,  6, 15, NULL, TO_DATE('2025-11-01','YYYY-MM-DD'), TO_DATE('2025-11-03','YYYY-MM-DD'), 10000, 'COMPLETED',  TO_DATE('2025-10-29','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 10, 16, NULL, TO_DATE('2025-10-20','YYYY-MM-DD'), TO_DATE('2025-10-22','YYYY-MM-DD'), 24000, 'COMPLETED',  TO_DATE('2025-10-18','YYYY-MM-DD'));
INSERT INTO booking VALUES (seq_booking.NEXTVAL, 11, 12, NULL, TO_DATE('2025-09-25','YYYY-MM-DD'), TO_DATE('2025-09-28','YYYY-MM-DD'), 36000, 'COMPLETED',  TO_DATE('2025-09-22','YYYY-MM-DD'));


-- ============================================================
-- PAYMENT
-- ============================================================
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  1, 15000, TO_DATE('2025-01-10','YYYY-MM-DD'), 'CREDIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  2, 24000, TO_DATE('2025-01-15','YYYY-MM-DD'), 'CASH');
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  3, 43200, TO_DATE('2025-06-20','YYYY-MM-DD'), 'BANK_TRANSFER');
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  4, 60000, TO_DATE('2025-02-01','YYYY-MM-DD'), 'CREDIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  5,  7600, TO_DATE('2025-03-05','YYYY-MM-DD'), 'DEBIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  6, 24000, TO_DATE('2025-03-20','YYYY-MM-DD'), 'CASH');
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  7, 20000, TO_DATE('2025-04-10','YYYY-MM-DD'), 'CREDIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  8, 30600, TO_DATE('2025-04-22','YYYY-MM-DD'), 'BANK_TRANSFER');
INSERT INTO payment VALUES (seq_payment.NEXTVAL,  9, 48000, TO_DATE('2025-05-01','YYYY-MM-DD'), 'CREDIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 10, 36000, TO_DATE('2025-05-10','YYYY-MM-DD'), 'DEBIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 11, 10000, TO_DATE('2025-07-01','YYYY-MM-DD'), 'CASH');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 12, 24000, TO_DATE('2025-03-29','YYYY-MM-DD'), 'CREDIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 13, 60000, TO_DATE('2025-08-15','YYYY-MM-DD'), 'BANK_TRANSFER');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 14, 24000, TO_DATE('2025-09-01','YYYY-MM-DD'), 'CASH');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 15, 43200, TO_DATE('2025-07-10','YYYY-MM-DD'), 'CREDIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 16, 24000, TO_DATE('2025-09-10','YYYY-MM-DD'), 'DEBIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 17, 48000, TO_DATE('2025-10-01','YYYY-MM-DD'), 'CREDIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 18, 51000, TO_DATE('2025-10-15','YYYY-MM-DD'), 'BANK_TRANSFER');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 26, 10000, TO_DATE('2025-11-01','YYYY-MM-DD'), 'CASH');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 27, 24000, TO_DATE('2025-10-20','YYYY-MM-DD'), 'CREDIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 28, 36000, TO_DATE('2025-09-25','YYYY-MM-DD'), 'DEBIT_CARD');
INSERT INTO payment VALUES (seq_payment.NEXTVAL, 24, 24000, TO_DATE('2025-12-15','YYYY-MM-DD'), 'CASH');


-- ============================================================
-- STAFF
-- ============================================================
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 1, 'Ahmed',   'Raza',    '03001111001', 'ahmed.raza@pclahore.com',    TO_DATE('2020-03-15','YYYY-MM-DD'), 55000, 'RECEPTIONIST');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 1, 'Sobia',   'Fatima',  '03001111002', 'sobia.fatima@pclahore.com',  TO_DATE('2021-07-01','YYYY-MM-DD'), 50000, 'RECEPTIONIST');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 1, 'Imran',   'Bashir',  '03001111003', 'imran.bashir@pclahore.com',  TO_DATE('2019-11-10','YYYY-MM-DD'), 38000, 'HOUSEKEEPING');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 1, 'Kiran',   'Akhtar',  '03001111004', 'kiran.akhtar@pclahore.com',  TO_DATE('2022-01-20','YYYY-MM-DD'), 36000, 'HOUSEKEEPING');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 2, 'Fahad',   'Qureshi', '03001111005', 'fahad.qureshi@serena.com',   TO_DATE('2018-06-05','YYYY-MM-DD'), 58000, 'RECEPTIONIST');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 2, 'Nazia',   'Zafar',   '03001111006', 'nazia.zafar@serena.com',     TO_DATE('2023-02-14','YYYY-MM-DD'), 52000, 'RECEPTIONIST');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 2, 'Shahid',  'Pervaiz', '03001111007', 'shahid.pervaiz@serena.com',  TO_DATE('2020-09-01','YYYY-MM-DD'), 40000, 'HOUSEKEEPING');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 3, 'Asim',    'Niazi',   '03001111008', 'asim.niazi@avari.com',       TO_DATE('2021-04-12','YYYY-MM-DD'), 54000, 'RECEPTIONIST');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 3, 'Saima',   'Mirza',   '03001111009', 'saima.mirza@avari.com',      TO_DATE('2022-08-30','YYYY-MM-DD'), 37000, 'HOUSEKEEPING');
INSERT INTO staff VALUES (seq_staff.NEXTVAL, 3, 'Waseem',  'Hayat',   '03001111010', 'waseem.hayat@avari.com',     TO_DATE('2017-12-01','YYYY-MM-DD'), 39000, 'HOUSEKEEPING');


-- ============================================================
-- RECEPTIONIST (subclass)
-- ============================================================
INSERT INTO receptionist VALUES (1, 'DESK-01', 'MORNING');
INSERT INTO receptionist VALUES (2, 'DESK-02', 'EVENING');
INSERT INTO receptionist VALUES (5, 'DESK-01', 'MORNING');
INSERT INTO receptionist VALUES (6, 'DESK-02', 'NIGHT');
INSERT INTO receptionist VALUES (8, 'DESK-01', 'EVENING');


-- ============================================================
-- HOUSEKEEPING (subclass)
-- ============================================================
INSERT INTO housekeeping VALUES (3,  1, 'DAILY');
INSERT INTO housekeeping VALUES (4,  2, 'DAILY');
INSERT INTO housekeeping VALUES (7,  3, 'ALTERNATE');
INSERT INTO housekeeping VALUES (9,  1, 'DAILY');
INSERT INTO housekeeping VALUES (10, 4, 'ALTERNATE');


COMMIT;
