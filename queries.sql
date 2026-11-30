USE gym;

-- Q1
SELECT s.session_id, s.session_date, s.start_time, c.name AS class_name, t.name AS trainer_name,
       COUNT(b.member_id) AS num_booked
FROM session s
JOIN gym_class c ON c.class_id = s.class_id
JOIN trainer t ON t.trainer_id = s.trainer_id
LEFT JOIN booking b ON b.session_id = s.session_id
GROUP BY s.session_id, s.session_date, s.start_time, c.name, t.name
ORDER BY s.session_date, s.start_time;

-- Q2
SELECT t.trainer_id, t.name, COUNT(*) AS nov_sessions
FROM trainer t
JOIN session s ON s.trainer_id = t.trainer_id
WHERE s.session_date >= '2026-11-01' AND s.session_date < '2026-12-01'
GROUP BY t.trainer_id, t.name
HAVING COUNT(*) > 5
ORDER BY nov_sessions DESC, t.name;

-- Q4
SELECT member_id, member_name, session_id, session_date, start_time, class_name
FROM (
  SELECT m.member_id, m.name AS member_name, s.session_id, s.session_date, s.start_time, c.name AS class_name,
         ROW_NUMBER() OVER (PARTITION BY m.member_id ORDER BY s.session_date DESC, s.start_time DESC) AS rn
  FROM member m
  JOIN booking b ON b.member_id = m.member_id
  JOIN session s ON s.session_id = b.session_id
  JOIN gym_class c ON c.class_id = s.class_id
) x
WHERE rn = 1
ORDER BY member_id;

-- Q5
SELECT class_name, trainer_name, attended_count,
       RANK() OVER (PARTITION BY class_id ORDER BY attended_count DESC) AS trainer_rank
FROM (
  SELECT c.class_id, c.name AS class_name, t.name AS trainer_name, COUNT(*) AS attended_count
  FROM booking b
  JOIN session s ON s.session_id = b.session_id
  JOIN gym_class c ON c.class_id = s.class_id
  JOIN trainer t ON t.trainer_id = s.trainer_id
  WHERE b.attended = TRUE
  GROUP BY c.class_id, c.name, t.name
) a
ORDER BY class_name, trainer_rank, trainer_name;
USE gym;

-- Q3: members who have not attended any session in the last 30 days(subquery)
SELECT m.member_id, m.name, m.email
FROM member m

WHERE m.member_id NOT IN (
    SELECT b.member_id
    FROM booking b
    JOIN session s ON s.session_id = b.session_id
    WHERE b.attended = TRUE
      AND s.session_date >= CURDATE() - INTERVAL 30 DAY
)

ORDER BY m.member_id;

-- Q6: members who have never booked a session(LEFT JOIN)
SELECT m.member_id, m.name, m.email
FROM member m
LEFT JOIN booking b ON b.member_id = m.member_id
WHERE b.member_id IS NULL
ORDER BY m.member_id;USE gym;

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