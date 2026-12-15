import psycopg2
import PortalConnection

def pause():
  input("Press Enter to continue...")
  print("")

def printTable(tableName):
    cur.execute(f"SELECT * FROM {tableName}")
    colnames = [d.name for d in cur.description]
    print(colnames)
    for row in cur.fetchall():
        print(row)

if __name__ == "__main__":        

    raw = psycopg2.connect(
        host="localhost",
        user="oscar",
        password="oscar")

    raw.autocommit = True
    cur = raw.cursor()
    conn = PortalConnection.PortalConnection()

    # Write your tests here. Add/remove calls to pause() as desired. 
    
    print("Test 1:")
    print(conn.getInfo("2222222222"))
    pause()
    
    print("Test 2:")
    print(conn.register("2222222222", "CCC111"))
    print(conn.getInfo("2222222222"))
    pause()

    print("Test 3:")
    print(conn.register("2222222222", "CCC111")) 
    pause()
    
    print("Test 4:")
    print(conn.unregister("2222222222", "CCC111")) 
    print(conn.unregister("2222222222", "CCC111")) 
    pause()
    
    print("Test 5:")
    print(conn.register("2222222222", "CCC444")) 
    pause()
    
    print("Test 6:")
    print(conn.register("2222222222", "CCC222")) 
    print(conn.register("1111111111", "CCC222")) 
    print(conn.register("3333333333", "CCC222")) 
    printTable("WaitingList")
    print(conn.unregister("2222222222", "CCC222")) 
    print(conn.register("2222222222", "CCC222")) 
    printTable("WaitingList")
    pause()

    print("Test 7:")
    printTable("WaitingList")
    print(conn.unregister("2222222222", "CCC222")) 
    print(conn.register("2222222222", "CCC222")) 
    printTable("WaitingList")
    pause()
    
    print("Test 8:")
    print(conn.unregister("1111111111", "CCC222"))
    printTable("Registrations")
    cur.execute("INSERT INTO Registered VALUES(%s, %s);", ("1111111111", "CCC222"))
    #print(conn.register("1111111111", "CCC222"))

    printTable("Registrations")
    print(conn.unregister("1111111111", "CCC222"))
    printTable("Registrations")
    pause()
    
    print("Test 9:")
    printTable("Registered")
    print(conn.unregister("2222222222", "CCC111' OR 'x' = 'x"))
    printTable("Registered")
    pause()
    
