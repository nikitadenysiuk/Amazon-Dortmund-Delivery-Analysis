import pandas as pd
import psycopg2
from psycopg2 import sql

conn = psycopg2.connect(
    host="localhost",
    port="5432",
    database="postgres",
    user="postgres",
    password="1234"
)

files = {
    "stadtbezirke": r"C:\Users\Name\Desktop\Amazon Project\Data\fb62-stadtbezirke.csv",
    "strassen": r"C:\Users\Name\Desktop\Amazon Project\Data\fb62-strassen.csv",
    "baustellen": r"C:\Users\Name\Desktop\Amazon Project\Data\fb66-baustellen-geplant-flachen.csv",
    "bevolkerung": r"C:\Users\Name\Desktop\Amazon Project\Data\hauptwohnbevolkerung-nach-haushaltstypen-2023-5errundung.csv",
}

cur = conn.cursor()

for table, filepath in files.items():
    print(f"lade {table}...")
    df = pd.read_csv(filepath, sep=None, engine='python', dtype=str, encoding='utf-8-sig')
    df.columns = [
    c.lower()
    .strip()
    .replace(' ', '_')
    .replace('ü', 'ue')
    .replace('ä', 'ae')
    .replace('ö', 'oe')
    .replace('ß', 'ss')
    .replace('(', '')
    .replace(')', '')
    .replace('-', '')
    .replace('.', '')
    for c in df.columns
]
    
    cur.execute(f"DROP TABLE IF EXISTS {table}")
    
    columns = ", ".join([f'"{col}" TEXT' for col in df.columns])
    cur.execute(f"CREATE TABLE {table} ({columns})")
    
    for _, row in df.iterrows():
        values = [None if pd.isna(v) else v for v in row]
        placeholders = ", ".join(["%s"] * len(values))
        cur.execute(f"INSERT INTO {table} VALUES ({placeholders})", values)
    
    conn.commit()
    print(f"✓ {table} geladen — {len(df)} Zeilen")

cur.close()
conn.close()
print("Fertig")