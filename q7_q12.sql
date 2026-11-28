USE gym;

-- Q7 (R11, R12): move a session to another trainer
START TRANSACTION;
SELECT session_id, trainer_id FROM session WHERE session_id = 30;
UPDATE session SET trainer_id = 1 WHERE session_id = 30;
SELECT session_id, trainer_id FROM session WHERE session_id = 30;
COMMIT;

-- Q8 (R10): delete a member, their bookings are deleted by CASCADE
START TRANSACTION;
SELECT COUNT(*) AS bookings FROM booking WHERE member_id = 1;
DELETE FROM member WHERE member_id = 1;
SELECT COUNT(*) AS bookings FROM booking WHERE member_id = 1;
ROLLBACK;  -- keeps the data for the demo

-- Q9 (R9): upcoming sessions with spots left
CREATE VIEW upcoming_sessions AS
SELECT s.session_id, s.session_date, s.start_time,
       c.name AS class_name, t.name AS trainer_name,
       s.capacity - COUNT(b.member_id) AS spots_left
FROM session s
JOIN gym_class c ON c.class_id = s.class_id
JOIN trainer t ON t.trainer_id = s.trainer_id
LEFT JOIN booking b ON b.session_id = s.session_id
WHERE s.session_date >= CURDATE()
GROUP BY s.session_id, s.session_date, s.start_time, c.name, t.name, s.capacity;

SELECT * FROM upcoming_sessions;

-- Q10 (R9): sessions at least 80% full
SELECT s.session_id, s.capacity, COUNT(*) AS booked
FROM session s
JOIN booking b ON b.session_id = s.session_id
GROUP BY s.session_id, s.capacity
HAVING COUNT(*) >= 0.8 * s.capacity;

-- Q11 (R14): equipment each class needs
SELECT c.name AS class_name, e.name AS equipment, ce.quantity_needed
FROM class_equipment ce
JOIN gym_class c ON c.class_id = ce.class_id
JOIN equipment e ON e.equipment_id = ce.equipment_id;

-- Q12 (R9): upcoming sessions that are almost full
SELECT * FROM upcoming_sessions WHERE spots_left <= 3;