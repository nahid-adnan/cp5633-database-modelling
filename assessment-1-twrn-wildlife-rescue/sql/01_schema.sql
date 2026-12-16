-- ----------------------------------------------------------------------------
-- MySQL Workbench Migration
-- Migrated Schemata: twrn
-- Source Schemata: 
-- Created: Mon Nov  2 21:09:06 2026
-- Workbench Version: 8.0.47
-- ----------------------------------------------------------------------------

SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- Schema twrn
-- ----------------------------------------------------------------------------
DROP SCHEMA IF EXISTS `twrn` ;
CREATE SCHEMA IF NOT EXISTS `twrn` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci ;

-- ----------------------------------------------------------------------------
-- Table twrn.CENTRE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`CENTRE` (
  `Centre_ID` VARCHAR(6) NOT NULL COMMENT 'Unique centre number',
  `Centre_Name` VARCHAR(80) NOT NULL,
  `Centre_Street` VARCHAR(100) NOT NULL COMMENT 'Location, split into simple attributes',
  `Centre_Town` VARCHAR(60) NOT NULL,
  `Centre_Postcode` CHAR(4) NOT NULL,
  `Centre_Phone` VARCHAR(15) NOT NULL COMMENT 'Contact details',
  `Centre_Email` VARCHAR(100) NULL,
  `Centre_Care_Level` VARCHAR(40) NOT NULL COMMENT 'Levels of care the centre can provide',
  `Centre_Animal_Types` VARCHAR(150) NOT NULL COMMENT 'Types of animals the centre can care for (description)',
  `Emp_ID` VARCHAR(6) NOT NULL COMMENT 'Current centre coordinator; UNIQUE (one centre per coordinator)',
  PRIMARY KEY (`Centre_ID`),
  UNIQUE INDEX `uq_centre_employee` (`Emp_ID` ASC) VISIBLE,
  CONSTRAINT `fk_centre_employee`
    FOREIGN KEY (`Emp_ID`)
    REFERENCES `twrn`.`EMPLOYEE` (`Emp_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'A TWRN rehabilitation centre. Emp_ID (the coordinates relationship) is the current coordinator (1:1); past coordinators are CENTRE_ASSIGNMENT rows with that role.';

-- ----------------------------------------------------------------------------
-- Table twrn.EMPLOYEE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`EMPLOYEE` (
  `Emp_ID` VARCHAR(6) NOT NULL COMMENT 'Unique employee number, e.g. E017',
  `Emp_First_Name` VARCHAR(40) NOT NULL,
  `Emp_Last_Name` VARCHAR(40) NOT NULL,
  `Emp_Phone` VARCHAR(15) NOT NULL COMMENT 'Contact details',
  `Emp_Email` VARCHAR(100) NULL,
  `Emp_Employment_Type` VARCHAR(20) NOT NULL COMMENT 'e.g. Full-time, Part-time, Casual',
  `Emp_Date_Commenced` DATE NOT NULL,
  `Emp_Status` VARCHAR(20) NOT NULL COMMENT 'Current employment status',
  PRIMARY KEY (`Emp_ID`))
ENGINE = InnoDB
COMMENT = 'Carers, veterinary professionals, rescue officers and administrative staff. Role is recorded per centre assignment.';

-- ----------------------------------------------------------------------------
-- Table twrn.CENTRE_ASSIGNMENT
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`CENTRE_ASSIGNMENT` (
  `Emp_ID` VARCHAR(6) NOT NULL,
  `Centre_ID` VARCHAR(6) NOT NULL,
  `Assign_Start_Date` DATE NOT NULL,
  `Assign_End_Date` DATE NULL COMMENT 'NULL = current assignment',
  `Assign_Role` VARCHAR(40) NOT NULL COMMENT 'Role at that centre',
  PRIMARY KEY (`Emp_ID`, `Centre_ID`, `Assign_Start_Date`),
  INDEX `idx_centre_assignment_centre` (`Centre_ID` ASC) VISIBLE,
  CONSTRAINT `fk_centre_assignment_employee`
    FOREIGN KEY (`Emp_ID`)
    REFERENCES `twrn`.`EMPLOYEE` (`Emp_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_centre_assignment_centre`
    FOREIGN KEY (`Centre_ID`)
    REFERENCES `twrn`.`CENTRE` (`Centre_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Employee work history at centres (time-variant). A repeat assignment to the same centre is a new row with a new start date.';

-- ----------------------------------------------------------------------------
-- Table twrn.QUALIFICATION
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`QUALIFICATION` (
  `Qual_Code` VARCHAR(10) NOT NULL,
  `Qual_Name` VARCHAR(80) NOT NULL,
  `Qual_Category` VARCHAR(20) NOT NULL COMMENT 'Qualification or Authorisation',
  PRIMARY KEY (`Qual_Code`))
ENGINE = InnoDB
COMMENT = 'Catalogue of formal qualifications and internal authorisations (e.g. veterinary registration, reptile handling).';

-- ----------------------------------------------------------------------------
-- Table twrn.EMP_QUALIFICATION
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`EMP_QUALIFICATION` (
  `Emp_ID` VARCHAR(6) NOT NULL,
  `Qual_Code` VARCHAR(10) NOT NULL,
  `EmpQual_Date_Obtained` DATE NOT NULL,
  `EmpQual_Expiry_Date` DATE NULL COMMENT 'NULL where no expiry applies',
  `EmpQual_Status` VARCHAR(20) NOT NULL COMMENT 'Current status, e.g. Current, Suspended, Expired',
  PRIMARY KEY (`Emp_ID`, `Qual_Code`, `EmpQual_Date_Obtained`),
  INDEX `idx_emp_qualification_qualification` (`Qual_Code` ASC) VISIBLE,
  CONSTRAINT `fk_emp_qualification_employee`
    FOREIGN KEY (`Emp_ID`)
    REFERENCES `twrn`.`EMPLOYEE` (`Emp_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_emp_qualification_qualification`
    FOREIGN KEY (`Qual_Code`)
    REFERENCES `twrn`.`QUALIFICATION` (`Qual_Code`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'A qualification/authorisation held by an employee. A renewal is a new row, so earlier holdings are kept.';

-- ----------------------------------------------------------------------------
-- Table twrn.REPORTER
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`REPORTER` (
  `Reporter_ID` INT NOT NULL AUTO_INCREMENT COMMENT 'Surrogate key (no business number exists)',
  `Reporter_First_Name` VARCHAR(40) NOT NULL,
  `Reporter_Last_Name` VARCHAR(40) NULL,
  `Reporter_Phone` VARCHAR(15) NULL,
  `Reporter_Email` VARCHAR(100) NULL,
  PRIMARY KEY (`Reporter_ID`))
ENGINE = InnoDB
COMMENT = 'A member of the public who gave a name. Anonymous reports have no reporter row.';

-- ----------------------------------------------------------------------------
-- Table twrn.RESCUE_REPORT
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`RESCUE_REPORT` (
  `Report_ID` VARCHAR(8) NOT NULL COMMENT 'Unique report number, e.g. R260731',
  `Reporter_ID` INT NULL COMMENT 'NULL = anonymous report',
  `Report_Date` DATE NOT NULL,
  `Report_Time` TIME NOT NULL,
  `Report_Location` VARCHAR(150) NOT NULL COMMENT 'Approximate location',
  `Report_Species` VARCHAR(60) NULL COMMENT 'As reported by the caller, if known (free text)',
  `Report_Problem` VARCHAR(255) NOT NULL,
  `Report_Urgency` VARCHAR(10) NOT NULL COMMENT 'High, Medium or Low',
  `Report_Resolution` VARCHAR(40) NULL COMMENT 'How the report was closed without an operation, e.g. Advice Provided; NULL otherwise',
  PRIMARY KEY (`Report_ID`),
  INDEX `idx_rescue_report_reporter` (`Reporter_ID` ASC) VISIBLE,
  CONSTRAINT `fk_rescue_report_reporter`
    FOREIGN KEY (`Reporter_ID`)
    REFERENCES `twrn`.`REPORTER` (`Reporter_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'A public report of wildlife needing help. Report_Resolution is set only when a report is closed without a rescue operation (e.g. Advice Provided).';

-- ----------------------------------------------------------------------------
-- Table twrn.RESCUE_OPERATION
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`RESCUE_OPERATION` (
  `Operation_ID` VARCHAR(8) NOT NULL COMMENT 'e.g. RO260411',
  `Report_ID` VARCHAR(8) NOT NULL COMMENT 'UNIQUE',
  `Emp_ID` VARCHAR(6) NOT NULL COMMENT 'Attending rescue officer',
  `Operation_Date` DATE NOT NULL,
  `Operation_Time` TIME NOT NULL,
  `Operation_Outcome` VARCHAR(40) NOT NULL COMMENT 'e.g. Animal Admitted, Relocated at Site',
  `Operation_Destination` VARCHAR(100) NULL COMMENT 'NULL when nothing was transported',
  PRIMARY KEY (`Operation_ID`),
  UNIQUE INDEX `uq_rescue_operation_rescue_report` (`Report_ID` ASC) VISIBLE,
  INDEX `idx_rescue_operation_employee` (`Emp_ID` ASC) VISIBLE,
  CONSTRAINT `fk_rescue_operation_rescue_report`
    FOREIGN KEY (`Report_ID`)
    REFERENCES `twrn`.`RESCUE_REPORT` (`Report_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_rescue_operation_employee`
    FOREIGN KEY (`Emp_ID`)
    REFERENCES `twrn`.`EMPLOYEE` (`Emp_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'One attendance by one rescue officer. UNIQUE(Report_ID): at most one operation per report; a repeat attendance is logged under a new report (assumption).';

-- ----------------------------------------------------------------------------
-- Table twrn.SPECIES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`SPECIES` (
  `Species_Code` VARCHAR(8) NOT NULL,
  `Species_Common_Name` VARCHAR(60) NOT NULL COMMENT 'UNIQUE (candidate key)',
  `Species_Group` VARCHAR(30) NOT NULL COMMENT 'e.g. Birds, Mammals, Reptiles',
  PRIMARY KEY (`Species_Code`),
  UNIQUE INDEX `uq_species_name` (`Species_Common_Name` ASC) VISIBLE)
ENGINE = InnoDB
COMMENT = 'Species and its reporting group. Removes the transitive dependency Animal_ID -> Species -> Species_Group.';

-- ----------------------------------------------------------------------------
-- Table twrn.ANIMAL
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`ANIMAL` (
  `Animal_ID` VARCHAR(8) NOT NULL COMMENT 'Unique animal number, e.g. A1048',
  `Species_Code` VARCHAR(8) NOT NULL,
  `Animal_Sex` VARCHAR(7) NOT NULL COMMENT 'M, F or Unknown',
  `Animal_Est_Birth_Date` DATE NOT NULL COMMENT 'Estimated date of birth, set from the age estimate at the first admission; the age category is derived from it',
  `Animal_Features` VARCHAR(255) NULL COMMENT 'Identifying characteristics',
  PRIMARY KEY (`Animal_ID`),
  INDEX `idx_animal_species` (`Species_Code` ASC) VISIBLE,
  CONSTRAINT `fk_animal_species`
    FOREIGN KEY (`Species_Code`)
    REFERENCES `twrn`.`SPECIES` (`Species_Code`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Permanent identity of an individual animal across all of its care episodes.';

-- ----------------------------------------------------------------------------
-- Table twrn.CARE_EPISODE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`CARE_EPISODE` (
  `Care_Episode_ID` VARCHAR(10) NOT NULL COMMENT 'e.g. CE260041',
  `Animal_ID` VARCHAR(8) NOT NULL,
  `Centre_ID` VARCHAR(6) NOT NULL COMMENT 'Centre that admitted the animal',
  `Operation_ID` VARCHAR(8) NULL COMMENT 'Rescue operation through which the animal arrived, where applicable',
  `Episode_Admission_Date` DATE NOT NULL,
  `Episode_Admission_Reason` VARCHAR(60) NOT NULL,
  `Episode_Circumstances` VARCHAR(255) NULL,
  `Episode_Initial_Condition` VARCHAR(255) NOT NULL,
  `Episode_Outcome` VARCHAR(30) NULL COMMENT 'Released, Permanent Care, External Transfer or Died; NULL = in care',
  `Episode_Outcome_Date` DATE NULL COMMENT 'Date the episode ended; NULL = in care',
  PRIMARY KEY (`Care_Episode_ID`),
  INDEX `idx_care_episode_animal` (`Animal_ID` ASC) VISIBLE,
  INDEX `idx_care_episode_centre` (`Centre_ID` ASC) VISIBLE,
  INDEX `idx_care_episode_rescue_operation` (`Operation_ID` ASC) VISIBLE,
  CONSTRAINT `fk_care_episode_animal`
    FOREIGN KEY (`Animal_ID`)
    REFERENCES `twrn`.`ANIMAL` (`Animal_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_care_episode_centre`
    FOREIGN KEY (`Centre_ID`)
    REFERENCES `twrn`.`CENTRE` (`Centre_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_care_episode_rescue_operation`
    FOREIGN KEY (`Operation_ID`)
    REFERENCES `twrn`.`RESCUE_OPERATION` (`Operation_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'One admission of one animal. Outcome fields stay NULL while in care. For a release, Episode_Outcome_Date is the release date (inherited by RELEASED_EPISODE).';

-- ----------------------------------------------------------------------------
-- Table twrn.RELEASED_EPISODE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`RELEASED_EPISODE` (
  `Care_Episode_ID` VARCHAR(10) NOT NULL COMMENT 'PK and FK to the supertype',
  `Release_Location` VARCHAR(150) NOT NULL,
  `Emp_ID` VARCHAR(6) NOT NULL COMMENT 'Employee who authorised the release',
  `Release_Condition` VARCHAR(150) NULL COMMENT 'Condition of the animal when released',
  PRIMARY KEY (`Care_Episode_ID`),
  INDEX `idx_released_episode_employee` (`Emp_ID` ASC) VISIBLE,
  CONSTRAINT `fk_released_episode_care_episode`
    FOREIGN KEY (`Care_Episode_ID`)
    REFERENCES `twrn`.`CARE_EPISODE` (`Care_Episode_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_released_episode_employee`
    FOREIGN KEY (`Emp_ID`)
    REFERENCES `twrn`.`EMPLOYEE` (`Emp_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Subtype of CARE_EPISODE (partial). Exists iff Episode_Outcome = Released. Release date = CARE_EPISODE.Episode_Outcome_Date (inherited).';

-- ----------------------------------------------------------------------------
-- Table twrn.CENTRE_TRANSFER
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`CENTRE_TRANSFER` (
  `Care_Episode_ID` VARCHAR(10) NOT NULL,
  `Transfer_Date` DATE NOT NULL,
  `From_Centre_ID` VARCHAR(6) NOT NULL COMMENT 'Sending centre',
  `To_Centre_ID` VARCHAR(6) NOT NULL COMMENT 'Receiving centre',
  `Transfer_Reason` VARCHAR(150) NOT NULL,
  `Transfer_Notes` VARCHAR(255) NULL COMMENT 'Handover notes, e.g. condition and medication at transfer',
  PRIMARY KEY (`Care_Episode_ID`, `Transfer_Date`),
  INDEX `idx_centre_transfer_centre` (`To_Centre_ID` ASC) VISIBLE,
  INDEX `idx_centre_transfer_centre_2` (`From_Centre_ID` ASC) VISIBLE,
  CONSTRAINT `fk_centre_transfer_care_episode`
    FOREIGN KEY (`Care_Episode_ID`)
    REFERENCES `twrn`.`CARE_EPISODE` (`Care_Episode_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_centre_transfer_centre`
    FOREIGN KEY (`To_Centre_ID`)
    REFERENCES `twrn`.`CENTRE` (`Centre_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_centre_transfer_centre_2`
    FOREIGN KEY (`From_Centre_ID`)
    REFERENCES `twrn`.`CENTRE` (`Centre_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Transfer of an animal between TWRN centres during one episode (at most one transfer per episode per day).';

-- ----------------------------------------------------------------------------
-- Table twrn.ENCLOSURE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`ENCLOSURE` (
  `Centre_ID` VARCHAR(6) NOT NULL,
  `Enclosure_No` VARCHAR(5) NOT NULL COMMENT 'Local identifier, e.g. T02 or R03',
  `Enclosure_Type` VARCHAR(40) NOT NULL,
  `Enclosure_Capacity` SMALLINT NOT NULL COMMENT 'Positive',
  `Enclosure_Status` VARCHAR(20) NOT NULL COMMENT 'Current operational status',
  PRIMARY KEY (`Centre_ID`, `Enclosure_No`),
  CONSTRAINT `fk_enclosure_centre`
    FOREIGN KEY (`Centre_ID`)
    REFERENCES `twrn`.`CENTRE` (`Centre_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Weak entity: the enclosure number (e.g. T02) is unique only within its centre. Labels such as CWC-T02 add a centre abbreviation for display.';

-- ----------------------------------------------------------------------------
-- Table twrn.ENCLOSURE_PLACEMENT
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`ENCLOSURE_PLACEMENT` (
  `Care_Episode_ID` VARCHAR(10) NOT NULL,
  `Placement_Start_Date` DATE NOT NULL,
  `Centre_ID` VARCHAR(6) NOT NULL COMMENT 'Composite FK to ENCLOSURE',
  `Enclosure_No` VARCHAR(5) NOT NULL COMMENT 'Composite FK to ENCLOSURE',
  `Placement_End_Date` DATE NULL COMMENT 'NULL = current placement',
  `Placement_Reason` VARCHAR(150) NULL,
  PRIMARY KEY (`Care_Episode_ID`, `Placement_Start_Date`),
  INDEX `idx_enclosure_placement_enclosure` (`Centre_ID` ASC, `Enclosure_No` ASC) VISIBLE,
  CONSTRAINT `fk_enclosure_placement_care_episode`
    FOREIGN KEY (`Care_Episode_ID`)
    REFERENCES `twrn`.`CARE_EPISODE` (`Care_Episode_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_enclosure_placement_enclosure`
    FOREIGN KEY (`Centre_ID` , `Enclosure_No`)
    REFERENCES `twrn`.`ENCLOSURE` (`Centre_ID` , `Enclosure_No`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Where an animal was housed during an episode. One enclosure at a time; at most one new placement per episode per day.';

-- ----------------------------------------------------------------------------
-- Table twrn.TREATMENT
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`TREATMENT` (
  `Treatment_ID` VARCHAR(8) NOT NULL COMMENT 'e.g. T7812',
  `Care_Episode_ID` VARCHAR(10) NOT NULL,
  `Emp_ID` VARCHAR(6) NOT NULL COMMENT 'Employee responsible for the treatment',
  `Treatment_Type` VARCHAR(40) NOT NULL COMMENT 'e.g. Medication, Wound Care',
  `Treatment_Date` DATE NOT NULL,
  `Treatment_Time` TIME NOT NULL,
  `Treatment_Notes` VARCHAR(255) NULL,
  PRIMARY KEY (`Treatment_ID`),
  INDEX `idx_treatment_care_episode` (`Care_Episode_ID` ASC) VISIBLE,
  INDEX `idx_treatment_employee` (`Emp_ID` ASC) VISIBLE,
  CONSTRAINT `fk_treatment_care_episode`
    FOREIGN KEY (`Care_Episode_ID`)
    REFERENCES `twrn`.`CARE_EPISODE` (`Care_Episode_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_treatment_employee`
    FOREIGN KEY (`Emp_ID`)
    REFERENCES `twrn`.`EMPLOYEE` (`Emp_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'A treatment given during an episode by one responsible employee.';

-- ----------------------------------------------------------------------------
-- Table twrn.TREATMENT_PRODUCT
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`TREATMENT_PRODUCT` (
  `Treatment_ID` VARCHAR(8) NOT NULL,
  `Product_Code` VARCHAR(10) NOT NULL,
  `TreatProd_Quantity` DECIMAL(8,2) NOT NULL COMMENT 'In the product unit of measure; positive',
  `TreatProd_Instructions` VARCHAR(150) NULL COMMENT 'Dose, route or application instructions',
  PRIMARY KEY (`Treatment_ID`, `Product_Code`),
  INDEX `idx_treatment_product_product` (`Product_Code` ASC) VISIBLE,
  CONSTRAINT `fk_treatment_product_treatment`
    FOREIGN KEY (`Treatment_ID`)
    REFERENCES `twrn`.`TREATMENT` (`Treatment_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_treatment_product_product`
    FOREIGN KEY (`Product_Code`)
    REFERENCES `twrn`.`PRODUCT` (`Product_Code`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Products used in a treatment (M:N bridge).';

-- ----------------------------------------------------------------------------
-- Table twrn.PRODUCT
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`PRODUCT` (
  `Product_Code` VARCHAR(10) NOT NULL,
  `Product_Description` VARCHAR(150) NOT NULL,
  `Product_Category` VARCHAR(30) NOT NULL COMMENT 'Medicine, Specialised Feed or Rehabilitation Supply',
  `Product_Unit` VARCHAR(15) NOT NULL,
  `Product_Storage` VARCHAR(150) NULL COMMENT 'e.g. Refrigerate; use within 3 days of opening',
  PRIMARY KEY (`Product_Code`))
ENGINE = InnoDB
COMMENT = 'Medicines, specialised feeds and rehabilitation supplies. Facts that depend only on Product_Code.';

-- ----------------------------------------------------------------------------
-- Table twrn.CENTRE_STOCK
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`CENTRE_STOCK` (
  `Centre_ID` VARCHAR(6) NOT NULL,
  `Product_Code` VARCHAR(10) NOT NULL,
  `Stock_Quantity` DECIMAL(10,2) NOT NULL COMMENT 'Non-negative',
  `Stock_Count_Date` DATE NOT NULL COMMENT 'Date the quantity was last counted',
  PRIMARY KEY (`Centre_ID`, `Product_Code`),
  INDEX `idx_centre_stock_product` (`Product_Code` ASC) VISIBLE,
  CONSTRAINT `fk_centre_stock_centre`
    FOREIGN KEY (`Centre_ID`)
    REFERENCES `twrn`.`CENTRE` (`Centre_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_centre_stock_product`
    FOREIGN KEY (`Product_Code`)
    REFERENCES `twrn`.`PRODUCT` (`Product_Code`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Stock quantity of a product at a centre (M:N bridge). Quantity depends on the whole key.';

-- ----------------------------------------------------------------------------
-- Table twrn.SUPPLIER
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`SUPPLIER` (
  `Supplier_ID` VARCHAR(8) NOT NULL,
  `Supplier_Name` VARCHAR(80) NOT NULL,
  `Supplier_Phone` VARCHAR(15) NOT NULL COMMENT 'Contact information',
  `Supplier_Email` VARCHAR(100) NULL,
  `Supplier_Category` VARCHAR(40) NOT NULL,
  PRIMARY KEY (`Supplier_ID`))
ENGINE = InnoDB
COMMENT = 'Approved supplier.';

-- ----------------------------------------------------------------------------
-- Table twrn.PRODUCT_SUPPLIER
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`PRODUCT_SUPPLIER` (
  `Product_Code` VARCHAR(10) NOT NULL,
  `Supplier_ID` VARCHAR(8) NOT NULL,
  `ProdSupp_Approval_Date` DATE NOT NULL COMMENT 'Date the supplier was approved for this product',
  `ProdSupp_Status` VARCHAR(10) NOT NULL COMMENT 'Approved or Suspended',
  PRIMARY KEY (`Product_Code`, `Supplier_ID`),
  INDEX `idx_product_supplier_supplier` (`Supplier_ID` ASC) VISIBLE,
  CONSTRAINT `fk_product_supplier_product`
    FOREIGN KEY (`Product_Code`)
    REFERENCES `twrn`.`PRODUCT` (`Product_Code`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_product_supplier_supplier`
    FOREIGN KEY (`Supplier_ID`)
    REFERENCES `twrn`.`SUPPLIER` (`Supplier_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Which approved suppliers can provide which products (M:N bridge).';

-- ----------------------------------------------------------------------------
-- Table twrn.EQUIPMENT
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`EQUIPMENT` (
  `Equipment_ID` VARCHAR(8) NOT NULL COMMENT 'e.g. EQ0142',
  `Equipment_Type` VARCHAR(40) NOT NULL,
  `Equipment_Purchase_Date` DATE NOT NULL,
  `Equipment_Status` VARCHAR(20) NOT NULL COMMENT 'Operational status: In Service, Under Repair or Retired (Issued is derived from an open issue)',
  PRIMARY KEY (`Equipment_ID`))
ENGINE = InnoDB
COMMENT = 'Rescue equipment owned by TWRN (cages, capture equipment, monitoring units).';

-- ----------------------------------------------------------------------------
-- Table twrn.EQUIPMENT_ISSUE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`EQUIPMENT_ISSUE` (
  `Equipment_ID` VARCHAR(8) NOT NULL,
  `Emp_ID` VARCHAR(6) NOT NULL,
  `Issue_Date` DATE NOT NULL,
  `Issue_Return_Date` DATE NULL,
  `Issue_Return_Condition` VARCHAR(30) NULL,
  PRIMARY KEY (`Equipment_ID`, `Emp_ID`, `Issue_Date`),
  INDEX `idx_equipment_issue_employee` (`Emp_ID` ASC) VISIBLE,
  CONSTRAINT `fk_equipment_issue_equipment`
    FOREIGN KEY (`Equipment_ID`)
    REFERENCES `twrn`.`EQUIPMENT` (`Equipment_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_equipment_issue_employee`
    FOREIGN KEY (`Emp_ID`)
    REFERENCES `twrn`.`EMPLOYEE` (`Emp_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Issue history of equipment to employees. Issue_Return_Date NULL = still issued.';

-- ----------------------------------------------------------------------------
-- Table twrn.MAINTENANCE_EVENT
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`MAINTENANCE_EVENT` (
  `Equipment_ID` VARCHAR(8) NOT NULL,
  `Maint_Date` DATE NOT NULL,
  `Maint_Type` VARCHAR(20) NOT NULL COMMENT 'Inspection or Repair',
  `Maint_Action` VARCHAR(255) NOT NULL COMMENT 'Action undertaken',
  `Maint_Cost` DECIMAL(9,2) NOT NULL COMMENT 'Non-negative',
  PRIMARY KEY (`Equipment_ID`, `Maint_Date`),
  CONSTRAINT `fk_maintenance_event_equipment`
    FOREIGN KEY (`Equipment_ID`)
    REFERENCES `twrn`.`EQUIPMENT` (`Equipment_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Inspection or repair of an equipment item (at most one event per item per day).';

-- ----------------------------------------------------------------------------
-- Table twrn.TRACKING_DEVICE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`TRACKING_DEVICE` (
  `Device_ID` VARCHAR(10) NOT NULL,
  `Device_Type` VARCHAR(40) NOT NULL COMMENT 'e.g. GPS collar, radio transmitter',
  `Device_Status` VARCHAR(20) NOT NULL COMMENT 'Operational state, e.g. In Service, Faulty, Retired (whether it is fitted now is derived from an open fitting)',
  PRIMARY KEY (`Device_ID`))
ENGINE = InnoDB
COMMENT = 'Tracking device that can be fitted to a released animal.';

-- ----------------------------------------------------------------------------
-- Table twrn.DEVICE_FITTING
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`DEVICE_FITTING` (
  `Care_Episode_ID` VARCHAR(10) NOT NULL COMMENT 'FK to RELEASED_EPISODE',
  `Device_ID` VARCHAR(10) NOT NULL,
  `Fitting_Date` DATE NOT NULL,
  `Fitting_Removal_Date` DATE NULL COMMENT 'NULL while fitted; recorded before the device is reused',
  PRIMARY KEY (`Care_Episode_ID`, `Device_ID`),
  INDEX `idx_device_fitting_tracking_device` (`Device_ID` ASC) VISIBLE,
  CONSTRAINT `fk_device_fitting_released_episode`
    FOREIGN KEY (`Care_Episode_ID`)
    REFERENCES `twrn`.`RELEASED_EPISODE` (`Care_Episode_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_device_fitting_tracking_device`
    FOREIGN KEY (`Device_ID`)
    REFERENCES `twrn`.`TRACKING_DEVICE` (`Device_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Which device was fitted to which released animal, and when (M:N bridge).';

-- ----------------------------------------------------------------------------
-- Table twrn.FOLLOW_UP_OBSERVATION
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `twrn`.`FOLLOW_UP_OBSERVATION` (
  `Observation_ID` INT NOT NULL AUTO_INCREMENT COMMENT 'Surrogate key',
  `Care_Episode_ID` VARCHAR(10) NOT NULL COMMENT 'Composite FK to DEVICE_FITTING',
  `Device_ID` VARCHAR(10) NOT NULL COMMENT 'Composite FK to DEVICE_FITTING',
  `Observation_Date` DATE NOT NULL,
  `Observation_Location` VARCHAR(150) NOT NULL,
  `Observation_Notes` VARCHAR(255) NULL,
  PRIMARY KEY (`Observation_ID`),
  INDEX `idx_follow_up_observation_device_fitting` (`Care_Episode_ID` ASC, `Device_ID` ASC) VISIBLE,
  CONSTRAINT `fk_follow_up_observation_device_fitting`
    FOREIGN KEY (`Care_Episode_ID` , `Device_ID`)
    REFERENCES `twrn`.`DEVICE_FITTING` (`Care_Episode_ID` , `Device_ID`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB
COMMENT = 'Observation generated after release through a fitted tracking device.';
SET FOREIGN_KEY_CHECKS = 1;
