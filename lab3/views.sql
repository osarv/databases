CREATE VIEW BasicInformation AS SELECT idnr, name, login, students.program, branch 
    FROM students LEFT OUTER JOIN studentbranches
        ON idnr = student;

CREATE VIEW FinishedCourses AS
SELECT student, course, courses.name AS courseName, grade, credits
    FROM Students JOIN Taken
        ON idnr = student
    JOIN Courses 
        ON course = code
    ORDER BY student, course;

CREATE VIEW Registrations AS
SELECT student, course, 'registered' AS status
    FROM students JOIN registered
        ON idnr = student
UNION SELECT student, course, 'waiting' AS status
    FROM students JOIN waitingList
        ON idnr = student
    ORDER BY status, course, student;

CREATE VIEW PassedCourses AS
SELECT student, course, credits
FROM FinishedCourses WHERE grade IN ('3', '4', '5');

CREATE FUNCTION TryRegister() RETURNS trigger AS $$
BEGIN
    IF EXISTS (SELECT FROM PassedCourses WHERE course = NEW.course AND student = NEW.student) THEN
        RAISE EXCEPTION 'already passed the course'; END IF;

    IF EXISTS (SELECT FROM Registered WHERE course = NEW.course AND student = NEW.student) THEN
        RAISE EXCEPTION 'already registered'; END IF;

    IF EXISTS (SELECT prerequisite FROM Prerequisites WHERE Prerequisites.course = NEW.course EXCEPT
    SELECT course as prerequisite FROM PassedCourses WHERE student = NEW.student) THEN
    RAISE EXCEPTION 'missing prerequsite'; END IF;

    IF NOT EXISTS (SELECT FROM LimitedCourses WHERE code = NEW.course) THEN
        INSERT INTO Registered VALUES (NEW.student, NEW.course);
        RETURN NEW;
    END IF;

    IF EXISTS (SELECT FROM WaitingList WHERE course = NEW.course AND student = NEW.student) THEN
        RAISE EXCEPTION 'already on the waiting list'; END IF;

    IF (SELECT capacity FROM LimitedCourses WHERE code = NEW.course) >
    (SELECT Count(*) FROM Registered WHERE course = NEW.course) THEN
        INSERT INTO Registered VALUES (NEW.student, NEW.course);
    ELSE
        INSERT INTO WaitingList VALUES (NEW.student, NEW.course, (SELECT Count(*) FROM WaitingList where course = NEW.course) +1);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE FUNCTION TryUnregister() RETURNS Trigger AS $$
DECLARE
    savedPosition INT;
    savedStudent TEXT;
    savedCourse CHAR(6);
BEGIN
    IF NOT EXISTS (
        SELECT FROM Registered WHERE course = OLD.course AND student = OLD.student
            UNION
        SELECT FROM WaitingList WHERE course = OLD.course AND student = OLD.student
    ) THEN RAISE EXCEPTION 'noting to unregister'; END IF;

    SELECT position INTO savedPosition FROM WaitingList where course = OLD.course AND student = OLD.student;
    IF savedPosition IS NOT NULL THEN
        --remove from waiting list
        DELETE FROM WaitingList WHERE course = OLD.course AND student = OLD.student;
        UPDATE WaitingList SET position = position -1 WHERE course = savedCourse;
    ELSE
        --remove from registered
        DELETE FROM Registered WHERE course = OLD.course AND student = OLD.student;
        SELECT student, course, position INTO savedStudent, savedCourse, savedPosition
        FROM WaitingList where course = OLD.course AND position = 1;
        IF savedStudent IS NOT NULL AND (SELECT capacity FROM LimitedCourses WHERE code = OLD.course) >
        (SELECT Count(*) FROM Registered WHERE course = OLD.course) THEN
        --if waiting list has students waiting and the course has capacity for a new student to register
            INSERT INTO Registered VALUES (savedStudent, savedCourse);
            DELETE FROM WaitingList WHERE course = savedCourse AND student = savedStudent;
            UPDATE WaitingList SET position = position -1 WHERE course = savedCourse;
        END IF;

    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE FUNCTION TryMakeMandatory() RETURNS Trigger AS $$ BEGIN
    IF EXISTS SELECT FROM RecommendedBranch WHERE course = NEW.course THEN
        RAISE EXCEPTION 'course can not be both recommended and mandatory';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE FUNCTION TryMakeRecommended() RETURNS Trigger AS $$ BEGIN
    IF EXISTS
        (SELECT course FROM MandatoryBranch WHERE course = NEW.course
            UNION
        SELECT course FROM MandatoryProgram WHERE course = NEW.course)
    THEN
        RAISE EXCEPTION 'course can not be both recommended and mandatory';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;



CREATE TRIGGER OnTryRegister INSTEAD OF INSERT ON Registrations FOR EACH ROW EXECUTE PROCEDURE TryRegister();
CREATE TRIGGER OnTryUnregister INSTEAD OF DELETE ON Registrations FOR EACH ROW EXECUTE PROCEDURE TryUnregister();

CREATE TRIGGER OnTryMakeRecommendedOrMandatory
BEFORE INSERT OR UPDATE ON RecommendedBranch EXECUTE PROCEDURE TryMakeRecommended();

CREATE TRIGGER OnTryMakeRecommendedOrMandatory
BEFORE INSERT OR UPDATE ON MandatoryBranch EXECUTE PROCEDURE TryMakeMandatory();

CREATE TRIGGER OnTryMakeRecommendedOrMandatory
BEFORE INSERT OR UPDATE ON MandatoryProgram EXECUTE PROCEDURE TryMakeMandatory();

CREATE VIEW UnreadMandatory AS
SELECT idnr AS student, course
    FROM students JOIN mandatoryprogram
        ON students.program = mandatoryprogram.program
UNION SELECT student, course
    FROM studentbranches JOIN mandatorybranch
        ON (studentbranches.branch = mandatorybranch.branch
            AND studentbranches.program = mandatorybranch.program)
EXCEPT SELECT student, course FROM PassedCourses;

CREATE VIEW TakenCredits AS
SELECT student, SUM(credits) AS totalCredits FROM PassedCourses GROUP BY student;

CREATE VIEW NumMandatoryLeft AS
SELECT student, COUNT(*) AS mandatoryLeft FROM UnreadMandatory GROUP BY student;

CREATE VIEW MathCredits AS
SELECT student, SUM(credits) AS mathcredits FROM Passedcourses JOIN Classified ON 
Passedcourses.course = Classified.course AND Classified.Classification = 'math' GROUP BY student;

CREATE VIEW NumSeminarCourses AS
SELECT student, COUNT(*) AS seminarCourses FROM Passedcourses JOIN Classified ON 
Passedcourses.course = Classified.course AND Classified.Classification = 'seminar' GROUP BY student;

CREATE VIEW RecommendedCoursesHelper AS
SELECT idnr AS student, course FROM Basicinformation 
JOIN recommendedbranch ON Basicinformation.program = recommendedbranch.program 
AND Basicinformation.branch = recommendedbranch.branch;

CREATE VIEW RecommendedCourses AS
SELECT Passedcourses.student, Passedcourses.course, SUM(credits) AS credits 
FROM recommendedcourseshelper JOIN Passedcourses ON recommendedcourseshelper.student = Passedcourses.student AND recommendedcourseshelper.course = Passedcourses.course GROUP BY Passedcourses.student, Passedcourses.course;

CREATE VIEW PathToGraduation AS
SELECT
    students.idnr AS student,
    COALESCE(totalCredits, 0) AS totalCredits,
    COALESCE(mandatoryLeft, 0) AS mandatoryleft,
    COALESCE(mathCredits, 0) AS mathCredits,
    COALESCE(seminarCourses, 0) AS seminarcourses,

    COALESCE(mandatoryLeft = 0, TRUE)
    AND COALESCE(totalCredits >= 10, FALSE)
    AND COALESCE(recommendedcourses.credits >= 10, FALSE)
    AND COALESCE(mathcredits >= 20 AND seminarcourses > 0, FALSE) AS qualified

FROM students FULL OUTER JOIN TakenCredits ON students.idnr = TakenCredits.student
    FULL OUTER JOIN NumMandatoryLeft ON students.idnr = NumMandatoryLeft.student
    FULL OUTER JOIN MathCredits ON students.idnr = MathCredits.student
    FULL OUTER JOIN numseminarcourses ON students.idnr = NumSeminarCourses.student
    FULL OUTER JOIN recommendedcourses ON students.idnr = recommendedcourses.student;

CREATE VIEW warnrecmand AS
SELECT recommendedbranch.course, branch FROM RecommendedBranch JOIN MandatoryProgram ON RecommendedBranch.program = MandatoryProgram.program AND recommendedbranch.course = mandatoryprogram.course;

CREATE VIEW registercount AS
SELECT course, COUNT(*) FROM registrations WHERE status = 'registered' GROUP BY course;

CREATE VIEW warnOverfull AS
SELECT Course FROM limitedcourses JOIN registercount ON limitedcourses.code = registercount.course
AND registercount.COUNT > limitedcourses.capacity;
