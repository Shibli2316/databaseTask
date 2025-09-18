
import psycopg2
from datetime import datetime, timedelta
import random

# Database connection - ADJUST THESE TO YOUR LOCAL CREDENTIALS
conn = psycopg2.connect(
    dbname='health',  # Your database name
    user='postgres',  # Your PostgreSQL username (default is 'postgres')
    password='pass',  # Replace with your actual password
    host='localhost',  # Localhost for local setup
    port='5433'  # Default PostgreSQL port
)
cur = conn.cursor()

# Users
users = ['user1', 'user2', 'user3', 'user4', 'user5']

# Time range: 2025-09-12 00:00 to 23:59
start_time = datetime(2025, 9, 12, 0, 0, 0)
end_time = start_time + timedelta(hours=24)

# Generate data for each user
for user in users:
    current_time = start_time
    while current_time < end_time:
        # Simulate missing data: 80% chance to insert
        if random.random() < 0.8:
            # Determine if daytime (07:00-21:00) for higher activity
            hour = current_time.hour
            is_daytime = 7 <= hour <= 21
            
            # Heart rate: 60-110, higher in day
            heart_rate = random.randint(70 if is_daytime else 60, 100 if is_daytime else 80)
            heart_rate_min = max(40, heart_rate - random.randint(0, 10))
            heart_rate_max = min(180, heart_rate + random.randint(0, 10))
            
            # Other fields
            respiratory_rate = round(random.uniform(12, 20), 1) if random.random() > 0.2 else None
            steps = random.randint(0, 20 if is_daytime else 5)
            activity_energy = round(random.uniform(0, 50), 1) if steps > 0 else 0
            distance = round(random.uniform(0, 50), 1) if steps > 0 else 0
            
            # Insert (only required fields; others NULL)
            cur.execute("""
                INSERT INTO public.health_data 
                (user_id, "timestamp", heart_rate, heart_rate_min, heart_rate_max, 
                 respiratory_rate, steps, activity_energy, distance)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (user, current_time, heart_rate, heart_rate_min, heart_rate_max, 
                  respiratory_rate, steps, activity_energy, distance))
        
        # Next minute
        current_time += timedelta(minutes=1)

# Commit and close
conn.commit()
cur.close()
conn.close()
print("Dummy data inserted successfully.")