-- TWRN final model: constraints added AFTER the Workbench forward-engineered schema.
-- Why separate: MySQL Workbench 8.0.47 models cannot hold CHECK constraints or triggers, so these
-- rules are NOT shown in the ERD. They were executed and tested on MySQL Server 8.0.46 (19 Oct 2026).
-- MySQL CHECK accepts TRUE or UNKNOWN, so nullable columns are tested explicitly with IS NULL.
-- A CHECK can only read its own row; rules that need another table use triggers below.
USE twrn;

-- ---------- Single-row CHECK constraints ----------
ALTER TABLE CENTRE_ASSIGNMENT ADD CONSTRAINT ck_assign_dates
  CHECK (Assign_End_Date IS NULL OR Assign_End_Date >= Assign_Start_Date);
ALTER TABLE QUALIFICATION ADD CONSTRAINT ck_qual_category
  CHECK (Qual_Category IN ('Qualification', 'Authorisation'));
ALTER TABLE EMP_QUALIFICATION ADD CONSTRAINT ck_qual_dates
  CHECK (EmpQual_Expiry_Date IS NULL OR EmpQual_Expiry_Date >= EmpQual_Date_Obtained);
ALTER TABLE RESCUE_REPORT ADD CONSTRAINT ck_report_urgency
  CHECK (Report_Urgency IN ('High', 'Medium', 'Low'));
ALTER TABLE ANIMAL ADD CONSTRAINT ck_animal_sex
  CHECK (Animal_Sex IN ('M', 'F', 'Unknown'));
ALTER TABLE CARE_EPISODE ADD CONSTRAINT ck_episode_outcome_domain
  CHECK (Episode_Outcome IS NULL OR Episode_Outcome IN ('Released', 'Permanent Care', 'External Transfer', 'Died'));
ALTER TABLE CARE_EPISODE ADD CONSTRAINT ck_episode_outcome_pair
  CHECK ((Episode_Outcome IS NULL) = (Episode_Outcome_Date IS NULL));
ALTER TABLE CARE_EPISODE ADD CONSTRAINT ck_episode_dates
  CHECK (Episode_Outcome_Date IS NULL OR Episode_Outcome_Date >= Episode_Admission_Date);
ALTER TABLE CENTRE_TRANSFER ADD CONSTRAINT ck_transfer_two_centres
  CHECK (From_Centre_ID <> To_Centre_ID);
ALTER TABLE ENCLOSURE ADD CONSTRAINT ck_enclosure_capacity
  CHECK (Enclosure_Capacity > 0);
ALTER TABLE ENCLOSURE_PLACEMENT ADD CONSTRAINT ck_placement_dates
  CHECK (Placement_End_Date IS NULL OR Placement_End_Date >= Placement_Start_Date);
ALTER TABLE TREATMENT_PRODUCT ADD CONSTRAINT ck_quantity_used
  CHECK (TreatProd_Quantity > 0);
ALTER TABLE CENTRE_STOCK ADD CONSTRAINT ck_stock_quantity
  CHECK (Stock_Quantity >= 0);
ALTER TABLE EQUIPMENT_ISSUE ADD CONSTRAINT ck_issue_dates
  CHECK (Issue_Return_Date IS NULL OR Issue_Return_Date >= Issue_Date);
ALTER TABLE EQUIPMENT_ISSUE ADD CONSTRAINT ck_return_condition_needs_return
  CHECK (Issue_Return_Condition IS NULL OR Issue_Return_Date IS NOT NULL);
ALTER TABLE EQUIPMENT ADD CONSTRAINT ck_equipment_status
  CHECK (Equipment_Status IN ('In Service', 'Under Repair', 'Retired'));
ALTER TABLE MAINTENANCE_EVENT ADD CONSTRAINT ck_maint_type
  CHECK (Maint_Type IN ('Inspection', 'Repair'));
ALTER TABLE MAINTENANCE_EVENT ADD CONSTRAINT ck_maint_cost
  CHECK (Maint_Cost >= 0);
ALTER TABLE DEVICE_FITTING ADD CONSTRAINT ck_fitting_dates
  CHECK (Fitting_Removal_Date IS NULL OR Fitting_Removal_Date >= Fitting_Date);
ALTER TABLE PRODUCT_SUPPLIER ADD CONSTRAINT ck_prodsupp_status
  CHECK (ProdSupp_Status IN ('Approved', 'Suspended'));

-- ---------- Derived value used by reports and by a trigger ----------
-- The centre holding an episode on a given date: the receiving centre of the latest transfer
-- on or before that date, otherwise the admission centre. Nothing stores "current centre".
DELIMITER //
CREATE FUNCTION fn_centre_on(p_episode VARCHAR(10), p_date DATE) RETURNS VARCHAR(6)
READS SQL DATA
BEGIN
  DECLARE v_centre VARCHAR(6);
  SELECT t.To_Centre_ID INTO v_centre FROM CENTRE_TRANSFER t
   WHERE t.Care_Episode_ID = p_episode AND t.Transfer_Date <= p_date
   ORDER BY t.Transfer_Date DESC LIMIT 1;
  IF v_centre IS NULL THEN
    SELECT e.Centre_ID INTO v_centre FROM CARE_EPISODE e WHERE e.Care_Episode_ID = p_episode;
  END IF;
  RETURN v_centre;
END//

-- ---------- Cross-table rules (triggers; documented business rules in the ERD) ----------
-- R4: a RELEASED_EPISODE row may exist only for an episode whose outcome is Released.
CREATE TRIGGER trg_release_requires_outcome BEFORE INSERT ON RELEASED_EPISODE FOR EACH ROW
BEGIN
  IF NOT ((SELECT Episode_Outcome FROM CARE_EPISODE WHERE Care_Episode_ID = NEW.Care_Episode_ID) <=> 'Released') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R4: release details require Episode_Outcome = Released';
  END IF;
END//
CREATE TRIGGER trg_outcome_keeps_release BEFORE UPDATE ON CARE_EPISODE FOR EACH ROW
BEGIN
  IF NOT (NEW.Episode_Outcome <=> 'Released')
     AND EXISTS (SELECT 1 FROM RELEASED_EPISODE r WHERE r.Care_Episode_ID = NEW.Care_Episode_ID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R4: episode has release details; outcome must stay Released';
  END IF;
END//
-- R6/R7: placements fall inside the episode, do not overlap, and use an enclosure at the centre
-- that holds the animal on the placement start date.
CREATE TRIGGER trg_placement_rules BEFORE INSERT ON ENCLOSURE_PLACEMENT FOR EACH ROW
BEGIN
  DECLARE v_adm DATE; DECLARE v_end DATE;
  SELECT Episode_Admission_Date, Episode_Outcome_Date INTO v_adm, v_end FROM CARE_EPISODE WHERE Care_Episode_ID = NEW.Care_Episode_ID;
  IF NEW.Placement_Start_Date < v_adm OR (v_end IS NOT NULL AND NEW.Placement_Start_Date > v_end) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R6: placement must start within its care episode';
  END IF;
  IF EXISTS (SELECT 1 FROM ENCLOSURE_PLACEMENT p
              WHERE p.Care_Episode_ID = NEW.Care_Episode_ID
                AND p.Placement_Start_Date < IFNULL(NEW.Placement_End_Date, '9999-12-31')
                AND IFNULL(p.Placement_End_Date, '9999-12-31') > NEW.Placement_Start_Date) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R6: placements of one episode must not overlap';
  END IF;
  IF NEW.Centre_ID <> fn_centre_on(NEW.Care_Episode_ID, NEW.Placement_Start_Date) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R7: enclosure must be at the centre holding the animal';
  END IF;
END//
-- R10: an item cannot be issued while a previous issue is still open.
CREATE TRIGGER trg_issue_no_overlap BEFORE INSERT ON EQUIPMENT_ISSUE FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM EQUIPMENT_ISSUE i WHERE i.Equipment_ID = NEW.Equipment_ID
              AND i.Issue_Date <= NEW.Issue_Date AND (i.Issue_Return_Date IS NULL OR i.Issue_Return_Date > NEW.Issue_Date)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R10: equipment is still issued';
  END IF;
END//
-- R12: a device is fitted on or after the release date (CARE_EPISODE.Episode_Outcome_Date).
CREATE TRIGGER trg_fitting_after_release BEFORE INSERT ON DEVICE_FITTING FOR EACH ROW
BEGIN
  IF NEW.Fitting_Date < (SELECT Episode_Outcome_Date FROM CARE_EPISODE WHERE Care_Episode_ID = NEW.Care_Episode_ID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R12: device fitted before release';
  END IF;
END//
DELIMITER ;
