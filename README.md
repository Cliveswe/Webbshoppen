# Webbshoppendb-hdd

## Overview

This repository contains the database schema, sample data, and SQL query examples for **Webbshoppendb-hdd**, a PostgreSQL database designed to manage an e-commerce platform.

The project demonstrates relational database design, data management, and SQL operations, including table creation, data insertion, relationships, joins, and data aggregation.

## Database Overview

The database is built using **PostgreSQL 18.6.0** (or a compatible version) and uses the `public` schema.

Key features include:

- Relational database structure for an e-commerce platform.
- Primary keys and foreign keys to maintain data integrity.
- Relationships between customers, orders, products, and order items.
- Sample data for testing and practicing SQL queries.
- SQL examples demonstrating basic and advanced database operations.

## Database Structure

The database includes the following main tables:

| Table | Description |
|---|---|
| `customers` | Stores customer information. |
| `orders` | Contains customer order details. |
| `products` | Stores product information. |
| `order_items` | Links orders to products and stores order item details. |

Each table contains specific columns and constraints that define its structure and relationships with other tables.

## Repository Contents

The repository contains the following SQL scripts:

### `ledtion-4-exampledatabas.sql`

Contains SQL statements for creating and populating the database.

This script demonstrates:

- Creating the database schema and table structures.
- Defining primary keys and foreign key relationships.
- Inserting sample data for customers, products, orders, and order items.
- Establishing relationships between the database tables.

### `uppgift-2-fragor.sql`

Contains SQL queries demonstrating different database operations.

The queries include:

- Basic `SELECT` statements for retrieving data.
- `JOIN` operations between related tables.
- Aggregate functions for analyzing sales data.
- Filtering and sorting query results.
- More advanced SQL queries and database concepts.

## Getting Started

### Prerequisites

To use this database, you need:

- PostgreSQL 18.6.0 or a compatible version.
- A PostgreSQL client, such as [DBeaver](https://dbeaver.io/) or [psql](https://www.postgresql.org/docs/current/app-psql.html).

### Installation and Setup

1. Clone the repository:

   ```bash
   git clone <repository-url>
   ```

2. Navigate to the project directory:

   ```bash
   cd Webbshoppendb-hdd
   ```

3. Connect to your PostgreSQL server using DBeaver or `psql`.

4. Create the database if it does not already exist:

   ```sql
   CREATE DATABASE "Webbshoppendb-hdd";
   ```

5. Connect to the newly created database and execute the SQL script:

   ```bash
   psql -d Webbshoppendb-hdd -f ledtion-4-exampledatabas.sql
   ```

6. Execute the example queries:

   ```bash
   psql -d Webbshoppendb-hdd -f uppgift-2-fragor.sql
   ```

After completing these steps, the database should be populated with the sample data and ready for querying.

## Database Connection Details

Use the following connection details when connecting through a PostgreSQL client:

| Setting | Value |
|---|---|
| Host | Your PostgreSQL host |
| Port | Your PostgreSQL port (default: `5432`) |
| Database | `Webbshoppendb-hdd` |
| Schema | `public` |
| DBMS | PostgreSQL 18.6.0 |

Replace the host and port values with the configuration of your PostgreSQL server.

## Usage

This project can be used for:

- Managing customer information.
- Storing and retrieving product information.
- Tracking customer orders and order items.
- Practicing relational database design.
- Learning SQL syntax and database operations.
- Understanding primary keys and foreign key relationships.
- Practicing `JOIN` operations and complex queries.
- Analyzing e-commerce data using aggregate functions.

## Contributing

Contributions and improvements are welcome.

To contribute:

1. Fork the repository.
2. Create a new branch for your changes.
3. Commit your changes with a descriptive commit message.
4. Push your branch to your fork.
5. Submit a pull request.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for more information.
