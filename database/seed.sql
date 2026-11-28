USE autocare_db;

INSERT INTO users(username, password_hash, role) VALUES
('admin', 'pbkdf2:sha256:10000$On19Ve7becOTYY24$61e51ae2815600d71e1e7da2d85c84e2877b4038f8a509093eada722aed0efac', 'admin'),
('mechanic1', 'pbkdf2:sha256:10000$k8hJhjaYnyezuehZ$ddfb7a65ad01862dc194fc2faa4dd7354e4c8a55d627c0dbe5f2d955ee345e2a', 'mechanic'),
('mechanic2', 'pbkdf2:sha256:10000$k8hJhjaYnyezuehZ$ddfb7a65ad01862dc194fc2faa4dd7354e4c8a55d627c0dbe5f2d955ee345e2a', 'mechanic'),
('customer1', 'pbkdf2:sha256:10000$LEy36N9qlmKu8PFt$8aa1d990b8de042b1a06b7d866f090faeb35589e7bf2d81d97ab824f2b353c1d', 'customer');

INSERT INTO staff(user_id, first_name, last_name, phone, email, position, is_mechanic) VALUES
(NULL,'Rajesh','Kumar','9800000001','rajesh.admin@autocare.local','Workshop Manager',FALSE),
(2,'Arjun','Patel','9800000002','arjun.patel@autocare.local','Senior Mechanic',TRUE),
(3,'Meera','Sharma','9800000003','meera.sharma@autocare.local','Diagnostic Mechanic',TRUE),
(NULL,'Kiran','Rao','9800000004','kiran.rao@autocare.local','Spare Parts Executive',FALSE),
(NULL,'Neha','Iyer','9800000005','neha.iyer@autocare.local','Service Advisor',FALSE),
(NULL,'Vikram','Singh','9800000006','vikram.singh@autocare.local','Mechanic',TRUE);

INSERT INTO customers(user_id, first_name, last_name, phone, email, address) VALUES
(4,'Aarav','Sharma','9700000001','aarav@example.com','12 Lake Road, Bengaluru'),
(NULL,'Ananya','Iyer','9700000002','ananya@example.com','45 MG Road, Bengaluru'),
(NULL,'Vishal','Patel','9700000003','vishal@example.com','8 Hebbal, Bengaluru'),
(NULL,'Sneha','Reddy','9700000004','sneha@example.com','22 Whitefield, Bengaluru'),
(NULL,'Rohan','Das','9700000005','rohan@example.com','70 Indiranagar, Bengaluru'),
(NULL,'Kavya','Nair','9700000006','kavya@example.com','5 Koramangala, Bengaluru'),
(NULL,'Aditya','Joshi','9700000007','aditya@example.com','31 Jayanagar, Bengaluru'),
(NULL,'Nisha','Gupta','9700000008','nisha@example.com','16 BTM Layout, Bengaluru'),
(NULL,'Kabir','Singh','9700000009','kabir@example.com','9 HSR Layout, Bengaluru'),
(NULL,'Isha','Kapoor','9700000010','isha@example.com','25 Marathahalli, Bengaluru'),
(NULL,'Nikhil','Verma','9700000011','nikhil@example.com','18 Banashankari, Bengaluru'),
(NULL,'Priya','Menon','9700000012','priya@example.com','44 Richmond Road, Bengaluru'),
(NULL,'Armaan','Khan','9700000013','armaan@example.com','52 Ulsoor, Bengaluru'),
(NULL,'Divya','Bhat','9700000014','divya@example.com','11 Vijayanagar, Bengaluru'),
(NULL,'Manoj','Rao','9700000015','manoj@example.com','33 Rajajinagar, Bengaluru'),
(NULL,'Tara','Mishra','9700000016','tara@example.com','27 Yelahanka, Bengaluru'),
(NULL,'Sameer','Ali','9700000017','sameer@example.com','14 Electronic City, Bengaluru'),
(NULL,'Lakshmi','Pillai','9700000018','lakshmi@example.com','39 JP Nagar, Bengaluru'),
(NULL,'Dev','Chatterjee','9700000019','dev@example.com','21 Domlur, Bengaluru'),
(NULL,'Pooja','Kulkarni','9700000020','pooja@example.com','48 Bellandur, Bengaluru');

INSERT INTO vehicles(customer_id, registration_number, make, model, manufacture_year, vin, color) VALUES
(1,'KA01AB1001','Maruti','Swift',2021,'MA3EWDE1S00100001','Red'),
(1,'KA01AB1002','Honda','City',2019,'HMRGG2A18K100002','Silver'),
(2,'KA02CD2001','Hyundai','i20',2022,'MALBK51BLM200001','Blue'),
(3,'KA03EF3001','Tata','Nexon',2020,'MAT627227L300001','White'),
(4,'KA04GH4001','Toyota','Innova',2018,'MBJBB3EM9J400001','Black'),
(5,'KA05IJ5001','Kia','Seltos',2023,'MZBECT3BA5000001','Grey'),
(6,'KA06KL6001','Honda','Amaze',2021,'HMRGC8A22M600001','Blue'),
(7,'KA07MN7001','Mahindra','XUV700',2022,'MA1XL2LXKN700001','Red'),
(8,'KA08OP8001','Maruti','Baleno',2020,'MBHCZC51S0800001','White'),
(9,'KA09QR9001','Hyundai','Creta',2021,'MALPA81XLMM90001','Orange'),
(10,'KA10ST1001','Volkswagen','Virtus',2023,'WVWZZZ6RZP100001','Silver'),
(11,'KA11UV1101','Toyota','Fortuner',2019,'MBJFR22G1K110001','White'),
(12,'KA12WX1201','Mahindra','Thar',2022,'MA1WA2WKPN120001','Green'),
(13,'KA13YZ1301','Tata','Punch',2023,'MAT627501L130001','Yellow'),
(14,'KA14AB1401','Maruti','Ertiga',2020,'MA3EBV410S140001','Silver'),
(15,'KA15CD1501','Skoda','Kushaq',2022,'TMBLA7NW7N150001','Blue'),
(16,'KA16EF1601','MG','Hector',2021,'MGH2D4FJ6M160001','Black'),
(17,'KA17GH1701','Nissan','Magnite',2022,'MDHNB4A55N170001','Orange'),
(18,'KA18IJ1801','Renault','Kiger',2021,'MEEBNCB80R180001','Red'),
(19,'KA19KL1901','Jeep','Compass',2020,'MCA012345K190001','Grey'),
(20,'KA20MN2001','Honda','Jazz',2019,'HMRGK3870L200001','White'),
(2,'KA21OP2101','Maruti','Dzire',2018,'MA3FJEB1S0210001','Brown'),
(5,'KA22QR2201','Hyundai','Venue',2021,'MALFC81ULL220001','Blue'),
(8,'KA23ST2301','Toyota','Glanza',2022,'MBHFZ63ELT230001','White'),
(12,'KA24UV2401','Kia','Carens',2023,'MZBGP413AN240001','Silver'),
(15,'KA25WX2501','Maruti','Brezza',2022,'MA3NYFJ1S0250001','Red');

INSERT INTO service_categories(category_name, description) VALUES
('Routine Maintenance','Periodic and preventive service'),
('Engine','Engine diagnostics and repair'),
('Brakes','Brake systems and safety'),
('Tyres','Tyre fitting and alignment'),
('Electrical','Electrical and electronic systems'),
('Air Conditioning','Climate control systems'),
('Suspension','Suspension and ride quality'),
('Transmission','Gearbox and clutch'),
('Body Repair','Dents and body restoration'),
('Cleaning','Wash and detailing');

INSERT INTO services(category_id, service_name, description, standard_price, estimated_minutes) VALUES
(1,'Basic Service','Oil and filter inspection',2499,60),(1,'Premium Service','Full periodic maintenance',4999,120),
(2,'Engine Diagnostics','Fault code and engine inspection',1499,45),(2,'Engine Oil Change','Oil and filter replacement',1999,45),
(3,'Brake Pad Replacement','Replace front brake pads',3499,90),(3,'Brake Fluid Flush','Replace brake fluid',1299,45),
(4,'Wheel Alignment','Four-wheel alignment',999,40),(4,'Tyre Rotation','Rotate and inspect tyres',699,30),
(5,'Battery Replacement','Replace automotive battery',5999,30),(5,'Alternator Inspection','Alternator output check',1299,60),
(6,'AC Service','Clean and recharge AC system',2499,90),(7,'Shock Absorber Replacement','Replace shock absorbers',4999,120),
(8,'Clutch Inspection','Inspect clutch assembly',1799,75),(9,'Dent Repair','Minor dent restoration',2999,180),
(10,'Full Wash','Exterior and interior wash',799,40);

INSERT INTO suppliers(supplier_name, contact_name, phone, email, address) VALUES
('AutoSpare India','Ramesh Kumar','9811000001','supply1@autospare.in','Peenya, Bengaluru'),
('Precision Parts Co','Sana Ali','9811000002','supply2@precision.in','Bommasandra, Bengaluru'),
('Central Lubricants','Venu Nair','9811000003','supply3@centrallube.in','Whitefield, Bengaluru'),
('BrakeTech Systems','Ajay Rao','9811000004','supply4@braketech.in','Electronic City, Bengaluru'),
('TyreMart Wholesale','Megha Joshi','9811000005','supply5@tyremart.in','Jayanagar, Bengaluru');

INSERT INTO spare_parts(part_code, part_name, description, unit_price, current_stock, reorder_level) VALUES
('ENG-OIL-5W30','Engine Oil 5W30','Synthetic engine oil',750,60,15),
('OIL-FLT-001','Oil Filter','Standard oil filter',450,35,10),
('AIR-FLT-001','Air Filter','Engine air filter',650,25,8),
('BRK-PAD-001','Brake Pad Set','Front brake pad set',2200,12,5),
('BRK-FLD-001','Brake Fluid','DOT 4 brake fluid',650,18,5),
('BAT-44AH','Car Battery 44Ah','Maintenance-free battery',4800,8,3),
('SPK-PLG-001','Spark Plug','Iridium spark plug',800,30,10),
('BELT-001','Drive Belt','Serpentine drive belt',1800,10,4),
('SHCK-001','Shock Absorber','Front shock absorber',3200,6,3),
('CLCH-KT-001','Clutch Kit','Clutch replacement kit',6500,4,2),
('TYR-195','Tyre 195/65R15','All-season tyre',5200,16,4),
('WPR-BLD-001','Wiper Blade','Dual wiper blade',900,20,6),
('AC-FLT-001','Cabin Filter','Cabin air filter',550,24,8),
('COOL-001','Coolant','Long-life coolant',800,22,8),
('LAM-LED-001','LED Headlamp','Replacement headlamp',2400,7,3);

INSERT INTO appointments(customer_id, vehicle_id, appointment_datetime, status, notes) VALUES
(1,1,'2026-01-08 09:30:00','completed','Periodic service'),
(1,2,'2026-02-10 11:00:00','completed','Brake inspection'),
(2,3,'2026-02-18 10:00:00','completed','Oil change'),
(3,4,'2026-03-05 09:00:00','completed','AC service'),
(4,5,'2026-03-12 14:00:00','completed','Tyre alignment'),
(5,6,'2026-04-02 10:30:00','completed','Engine diagnostics'),
(6,7,'2026-04-15 12:00:00','completed','Battery issue'),
(7,8,'2026-05-06 09:30:00','completed','Full service'),
(8,9,'2026-05-20 15:00:00','completed','Clutch inspection'),
(9,10,'2026-06-03 10:00:00','completed','Wheel alignment'),
(10,11,'2026-06-18 11:30:00','completed','Brake pad replacement'),
(11,12,'2026-07-01 09:00:00','completed','Suspension noise'),
(12,13,'2026-07-14 16:00:00','completed','Electrical check'),
(13,14,'2026-08-04 10:00:00','completed','Tyre replacement'),
(14,15,'2026-08-19 13:00:00','completed','Premium service'),
(15,16,'2026-09-07 09:30:00','completed','AC not cooling'),
(16,17,'2026-09-22 11:00:00','completed','Battery replacement'),
(17,18,'2026-10-05 14:30:00','completed','Engine oil change'),
(18,19,'2026-10-16 10:30:00','completed','Dent repair'),
(19,20,'2026-11-03 12:00:00','completed','Full wash'),
(20,21,'2026-11-09 09:00:00','completed','Premium service'),
(2,22,'2026-11-12 10:30:00','completed','Brake fluid flush'),
(5,23,'2026-11-14 15:00:00','scheduled','Routine check'),
(8,24,'2026-11-17 11:00:00','confirmed','Oil change'),
(12,25,'2026-11-19 09:30:00','scheduled','Wheel alignment'),
(3,4,'2026-11-20 13:00:00','confirmed','Engine inspection'),
(7,8,'2026-11-21 10:00:00','scheduled','Battery inspection'),
(10,11,'2026-11-23 12:30:00','scheduled','General service'),
(14,15,'2026-11-24 09:00:00','cancelled','Customer rescheduled'),
(20,21,'2026-11-26 15:30:00','scheduled','Clutch check');

INSERT INTO work_orders(appointment_id, vehicle_id, mechanic_id, status, received_at, started_at, completed_at, odometer_reading) VALUES
(1,1,2,'completed','2026-01-08 09:45:00','2026-01-08 10:00:00','2026-01-08 12:00:00',18200),
(2,2,3,'completed','2026-02-10 11:10:00','2026-02-10 11:30:00','2026-02-10 14:00:00',44500),
(3,3,2,'completed','2026-02-18 10:10:00','2026-02-18 10:30:00','2026-02-18 11:30:00',22000),
(4,4,3,'completed','2026-03-05 09:10:00','2026-03-05 09:30:00','2026-03-05 12:00:00',51000),
(5,5,6,'completed','2026-03-12 14:10:00','2026-03-12 14:30:00','2026-03-12 15:30:00',12800),
(6,6,2,'completed','2026-04-02 10:40:00','2026-04-02 11:00:00','2026-04-02 13:00:00',36000),
(7,7,3,'completed','2026-04-15 12:10:00','2026-04-15 12:30:00','2026-04-15 13:20:00',27500),
(8,8,6,'completed','2026-05-06 09:40:00','2026-05-06 10:00:00','2026-05-06 13:00:00',33000),
(9,9,2,'completed','2026-05-20 15:10:00','2026-05-20 15:30:00','2026-05-20 17:30:00',24000),
(10,10,3,'completed','2026-06-03 10:10:00','2026-06-03 10:30:00','2026-06-03 11:30:00',15000),
(11,11,6,'completed','2026-06-18 11:40:00','2026-06-18 12:00:00','2026-06-18 14:00:00',62000),
(12,12,2,'completed','2026-07-01 09:10:00','2026-07-01 09:30:00','2026-07-01 12:30:00',18000),
(13,13,3,'completed','2026-07-14 16:10:00','2026-07-14 16:30:00','2026-07-14 18:00:00',21000),
(14,14,6,'completed','2026-08-04 10:10:00','2026-08-04 10:30:00','2026-08-04 12:30:00',29000),
(15,15,2,'completed','2026-08-19 13:10:00','2026-08-19 13:30:00','2026-08-19 16:00:00',34000),
(16,16,3,'completed','2026-09-07 09:40:00','2026-09-07 10:00:00','2026-09-07 12:00:00',27000),
(17,17,6,'completed','2026-09-22 11:10:00','2026-09-22 11:30:00','2026-09-22 12:20:00',19000),
(18,18,2,'completed','2026-10-05 14:40:00','2026-10-05 15:00:00','2026-10-05 16:30:00',32000),
(19,19,3,'completed','2026-10-16 10:40:00','2026-10-16 11:00:00','2026-10-16 14:30:00',41000),
(20,20,6,'completed','2026-11-03 12:10:00','2026-11-03 12:30:00','2026-11-03 13:30:00',39000),
(21,21,2,'completed','2026-11-09 09:10:00','2026-11-09 09:30:00','2026-11-09 12:00:00',48000),
(22,22,3,'completed','2026-11-12 10:40:00','2026-11-12 11:00:00','2026-11-12 12:00:00',25000),
(23,23,2,'pending','2026-11-14 15:10:00',NULL,NULL,20000),
(24,24,6,'in_progress','2026-11-17 11:10:00','2026-11-17 11:30:00',NULL,17000),
(25,25,3,'pending','2026-11-19 09:40:00',NULL,NULL,23000);

INSERT INTO work_order_services(work_order_id, service_id, quantity, unit_price) VALUES
(1,1,1,2499),(2,5,1,3499),(3,4,1,1999),(4,11,1,2499),(5,7,1,999),
(6,3,1,1499),(7,9,1,5999),(8,2,1,4999),(9,13,1,1799),(10,7,1,999),
(11,5,1,3499),(12,12,1,4999),(13,5,1,1299),(14,4,1,1999),(15,2,1,4999),
(16,11,1,2499),(17,9,1,5999),(18,4,1,1999),(19,14,1,2999),(20,15,1,799),
(21,2,1,4999),(22,6,1,1299),(23,1,1,2499),(24,4,1,1999),(25,7,1,999);

INSERT INTO purchase_orders(supplier_id, status, order_date, expected_date, received_date) VALUES
(1,'received','2026-01-03','2026-01-08','2026-01-08'),(2,'received','2026-03-10','2026-03-15','2026-03-15'),
(3,'received','2026-05-08','2026-05-12','2026-05-12'),(4,'received','2026-07-01','2026-07-06','2026-07-06'),
(5,'received','2026-09-02','2026-09-08','2026-09-08'),(1,'ordered','2026-11-20','2026-11-30',NULL);

INSERT INTO purchase_order_items(purchase_order_id, spare_part_id, quantity, unit_cost) VALUES
(1,1,30,650),(1,2,20,390),(1,3,15,580),(2,4,8,1900),(2,5,10,550),
(3,6,5,4200),(3,7,20,700),(3,14,12,680),(4,8,6,1550),(4,9,4,2800),
(5,10,3,5700),(5,11,8,4600),(6,12,10,780),(6,13,12,480),(6,15,4,2100);

INSERT INTO parts_used(work_order_id, spare_part_id, quantity, unit_price) VALUES
(1,1,4,750),(1,2,1,450),(2,4,1,2200),(3,1,4,750),(3,2,1,450),
(4,13,1,550),(4,14,2,800),(5,11,1,5200),(6,3,1,650),(7,6,1,4800),
(8,1,5,750),(8,2,1,450),(9,10,1,6500),(10,11,1,5200),(11,4,1,2200),
(12,9,2,3200),(13,12,1,900),(14,11,2,5200),(15,1,5,750),(16,13,1,550),
(17,6,1,4800),(18,1,4,750),(18,2,1,450),(19,15,1,2400),(21,1,5,750);

INSERT INTO invoices(work_order_id, invoice_number, invoice_date, subtotal, tax_amount, discount_amount, total_amount, status) VALUES
(1,'INV-2026-0001','2026-01-09',3699,370,0,4069,'paid'),
(2,'INV-2026-0002','2026-02-11',5699,570,0,6269,'paid'),
(3,'INV-2026-0003','2026-02-19',3799,380,0,4179,'paid'),
(4,'INV-2026-0004','2026-03-06',3650,365,0,4015,'paid'),
(5,'INV-2026-0005','2026-03-13',6199,620,0,6819,'paid'),
(6,'INV-2026-0006','2026-04-03',2149,215,0,2364,'paid'),
(7,'INV-2026-0007','2026-04-16',10799,1080,0,11879,'paid'),
(8,'INV-2026-0008','2026-05-07',9499,950,0,10449,'paid'),
(9,'INV-2026-0009','2026-05-21',8299,830,0,9129,'paid'),
(10,'INV-2026-0010','2026-06-04',6199,620,0,6819,'paid'),
(11,'INV-2026-0011','2026-06-19',5699,570,0,6269,'paid'),
(12,'INV-2026-0012','2026-07-02',11399,1140,0,12539,'paid'),
(13,'INV-2026-0013','2026-07-15',2199,220,0,2419,'paid'),
(14,'INV-2026-0014','2026-08-05',12399,1240,0,13639,'paid'),
(15,'INV-2026-0015','2026-08-20',8749,875,0,9624,'paid'),
(16,'INV-2026-0016','2026-09-08',3049,305,0,3354,'partially_paid'),
(17,'INV-2026-0017','2026-09-23',10799,1080,0,11879,'paid'),
(18,'INV-2026-0018','2026-10-06',6199,620,0,6819,'paid'),
(19,'INV-2026-0019','2026-10-17',5399,540,0,5939,'issued'),
(20,'INV-2026-0020','2026-11-04',799,80,0,879,'paid'),
(21,'INV-2026-0021','2026-11-10',8749,875,0,9624,'partially_paid'),
(22,'INV-2026-0022','2026-11-13',1299,130,0,1429,'issued');

INSERT INTO payments(invoice_id, amount, payment_date, method, reference_number) VALUES
(1,4069,'2026-01-09 15:00:00','upi','UPI1001'),(2,6269,'2026-02-12 12:00:00','card','CARD1002'),
(3,4179,'2026-02-20 10:00:00','cash','CASH1003'),(4,4015,'2026-03-07 14:00:00','bank_transfer','BANK1004'),
(5,6819,'2026-03-14 15:00:00','card','CARD1005'),(6,2364,'2026-04-04 11:00:00','upi','UPI1006'),
(7,11879,'2026-04-17 12:00:00','bank_transfer','BANK1007'),(8,10449,'2026-05-08 16:00:00','card','CARD1008'),
(9,9129,'2026-05-22 13:00:00','upi','UPI1009'),(10,6819,'2026-06-05 10:00:00','cash','CASH1010'),
(11,6269,'2026-06-20 12:00:00','upi','UPI1011'),(12,12539,'2026-07-03 11:00:00','bank_transfer','BANK1012'),
(13,2419,'2026-07-16 17:00:00','card','CARD1013'),(14,13639,'2026-08-06 14:00:00','upi','UPI1014'),
(15,9624,'2026-08-21 12:00:00','bank_transfer','BANK1015'),(16,2000,'2026-09-09 10:00:00','cash','CASH1016'),
(17,11879,'2026-09-24 15:00:00','upi','UPI1017'),(18,6819,'2026-10-07 11:00:00','card','CARD1018'),
(20,879,'2026-11-05 13:00:00','cash','CASH1020'),(21,5000,'2026-11-11 14:00:00','upi','UPI1021');
