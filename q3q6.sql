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
ORDER BY m.member_id;