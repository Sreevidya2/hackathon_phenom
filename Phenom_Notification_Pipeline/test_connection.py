
import pyodbc

connection_string = (
    r"DRIVER={ODBC Driver 18 for SQL Server};"
    r"SERVER=YESWANTH_TEJA\MSSQLSERVER01;"
    r"DATABASE=my_db;"
    r"Trusted_Connection=yes;"
    r"TrustServerCertificate=yes;"
)

try:
    conn = pyodbc.connect(connection_string, timeout=10)
    cursor = conn.cursor()

    print("SQL Server connection successful!")

    # Check the database and login
    cursor.execute(
        "SELECT @@SERVERNAME, DB_NAME(), SUSER_SNAME()"
    )
    print("Connection details:", cursor.fetchone())

    # Check that the Balance Table exists and has records
    cursor.execute("""
        SELECT COUNT(*)
        FROM dbo.BalanceTable
    """)
    print("Balance Table records:", cursor.fetchone()[0])

    conn.close()

except pyodbc.Error as error:
    print("Connection failed:", error)
