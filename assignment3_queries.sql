-- Assignment 3: DML Queries

-- 4.2a: Instructors with number of sections taught (include zero counts).
SELECT
    i.ID,
    COUNT(t.course_id) AS num_sections
FROM instructor AS i
LEFT JOIN teaches AS t
    ON i.ID = t.ID
GROUP BY i.ID
ORDER BY i.ID;

-- 4.2b: Same as 4.2a using a scalar subquery (no outer join).
SELECT
    i.ID,
    (
        SELECT COUNT(*)
        FROM teaches AS t
        WHERE t.ID = i.ID
    ) AS num_sections
FROM instructor AS i
ORDER BY i.ID;

-- 4.2c: Spring 2018 sections with instructor ID and name ("-" if none).
SELECT
    s.course_id,
    s.sec_id,
    s.semester,
    s.year,
    COALESCE(i.ID, '-') AS instructor_id,
    COALESCE(i.name, '-') AS instructor_name
FROM section AS s
LEFT JOIN teaches AS t
    ON s.course_id = t.course_id
    AND s.sec_id = t.sec_id
    AND s.semester = t.semester
    AND s.year = t.year
LEFT JOIN instructor AS i
    ON t.ID = i.ID
WHERE s.semester = 'Spring'
  AND s.year = 2018
ORDER BY s.course_id, s.sec_id, instructor_id;

-- 4.2d: Departments with total number of instructors (include zero counts).
SELECT
    d.dept_name,
    COUNT(i.ID) AS num_instructors
FROM department AS d
LEFT JOIN instructor AS i
    ON d.dept_name = i.dept_name
GROUP BY d.dept_name
ORDER BY d.dept_name;

-- 4.17: Original statement (for reference).
SELECT ID
FROM student
EXCEPT
SELECT s_ID
FROM advisor
WHERE i_ID IS NOT NULL;

-- 4.17: Equivalent query with no subqueries and no set operations.
SELECT
    s.ID
FROM student AS s
LEFT JOIN advisor AS a
    ON s.ID = a.s_ID
    AND a.i_ID IS NOT NULL
WHERE a.s_ID IS NULL
ORDER BY s.ID;

-- 3: Add a student (student + advisor) and list students who did not submit any assignments.
INSERT INTO student (ID, name, dept_name, tot_cred)
VALUES ('99999', 'No Submission', NULL, 0);

INSERT INTO advisor (s_ID, i_ID)
SELECT '99999', MIN(ID)
FROM instructor;

SELECT
    s.ID,
    s.name
FROM student AS s
LEFT JOIN takes AS t
    ON s.ID = t.ID
WHERE t.ID IS NULL
ORDER BY s.ID;

-- 4: List all instructors and courses they teach (include instructors with no courses).
SELECT
    i.name AS instructor_name,
    c.title AS course_title
FROM instructor AS i
LEFT JOIN teaches AS t
    ON i.ID = t.ID
LEFT JOIN course AS c
    ON t.course_id = c.course_id
ORDER BY i.name, c.title;

-- 5: Rooms with more than 3 distinct courses scheduled, sorted by building.
SELECT
    s.building,
    s.room_number,
    COUNT(DISTINCT s.course_id) AS course_count
FROM section AS s
GROUP BY s.building, s.room_number
HAVING COUNT(DISTINCT s.course_id) > 3
ORDER BY s.building, s.room_number;

-- 6: Each course title and number of students registered so far.
SELECT
    c.title,
    COUNT(DISTINCT t.ID) AS num_students
FROM course AS c
LEFT JOIN takes AS t
    ON c.course_id = t.course_id
GROUP BY c.course_id, c.title
ORDER BY c.title;

-- 7: Each instructor and number of students taught, sorted by number of students.
SELECT
    i.name AS instructor_name,
    COUNT(DISTINCT tk.ID) AS num_students
FROM instructor AS i
LEFT JOIN teaches AS t
    ON i.ID = t.ID
LEFT JOIN takes AS tk
    ON t.course_id = tk.course_id
    AND t.sec_id = tk.sec_id
    AND t.semester = tk.semester
    AND t.year = tk.year
GROUP BY i.ID, i.name
ORDER BY num_students DESC, i.name;
