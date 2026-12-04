-- This file is used to run your whole database setup. It will:
-- * Delete the whole database (!)
-- * Run files that create tables, insert data, create views, and later create triggers.
-- * Do any additional stuff you need, like testing views or triggers
-- You can and should modify this file as you progress in the assignment.

-- Command to run this file (modify this if needed):
-- psql -f runsetup.sql


-- This script deletes everything in your database
-- this is the only part of the script you do not need to understand
\set QUIET true
SET client_min_messages TO WARNING; -- Less talk please.
-- This script deletes everything in your database
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
GRANT ALL ON SCHEMA public TO CURRENT_USER;
-- This line makes psql stop on the first error it encounters
-- You may want to remove this when running tests that are intended to fail
\set ON_ERROR_STOP ON
SET client_min_messages TO NOTICE; -- More talk
\set QUIET false


-- \ir is for include relative, it will run files in the same directory as this file
-- Note that these are not SQL statements but rather Postgres commands (no terminating semicolon). 
\ir tables.sql
\ir views.sql
\ir triggers.sql
\ir inserts.sql

-- Task 3 stuff
-- \ir triggers.sql
-- This line makes psql continue even if there are errors (useful for testing triggers)
-- \set ON_ERROR_STOP OFF
-- \ir tests.sql


-- Tests various queries from the assignment, uncomment these as you make progress
-- SELECT idnr, name, login, program, branch FROM BasicInformation ORDER BY idnr;

-- SELECT student, course, courseName, grade, credits FROM FinishedCourses ORDER BY (student, course);

-- SELECT student, course, status FROM Registrations ORDER BY (status, course, student);

-- SELECT student, totalCredits, mandatoryLeft, mathCredits, seminarCourses, qualified FROM PathToGraduation ORDER BY student;

-- Helper views for PathToGraduation (optional)
--SELECT student, course, credits FROM PassedCourses ORDER BY (student, course);
--SELECT student, course FROM UnreadMandatory ORDER BY (student, course);
--SELECT student, course, credits FROM RecommendedCourses ORDER BY (student, course);


-- Life-hack: When working on a new view you can write it as a query here (without creating a view) and when it works just add CREATE VIEW and put it in views.sql







\echo Testing initial setup
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status      position
-----------  ----------  ----------  ----------
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered

\echo test1
INSERT INTO Registrations VALUES ('1111111111', 'CCC111');
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status      position
-----------  ----------  ----------  ----------
-- CCC111    1111111111  registered
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered

\echo test2
INSERT INTO Registrations VALUES ('5555555555', 'CCC333');
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC111    1111111111  registered
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered
-- CCC333    5555555555  waiting              1

\echo test3
INSERT INTO Registrations VALUES ('6666666666', 'CCC333');
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC111    1111111111  registered
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered
-- CCC333    5555555555  waiting              1
-- CCC333    6666666666  waiting              2

\echo test4
INSERT INTO Registrations VALUES ('6666666666', 'CCC222');
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC111    1111111111  registered
-- CCC222    6666666666  registered
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered
-- CCC333    5555555555  waiting              1
-- CCC333    6666666666  waiting              2

\echo test5
INSERT INTO Registrations VALUES ('2222222222', 'CCC222');
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC111    1111111111  registered
-- CCC222    2222222222  waiting              1
-- CCC222    6666666666  registered
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered
-- CCC333    5555555555  waiting              1
-- CCC333    6666666666  waiting              2

\echo test6
INSERT INTO Registrations VALUES ('5555555555', 'CCC444');
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC111    1111111111  registered
-- CCC222    2222222222  waiting              1
-- CCC222    6666666666  registered
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered
-- CCC333    5555555555  waiting              1
-- CCC333    6666666666  waiting              2
-- CCC444    5555555555  registered

\echo test7
\set ON_ERROR_STOP OFF
INSERT INTO Registrations VALUES ('4444444444', 'CCC111');
-- Failure: Student has passed course

\echo test8
INSERT INTO Registrations VALUES ('1111111111', 'CCC111');
-- Failure: Already registered or in waiting list

\echo test9
INSERT INTO Registrations VALUES ('5555555555', 'CCC333');
-- Failure: Already registered or in waiting list

\echo test10
INSERT INTO Registrations VALUES ('6666666666', 'CCC444');
-- Failure: Student has not passed all the prerequisite courses.

\echo test11
INSERT INTO Registrations VALUES ('2222222222', 'CCC444');
-- Failure: Student has not passed all the prerequisite courses.
\set ON_ERROR_STOP ON

\echo test12
DELETE FROM Registrations WHERE student='1111111111'; 
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- DELETE 2
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC222    2222222222  waiting              1
-- CCC222    6666666666  registered
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered
-- CCC333    5555555555  waiting              1
-- CCC333    6666666666  waiting              2
-- CCC444    5555555555  registered

\echo test13
INSERT INTO Registrations VALUES ('1111111111', 'CCC333');
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC222    2222222222  waiting              1
-- CCC222    6666666666  registered
-- CCC333    1111111111  waiting              3
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered
-- CCC333    5555555555  waiting              1
-- CCC333    6666666666  waiting              2
-- CCC444    5555555555  registered

\echo test14
DELETE FROM Registrations WHERE student='6666666666' AND course='CCC333';
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- DELETE 1
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC222    2222222222  waiting              1
-- CCC222    6666666666  registered
-- CCC333    1111111111  waiting              2
-- CCC333    2222222222  registered
-- CCC333    3333333333  registered
-- CCC333    5555555555  waiting              1
-- CCC444    5555555555  registered

\echo test15
DELETE FROM Registrations WHERE student='3333333333' AND course='CCC333';
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- DELETE 1
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC222    2222222222  waiting              1
-- CCC222    6666666666  registered
-- CCC333    1111111111  waiting              1
-- CCC333    2222222222  registered
-- CCC333    5555555555  registered
-- CCC444    5555555555  registered

\echo test16
DELETE FROM Registrations WHERE student='5555555555' AND course='CCC333';
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- DELETE 1
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC222    2222222222  waiting              1
-- CCC222    6666666666  registered
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC444    5555555555  registered

\echo test17
INSERT INTO Registrations VALUES ('2222222222', 'CCC111');
SELECT course, student, status, position FROM Registrations NATURAL LEFT JOIN WaitingList ORDER BY (course, student);
-- course       student  status        position
-----------  ----------  ----------  ----------
-- CCC111    2222222222  registered
-- CCC222    2222222222  waiting              1
-- CCC222    6666666666  registered
-- CCC333    1111111111  registered
-- CCC333    2222222222  registered
-- CCC444    5555555555  registered
