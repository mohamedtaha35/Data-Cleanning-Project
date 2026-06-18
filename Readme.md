# Nashville Housing Data Cleaning Project (MySQL)

## 📌 Project Overview
This project focuses on the end-to-end data cleaning and transformation of a messy, real-world real estate dataset containing over 56,000 records of Nashville housing data. Using **MySQL**, the raw dataset was ingested, parsed, formatted, and structured into a clean database state ready for reliable business intelligence reporting and exploratory data analysis (EDA).

The primary objective was to demonstrate advanced SQL data manipulation language (DML) and data definition language (DDL) techniques, tackling issues ranging from improper data types and hidden Windows line endings to complex string parsing and deduplication.

---

## 🛠️ Tech Stack & Key Concepts Used
* **Database Engine:** MySQL Server 8.0
* **Core Concepts:** Data Ingestion (`LOAD DATA INFILE`), Data Type Modification, String Manipulation (`SUBSTRING_INDEX`, `TRIM`), Date Standardizing (`STR_TO_DATE`), Advanced Window Functions (`ROW_NUMBER() OVER PARTITION`), Common Table Expressions (CTEs), Multi-table `DELETE JOIN` operations.

---

## 🚀 Data Cleaning Process & Challenges Overcome

### 1. Robust Data Ingestion & Schema Optimization
* **The Challenge:** The raw CSV contained empty strings (`''`) for numeric fields, missing values, and inconsistent formatting (e.g., some `SalePrice` records had hidden currency symbols and thousands separators like `$120,000`). Attempting to load these directly into strict integer columns caused system-wide crashes (Error 1366/1265). Additionally, Windows carriage returns (`\r\n`) left trailing junk characters on the last columns.
* **The Solution:** 1. Staged `SalePrice` temporarily as a `VARCHAR` string to capture raw values safely.
  2. Configured `LINES TERMINATED BY '\r\n'` to clean hidden text artifacts.
  3. Utilized session variables (`@raw_date`, `@raw_price`, etc.) paired with conditional mapping logic via `NULLIF()` to gracefully catch empty cells as database `NULL`s instead of crashing.

### 2. Standardizing Dates
* **The Challenge:** Dates were formatted in human-readable text strings (e.g., "April 9, 2013") instead of standard database format.
* **The Solution:** Transformed the text values on-the-fly during ingestion into standard `YYYY-MM-DD` using `STR_TO_DATE()` mapping:


### 3. Advanced String Splitting (Property & Owner Addresses)
* **The Challenge:** Addresses were stored as full comma-separated strings (e.g., `"1808 FOX CHASE DR, GOODLETTSVILLE, TN"`). For proper regional analysis, these components needed to be atomized into independent Street, City, and State fields.
* **The Solution:** Navigated around the lack of a native `PARSENAME` function in MySQL by designing nested `SUBSTRING_INDEX` and `TRIM` logic to cleanly pull apart components relative to delimiters.

### 4. Data Transformation & Post-Cleaning Type Conversion
* **The Challenge:** Stripping text formatting out of financial metrics within the table.
* **The Solution:** Executed bulk internal transformations to purge currency metadata before permanently hardening the dataset's structural schema with accurate numeric keys.'

### 5. Advanced Deduplication
* **The Challenge:** Identifying and eliminating duplicate rows based on unique property transaction parameters. MySQL strictly prohibits a direct `DELETE` from a CTE or subquery targeting the source table.
* **The Solution:** Formulated a structured CTE utilizing the `ROW_NUMBER()` window function partitioned by critical transaction features (`ParcelID`, `PropertyAddress`, `SaleDate`, `SalePrice`, `LegalReference`). The resulting duplicate arrays were targeted and scrubbed safely by chaining a relational `DELETE JOIN` mapping to the explicit database record identifier (`UniqueID`).