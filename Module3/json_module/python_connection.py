import psycopg2
#pip install psycopg2-binary

import hidden

secrets = hidden.secrets()

conn = psycopg2.connect(host = secrets['host'], 
                        database = secrets['database'],
                        user = secrets['user'],
                        password =  secrets['password'],
                        connect_timeout = 3)

cur = conn.cursor() 
cur.execute('SELECT version()')
