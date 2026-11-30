# Testing
What to check for each query after loading schema.sql and data.sql.

## Q1 - sessions with trainer, class, booked count
30 rows total, one per session. Every row has a class name and trainer name. Sessions with no bookings show 0.

## Q2 - trainers with 5+ sessions in Nov
Two rows: Coach Lin (7 sessions) and Coach Priya (6 sessions). Nobody else hits 5.

## Q3 - members with no attendance in last 30 days
Results depend on today's date. On Nov 29 2026 you should get members 16, 19, 21, 22, 23, 24 and 25. Members 24 and 25 never booked at all so they show up here too.

## Q4 - each member's most recent session
One row per member who has at least one booking. Members 24 and 25 don't appear since they have no bookings.

## Q5 - rank trainers by attendance per class
Only counts rows where attended = TRUE. Trainers with the same attendance count in the same class get the same rank.

## Q6 - members who never booked
Two rows: member 24 (Yusuf Demir) and member 25 (Zoe Anderson). They have zero rows in the booking table.

## Q7 - reassign session to different trainer
First SELECT shows session 30 with trainer 4. After the UPDATE it shows trainer 1. Wrapped in a transaction.

## Q8 - delete a member, show cascade
Shows booking count for member 1 before and after DELETE. Before is nonzero, after is 0 because ON DELETE CASCADE removes their bookings. Uses ROLLBACK so member 1 stays in the database.

## Q9 - upcoming sessions view
Creates the upcoming_sessions view. Only shows sessions where session_date >= today. spots_left = capacity minus number of bookings.

## Q10 - sessions 90%+ full
Should catch sessions like s3 (5/6), s8 (4/5), s12 (5/6), s17 (4/5), s21 (4/5), s24 (5/6) and s27 (4/5).

## Q11 - equipment per class
One row per class-equipment pair. Every class appears at least once.

## Q12 - almost full upcoming sessions
Filters the Q9 view to spots_left <= 3. Only returns upcoming sessions close to full.