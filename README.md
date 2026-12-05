# Game Library Backend

A Java, MyBatis, and MySQL practice project from my database systems class. The API lets users browse games, manage a personal library, and see their collection and playtime stats. The SQL scripts can also be used on their own for the class demo.

## MySQL files

- `sql/schema.sql` creates the five tables in a new `game_library_test` database.
- `sql/sample-data.sql` adds demo data, including Alex, Bella, and Chris.
- `sql/queries.sql` has example queries we can use in the class presentation.

For a fresh demo database, open `schema.sql` in MySQL Workbench and run it first. Then run `sample-data.sql` once against the empty tables. If your local database already has the schema and data you need, keep using it and skip the import. To try the supplied example queries, use the demo database.

For the direct Streamlit setup, point SQLAlchemy at your local MySQL database with your own credentials. The sample user IDs are 1 for Alex, 2 for Bella, and 3 for Chris. To check the demo, browse games, open Alex's library, then add or edit a library entry and check the saved result.

## Optional Java API

Open `java-backend` in IntelliJ as a Maven project. With Java 21, Maven, and MySQL ready, copy `application-local.properties.example` to `application-local.properties` in that folder and fill in your MySQL credentials. The example uses `game_library_test`. Change `DB_NAME` if you're using a different database with the same tables.

From the `java-backend` folder, run:

```bash
mvn spring-boot:run
```

Open [the health endpoint](http://localhost:8081/api/health) to check the connection. If you use this setup, Streamlit can talk to the local API described in [FRONTEND.md](java-backend/FRONTEND.md).
