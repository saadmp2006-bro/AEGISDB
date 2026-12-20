create database AegisResponse;
Use Aegisresponse;

-- Master Table creation
create table IncidentTypes(
IncidentTypeID int auto_increment not null primary key,
TypeName varchar(60) not null,
DescriptionT varchar(255));

create table Hospitals(
HospitalID int auto_increment not null primary key,
HospitalName varchar(60) not null,
Address varchar(255) not null,
City varchar(60) not null,
EmergencyCapacity int not null check(EmergencyCapacity>0),
AvailableBeds int not null check(EmergencyCapacity>=0),
TraumaLevel varchar(20) not null ,check(AvailableBeds <= EmergencyCapacity));

create table Citizens(
CitizenID int auto_increment not null primary key,
FirstName varchar(20) not null,
LastName varchar(20) not null,
Phone varchar(25) not null unique,
Address varchar(255) not null,
City varchar(60) not null,
DateOfBirth date null);

Create table Responders(
ResponderID int auto_increment not null primary key,
FirstName varchar(20) not null,
LastName varchar(20) not null,
Role varchar(50) not null,
Phone varchar(25) not null unique,
HireDate date not null,
StatusR varchar(20) not null, check(StatusR in('Available','Dispatched','Maintenance','Unavailable')));

CREATE TABLE Vehicles (
 VehicleID INT AUTO_INCREMENT PRIMARY KEY,
 VehicleNumber VARCHAR(30) NOT NULL UNIQUE,
 VehicleType VARCHAR(40) NOT NULL,
 LicensePlate VARCHAR(30) NOT NULL UNIQUE,
 StatusV VARCHAR(20) NOT NULL,
 CurrentLocation VARCHAR(100) NOT NULL,
 CHECK (StatusV IN ('Available','Dispatched','Maintenance','Unavailable'))
);

CREATE TABLE ResponseTeams (
 TeamID INT AUTO_INCREMENT PRIMARY KEY,
 TeamName VARCHAR(80) NOT NULL UNIQUE,
 TeamType VARCHAR(50) NOT NULL,
 BaseLocation VARCHAR(100) NOT NULL,
 StatusT VARCHAR(20) NOT NULL,
 CHECK (StatusT IN ('Available','On Duty','Standby','Unavailable'))
);

Create table Equipment(
EquipmentID int auto_increment not null,
EquipmentName varchar(150) not null unique,
TeamType varchar(50) not null,
BaseLocation varchar(100) not null,
StatusE varchar(20) not null,
CHECK (Status IN ('Available','On Duty','Standby','Unavailable')));

-- Transaction tables
CREATE TABLE Incidents (
 IncidentID INT AUTO_INCREMENT PRIMARY KEY,
 CitizenID INT NOT NULL,
 IncidentTypeID INT NOT NULL,
 ReportedAt DATETIME NOT NULL,
 Location VARCHAR(255) NOT NULL,
 City VARCHAR(60) NOT NULL,
 Priority VARCHAR(20) NOT NULL,
 Status VARCHAR(20) NOT NULL,
 Description VARCHAR(500) NOT NULL,
 ResolvedAt DATETIME NULL,
 CONSTRAINT fk_incident_citizen
 FOREIGN KEY (CitizenID) REFERENCES Citizens(CitizenID),
 CONSTRAINT fk_incident_type
 FOREIGN KEY (IncidentTypeID) REFERENCES IncidentTypes(IncidentTypeID),
 CHECK (Priority IN ('Critical','High','Medium','Low')),
 CHECK (Status IN ('Reported','Dispatched','In Progress','Resolved','Cancelled'))
);
CREATE TABLE TeamMembers (
 TeamID INT NOT NULL,
 ResponderID INT NOT NULL,
 AssignedFrom DATE NOT NULL,
 AssignedTo DATE NULL,
 PRIMARY KEY (TeamID, ResponderID),
 FOREIGN KEY (TeamID) REFERENCES ResponseTeams(TeamID),
 FOREIGN KEY (ResponderID) REFERENCES Responders(ResponderID),
 CHECK (AssignedTo IS NULL OR AssignedTo >= AssignedFrom)
);
CREATE TABLE Dispatches (
 DispatchID INT AUTO_INCREMENT PRIMARY KEY,
 IncidentID INT NOT NULL,
 TeamID INT NOT NULL,
 VehicleID INT NOT NULL,
 DispatchedAt DATETIME NOT NULL,
 ArrivedAt DATETIME NULL,
 CompletedAt DATETIME NULL,
 DispatchStatus VARCHAR(20) NOT NULL,
 FOREIGN KEY (IncidentID) REFERENCES Incidents(IncidentID),
 FOREIGN KEY (TeamID) REFERENCES ResponseTeams(TeamID),
 FOREIGN KEY (VehicleID) REFERENCES Vehicles(VehicleID),
 CHECK (DispatchStatus IN ('Dispatched','En Route','Arrived','Completed','Cancelled')),
 CHECK (ArrivedAt IS NULL OR ArrivedAt >= DispatchedAt),
 CHECK (CompletedAt IS NULL OR ArrivedAt IS NULL OR CompletedAt >= ArrivedAt)
);
CREATE TABLE Patients (
 PatientID INT AUTO_INCREMENT PRIMARY KEY,
 CitizenID INT NOT NULL,
 IncidentID INT NOT NULL UNIQUE,
 ConditionAtScene VARCHAR(100) NOT NULL,
 Severity VARCHAR(20) NOT NULL,
 TreatmentNotes VARCHAR(500) NOT NULL,
 FOREIGN KEY (CitizenID) REFERENCES Citizens(CitizenID),
 FOREIGN KEY (IncidentID) REFERENCES Incidents(IncidentID),
 CHECK (Severity IN ('Critical','Serious','Moderate','Minor','Stable'))
);
CREATE TABLE HospitalAdmissions (
 AdmissionID INT AUTO_INCREMENT PRIMARY KEY,
 PatientID INT NOT NULL,
 HospitalID INT NOT NULL,
 AdmissionTime DATETIME NOT NULL,
 DischargeTime DATETIME NULL,
 Department VARCHAR(80) NOT NULL,
 Outcome VARCHAR(40) NULL,
 FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
 FOREIGN KEY (HospitalID) REFERENCES Hospitals(HospitalID),
 CHECK (DischargeTime IS NULL OR DischargeTime >= AdmissionTime),
 CHECK (Outcome IS NULL OR Outcome IN ('Discharged','Admitted','Transferred','Deceased','Under Observation'))
);
CREATE TABLE VehicleEquipment (
 VehicleID INT NOT NULL,
 EquipmentID INT NOT NULL,
 Quantity INT NOT NULL CHECK (Quantity > 0),
 PRIMARY KEY (VehicleID, EquipmentID),
 FOREIGN KEY (VehicleID) REFERENCES Vehicles(VehicleID),
 FOREIGN KEY (EquipmentID) REFERENCES Equipment(EquipmentID));
 
 -- master data
 -- 3. REFERENCE DATA

INSERT INTO IncidentTypes (TypeName, DescriptionT) VALUES
('Medical Emergency','Acute illness, collapse or other medical emergency'),
('Road Traffic Accident','Vehicle collision or road-related injury'),
('Fire','Structural, commercial or vehicle fire'),
('Cardiac Emergency','Suspected cardiac event requiring urgent response'),
('Trauma','Serious physical injury requiring emergency treatment'),
('Water Rescue','Drowning, near-drowning or water-related rescue'),
('Hazardous Material','Chemical, gas or other hazardous-material incident'),
('Structural Collapse','Building or infrastructure collapse/rescue'),
('Natural Disaster','Flood, storm, heatwave or related disaster response');
 
INSERT INTO Hospitals
(HospitalName, Address, City, EmergencyCapacity, AvailableBeds, TraumaLevel) VALUES
('Jinnah Postgraduate Medical Centre (JPMC)','Rafiqui Shaheed Road, Karachi','Karachi',180,62,'Level 1'),
('Civil Hospital Karachi','Dr. Ruth Pfau Civil Hospital, Karachi','Karachi',150,48,'Level 1'),
('National Institute of Child Health (NICH)','Rafiqui Shaheed Road, Karachi','Karachi',90,31,'Level 2'),
('National Institute of Cardiovascular Diseases (NICVD)','Rafiqui H. J. Shaheed Road, Karachi','Karachi',120,27,'Level 1'),
('Abbasi Shaheed Hospital','North Nazimabad, Karachi','Karachi',110,36,'Level 2'),
('Indus Hospital & Health Network','Korangi Crossing, Karachi','Karachi',130,44,'Level 2'),
('Aga Khan University Hospital','Stadium Road, Karachi','Karachi',140,51,'Level 1'),
('Liaquat National Hospital','Stadium Road, Karachi','Karachi',125,39,'Level 1');
 

-- 4. SYNTHETIC CITIZEN DATA 

INSERT INTO Citizens (FirstName, LastName, Phone, Address, City, DateOfBirth) VALUES
('Citizen','A01','+92-300-9000001','Gulshan-e-Iqbal Block 13','Karachi','1994-02-11'),
('Citizen','A02','+92-300-9000002','North Nazimabad Block H','Karachi','1987-07-23'),
('Citizen','A03','+92-300-9000003','Clifton Block 2','Karachi','1999-11-04'),
('Citizen','A04','+92-300-9000004','PECHS Block 6','Karachi','1978-05-19'),
('Citizen','A05','+92-300-9000005','Korangi Sector 35-C','Karachi','1992-09-08'),
('Citizen','A06','+92-300-9000006','Federal B Area Block 15','Karachi','1983-12-16'),
('Citizen','A07','+92-300-9000007','Saddar','Karachi','1996-01-28'),
('Citizen','A08','+92-300-9000008','Malir Cantt','Karachi','1974-03-12'),
('Citizen','A09','+92-300-9000009','Gulistan-e-Jauhar Block 15','Karachi','2001-08-30'),
('Citizen','A10','+92-300-9000010','Orangi Town Sector 11','Karachi','1989-10-06'),
('Citizen','A11','+92-300-9000011','DHA Phase 6','Karachi','1991-06-21'),
('Citizen','A12','+92-300-9000012','Shah Faisal Colony','Karachi','1980-04-17'),
('Citizen','A13','+92-300-9000013','Nazimabad No. 2','Karachi','1997-12-02'),
('Citizen','A14','+92-300-9000014','Landhi 6','Karachi','1986-02-25'),
('Citizen','A15','+92-300-9000015','Bahadurabad','Karachi','1993-09-14'),
('Citizen','A16','+92-300-9000016','Tariq Road','Karachi','1979-11-18'),
('Citizen','A17','+92-300-9000017','Surjani Town','Karachi','1990-07-05'),
('Citizen','A18','+92-300-9000018','Gulshan-e-Maymar','Karachi','1985-01-09'),
('Citizen','A19','+92-300-9000019','Kharadar','Karachi','1998-04-27'),
('Citizen','A20','+92-300-9000020','Lyari','Karachi','1976-08-15'),
('Citizen','A21','+92-300-9000021','Gulshan-e-Iqbal Block 10','Karachi','1995-03-03'),
('Citizen','A22','+92-300-9000022','North Karachi Sector 11-B','Karachi','1982-10-29'),
('Citizen','A23','+92-300-9000023','DHA Phase 5','Karachi','1994-06-12'),
('Citizen','A24','+92-300-9000024','PECHS Block 2','Karachi','1988-01-31'),
('Citizen','A25','+92-300-9000025','Korangi Industrial Area','Karachi','1996-09-20');
 

-- 5. RESPONDERS / VEHICLES / TEAMS / EQUIPMENT
INSERT INTO Responders
(FirstName, LastName, Role, Phone, HireDate, StatusR) VALUES
('Responder','R01','Paramedic','+92-301-9100001','2023-01-15','On Duty'),
('Responder','R02','Paramedic','+92-301-9100002','2023-03-08','Available'),
('Responder','R03','EMT','+92-301-9100003','2024-02-12','On Duty'),
('Responder','R04','EMT','+92-301-9100004','2024-05-19','Available'),
('Responder','R05','Firefighter','+92-301-9100005','2022-09-10','On Duty'),
('Responder','R06','Firefighter','+92-301-9100006','2023-11-03','Available'),
('Responder','R07','Rescue Specialist','+92-301-9100007','2024-01-27','On Call'),
('Responder','R08','Paramedic','+92-301-9100008','2022-06-14','On Duty'),
('Responder','R09','EMT','+92-301-9100009','2023-07-21','Available'),
('Responder','R10','Firefighter','+92-301-9100010','2021-04-18','On Duty'),
('Responder','R11','Police Liaison','+92-301-9100011','2023-10-11','Available'),
('Responder','R12','Paramedic','+92-301-9100012','2024-06-09','On Duty'),
('Responder','R13','Rescue Specialist','+92-301-9100013','2022-12-01','Available'),
('Responder','R14','EMT','+92-301-9100014','2024-03-17','On Duty'),
('Responder','R15','Firefighter','+92-301-9100015','2022-02-24','Available'),
('Responder','R16','Paramedic','+92-301-9100016','2023-08-29','On Duty'),
('Responder','R17','EMT','+92-301-9100017','2024-04-05','Available'),
('Responder','R18','Rescue Specialist','+92-301-9100018','2023-05-13','On Duty'),
('Responder','R19','Paramedic','+92-301-9100019','2021-12-20','Available'),
('Responder','R20','Firefighter','+92-301-9100020','2022-07-07','On Duty');
 
INSERT INTO Vehicles
(VehicleNumber, VehicleType, LicensePlate, StatusV, CurrentLocation) VALUES
('AMB-KHI-01','Ambulance','RES-1122-01','Available','Gulshan-e-Iqbal'),
('AMB-KHI-02','Ambulance','RES-1122-02','Dispatched','North Nazimabad'),
('AMB-KHI-03','Ambulance','RES-1122-03','Available','Clifton'),
('AMB-KHI-04','Ambulance','RES-1122-04','Available','Korangi'),
('AMB-KHI-05','Ambulance','RES-1122-05','Maintenance','Central Workshop'),
('FIR-KHI-01','Fire Truck','RES-FIRE-01','Available','Central Fire Station'),
('FIR-KHI-02','Fire Truck','RES-FIRE-02','Dispatched','Gulshan-e-Iqbal'),
('FIR-KHI-03','Fire Truck','RES-FIRE-03','Available','North Karachi'),
('POL-KHI-01','Police Vehicle','RES-POL-01','Available','Saddar'),
('POL-KHI-02','Police Vehicle','RES-POL-02','Dispatched','Korangi'),
('RSQ-KHI-01','Rescue Vehicle','RES-RSQ-01','Available','Malir'),
('RSQ-KHI-02','Rescue Vehicle','RES-RSQ-02','Available','Clifton');
 
INSERT INTO ResponseTeams
(TeamName, TeamType, BaseLocation, StatusT) VALUES
('Alpha Medical','Medical Response','Gulshan-e-Iqbal','Available'),
('Bravo Medical','Medical Response','North Nazimabad','On Duty'),
('Central Trauma','Trauma Response','Saddar','On Duty'),
('East Fire','Fire Response','Gulshan-e-Iqbal','Available'),
('West Fire','Fire Response','Orangi Town','Standby'),
('Rapid Rescue 01','Urban Rescue','Malir','On Duty'),
('Rapid Rescue 02','Urban Rescue','Clifton','Available'),
('Water Rescue 01','Water Rescue','Clifton','Standby'),
('Hazmat Unit 01','Hazmat Response','Korangi','Available'),
('Night Medical','Medical Response','PECHS','On Duty');
 
INSERT INTO Equipment (EquipmentName, Category, QuantityAvailable, EquipmentCondition) VALUES
('Automated External Defibrillator','Cardiac',14,'Operational'),
('Portable Oxygen Cylinder','Respiratory',38,'Operational'),
('Trauma Kit','Trauma',22,'Operational'),
('Spinal Board','Trauma',16,'Operational'),
('Burn Kit','Fire/Trauma',12,'Operational'),
('Portable Suction Unit','Medical',10,'Operational'),
('Rescue Rope','Rescue',18,'Operational'),
('Hydraulic Cutter','USAR',6,'Operational'),
('Breathing Apparatus Set','Fire',14,'Operational'),
('Hazmat Protective Suit','Hazmat',10,'Operational'),
('Thermal Imaging Camera','Fire/Rescue',7,'Operational'),
('Water Rescue Float','Water Rescue',12,'Operational');
 
-- Team membership
INSERT INTO TeamMembers (TeamID, ResponderID, AssignedFrom) VALUES
(1,1,'2025-01-01'),(1,2,'2025-01-01'),
(2,3,'2025-01-01'),(2,4,'2025-01-01'),
(3,8,'2025-01-01'),(3,9,'2025-01-01'),(3,16,'2025-01-01'),
(4,5,'2025-01-01'),(4,6,'2025-01-01'),
(5,10,'2025-01-01'),(5,15,'2025-01-01'),
(6,7,'2025-01-01'),(6,13,'2025-01-01'),
(7,18,'2025-01-01'),(7,14,'2025-01-01'),
(8,18,'2025-01-01'),(8,13,'2025-01-01'),
(9,11,'2025-01-01'),(9,20,'2025-01-01'),
(10,12,'2025-01-01'),(10,17,'2025-01-01');
 

-- 6. INCIDENT DATA

INSERT INTO Incidents
(CitizenID, IncidentTypeID, ReportedAt, Location, City, Priority, Status, Description, ResolvedAt) VALUES
(1,2,'2026-01-05 08:14:00','University Road near Hassan Square','Karachi','High','Resolved','Two-vehicle collision with reported injuries','2026-01-05 10:05:00'),
(2,1,'2026-01-07 21:32:00','North Nazimabad Block H','Karachi','High','Resolved','Adult patient with acute breathing difficulty','2026-01-07 23:18:00'),
(3,4,'2026-01-10 17:46:00','Clifton Block 2','Karachi','Critical','Resolved','Suspected acute cardiac event','2026-01-10 19:12:00'),
(4,3,'2026-01-12 14:22:00','PECHS Block 6','Karachi','High','Resolved','Commercial kitchen fire with smoke exposure','2026-01-12 16:01:00'),
(5,2,'2026-01-15 09:05:00','Korangi Industrial Area','Karachi','Critical','Resolved','Industrial road collision with multiple casualties','2026-01-15 12:44:00'),
(6,1,'2026-01-18 23:18:00','Federal B Area Block 15','Karachi','Medium','Resolved','Patient fainted and sustained minor injury','2026-01-19 00:31:00'),
(7,5,'2026-01-20 18:55:00','Saddar near Empress Market','Karachi','High','Resolved','Pedestrian trauma after road incident','2026-01-20 21:07:00'),
(8,1,'2026-01-23 07:40:00','Malir Cantt vicinity','Karachi','Medium','Resolved','High fever and dehydration','2026-01-23 09:10:00'),
(9,2,'2026-01-25 16:28:00','Gulistan-e-Jauhar Block 15','Karachi','High','Resolved','Motorcycle collision with suspected fracture','2026-01-25 18:35:00'),
(10,3,'2026-01-28 03:17:00','Orangi Town Sector 11','Karachi','Critical','Resolved','Residential structure fire','2026-01-28 06:44:00'),
(11,4,'2026-02-02 11:11:00','DHA Phase 6','Karachi','Critical','Resolved','Chest pain and collapse','2026-02-02 13:02:00'),
(12,7,'2026-02-04 15:36:00','Shah Faisal Colony industrial road','Karachi','High','Resolved','Chemical odor and suspected exposure','2026-02-04 18:21:00'),
(13,2,'2026-02-08 19:44:00','Nazimabad No. 2','Karachi','High','Resolved','Vehicle collision involving three occupants','2026-02-08 21:15:00'),
(14,1,'2026-02-12 06:19:00','Landhi 6','Karachi','Medium','Resolved','Severe abdominal pain','2026-02-12 08:01:00'),
(15,5,'2026-02-16 20:08:00','Bahadurabad','Karachi','High','Resolved','Fall from height with lower-limb injury','2026-02-16 22:36:00'),
(16,1,'2026-02-20 13:50:00','Tariq Road','Karachi','Medium','Resolved','Acute migraine with vomiting','2026-02-20 15:12:00'),
(17,3,'2026-02-24 22:03:00','Surjani Town','Karachi','High','Resolved','House fire with smoke inhalation','2026-02-25 00:47:00'),
(18,9,'2026-03-01 05:42:00','Gulshan-e-Maymar','Karachi','High','Resolved','Localized flooding after intense rainfall','2026-03-01 08:32:00'),
(19,6,'2026-03-04 17:28:00','Kharadar waterfront','Karachi','Critical','Resolved','Water rescue following near-drowning','2026-03-04 19:16:00'),
(20,8,'2026-03-08 10:21:00','Lyari','Karachi','Critical','Resolved','Partial structural collapse','2026-03-08 14:08:00'),
(21,1,'2026-03-11 09:17:00','Gulshan-e-Iqbal Block 10','Karachi','Medium','Resolved','Acute allergic reaction','2026-03-11 10:51:00'),
(22,2,'2026-03-15 18:31:00','North Karachi Sector 11-B','Karachi','High','Resolved','Car collision at intersection','2026-03-15 20:22:00'),
(23,4,'2026-03-19 12:03:00','DHA Phase 5','Karachi','Critical','Resolved','Suspected cardiac event in adult','2026-03-19 13:48:00'),
(24,3,'2026-03-23 16:42:00','PECHS Block 2','Karachi','High','Resolved','Electrical fire in residential building','2026-03-23 18:50:00'),
(25,1,'2026-03-27 02:55:00','Korangi Sector 35-C','Karachi','Medium','Resolved','Acute fever and weakness','2026-03-27 04:17:00'),
(1,2,'2026-04-02 08:49:00','Shahrah-e-Faisal near Nursery','Karachi','Critical','Resolved','Multi-vehicle collision during morning traffic','2026-04-02 11:36:00'),
(2,1,'2026-04-06 20:15:00','North Nazimabad Block H','Karachi','High','Resolved','Severe respiratory distress','2026-04-06 22:01:00'),
(3,5,'2026-04-11 15:23:00','Clifton Block 2','Karachi','Medium','Resolved','Fall with suspected wrist fracture','2026-04-11 17:04:00'),
(4,3,'2026-04-16 01:39:00','PECHS Block 6','Karachi','Critical','Resolved','Warehouse fire with smoke exposure','2026-04-16 05:02:00'),
(5,7,'2026-04-21 13:12:00','Korangi Industrial Area','Karachi','Critical','Resolved','Hazardous-material exposure at industrial site','2026-04-21 16:27:00'),
(6,2,'2026-04-25 17:08:00','Federal B Area Block 15','Karachi','High','Resolved','Motorcycle collision','2026-04-25 19:11:00'),
(7,1,'2026-05-01 06:27:00','Saddar','Karachi','Medium','Resolved','Patient with severe dehydration','2026-05-01 08:06:00'),
(8,4,'2026-05-05 19:54:00','Malir Cantt vicinity','Karachi','Critical','Resolved','Chest pain with loss of consciousness','2026-05-05 21:41:00'),
(9,2,'2026-05-10 14:33:00','Gulistan-e-Jauhar Block 15','Karachi','High','Resolved','Road accident involving motorcycle and car','2026-05-10 16:47:00'),
(10,3,'2026-05-15 22:12:00','Orangi Town Sector 11','Karachi','High','Resolved','Residential fire','2026-05-16 01:10:00'),
(11,5,'2026-05-20 11:48:00','DHA Phase 6','Karachi','Medium','Resolved','Sports injury with suspected fracture','2026-05-20 13:36:00'),
(12,1,'2026-05-24 03:41:00','Shah Faisal Colony','Karachi','High','Resolved','Acute breathing difficulty','2026-05-24 05:15:00'),
(13,8,'2026-05-29 09:25:00','Nazimabad No. 2','Karachi','Critical','Resolved','Partial wall collapse after structural failure','2026-05-29 12:52:00'),
(14,2,'2026-06-03 18:06:00','Landhi 6','Karachi','High','Resolved','Two-vehicle collision','2026-06-03 20:04:00'),
(15,1,'2026-06-08 12:19:00','Bahadurabad','Karachi','Medium','Resolved','Acute gastrointestinal symptoms','2026-06-08 14:02:00'),
(16,4,'2026-06-12 07:53:00','Tariq Road','Karachi','Critical','Resolved','Suspected acute cardiac event','2026-06-12 09:46:00'),
(17,3,'2026-06-17 20:33:00','Surjani Town','Karachi','High','Resolved','Small commercial fire','2026-06-17 22:58:00'),
(18,9,'2026-06-21 16:18:00','Gulshan-e-Maymar','Karachi','High','Resolved','Urban flooding affecting residential streets','2026-06-21 19:24:00'),
(19,6,'2026-06-25 11:07:00','Kharadar waterfront','Karachi','High','Resolved','Water rescue response','2026-06-25 12:51:00'),
(20,2,'2026-06-29 23:16:00','Lyari','Karachi','Critical','Resolved','Road collision with multiple injuries','2026-06-30 02:02:00'),
(21,1,'2026-07-04 10:31:00','Gulshan-e-Iqbal Block 10','Karachi','Medium','Resolved','Heat-related illness','2026-07-04 12:12:00'),
(22,3,'2026-07-09 18:43:00','North Karachi Sector 11-B','Karachi','High','Resolved','Residential fire','2026-07-09 21:20:00'),
(23,4,'2026-07-14 09:12:00','DHA Phase 5','Karachi','Critical','Resolved','Cardiac emergency','2026-07-14 11:03:00'),
(24,5,'2026-07-19 14:37:00','PECHS Block 2','Karachi','High','Resolved','Fall with head injury','2026-07-19 16:29:00'),
(25,2,'2026-07-24 20:51:00','Korangi Sector 35-C','Karachi','High','Resolved','Motorcycle collision','2026-07-24 23:04:00');
 

-- 7. DISPATCHES

INSERT INTO Dispatches
(IncidentID, TeamID, VehicleID, DispatchedAt, ArrivedAt, CompletedAt, DispatchStatus) VALUES
(1,3,3,'2026-01-05 08:18:00','2026-01-05 08:27:00','2026-01-05 09:42:00','Completed'),
(2,2,2,'2026-01-07 21:35:00','2026-01-07 21:43:00','2026-01-07 22:55:00','Completed'),
(3,1,1,'2026-01-10 17:49:00','2026-01-10 17:56:00','2026-01-10 18:44:00','Completed'),
(4,4,6,'2026-01-12 14:25:00','2026-01-12 14:34:00','2026-01-12 15:43:00','Completed'),
(5,3,3,'2026-01-15 09:09:00','2026-01-15 09:20:00','2026-01-15 11:51:00','Completed'),
(6,10,4,'2026-01-18 23:22:00','2026-01-18 23:31:00','2026-01-19 00:08:00','Completed'),
(7,3,9,'2026-01-20 18:58:00','2026-01-20 19:07:00','2026-01-20 20:34:00','Completed'),
(8,1,1,'2026-01-23 07:43:00','2026-01-23 07:50:00','2026-01-23 08:44:00','Completed'),
(9,2,2,'2026-01-25 16:31:00','2026-01-25 16:40:00','2026-01-25 17:58:00','Completed'),
(10,5,7,'2026-01-28 03:21:00','2026-01-28 03:34:00','2026-01-28 05:52:00','Completed'),
(11,1,1,'2026-02-02 11:14:00','2026-02-02 11:21:00','2026-02-02 12:36:00','Completed'),
(12,9,10,'2026-02-04 15:40:00','2026-02-04 15:53:00','2026-02-04 17:31:00','Completed'),
(13,3,3,'2026-02-08 19:48:00','2026-02-08 19:57:00','2026-02-08 20:46:00','Completed'),
(14,10,4,'2026-02-12 06:23:00','2026-02-12 06:31:00','2026-02-12 07:39:00','Completed'),
(15,6,11,'2026-02-16 20:12:00','2026-02-16 20:23:00','2026-02-16 21:48:00','Completed'),
(16,2,2,'2026-02-20 13:54:00','2026-02-20 14:02:00','2026-02-20 14:54:00','Completed'),
(17,5,7,'2026-02-24 22:07:00','2026-02-24 22:19:00','2026-02-24 23:58:00','Completed'),
(18,7,12,'2026-03-01 05:46:00','2026-03-01 05:58:00','2026-03-01 07:48:00','Completed'),
(19,8,12,'2026-03-04 17:32:00','2026-03-04 17:41:00','2026-03-04 18:31:00','Completed'),
(20,6,11,'2026-03-08 10:25:00','2026-03-08 10:39:00','2026-03-08 13:06:00','Completed'),
(21,1,1,'2026-03-11 09:20:00','2026-03-11 09:27:00','2026-03-11 10:20:00','Completed'),
(22,2,2,'2026-03-15 18:35:00','2026-03-15 18:44:00','2026-03-15 19:56:00','Completed'),
(23,1,1,'2026-03-19 12:06:00','2026-03-19 12:14:00','2026-03-19 13:11:00','Completed'),
(24,4,6,'2026-03-23 16:45:00','2026-03-23 16:56:00','2026-03-23 18:04:00','Completed'),
(25,10,4,'2026-03-27 02:58:00','2026-03-27 03:07:00','2026-03-27 03:46:00','Completed'),
(26,3,3,'2026-04-02 08:53:00','2026-04-02 09:05:00','2026-04-02 10:31:00','Completed'),
(27,2,2,'2026-04-06 20:19:00','2026-04-06 20:27:00','2026-04-06 21:41:00','Completed'),
(28,7,11,'2026-04-11 15:27:00','2026-04-11 15:36:00','2026-04-11 16:41:00','Completed'),
(29,4,6,'2026-04-16 01:43:00','2026-04-16 01:55:00','2026-04-16 04:21:00','Completed'),
(30,9,10,'2026-04-21 13:16:00','2026-04-21 13:29:00','2026-04-21 15:41:00','Completed'),
(31,3,3,'2026-04-25 17:12:00','2026-04-25 17:21:00','2026-04-25 18:41:00','Completed'),
(32,1,1,'2026-05-01 06:31:00','2026-05-01 06:38:00','2026-05-01 07:31:00','Completed'),
(33,1,1,'2026-05-05 19:58:00','2026-05-05 20:06:00','2026-05-05 21:02:00','Completed'),
(34,2,2,'2026-05-10 14:37:00','2026-05-10 14:46:00','2026-05-10 16:02:00','Completed'),
(35,5,7,'2026-05-15 22:16:00','2026-05-15 22:28:00','2026-05-16 00:31:00','Completed'),
(36,3,9,'2026-05-20 11:52:00','2026-05-20 12:01:00','2026-05-20 13:07:00','Completed'),
(37,2,2,'2026-05-24 03:45:00','2026-05-24 03:53:00','2026-05-24 04:46:00','Completed'),
(38,6,11,'2026-05-29 09:29:00','2026-05-29 09:43:00','2026-05-29 11:44:00','Completed'),
(39,3,3,'2026-06-03 18:10:00','2026-06-03 18:19:00','2026-06-03 19:38:00','Completed'),
(40,10,4,'2026-06-08 12:23:00','2026-06-08 12:32:00','2026-06-08 13:31:00','Completed'),
(41,1,1,'2026-06-12 07:57:00','2026-06-12 08:05:00','2026-06-12 09:01:00','Completed'),
(42,4,6,'2026-06-17 20:37:00','2026-06-17 20:47:00','2026-06-17 22:04:00','Completed'),
(43,7,12,'2026-06-21 16:22:00','2026-06-21 16:35:00','2026-06-21 18:31:00','Completed'),
(44,8,12,'2026-06-25 11:11:00','2026-06-25 11:20:00','2026-06-25 12:21:00','Completed'),
(45,3,3,'2026-06-29 23:20:00','2026-06-29 23:31:00','2026-06-30 01:06:00','Completed'),
(46,1,1,'2026-07-04 10:35:00','2026-07-04 10:42:00','2026-07-04 11:38:00','Completed'),
(47,5,7,'2026-07-09 18:47:00','2026-07-09 18:59:00','2026-07-09 20:32:00','Completed'),
(48,1,1,'2026-07-14 09:16:00','2026-07-14 09:24:00','2026-07-14 10:31:00','Completed'),
(49,3,9,'2026-07-19 14:41:00','2026-07-19 14:50:00','2026-07-19 15:58:00','Completed'),
(50,2,2,'2026-07-24 20:55:00','2026-07-24 21:05:00','2026-07-24 22:31:00','Completed');
 

-- 8. PATIENTS / ADMISSIONS

INSERT INTO Patients
(CitizenID, IncidentID, ConditionAtScene, Severity, TreatmentNotes) VALUES
(1,1,'Lower-limb pain and bruising','Moderate','Spinal precautions and wound assessment'),
(2,2,'Respiratory distress','Serious','Oxygen support and monitoring'),
(3,3,'Chest pain and collapse','Critical','ECG monitoring and urgent cardiac transfer'),
(4,4,'Smoke exposure','Moderate','Airway assessment and oxygen support'),
(5,5,'Multiple trauma','Critical','Bleeding control and spinal immobilization'),
(7,7,'Suspected fracture','Serious','Splinting and pain management'),
(9,9,'Lower-limb injury','Moderate','Immobilization and pain management'),
(10,10,'Smoke inhalation','Serious','Oxygen therapy and airway monitoring'),
(11,11,'Loss of consciousness','Critical','Cardiac monitoring and urgent transfer'),
(12,12,'Chemical exposure','Serious','Decontamination and observation'),
(15,15,'Lower-limb trauma','Serious','Immobilization and analgesia'),
(17,17,'Smoke inhalation','Serious','Oxygen therapy and monitoring'),
(19,19,'Near-drowning','Critical','Airway support and oxygen therapy'),
(20,20,'Crush injury','Critical','Extrication support and trauma stabilization'),
(23,23,'Chest pain','Critical','ECG monitoring and urgent transfer'),
(24,24,'Smoke exposure','Moderate','Airway assessment'),
(1,26,'Multiple trauma','Critical','Trauma stabilization and rapid transport'),
(2,27,'Respiratory distress','Serious','Oxygen support'),
(3,28,'Wrist injury','Moderate','Splinting'),
(4,29,'Smoke inhalation','Critical','Airway management and oxygen'),
(5,30,'Chemical exposure','Critical','Decontamination and monitoring'),
(6,31,'Road trauma','Serious','Bleeding control and immobilization'),
(8,33,'Cardiac symptoms','Critical','ECG and urgent transfer'),
(9,34,'Road trauma','Serious','Immobilization and observation'),
(10,35,'Smoke inhalation','Serious','Oxygen support'),
(12,37,'Respiratory distress','Serious','Oxygen support'),
(13,38,'Head trauma','Critical','Neurological assessment and immobilization'),
(14,39,'Road trauma','Serious','Splinting and pain management'),
(16,41,'Chest pain','Critical','ECG monitoring and urgent transfer'),
(18,43,'Flood-related injury','Serious','Wound care and observation'),
(19,44,'Near-drowning','Critical','Airway support and oxygen'),
(20,45,'Multiple trauma','Critical','Trauma stabilization'),
(21,46,'Heat-related illness','Moderate','Cooling measures and hydration'),
(22,47,'Smoke inhalation','Serious','Oxygen support'),
(23,48,'Cardiac symptoms','Critical','ECG monitoring'),
(24,49,'Head injury','Serious','Neurological observation'),
(25,50,'Road trauma','Serious','Immobilization and pain management');
 
INSERT INTO HospitalAdmissions
(PatientID, HospitalID, AdmissionTime, DischargeTime, Department, Outcome) VALUES
(1,1,'2026-01-05 09:58:00','2026-01-06 13:20:00','Orthopaedics','Discharged'),
(2,5,'2026-01-07 22:42:00','2026-01-09 10:15:00','Emergency Medicine','Discharged'),
(3,4,'2026-01-10 18:57:00','2026-01-13 14:40:00','Cardiology','Admitted'),
(4,7,'2026-01-12 15:48:00','2026-01-13 09:05:00','Emergency Medicine','Discharged'),
(5,1,'2026-01-15 11:58:00','2026-01-19 16:10:00','Trauma','Admitted'),
(6,1,'2026-01-20 20:42:00','2026-01-21 11:30:00','Orthopaedics','Discharged'),
(7,8,'2026-01-25 18:18:00','2026-01-26 15:20:00','Orthopaedics','Discharged'),
(8,2,'2026-01-28 06:05:00','2026-01-30 10:40:00','Emergency Medicine','Discharged'),
(9,4,'2026-02-02 12:48:00','2026-02-06 09:15:00','Cardiology','Admitted'),
(10,6,'2026-02-04 17:48:00','2026-02-05 12:00:00','Emergency Medicine','Discharged'),
(11,1,'2026-02-16 21:58:00','2026-02-18 13:00:00','Trauma','Discharged'),
(12,2,'2026-02-24 23:41:00','2026-02-26 10:20:00','Emergency Medicine','Discharged'),
(13,2,'2026-03-04 18:44:00','2026-03-06 12:00:00','Emergency Medicine','Discharged'),
(14,1,'2026-03-08 13:19:00','2026-03-14 15:10:00','Trauma','Admitted'),
(15,4,'2026-03-19 13:22:00','2026-03-22 09:45:00','Cardiology','Admitted'),
(16,7,'2026-03-23 18:16:00','2026-03-24 11:30:00','Emergency Medicine','Discharged'),
(17,1,'2026-04-02 10:48:00','2026-04-07 14:00:00','Trauma','Admitted'),
(18,5,'2026-04-06 21:57:00','2026-04-08 10:10:00','Emergency Medicine','Discharged'),
(19,7,'2026-04-11 16:53:00','2026-04-12 12:20:00','Orthopaedics','Discharged'),
(20,2,'2026-04-16 04:39:00','2026-04-20 16:30:00','Emergency Medicine','Admitted'),
(21,6,'2026-04-21 15:55:00','2026-04-22 11:00:00','Emergency Medicine','Discharged'),
(22,1,'2026-04-25 18:55:00','2026-04-27 13:40:00','Trauma','Discharged'),
(23,4,'2026-05-05 21:18:00','2026-05-09 10:00:00','Cardiology','Admitted'),
(24,2,'2026-05-10 16:18:00','2026-05-11 14:10:00','Trauma','Discharged'),
(25,1,'2026-05-15 23:14:00','2026-05-18 11:35:00','Emergency Medicine','Discharged'),
(26,5,'2026-05-24 04:58:00','2026-05-27 09:15:00','Emergency Medicine','Admitted'),
(27,2,'2026-05-29 11:58:00','2026-06-04 15:30:00','Trauma','Admitted'),
(28,1,'2026-06-03 19:52:00','2026-06-05 10:20:00','Orthopaedics','Discharged'),
(29,4,'2026-06-12 09:17:00','2026-06-16 12:30:00','Cardiology','Admitted'),
(30,6,'2026-06-21 18:44:00','2026-06-23 09:00:00','Emergency Medicine','Discharged'),
(31,2,'2026-06-25 12:34:00','2026-06-27 13:45:00','Emergency Medicine','Discharged'),
(32,1,'2026-06-29 01:18:00','2026-07-03 16:00:00','Trauma','Admitted'),
(33,6,'2026-07-04 11:49:00','2026-07-05 10:30:00','Emergency Medicine','Discharged'),
(34,2,'2026-07-09 20:47:00','2026-07-12 11:20:00','Emergency Medicine','Discharged'),
(35,4,'2026-07-14 10:48:00','2026-07-18 09:40:00','Cardiology','Admitted'),
(36,1,'2026-07-19 16:13:00','2026-07-21 12:00:00','Trauma','Discharged'),
(37,2,'2026-07-24 22:47:00','2026-07-27 14:00:00','Trauma','Discharged');
 

-- 9. VEHICLE EQUIPMENT

INSERT INTO VehicleEquipment (VehicleID, EquipmentID, Quantity) VALUES
(1,1,1),(1,2,2),(1,3,2),(1,4,1),(1,6,1),
(2,1,1),(2,2,2),(2,3,2),(2,4,1),(2,6,1),
(3,1,1),(3,2,2),(3,3,2),(3,4,1),
(4,2,2),(4,3,2),(4,5,1),
(6,9,2),(6,11,1),
(7,9,2),(7,11,1),
(8,9,2),(8,11,1),
(11,7,3),(11,8,1),(11,12,2),
(12,7,3),(12,12,2);
 
 -- queries
 select * from Incidents where Priority='Critical'
 order by ReportedAt desc;
 
 select IncidentTypes.TypeName,count(*) as IncidentCount from Incidents
 join IncidentTypes on Incidents.IncidentTypeID=IncidentTypes.IncidentTypeID
 group by TypeName
 order by IncidentCount desc;
 
select City, count(*) as TotalIncidents from Incidents
group by City
order by TotalIncidents desc; 

select ResponseTeams.TeamName, ROUND(AVG(TIMESTAMPDIFF(MINUTE,Dispatches.DispatchedAt,Dispatches.ArrivedAt)),2) AS AvgResponseMinutes from Dispatches
join ResponseTeams on Dispatches.TeamID = ResponseTeams.TeamID
where ArrivedAt is not null
group by ResponseTeams.TeamName, ResponseTeams.TeamID
order by AvgResponseMinutes desc;