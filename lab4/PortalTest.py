import PortalConnection

def pause():
  input("Press Enter to continue...")
  print("")

if __name__ == "__main__":        
    c = PortalConnection.PortalConnection()
    
    # Write your tests here. Add/remove calls to pause() as desired. 
    
    print("Test 1:")
    print(c.getInfo("2222222222"))
    pause()
    
    print("Test 2:")
    print(c.register("2222222222", "CCC111")); 
    print(c.getInfo("2222222222"))
    pause()

    print("Test 3:")
    print(c.register("2222222222", "CCC111")); 
    print(c.getInfo("2222222222"))
    pause()
    
    print("Test 4:")
    print(c.unregister("2222222222", "CCC111")); 
    print(c.unregister("2222222222", "CCC111")); 
    print(c.getInfo("2222222222"))
    pause()
    
    print("Test 5:")
    print(c.register("2222222222", "CCC444")); 
    print(c.getInfo("2222222222"))
    pause()
    
    print("Test 6:")
    print(c.register("1111111111", "CCC222")); 
    print(c.register("3333333333", "CCC222")); 
    print(c.unregister("2222222222", "CCC222")); 
    print(c.register("2222222222", "CCC222")); 
    print(c.getInfo("2222222222"))
    pause()
    
    print("Test 7:")
    print(c.unregister("2222222222", "CCC222")); 
    print(c.register("2222222222", "CCC222")); 
    print(c.getInfo("2222222222"))
    pause()
    
    print("Test 8:")
    with conn.cursor() as cur:
        cur.execute("INSERT INTO Registered VALUES(%s, %s);", (4444444444, CCC222))

    print(c.unregister("2222222222", "CCC222")); 
    print(c.getInfo("2222222222"))
    pause()
    
    print("Test 9:")
    print(c.unregister("2222222222", "CCC111' OR 'x' = 'x")); 
    print(c.getInfo("2222222222"))
    pause()
    
