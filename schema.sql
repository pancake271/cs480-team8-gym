-- CS 480 Team 8 (Gym), D3 schema
-- Run: mysql -u root -p < schema.sql

DROP DATABASE IF EXISTS gym;
CREATE DATABASE gym;
USE gym;

CREATE TABLE membership_plan (
    plan_id        INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(50)  NOT NULL UNIQUE,
    monthly_price  DECIMAL(6,2) NOT NULL CHECK (monthly_price >= 0)
);

CREATE TABLE member (
    member_id    INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    plan_id      INT NOT NULL,
    referrer_id  INT,
    FOREIGN KEY (plan_id) REFERENCES membership_plan (plan_id)
        ON DELETE RESTRICT,   -- can not delete a plan that has members
    FOREIGN KEY (referrer_id) REFERENCES member (member_id)
        ON DELETE SET NULL    -- if the referrer is deleted, the member stays
);

CREATE TABLE trainer (
    trainer_id  INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL
);

CREATE TABLE gym_class (
    class_id  INT AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE session (
    session_id    INT AUTO_INCREMENT PRIMARY KEY,
    session_date  DATE        NOT NULL,
    start_time    TIME        NOT NULL,
    room          VARCHAR(30) NOT NULL,
    capacity      INT         NOT NULL CHECK (capacity > 0),
    class_id      INT         NOT NULL,
    trainer_id    INT         NOT NULL,
    UNIQUE (trainer_id, session_date, start_time),   -- a trainer can not lead two sessions at once
    FOREIGN KEY (class_id) REFERENCES gym_class (class_id)
        ON DELETE RESTRICT,   -- can not delete a class that has sessions
    FOREIGN KEY (trainer_id) REFERENCES trainer (trainer_id)
        ON DELETE RESTRICT    -- reassign sessions of thainer first
);

CREATE TABLE equipment (
    equipment_id    INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(50) NOT NULL,
    total_quantity  INT         NOT NULL CHECK (total_quantity >= 0)
);

CREATE TABLE member_phone (
    member_id  INT         NOT NULL,
    phone      VARCHAR(20) NOT NULL,
    PRIMARY KEY (member_id, phone),
    FOREIGN KEY (member_id) REFERENCES member (member_id)
        ON DELETE CASCADE
);

CREATE TABLE trainer_certification (
    trainer_id     INT         NOT NULL,
    certification  VARCHAR(50) NOT NULL,
    PRIMARY KEY (trainer_id, certification),
    FOREIGN KEY (trainer_id) REFERENCES trainer (trainer_id)
        ON DELETE CASCADE
);

CREATE TABLE booking (
    member_id   INT      NOT NULL,
    session_id  INT      NOT NULL,
    booked_at   DATETIME NOT NULL,
    attended    BOOLEAN  NOT NULL DEFAULT FALSE,
    PRIMARY KEY (member_id, session_id),   -- a member books a session at most once
    FOREIGN KEY (member_id) REFERENCES member (member_id)
        ON DELETE CASCADE,
    FOREIGN KEY (session_id) REFERENCES session (session_id)
        ON DELETE CASCADE
);

CREATE TABLE class_equipment (
    class_id         INT NOT NULL,
    equipment_id     INT NOT NULL,
    quantity_needed  INT NOT NULL CHECK (quantity_needed > 0),
    PRIMARY KEY (class_id, equipment_id),
    FOREIGN KEY (class_id) REFERENCES gym_class (class_id)
        ON DELETE CASCADE,
    FOREIGN KEY (equipment_id) REFERENCES equipment (equipment_id)
        ON DELETE RESTRICT    -- can not delete equipment a class still needs
);