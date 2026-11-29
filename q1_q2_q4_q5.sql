USE gym;

-- Q1 (R6, R9, R11, R13): every session with trainer, class and how many members booked it
SELECT s.session_id, s.session_date, s.start_time, c.name AS class_name, t.name AS trainer_name,
       COUNT(b.member_id) AS num_booked
FROM session s
JOIN gym_class c ON c.class_id = s.class_id
JOIN trainer t ON t.trainer_id = s.trainer_id
LEFT JOIN booking b ON b.session_id = s.session_id
GROUP BY s.session_id, s.session_date, s.start_time, c.name, t.name
ORDER BY s.session_date, s.start_time;

-- Q2 (R6, R11): trainers who led more than 5 sessions this month (Nov 2026)
SELECT t.trainer_id, t.name, COUNT(*) AS nov_sessions
FROM trainer t
JOIN session s ON s.trainer_id = t.trainer_id
WHERE s.session_date >= '2026-11-01' AND s.session_date < '2026-12-01'
GROUP BY t.trainer_id, t.name
HAVING COUNT(*) > 5
ORDER BY nov_sessions DESC, t.name;

-- Q4 (R9, R10): each member's most recent session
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

-- Q5 (R10, R11, R13): within each class, rank trainers by total attendance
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
