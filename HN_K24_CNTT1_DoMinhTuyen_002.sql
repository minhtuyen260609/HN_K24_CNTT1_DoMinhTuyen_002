create database HN_K24_CNTT1_DoMinhTuyen_002;
use HN_K24_CNTT1_DoMinhTuyen_002;

create table Customers (
customer_id varchar(10) primary key,
full_name varchar(100) not null,
phone_number varchar(15) unique not null,
email varchar(100),
join_date date
);

create table Insurance_Packages (
package_id varchar(10) primary key,
package_name varchar(100) not null,
max_limit decimal(15,0) check (max_limit > 0),
base_premium decimal(15,0) not null
);

create table Policies (
policy_id varchar(10) primary key,
customer_id varchar(10),
package_id varchar(10),
start_date date not null,
end_date date not null,
status varchar(20) check (status in ('Active','Expired','Cancelled')),
foreign key (customer_id) references Customers(customer_id),
foreign key (package_id) references Insurance_Packages(package_id)
);

create table Claims (
claim_id varchar(10) primary key,
policy_id varchar(6),
claim_date date not null,
claim_amount decimal(15,0) check (claim_amount > 0),
status varchar(20) check (status in ('Pending','Approved','Rejected')),
foreign key (policy_id) references Policies(policy_id)
);

create table Claim_Processing_Log (
log_id varchar(10) primary key,
claim_id varchar(10),
action_detail varchar(255),
recorded_at datetime,
processor varchar(50),
foreign key (claim_id) references Claims(claim_id)
);

insert into Customers(customer_id, full_name,phone_number, email, join_date) value
('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

insert into Insurance_Packages(package_id, package_name, max_limit, base_premium) value
('PKG01','Bảo hiểm sức khỏe GOLD',500000000,5000000),
('PKG02','Bảo hiểm ô tô Liberty',1000000000,15000000),
('PKG03','Bảo hiểm nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm du lịch quốc tế',100000000,1000000),
('PKG05','Bảo hiểm tai nạn 24/7',200000000,2500000);

insert into Policies(policy_id, customer_id, package_id, start_date, end_date, status) value
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');

insert into Claims(claim_id, policy_id, claim_amount, status) value
('CLM901','POL102','2024-06-15',12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM904','POL105','2026-01-15',2000000,'Rejected'),
('CLM905','POL102','2025-02-10',120000000,'Approved');

insert into Claim_Processing_Log(log_id, claim_id, action_detail, recorded_at, processor) value
('L001','CLM901','Đã chấp nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');

update Insurance_Packages
set base_premium = base_premium * 1.15
where max_limit > 500000000;

delete from Claim_Processing_Log
where recorded_at < '2025-06-20';
-- Phan 2
-- c1
select * from Policies
where status = 'Active' and year(end_date) = 2026;
-- c2
select full_name,email from Customers
where full_name like '%Hoang%' and year(join_date) >= 2025;
-- c3
select * from Claims
order by  claim_amount DESC 
limit 3 offset 1;

-- Phan 3
-- c1
select c.full_name, i.package_name, p.start_date, cl.claim_amount
from Policies p
join Customers c on p.customer_id = c.customer_id
join Insurance_Packages i on p.package_id = i.package_id
left join Claims cl on p.policy_id = cl.policy_id;
-- c2
select c.full_name, sum(cl.claim_amount) as total_paid
from Customers c
join Policies p on c.customer_id = p.customer_id
join Claims cl on p.policy_id = cl.policy_id
where cl.status = 'Approved'
group by c.customer_id having total_paid > 50000000;
-- c3
select i.package_name, COUNT(p.policy_id) AS total_customers
from Insurance_Packages i
join Policies p on i.package_id = p.package_id
group by i.package_id
order by total_customers DESC limit 1;

-- phan 4
create index idx_policy_status_date on Policies(status,start_date);
create view vw_customer_summary as
select c.full_name,
count(p.policy_id) as total_policies,
sum(i.base_premium) as total_premium
from Customers c
left join Policies p on c.customer_id = p.customer_id
left join Insurance_Packages i on p.package_id = i.package_id
group by c.customer_id;

