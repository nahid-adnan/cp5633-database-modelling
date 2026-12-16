-- Small, meaningful test data for the TWRN final model. Identifiers follow the brief's sample
-- reports (pp. 6-8). Values not given in the brief (names, dates, quantities) are invented test values.
-- Note: sample report 1 shows CE260041 and CE260045 (same animal A1048) both "In Care"; that cannot be
-- true at one time, so here CE260041 ends with a release before the August re-admission.
USE twrn;

INSERT INTO EMPLOYEE VALUES
 ('E017','Priya','Raman','0740001017','priya.raman@twrn.example','Full-time','2015-02-01','Active'),
 ('E024','Liam','Byrne','0740001024',NULL,'Part-time','2021-06-14','Active'),
 ('E031','Mia','Nguyen','0740001031',NULL,'Casual','2023-01-09','Active'),
 ('E036','Jack','Wilson','0740001036',NULL,'Full-time','2019-08-19','Active'),
 ('E042','Ava','Thompson','0740001042','ava.t@twrn.example','Full-time','2022-01-10','Active'),
 ('E051','Noah','Cooper','0740001051',NULL,'Full-time','2020-03-02','Active'),
 ('E070','Grace','Lee','0740001070',NULL,'Full-time','2016-04-04','Active'),
 ('E071','Oliver','Brown','0740001071',NULL,'Full-time','2017-09-11','Active'),
 ('E072','Chloe','Martin','0740001072',NULL,'Full-time','2018-02-05','Active'),
 ('E073','Ethan','Walker','0740001073',NULL,'Full-time','2019-07-01','Active');

INSERT INTO CENTRE VALUES
 ('C01','Cairns Wildlife Centre','12 Reef St','Cairns','4870','0740100001',NULL,'Intensive veterinary care','Macropods, birds, possums and reptiles','E070'),
 ('C02','Tablelands Recovery Centre','4 Ridge Rd','Atherton','4883','0740100002',NULL,'Rehabilitation','Macropods, possums and flying foxes','E071'),
 ('C03','Coastal Wildlife Centre','88 Esplanade','Port Douglas','4877','0740100003',NULL,'Marine and coastal','Marine turtles and seabirds','E072'),
 ('C04','Cassowary Coast Centre','7 Bruce Hwy','Innisfail','4860','0740100004',NULL,'Rehabilitation','Cassowaries, birds and macropods','E073');

INSERT INTO CENTRE_ASSIGNMENT VALUES
 ('E070','C01','2020-01-01',NULL,'Centre Coordinator'),
 ('E071','C02','2021-01-01',NULL,'Centre Coordinator'),
 ('E072','C03','2021-01-01',NULL,'Centre Coordinator'),
 ('E073','C04','2022-01-01',NULL,'Centre Coordinator'),
 ('E017','C01','2015-02-01',NULL,'Veterinarian'),
 ('E024','C01','2021-06-14','2025-12-31','Wildlife Carer'),
 ('E024','C02','2026-01-01',NULL,'Wildlife Carer'),
 ('E031','C03','2023-01-09',NULL,'Wildlife Carer'),
 ('E036','C01','2019-08-19',NULL,'Rescue Officer'),
 ('E042','C01','2022-01-10','2023-06-30','Rescue Officer'),
 ('E042','C04','2023-07-01','2025-02-28','Rescue Officer'),
 ('E042','C01','2025-03-01',NULL,'Senior Rescue Officer'),
 ('E051','C03','2020-03-02',NULL,'Rescue Officer');

INSERT INTO QUALIFICATION VALUES
 ('VETREG','Veterinary registration','Qualification'),
 ('WHP','Wildlife handling permit','Authorisation'),
 ('REPT','Specialist reptile handling','Authorisation'),
 ('FA','First aid','Qualification'),
 ('RVO','Rescue-vehicle operations','Authorisation');

INSERT INTO EMP_QUALIFICATION VALUES
 ('E017','VETREG','2015-02-01','2026-12-31','Current'),
 ('E024','WHP','2022-06-01',NULL,'Current'),
 ('E036','REPT','2024-11-01','2026-11-15','Current'),
 ('E042','FA','2020-11-10','2023-11-10','Expired'),
 ('E042','FA','2023-11-20','2026-11-20','Current'),
 ('E051','RVO','2025-05-01','2027-05-01','Current');

INSERT INTO REPORTER (Reporter_ID, Reporter_First_Name, Reporter_Last_Name, Reporter_Phone, Reporter_Email) VALUES
 (1,'Maria','Lopez','0412000001',NULL),
 (2,'Tom',NULL,'0412000002',NULL);

INSERT INTO RESCUE_REPORT VALUES
 ('R260101',1,'2026-02-12','11:05:00','Captain Cook Hwy, Smithfield','Wallaby','Wallaby hit by car, cannot stand','High',NULL),
 ('R260102',NULL,'2026-02-17','07:40:00','Four Mile Beach','Turtle','Turtle tangled in net','High',NULL),
 ('R260731',1,'2026-04-04','08:10:00','Smithfield','Wallaby','Injured wallaby on road verge','High',NULL),
 ('R260732',2,'2026-04-04','16:30:00','Trinity Beach','Flying Fox','Flying fox caught on fence','Medium',NULL),
 ('R260733',NULL,'2026-04-05','09:00:00','Gordonvale','Snake','Snake inside house','High',NULL),
 ('R260734',NULL,'2026-04-05','13:15:00','Edmonton',NULL,'Bird sitting on ground in yard','Low','Advice Provided'),
 ('R260735',1,'2026-04-06','19:45:00','Kuranda','Possum','Possum attacked by dog','Medium',NULL);

INSERT INTO RESCUE_OPERATION VALUES
 ('RO260101','R260101','E042','2026-02-12','11:50:00','Animal Admitted','Cairns Wildlife Centre'),
 ('RO260102','R260102','E051','2026-02-17','08:30:00','Animal Admitted','Coastal Wildlife Centre'),
 ('RO260411','R260731','E042','2026-04-04','08:55:00','Animal Admitted','Cairns Wildlife Centre'),
 ('RO260412','R260732','E036','2026-04-04','17:20:00','Animal Admitted','Cairns Wildlife Centre'),
 ('RO260413','R260733','E051','2026-04-05','10:05:00','Relocated at Site',NULL),
 ('RO260414','R260735','E042','2026-04-06','20:30:00','Animal Admitted','Cairns Wildlife Centre');

INSERT INTO SPECIES VALUES
 ('AGWAL','Agile Wallaby','Mammals'),
 ('SPFF','Spectacled Flying Fox','Mammals'),
 ('GSTUR','Green Sea Turtle','Reptiles'),
 ('RLORI','Rainbow Lorikeet','Birds'),
 ('BTPOS','Common Brushtail Possum','Mammals'),
 ('LKOOK','Laughing Kookaburra','Birds');

INSERT INTO ANIMAL VALUES
 ('A1048','AGWAL','F','2021-10-01','Notch in left ear'),
 ('A1049','SPFF','M','2025-11-01',NULL),
 ('A1050','GSTUR','Unknown','2025-09-01','Barnacle scar on carapace'),
 ('A1051','RLORI','F','2023-09-01',NULL),
 ('A1052','BTPOS','M','2022-08-01',NULL),
 ('A1053','LKOOK','Unknown','2022-11-01',NULL);

INSERT INTO CARE_EPISODE VALUES
 ('CE260041','A1048','C01','RO260101','2026-02-12','Vehicle strike','Struck on highway at dawn','Leg injury','Released','2026-03-20'),
 ('CE260042','A1049','C02',NULL,'2026-02-14','Found grounded','Brought in by member of public','Dehydrated','Released','2026-03-02'),
 ('CE260043','A1050','C03','RO260102','2026-02-17','Marine debris entanglement',NULL,'Moderate injury',NULL,NULL),
 ('CE260044','A1051','C01',NULL,'2026-02-19','Window collision','Brought in by member of public','Minor head trauma','Released','2026-02-26'),
 ('CE260045','A1048','C02',NULL,'2026-08-21','Fence injury','Found near farm fence','Laceration',NULL,NULL),
 ('CE260046','A1052','C01','RO260414','2026-04-06','Dog attack',NULL,'Severe bite wounds','Died','2026-04-07'),
 ('CE260047','A1053','C01','RO260411','2026-04-04','Vehicle strike','Found beside the injured wallaby','Wing injury','Permanent Care','2026-05-30');

INSERT INTO RELEASED_EPISODE VALUES
 ('CE260041','Smithfield bushland','E017','Fully weight bearing; normal gait'),
 ('CE260042','Kuranda roost site','E024','Flying strongly; good body weight'),
 ('CE260044','Cairns Botanic Gardens','E017',NULL);

INSERT INTO CENTRE_TRANSFER VALUES
 ('CE260043','2026-03-18','C03','C01','Specialist veterinary assessment','Transported in a wet towel; antibiotics continued');

INSERT INTO ENCLOSURE VALUES
 ('C01','R03','Recovery pen',4,'Operational'),
 ('C01','T02','Treatment tank',2,'Operational'),
 ('C01','A01','Aviary',10,'Operational'),
 ('C02','M01','Macropod yard',6,'Operational'),
 ('C03','T02','Turtle tank',2,'Operational'),
 ('C03','T05','Rehabilitation pool',1,'Operational');

INSERT INTO ENCLOSURE_PLACEMENT VALUES
 ('CE260041','2026-02-12','C01','R03','2026-03-20','Leg immobilised'),
 ('CE260043','2026-02-17','C03','T02','2026-02-24','Initial observation'),
 ('CE260043','2026-02-24','C03','T05','2026-03-18','Larger rehabilitation pool required'),
 ('CE260043','2026-03-18','C01','R03',NULL,'Post-treatment recovery'),
 ('CE260045','2026-08-21','C02','M01',NULL,'Laceration care');

INSERT INTO PRODUCT VALUES
 ('P001','Meloxicam injection 5 mg/mL','Medicine','mL','Store below 25 C'),
 ('P002','Wound dressing pack','Rehabilitation Supply','pack',NULL),
 ('P003','Macropod pellets','Specialised Feed','kg','Use within 3 days of opening');

INSERT INTO CENTRE_STOCK VALUES
 ('C01','P001',40.00,'2026-06-30'), ('C02','P001',15.00,'2026-06-30'), ('C01','P002',120.00,'2026-06-30'), ('C02','P003',30.00,'2026-06-28');

INSERT INTO SUPPLIER VALUES
 ('S01','VetSupply Qld','0740900001',NULL,'Veterinary medicines'),
 ('S02','Wildlife Feeds Co','0740900002',NULL,'Animal feeds');

INSERT INTO PRODUCT_SUPPLIER VALUES ('P001','S01','2024-01-15','Approved'), ('P002','S01','2024-01-15','Approved'),
 ('P003','S02','2023-07-01','Approved'), ('P003','S01','2025-02-10','Suspended');

INSERT INTO TREATMENT VALUES
 ('T7812','CE260041','E017','Initial Examination','2026-02-12','14:20:00','Suspected fracture to left hind leg'),
 ('T7824','CE260041','E024','Medication','2026-02-13','09:15:00','Anti-inflammatory medication administered'),
 ('T7856','CE260041','E024','Wound Care','2026-02-16','11:30:00','Wound cleaned and dressing replaced'),
 ('T7911','CE260041','E031','Rehabilitation Exercise','2026-02-22','10:00:00','Assisted movement; improved weight bearing'),
 ('T7982','CE260041','E017','Veterinary Review','2026-03-01','13:40:00','Recovery progressing; continue rehabilitation'),
 ('T8001','CE260043','E031','Initial Examination','2026-02-17','10:00:00','Net cut away; flipper abrasions'),
 ('T8002','CE260043','E017','Veterinary Review','2026-03-19','09:30:00','Assessed after transfer to Cairns');

INSERT INTO TREATMENT_PRODUCT VALUES ('T7824','P001',1.50,'Subcutaneous, once daily'), ('T7856','P002',1.00,'Apply at each dressing change');

INSERT INTO EQUIPMENT VALUES
 ('EQ0142','Wildlife Transport Cage','2023-05-10','In Service'),
 ('EQ0187','Snake Handling Kit','2022-09-01','In Service'),
 ('EQ0211','Wildlife Camera','2024-02-15','Under Repair'),
 ('EQ0098','Capture Net Kit','2021-11-30','In Service'),
 ('EQ0156','Animal Monitoring Unit','2025-01-20','In Service');

INSERT INTO EQUIPMENT_ISSUE VALUES
 ('EQ0142','E042','2026-01-05','2026-01-06','Good'),
 ('EQ0142','E051','2026-02-01','2026-02-03','Good'),
 ('EQ0142','E042','2026-03-03','2026-03-05','Good'),
 ('EQ0187','E036','2026-03-07','2026-03-07','Good'),
 ('EQ0211','E042','2026-03-09','2026-03-12','Damaged'),
 ('EQ0098','E051','2026-03-11','2026-03-14','Good'),
 ('EQ0156','E024','2026-03-15',NULL,NULL);

INSERT INTO MAINTENANCE_EVENT VALUES
 ('EQ0142','2026-01-10','Inspection','Door latch checked',0.00),
 ('EQ0098','2026-02-02','Inspection','Net mesh inspected',0.00),
 ('EQ0187','2026-02-22','Inspection','Tongs and bag checked',0.00),
 ('EQ0156','2026-02-28','Inspection','Battery test',0.00),
 ('EQ0211','2026-03-13','Repair','Cracked lens replaced',185.50);

INSERT INTO TRACKING_DEVICE VALUES
 ('TD001','GPS collar','In Service'),
 ('TD002','Radio transmitter','In Service');

INSERT INTO DEVICE_FITTING VALUES ('CE260041','TD001','2026-03-20',NULL);

INSERT INTO FOLLOW_UP_OBSERVATION (Care_Episode_ID, Device_ID, Observation_Date, Observation_Location, Observation_Notes) VALUES
 ('CE260041','TD001','2026-04-15','Smithfield bushland, 2 km north of release','Moving normally'),
 ('CE260041','TD001','2026-05-20','Smithfield creek line','Grazing with mob');
