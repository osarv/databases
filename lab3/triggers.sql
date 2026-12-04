CREATE FUNCTION TryRegister() RETURNS trigger AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM PassedCourses WHERE course = NEW.course AND student = NEW.student) THEN
        RAISE EXCEPTION 'already passed the course'; END IF;

    IF EXISTS (SELECT 1 FROM Registered WHERE course = NEW.course AND student = NEW.student) THEN
        RAISE EXCEPTION 'already registered'; END IF;

    IF EXISTS (SELECT prerequisite FROM Prerequisites WHERE Prerequisites.course = NEW.course EXCEPT
    SELECT course as prerequisite FROM PassedCourses WHERE student = NEW.student) THEN
    RAISE EXCEPTION 'missing prerequsite'; END IF;

    IF NOT EXISTS (SELECT 1 FROM LimitedCourses WHERE code = NEW.course) THEN
        INSERT INTO Registered VALUES (NEW.student, NEW.course);
        RETURN NEW;
    END IF;

    IF EXISTS (SELECT 1 FROM WaitingList WHERE course = NEW.course AND student = NEW.student) THEN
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
        SELECT 1 FROM Registered WHERE course = OLD.course AND student = OLD.student
            UNION
        SELECT 1 FROM WaitingList WHERE course = OLD.course AND student = OLD.student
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

CREATE FUNCTION TryMakeRecommendedBranch() RETURNS Trigger AS $$ BEGIN
    IF EXISTS (SELECT 1 FROM MandatoryProgram WHERE course = NEW.course AND program = NEW.program) THEN
        RAISE EXCEPTION 'course can not be both recommended and mandatory';
    END IF;

    IF EXISTS (SELECT 1 FROM MandatoryBranch
        WHERE branch = NEW.branch AND course = NEW.course AND program = NEW.program) THEN
        RAISE EXCEPTION 'course can not be both recommended and mandatory';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE FUNCTION TryMakeMandatoryBranch() RETURNS Trigger AS $$ BEGIN
    IF EXISTS (SELECT 1 FROM MandatoryProgram WHERE course = NEW.course AND program = NEW.program) THEN
        RAISE EXCEPTION 'course can not be both mandatory for the program and a branch on that program';
    END IF;

    IF EXISTS (SELECT 1 FROM RecommendedBranch
        WHERE branch = NEW.branch AND course = NEW.course AND program = NEW.program) THEN
        RAISE EXCEPTION 'course can not be both recommended and mandatory';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE FUNCTION TryMakeMandatoryProgram() RETURNS Trigger AS $$ BEGIN
    IF EXISTS 
        (SELECT 1 FROM RecommendedBranch
        WHERE course = NEW.course AND program = NEW.program)
    THEN
        RAISE EXCEPTION 'course can not be both recommended and mandatory';
    END IF;

    IF EXISTS (SELECT 1 FROM MandatoryBranch
        WHERE course = NEW.course AND program = NEW.program) THEN
        RAISE EXCEPTION 'course can not be both mandatory for the program and a branch on that program';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER OnTryRegister INSTEAD OF INSERT ON Registrations FOR EACH ROW EXECUTE PROCEDURE TryRegister();
CREATE TRIGGER OnTryUnregister INSTEAD OF DELETE ON Registrations FOR EACH ROW EXECUTE PROCEDURE TryUnregister();

CREATE TRIGGER OnTryMakeRecommendedBranch
BEFORE INSERT OR UPDATE ON RecommendedBranch FOR EACH ROW EXECUTE PROCEDURE TryMakeRecommendedBranch();

CREATE TRIGGER OnTryMakeMandatoryBranch
BEFORE INSERT OR UPDATE ON MandatoryBranch FOR EACH ROW EXECUTE PROCEDURE TryMakeMandatoryBranch();

CREATE TRIGGER OnTryMakeMandatoryProgram
BEFORE INSERT OR UPDATE ON MandatoryProgram FOR EACH ROW EXECUTE PROCEDURE TryMakeMandatoryProgram();
