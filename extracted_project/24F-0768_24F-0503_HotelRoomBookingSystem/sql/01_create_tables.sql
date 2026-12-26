-- ============================================================
-- Project  : Hotel Room Booking System
-- Course   : CL2005 - Database Systems Lab
-- Members  : Sumair Akram (24F-0768) | Rao Tabeed (24F-0503)
-- Campus   : FAST NUCES Chiniot-Faisalabad
-- File     : 01_create_tables.sql
-- Desc     : DDL - CREATE TABLE statements (Oracle 11g XE)
-- ============================================================


-- ROOM TYPE (lookup)
CREATE TABLE room_type (
    room_type_id   NUMBER(5)      NOT NULL,
    type_name      VARCHAR2(50)   NOT NULL,
    base_price     NUMBER(10,2)   NOT NULL,
    max_occupancy  NUMBER(3)      NOT NULL,
    CONSTRAINT pk_room_type PRIMARY KEY (room_type_id),
    CONSTRAINT uq_room_type_name UNIQUE (type_name),
    CONSTRAINT chk_base_price CHECK (base_price > 0),
    CONSTRAINT chk_max_occ CHECK (max_occupancy > 0)
);


-- HOTEL
CREATE TABLE hotel (
    hotel_id    NUMBER(5)      NOT NULL,
    hotel_name  VARCHAR2(100)  NOT NULL,
    address     VARCHAR2(200)  NOT NULL,
    city        VARCHAR2(50)   NOT NULL,
    phone       VARCHAR2(20)   NOT NULL,
    email       VARCHAR2(100)  NOT NULL,
    CONSTRAINT pk_hotel PRIMARY KEY (hotel_id),
    CONSTRAINT uq_hotel_email UNIQUE (email)
);


-- ROOM
CREATE TABLE room (
    room_id      NUMBER(7)    NOT NULL,
    hotel_id     NUMBER(5)    NOT NULL,
    room_type_id NUMBER(5)    NOT NULL,
    room_number  VARCHAR2(10) NOT NULL,
    floor_no     NUMBER(3)    NOT NULL,
    status       VARCHAR2(20) DEFAULT 'AVAILABLE' NOT NULL,
    CONSTRAINT pk_room PRIMARY KEY (room_id),
    CONSTRAINT fk_room_hotel FOREIGN KEY (hotel_id)
        REFERENCES hotel(hotel_id) ON DELETE CASCADE,
    CONSTRAINT fk_room_type FOREIGN KEY (room_type_id)
        REFERENCES room_type(room_type_id),
    CONSTRAINT chk_room_status CHECK (status IN ('AVAILABLE','OCCUPIED','MAINTENANCE')),
    CONSTRAINT uq_room_number UNIQUE (hotel_id, room_number)
);


-- AMENITY (lookup)
CREATE TABLE amenity (
    amenity_id   NUMBER(5)     NOT NULL,
    amenity_name VARCHAR2(50)  NOT NULL,
    description  VARCHAR2(200),
    CONSTRAINT pk_amenity PRIMARY KEY (amenity_id),
    CONSTRAINT uq_amenity_name UNIQUE (amenity_name)
);


-- ROOM_AMENITY (M:N bridge between room and amenity)
CREATE TABLE room_amenity (
    room_id    NUMBER(7) NOT NULL,
    amenity_id NUMBER(5) NOT NULL,
    CONSTRAINT pk_room_amenity PRIMARY KEY (room_id, amenity_id),
    CONSTRAINT fk_ra_room FOREIGN KEY (room_id)
        REFERENCES room(room_id) ON DELETE CASCADE,
    CONSTRAINT fk_ra_amenity FOREIGN KEY (amenity_id)
        REFERENCES amenity(amenity_id) ON DELETE CASCADE
);


-- GUEST
CREATE TABLE guest (
    guest_id    NUMBER(7)     NOT NULL,
    first_name  VARCHAR2(50)  NOT NULL,
    last_name   VARCHAR2(50)  NOT NULL,
    email       VARCHAR2(100) NOT NULL,
    phone       VARCHAR2(20)  NOT NULL,
    cnic        VARCHAR2(15)  NOT NULL,
    city        VARCHAR2(50),
    CONSTRAINT pk_guest PRIMARY KEY (guest_id),
    CONSTRAINT uq_guest_email UNIQUE (email),
    CONSTRAINT uq_guest_cnic  UNIQUE (cnic)
);


-- DISCOUNT (lookup)
CREATE TABLE discount (
    discount_id   NUMBER(5)    NOT NULL,
    discount_code VARCHAR2(20) NOT NULL,
    discount_pct  NUMBER(5,2)  NOT NULL,
    valid_from    DATE         NOT NULL,
    valid_to      DATE         NOT NULL,
    CONSTRAINT pk_discount PRIMARY KEY (discount_id),
    CONSTRAINT uq_discount_code UNIQUE (discount_code),
    CONSTRAINT chk_discount_pct CHECK (discount_pct > 0 AND discount_pct <= 100),
    CONSTRAINT chk_discount_dates CHECK (valid_to > valid_from)
);


-- BOOKING (main transaction table)
CREATE TABLE booking (
    booking_id    NUMBER(10)   NOT NULL,
    guest_id      NUMBER(7)    NOT NULL,
    room_id       NUMBER(7)    NOT NULL,
    discount_id   NUMBER(5),
    check_in      DATE         NOT NULL,
    check_out     DATE         NOT NULL,
    total_amount  NUMBER(10,2) NOT NULL,
    status        VARCHAR2(20) DEFAULT 'PENDING' NOT NULL,
    booked_on     DATE         DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pk_booking PRIMARY KEY (booking_id),
    CONSTRAINT fk_booking_guest FOREIGN KEY (guest_id)
        REFERENCES guest(guest_id),
    CONSTRAINT fk_booking_room FOREIGN KEY (room_id)
        REFERENCES room(room_id),
    CONSTRAINT fk_booking_discount FOREIGN KEY (discount_id)
        REFERENCES discount(discount_id) ON DELETE SET NULL,
    CONSTRAINT chk_booking_dates CHECK (check_out > check_in),
    CONSTRAINT chk_booking_status CHECK (status IN ('PENDING','CONFIRMED','CHECKED_IN','COMPLETED','CANCELLED')),
    CONSTRAINT chk_total_amount CHECK (total_amount >= 0)
);


-- PAYMENT
CREATE TABLE payment (
    payment_id     NUMBER(10)   NOT NULL,
    booking_id     NUMBER(10)   NOT NULL,
    amount_paid    NUMBER(10,2) NOT NULL,
    payment_date   DATE         DEFAULT SYSDATE NOT NULL,
    payment_method VARCHAR2(30) NOT NULL,
    CONSTRAINT pk_payment PRIMARY KEY (payment_id),
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id)
        REFERENCES booking(booking_id) ON DELETE CASCADE,
    CONSTRAINT chk_amount_paid CHECK (amount_paid > 0),
    CONSTRAINT chk_pay_method CHECK (payment_method IN ('CASH','CREDIT_CARD','DEBIT_CARD','BANK_TRANSFER'))
);


-- STAFF (superclass for EERD specialization)
CREATE TABLE staff (
    staff_id   NUMBER(7)     NOT NULL,
    hotel_id   NUMBER(5)     NOT NULL,
    first_name VARCHAR2(50)  NOT NULL,
    last_name  VARCHAR2(50)  NOT NULL,
    phone      VARCHAR2(20)  NOT NULL,
    email      VARCHAR2(100) NOT NULL,
    hire_date  DATE          NOT NULL,
    salary     NUMBER(10,2)  NOT NULL,
    staff_type VARCHAR2(20)  NOT NULL,
    CONSTRAINT pk_staff PRIMARY KEY (staff_id),
    CONSTRAINT fk_staff_hotel FOREIGN KEY (hotel_id)
        REFERENCES hotel(hotel_id) ON DELETE CASCADE,
    CONSTRAINT uq_staff_email UNIQUE (email),
    CONSTRAINT chk_salary CHECK (salary >= 0),
    CONSTRAINT chk_staff_type CHECK (staff_type IN ('RECEPTIONIST','HOUSEKEEPING'))
);


-- RECEPTIONIST (subclass - EERD specialization, disjoint total)
CREATE TABLE receptionist (
    staff_id    NUMBER(7)    NOT NULL,
    desk_number VARCHAR2(10) NOT NULL,
    shift       VARCHAR2(10) NOT NULL,
    CONSTRAINT pk_receptionist PRIMARY KEY (staff_id),
    CONSTRAINT fk_recep_staff FOREIGN KEY (staff_id)
        REFERENCES staff(staff_id) ON DELETE CASCADE,
    CONSTRAINT chk_shift CHECK (shift IN ('MORNING','EVENING','NIGHT'))
);


-- HOUSEKEEPING (subclass - EERD specialization, disjoint total)
CREATE TABLE housekeeping (
    staff_id       NUMBER(7)    NOT NULL,
    assigned_floor NUMBER(3)    NOT NULL,
    duty_schedule  VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_housekeeping PRIMARY KEY (staff_id),
    CONSTRAINT fk_hk_staff FOREIGN KEY (staff_id)
        REFERENCES staff(staff_id) ON DELETE CASCADE,
    CONSTRAINT chk_duty CHECK (duty_schedule IN ('DAILY','ALTERNATE','WEEKLY'))
);
