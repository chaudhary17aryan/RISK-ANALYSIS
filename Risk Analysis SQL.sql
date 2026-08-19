Create database Risk;
use risk;

Select * from branchs;
select * from collection_activity;
select * from credit_scores;
select * from customers;
select * from dates;
select * from loan_offers;
select * from loans;
select * from repayments;

# Data Cleaning :-


set sql_safe_updates=0;

Select * from branchs;
describe branchs;

select * from collection_Activity;
describe collection_Activity;

alter table collection_Activity
modify activity_Date date;

alter table collection_activity
modify amount_recovered float;

select * from credit_scores;
describe credit_scores;

alter table credit_scores
modify score_date date;

select * from customers;
describe customers;

alter table customers
modify gender varchar(10);

alter table customers
modify date_of_birth date;

alter table customers
drop column customer_id;

alter table customers
modify credit_score decimal(7,2);

select * from customers;
alter table customers

modify customer_since_date date;
select * from dates;

describe dates;
alter table dates

modify date date;
describe dates;

select * from loan_offers;
describe loan_offers;

select * from loans;
describe loans;

alter table loans
modify  disbursement_date date;

select * from repayments;
describe repayments;

select * from customers;
UPDATE CUSTOMERS
SET CUSTOMER_ID= REPLACE(customer_id, '%',' ') ;

#data cleaning complete

#problems:-

-- List all branches in the "West" region.

select * from branchs
where region='west';

-- Retrieve all customers with employment_type = "Salaried".

select * from customers
where employment_type = "Salaried";

-- Find all loans with loan_amount greater than 1,000,000.

selecT * from loans
where loan_amount > 1000000;

-- List the distinct loan_type values in the loans table.

select distinct(loan_type) from loans;

-- Retrieve all repayments where payment_status = "Missed".

select * from repayments
where payment_status ='Missed';

-- Find all customers with credit_score below 600.

select * from credit_scores
where credit_score<600;

-- List all loans disbursed in 2024, sorted by disbursement_date.

select * from loans
where disbursement_date>'2023-12-31'
order by disbursement_date;

-- Retrieve all collection_activity records where outcome = "Payment Received".

select * from collection_activity
where outcome = "payment received";

-- Count how many loans fall into each loan_status category.

select  loan_Status,
count(loan_status) as total_Status from loans
group by  loan_Status;

-- List all loan officers working at branch_id = 3.

select * from loans;
select * from loans
where branch_id=3;


-- Intermediate
Select * from branchs;
select * from collection_activity;
select * from credit_scores;
select * from customers;
select * from dates;
select * from loan_offers;
select * from loans;
select * from repayments;

-- Find the total loan_amount disbursed by each branch.

select b.branch_name,
sum(l.loan_amount) as total_Loan_Amount 
from loans  as l
right join branchs as b
on b.branch_id=l.branch_id
group by b.branch_name;

-- Calculate the average interest_rate_pct for each risk_category.

select risk_category,
avg(interest_rate_pct) as avg_intereset from loans
group by risk_category;
select * from loans;
use risk;

-- For each loan_type, find the number of loans and total collateral_value.

select loan_type,
count(loan_type) as total_loans , sum(collateral_value) as total_Collateral_value from loans
group by loan_type;
select * from loans;

-- List the top 10 customers by annual_income, along with their loan details.

select c.first_name,
c.last_name,
l.loan_id,
l.loan_type,
l.loan_status,
sum(annual_income) as total_Annual_income from customers c
right join branchs b
on c.city=b.city
join loans l
on b.branch_id=l.branch_id
group by c.first_name,
c.last_name,
l.loan_id,
l.loan_type,
l.loan_status
order by total_annual_income desc;

-- Count the number of NPA loans (npa_flag = TRUE) per branch.

select count(npa_flag) as total_count_npa_flag
from loans
where npa_flag="true";

-- Sum amount_recovered per loan_id from collection activity, keeping only loans with more than 50,000 recovered.

select 
l.loan_id,
sum(ca.amount_recovered ) as total_recovered 
from collection_Activity as ca
right join loans as l
on l.loan_id=ca.loan_id
group by l.loan_id
having total_recovered  > 500000;

-- Find the average days_late for repayments, grouped by dpd_bucket.

select * from repayments;
select dpd_bucket,
avG(days_late) as avg_days_late from repayments
group by dpd_bucket;

-- List every loan with its branch name and the officer's full name

select 
lo.first_name,
lo.last_name,
b.branch_name,
c.loan_type
from loan_offers lo
left join loans c
on c.officer_id =lo.officer_id
join branchs b
on b.branch_id= c.branch_id;




-- Find which month had the highest number of loan disbursements.

Select monthname(disbursement_date ) as Months , sum(loan_amount) as Total_loan_amount from loans
group by Months
order by Total_loan_amount desc
limit 1;



-- Label each loan a value segment (High/Mid/Low) using CASE, then count loans per segment.

select * ,
case
	when loan_amount > 800000 then " high"
    when loan_amount > 500000 then "mid"
    else "low"
end as value_sigments from loans;

-- Advanced

-- Rank customers within each branch by total loan_amount disbursed, using a window function.

Select c.first_name,
c.last_name,
b.branch_name,
sum(l.loan_amount) as total_loan_amount ,
rank() over(partition by branch_name order by sum(l.loan_amount)  desc) as rank_number
from loans l
right join customers c
on l.customer_id=c.customer_id
join branchs b
on b.branch_id=l.branch_id
group by c.first_name,
c.last_name,
b.branch_name;

-- Calculate a running (cumulative) monthly total of loan disbursement value.

select monthname(disbursement_date),
sum(loan_amount) as total_loan_amount , rank() over(partition by monthname(disbursement_date ) order by sum(loan_amount) ) as monthly from loans
group by monthname(disbursement_date);

-- Calculate the NPA rate (%) for each risk_category.

select risk_category,
 count( case when npa_flaG= 'true' then 1   end )*100 /count(npa_flag) as npa_rate from  loans
 group by risk_Category;


-- Find each customer's most recent credit_score using a CTE.

select * from (select  customer_id, first_name , last_name , credit_score,
				row_number() over(partition by customer_id order by credit_score desc) as Row_num
				from customers) as ABC
where row_num=1;
                                
-- Find loans where interest_rate_pct is higher, than the average rate, for that loan_type, using a correlated subquery.

select loan_type,interest_Rate_pct from loans L1
where  interest_Rate_pct > (select avg(interest_Rate_pct) from loans L2
							where L2.loan_type=L1.loan_type);
						
-- Find the earliest collection activity recorded for each defaulted loan, using ROW_NUMBER().

SELECT 
activity_date,
 row_number() over(partition by loan_id
 order by activity_date asc) AS  EARLIEST_COLLECTION 
 FROM COLLECTION_ACTIVITY;

-- Find loan officers whose portfolio NPA rate is above the overall average NPA rate

select * from loan_offers;
select lo.first_name,
lo.last_name, 
lo.officer_id,
count(case when l.NPA_flag= 'TRUE' then 1 end )*100.0/ count(l.NPA_flag) as NPA_Rate
from loans l
right join loan_offers lo
on lo.officer_id = l.officer_id
group by lo.first_name,
lo.last_name, 
lo.officer_id
having NPA_Rate > (select count(case when l.NPA_flag= 'TRUE' then 1 end )*100.0/ count(l.NPA_flag) from loans l);
