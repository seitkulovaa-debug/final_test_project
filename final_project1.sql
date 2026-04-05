create database final_project;
set sql_safe_updates = 0;
update customers SET Gender = NULL where Gender ='';
update customers SET Age = NULL where Gender ='';
update customers SET Gender = NULL
where Gender ='' or Gender is null or length(trim(gender))=0;
update customers SET Age = NULL
where Age ='' or Age is null or length(trim(gender))=0;
alter table Customers modify Age INT NULL;
select * from Customers;

create table Transactions
(date_new date,
Id_check INT,
ID_client INT,
Count_products decimal(10,3),
Sum_payment decimal(10,2));

load data infile "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\transactions_final.xlsx - TRANSACTIONS.csv"
into table transactions
fields terminated by ','
lines terminated by '\n'
ignore 1 rows;

select * from Transactions;

with monthly_stats as (
    select 
        `ID_client`,
        count(distinct substring(`date_new`, 4, 7)) as active_months,
        avg(`Sum_payment`) as avg_check,
        count(`Id_check`) as total_ops,
        sum(`Sum_payment`) as total_revenue
    from transactions
    where `date_new` like '%2015%' or `date_new` like '%2016%'
    group by `ID_client`
)
select 
    `ID_client`,
    avg_check,
    total_revenue / 12 as avg_monthly_revenue,
    total_ops
from monthly_stats
where active_months = 12;

select 
    substring(`date_new`, 4, 7) as month_year,
    avg(`Sum_payment`) as avg_check,
    count(`Id_check`) / count(distinct `ID_client`) as avg_ops_per_client,
    count(distinct `ID_client`) as active_clients,
    count(`Id_check`) / (select count(*) from transactions) as ops_share,
    sum(`Sum_payment`) / (select sum(`Sum_payment`) from transactions) as revenue_share
from transactions
group by month_year
order by right(month_year, 4), left(month_year, 2);

select 
    substring(t.`date_new`, 4, 7) as month_year,
    c.`Gender`,
    count(t.`Id_check`) as ops_count,
    count(t.`Id_check`) * 100 / sum(count(t.`Id_check`)) over(partition by substring(t.`date_new`, 4, 7)) as gender_ops_percent,
    sum(t.`Sum_payment`) * 100 / sum(sum(t.`Sum_payment`)) over(partition by substring(t.`date_new`, 4, 7)) as gender_spending_percent
from transactions t
left join customers c on t.`ID_client` = c.`Id_client`
group by month_year, c.`Gender`
order by right(month_year, 4), left(month_year, 2);

with age_logic as (
    select 
        case 
            when `Age` is null then 'no data'
            when `Age` between 0 and 9 then '0-10'
            when `Age` between 10 and 19 then '10-20'
            when `Age` between 20 and 29 then '20-30'
            when `Age` between 30 and 39 then '30-40'
            when `Age` between 40 and 49 then '40-50'
            when `Age` between 50 and 59 then '50-60'
            when `Age` between 60 and 69 then '60-70'
            else '70+'
        end as age_group,
        `Sum_payment`,
        `Id_check`,
        case 
            when substring(`date_new`, 4, 2) in ('01','02','03') then 1
            when substring(`date_new`, 4, 2) in ('04','05','06') then 2
            when substring(`date_new`, 4, 2) in ('07','08','09') then 3
            else 4
        end as qrtr
    from transactions t
    left join customers c on t.`ID_client` = c.`Id_client`
)
select 
    age_group,
    sum(`Sum_payment`) as total_sum,
    count(`Id_check`) as total_ops,
    qrtr as quarter,
    avg(`Sum_payment`) as avg_check_qrtr
from age_logic
group by age_group, qrtr
order by age_group, qrtr;

