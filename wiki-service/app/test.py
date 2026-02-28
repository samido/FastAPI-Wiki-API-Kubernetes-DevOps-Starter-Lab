import asyncio, asyncpg

async def main():
    print("Trying to connect to Postgres...")
    conn = await asyncpg.connect(
        user="wikiuser",
        password="wikisecret",
        database="wikidb",
        host="localhost",
        port=55432,  # 👈 NOTE: 55432 now
    )
    print("✅ Connected OK")
    await conn.close()

asyncio.run(main())
