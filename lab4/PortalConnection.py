import psycopg2

class PortalConnection:
    def __init__(self):
        self.conn = psycopg2.connect(
            host="localhost",
            user="oscar",
            password="oscar")
        self.conn.autocommit = True

    def getInfo(self,student):
      with self.conn.cursor() as cur:
        # Using jsonb_pretty to get more readable results
        sql = """
                SELECT jsonb_pretty(jsonData)
                FROM StudentData
                WHERE idnr = %s
              """
        cur.execute(sql, (student,))
        res = cur.fetchone()
        if res:
            return (str(res[0]))
        else:
            return """{"student":"Not found :("}"""

    def register(self, student, courseCode):
        try:
            with self.conn.cursor() as cur:
                cur.execute("INSERT INTO Registrations VALUES(%s, %s);", (student, courseCode))
            return '{"success": true}'
        except psycopg2.Error as e:
            message = getError(e)
            return '{"success": false, "error": "'+message+'"}'

    def unregister(self, student, courseCode):
        try:
            with self.conn.cursor() as cur:
                cur.execute("DELETE FROM Registrations WHERE student='%s' AND course='%s';" % (student, courseCode))
                if cur.rowcount >= 1:
                    return '{"success": true}'
                else:
                    return '{"success":false, "error": "You are not registered for this course"}'
        except psycopg2.Error as e:
            message = getError(e)
            return '{"success":false, "error": "'+message+'"}'

def getError(e):
    message = repr(e)
    message = message.replace("\\n"," ")
    message = message.replace("\"","\\\"")
    return message

