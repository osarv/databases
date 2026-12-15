CREATE OR REPLACE VIEW studentData AS
SELECT idnr, jsonb_build_object(
  'student', idnr,
  'name', name,
  'login', login,
  'program', program,
  'branch', branch,
  'seminarCourses', seminarCourses,
  'mathCredits', mathCredits,
  'totalCredits', totalCredits,
  'canGraduate', qualified,
  'finished', COALESCE ((SELECT jsonb_agg(jsonb_build_object(
                'course', courseName,
                'code', course,
                'grade', grade,
                'credits', credits))
               FROM FinishedCourses
               WHERE student = D.idnr)
              , jsonb_build_array()),

  'registered', COALESCE ((SELECT jsonb_agg(jsonb_build_object(
                'course', name,
                'code', code,
                'position', position,
                'status', status))
               FROM Registrations JOIN courses ON course=code LEFT OUTER JOIN WaitingList ON registrations.course = waitingList.course AND Registrations.student = waitingList.student
               WHERE Registrations.student = D.idnr)
              , jsonb_build_array())) :: JSONB AS jsonData
  FROM (BasicInformation join PathToGraduation on idnr = student) as D;
