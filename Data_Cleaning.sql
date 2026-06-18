

use nashville_housing_data;


-- creating the table to clean the data 


/*CREATE TABLE nashville_housing (
  UniqueID INT PRIMARY KEY,
  ParcelID VARCHAR(50),
  LandUse VARCHAR(50),
  PropertyAddress VARCHAR(100),
  SaleDate DATE,
  SalePrice VARCHAR(50),
  LegalReference VARCHAR(60),
  SoldAsVacant VARCHAR(10),
  OwnerName VARCHAR(100),
  OwnerAddress VARCHAR(100),
  Acreage DECIMAL(8,2),
  TaxDistrict VARCHAR(50),
  LandValue INT,
  BuildingValue INT,
  TotalValue INT,
  YearBuilt INT,
  Bedrooms INT,
  FullBath INT,
  HalfBath INT
);*/

-- this part was a real headache
-- uploading the data to MYSQL
  
/*SET sql_mode = '';

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Nashville Housing Data for Data Cleaning.csv'   
INTO TABLE nashville_housing   
FIELDS TERMINATED BY ','   
ENCLOSED BY '"'   
LINES TERMINATED BY '\r\n'   
IGNORE 1 LINES   
(
  UniqueID, 
  ParcelID, 
  LandUse, 
  PropertyAddress, 
  @raw_date, 
  SalePrice,      
  LegalReference, 
  SoldAsVacant, 
  OwnerName, 
  OwnerAddress, 
  @raw_acreage, 
  TaxDistrict, 
  @raw_land_val, 
  @raw_bldg_val, 
  @raw_tot_val, 
  @raw_yr_built, 
  @raw_bedrooms, 
  @raw_full_bath, 
  @raw_half_bath
)   
SET  
  SaleDate = STR_TO_DATE(@raw_date, '%M %e, %Y'),  
  Acreage = NULLIF(@raw_acreage, ''), 
  LandValue = NULLIF(@raw_land_val, ''), 
  BuildingValue = NULLIF(@raw_bldg_val, ''), 
  TotalValue = NULLIF(@raw_tot_val, ''), 
  YearBuilt = NULLIF(@raw_yr_built, ''), 
  Bedrooms = NULLIF(@raw_bedrooms, ''), 
  FullBath = NULLIF(@raw_full_bath, ''), 
  HalfBath = NULLIF(@raw_half_bath, '');

SET sql_mode = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION';*/


-- 1. Strip out commas, dollar signs, and clean up empty strings to NULL inside the table
/*UPDATE nashville_housing
SET SalePrice = NULLIF(REPLACE(REPLACE(TRIM(SalePrice), ',', ''), '$', ''), '');

-- 2. Modify the column type from VARCHAR to INT permanently
ALTER TABLE nashville_housing
MODIFY COLUMN SalePrice INT;*/


-- creating  table for cleaning process

/*create table nashville_housing_data.data_cleaning1
like nashville_housing_data.nashville_housing;*/
 

/*insert data_cleaning1
select * from nashville_housing;*/


-- isolating the row duplicates that need to be deleted

/*WITH ROWNUMCTE AS (
    SELECT *,
        ROW_NUMBER() OVER(
            PARTITION BY 
                ParcelID,          
                PropertyAddress,   
                SaleDate,          
                SalePrice,
                LegalReference,
                SoldAsVacant,
                OwnerName,
                OwnerAddress,
                LandValue,
                BuildingValue,
                TotalValue,
                YearBuilt 
            ORDER BY UniqueID
        ) AS row_num
    FROM data_cleaning1
)
SELECT *
FROM ROWNUMCTE
WHERE row_num > 1;*/

  
 
 -- deleting the duplicates
 
/*WITH deleteCTE AS (
    SELECT 
        UniqueID,
        ROW_NUMBER() OVER(
            PARTITION BY 
                ParcelID,
                PropertyAddress,
                SaleDate,
                SalePrice,
                LegalReference,
                SoldAsVacant,
                OwnerName,
                OwnerAddress,
                LandValue,
                BuildingValue,
                TotalValue,
                YearBuilt 
            ORDER BY UniqueID -- Keeps the first record (row_num = 1) and flags duplicates as 2, 3, etc.
        ) AS row_num
    FROM data_cleaning1
)
DELETE t1
FROM data_cleaning1 t1
JOIN deleteCTE t2 ON t1.UniqueID = t2.UniqueID
WHERE t2.row_num > 1;*/


-- splitng the PropertyAddress into 2 column adress and city

/*alter table data_cleaning1
add Property_Address varchar(255);

update data_cleaning1
set Property_Address = substring_index(PropertyAddress, ',', 1);


alter table data_cleaning1
add Property_City varchar(255);

update data_cleaning1
set Property_City = substring_index(PropertyAddress, ',', -1);*/


-- splitng the OwnerAddress into 3 column adress and city and State

/*alter table data_cleaning1
add Owner_Address varchar(255);

update data_cleaning1
set Owner_Address = TRIM(SUBSTRING_INDEX(OwnerAddress, ',', 1));


alter table data_cleaning1
add Owner_City varchar(255);

update data_cleaning1
set Owner_City = TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1));


alter table data_cleaning1
add Owner_State varchar(255);

update data_cleaning1
set Owner_State = TRIM(SUBSTRING_INDEX(OwnerAddress, ',', -1));*/

-- this quiry was for checking if it worked will
 
/*SELECT 
TRIM(SUBSTRING_INDEX(OwnerAddress, ',', -1)) AS State,
TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1)) as city,
TRIM(SUBSTRING_INDEX(OwnerAddress, ',', 1)) as Address,
Owner_Address,
Owner_City ,
Owner_State
FROM data_cleaning1;*/

-- change Y and N into YES and NO
 
 /* select SoldAsVacant,
     case 
     when SoldAsVacant = 'Y' then 'Yes'
     when SoldAsVacant = 'N' then 'No'
     else SoldAsVacant
     end as adj_SoldAsVacant
from data_cleaning1; */
 
 
 
/*update data_cleaning1
set  SoldAsVacant =
     case 
     when SoldAsVacant = 'Y' then 'Yes'
     when SoldAsVacant = 'N' then 'No'
     else SoldAsVacant
     end;*/
 
-- deleting the unused column


/*ALTER TABLE data_cleaning1
DROP COLUMN PropertyAddress,
DROP COLUMN OwnerAddress;*/







