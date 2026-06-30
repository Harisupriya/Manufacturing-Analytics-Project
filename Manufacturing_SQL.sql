SET GLOBAL local_infile = 1;
create database Manfac;
use manfac;
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Manufacturing_DS1.csv'
INTO TABLE manufacturing_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(

buyer,
cust_code,
cust_name,
delivery_period,
department_name,
designer,
@doc_date,
doc_num,
emp_code,
emp_name,
empcode_memp,
@end_time,
@fiscal_date,
@fiscal_datetime,
form_type,
in_active,
is_final_process,
item_code,
item_name,
machine_employee,
machine_code,
machine_code_emp,
machine_name,
machine_name_emp,
operation_code,
operation_name,
rpm,
sap_so_num,
sapgrno,
shift_code,
shortages,
sno,
@so_del_date,
@so_delivery_date,
@so_docdate,
@so_docdate_f,
@so_expected_delivery_f,
so_num,
@so_posting_date,
@start_time,
@u_grcdate,
u_grrate,
@u_unitdeldt,
user_id,
user_id1,
user_name,
variant_name,
@wo_date,
wo_number,
wo_status,
work_centre_code,
work_centre_name,
balance_qty,
docnum,
final_processed_qty,
fiscal_year,
man_rejc,
manufactured_qty,
per_day_machine_cost_made,
press_qty,
processed_qty,
produced_qty,
rejected_qty,
`repeat`,
today_manufactured_qty,
totalqty,
totalvalue,
wo_qty,
days_to_produce,
estimated_days,
final_processed_qty2,
rejected_qty_f,
@total_wastage_perc,
total_manufacturing_cost,
@wastage_standard_perc,
processed_qty2,
date_rejected_qty
)

SET

-- ✅ DATE CLEANING

doc_date =
STR_TO_DATE(NULLIF(NULLIF(@doc_date,''),'null'),'%Y-%m-%d'),

end_time =
STR_TO_DATE(NULLIF(NULLIF(@end_time,''),'null'),
'%Y-%m-%d %H:%i:%s'),

fiscal_date =
STR_TO_DATE(NULLIF(NULLIF(@fiscal_date,''),'null'),
'%Y-%m-%d'),

fiscal_datetime =
STR_TO_DATE(NULLIF(NULLIF(@fiscal_datetime,''),'null'),
'%Y-%m-%d %H:%i:%s'),

so_del_date =
STR_TO_DATE(NULLIF(NULLIF(@so_del_date,''),'null'),
'%Y-%m-%d'),

so_delivery_date =
STR_TO_DATE(NULLIF(NULLIF(@so_delivery_date,''),'null'),
'%Y-%m-%d'),

so_docdate =
STR_TO_DATE(NULLIF(NULLIF(@so_docdate,''),'null'),
'%Y-%m-%d'),

so_docdate_f =
STR_TO_DATE(NULLIF(NULLIF(@so_docdate_f,''),'null'),
'%Y-%m-%d'),

so_expected_delivery_f =
STR_TO_DATE(NULLIF(NULLIF(@so_expected_delivery_f,''),'null'),
'%Y-%m-%d'),

so_posting_date =
STR_TO_DATE(NULLIF(NULLIF(@so_posting_date,''),'null'),
'%Y-%m-%d'),

start_time =
STR_TO_DATE(NULLIF(NULLIF(@start_time,''),'null'),
'%Y-%m-%d %H:%i:%s'),

u_grcdate =
STR_TO_DATE(NULLIF(NULLIF(@u_grcdate,''),'null'),
'%Y-%m-%d'),

u_unitdeldt =
STR_TO_DATE(NULLIF(NULLIF(@u_unitdeldt,''),'null'),
'%Y-%m-%d'),

wo_date =
STR_TO_DATE(NULLIF(NULLIF(@wo_date,''),'null'),
'%Y-%m-%d'),

-- ✅ DECIMAL CLEANING (Excel Errors FIX)

total_wastage_perc =
CASE
 WHEN @total_wastage_perc IS NULL
      OR @total_wastage_perc=''
      OR LOWER(@total_wastage_perc)='null'
      OR @total_wastage_perc='#DIV/0!'
 THEN NULL
 ELSE @total_wastage_perc
END,

wastage_standard_perc =
CASE
 WHEN @wastage_standard_perc IS NULL
      OR @wastage_standard_perc=''
      OR LOWER(@wastage_standard_perc)='null'
      OR @wastage_standard_perc='#DIV/0!'
 THEN NULL
 ELSE @wastage_standard_perc
END;

select * from manufacturing_data;
ALTER TABLE manufacturing_data
MODIFY total_wastage_perc DECIMAL(10,2);

ALTER TABLE manufacturing_data
MODIFY total_manufacturing_cost DECIMAL(15,2),
MODIFY wastage_standard_perc DECIMAL(10,2);

select * from  manufacturing_data;

SELECT COUNT(*) FROM manufacturing_data;

-- Total manufacture Quantity ---
SELECT CONCAT(ROUND(SUM(`manufactured_qty`)/1000000,1),'M') AS manufacture_qty
FROM  manufacturing_data;


-- Total processed quantity ---
SELECT CONCAT(ROUND(SUM(`Processed_Qty`)/1000000,1),'M') AS processed_qty
FROM manufacturing_data;


-- Total rejected quantity ----
SELECT CONCAT(ROUND(SUM(`rejected_qty`)/1000000,1),'M') AS rejected_qty
FROM manufacturing_data;


-- Total  wastage percentage----
SELECT
    CONCAT(ROUND(SUM(produced_qty)/1000000,2),' M') AS total_produced,
    CONCAT(ROUND(SUM(rejected_qty)/1000000,2),' M') AS total_rejected,
    CONCAT(
        ROUND(
            (SUM(rejected_qty)/SUM(produced_qty))*100,
        2),
    '%') AS wastage_percentage
FROM manufacturing_data
WHERE produced_qty > 0;

-- Employee Wise Rejected Quantity ----
SELECT
    emp_name,
    SUM(rejected_qty) AS Total_Rejected_qty
FROM manufacturing_data
GROUP BY emp_name
ORDER BY total_rejected_qty DESC;

-- Machine Wise Rejected Quantity ---
SELECT
    machine_name,
    SUM(rejected_qty) AS Total_rejected_qty
FROM manufacturing_data
GROUP BY machine_name
ORDER BY total_rejected_qty DESC;

-- Production Comparison Trend (Date Wise) ---
SELECT
    doc_date,
    SUM(produced_qty) AS total_produced,
    SUM(rejected_qty) AS total_rejected
FROM manufacturing_data
GROUP BY doc_date
ORDER BY doc_date;
-- Manufacture vs Rejected --
SELECT
    CONCAT(ROUND(SUM(manufactured_qty)/1000000,2),' M') AS manufactured,
    CONCAT(ROUND(SUM(rejected_qty)/1000000,2),' M') AS rejected
FROM manufacturing_data;

-- Department Wise Manufacture vs Rejected--
SELECT
    department_name,
    CONCAT(ROUND(SUM(manufactured_qty)/1000000,2),' M')
        AS Total_Manufactured,
    CONCAT(ROUND(SUM(rejected_qty)/1000000,2),' M')
        AS Total_Rejected
FROM manufacturing_data
GROUP BY department_name
ORDER BY SUM(manufactured_qty) DESC;

-- Employee Wise Rejected Qty --
SELECT
    emp_name,
    SUM(produced_qty) AS Total_Produced,
    SUM(rejected_qty) AS Total_Pejected,
    ROUND(
        (SUM(rejected_qty)/SUM(produced_qty))*100,
        2
    ) AS Rejection_Percentage
FROM manufacturing_data
GROUP BY emp_name
ORDER BY rejection_percentage DESC;

-- Department Wise Wastage --
SELECT
    department_name,
    SUM(produced_qty) AS Produced,
    SUM(rejected_qty) AS Rejected,
    concat(
    ROUND(
        (SUM(rejected_qty)/SUM(produced_qty))*100,
        2),
         '%') AS wastage_percentage
FROM manufacturing_data
GROUP BY department_name
ORDER BY wastage_percentage DESC;

-- Top 10 Machines With Highest Rejection--
SELECT machine_name,
SUM(rejected_qty) AS Total_Rejected
FROM manufacturing_data
GROUP BY machine_name
ORDER BY total_rejected DESC
LIMIT 10;


-- Top 5 Days With Highest Rejection--
SELECT
    doc_date,
    SUM(rejected_qty) AS rejected
FROM manufacturing_data
GROUP BY doc_date
ORDER BY rejected DESC
LIMIT 5;

-- Employee Production Ranking --
SELECT emp_name,
concat(ROUND(SUM(produced_qty)/1000000,2),'M') AS Total_Produced,
Row_Number() OVER (ORDER BY SUM(produced_qty) DESC ) AS production_rank
FROM manufacturing_data
GROUP BY emp_name;




