-- ============================================================
-- RoadReady Fresh Database Setup
-- Target: MariaDB 10.4.32
--
-- IMPORTANT:
--   1. Create/select the EMPTY RoadReady database in Google Cloud/phpMyAdmin.
--   2. Run this entire file once against that database.
--   3. This is a fresh-install script, not a migration. It does not drop
--      existing tables or delete existing data.
--
-- Demo accounts (passwords are for local/testing use only):
--   sam.rivera@example.com   / MapleRoad!47
--   jamie.chen@example.com   / SilverTire!83
--   alicia.gomez@example.com / CedarDrive!26
--   marcus.webb@example.com  / AmberWrench!59
--   priya.patel@example.com  / RiverTrail!72
--
-- Demo vehicle ownership distribution: 1, 1, 2, 2, and 3 vehicles.
-- Total: 5 users and 9 vehicles.
-- ============================================================
CREATE DATABASE IF NOT EXISTS roadready;
USE roadready;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- RoadReady Database Schema + Dummy Test Data
-- MySQL 8+
--
-- Usage:
--   1. Create/select the database configured in .env (DB_NAME).
--   2. Run this entire file in MySQL/phpMyAdmin.
--
-- This script creates the RoadReady tables, views, and development
-- data in dependency order.
-- ============================================================

-- ------------------------------------------------------------
-- USERS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  email           VARCHAR(255) NOT NULL UNIQUE,
  password_hash   VARCHAR(255) NOT NULL,
  full_name       VARCHAR(120) NOT NULL,
  avatar_url      VARCHAR(500),
  created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- VEHICLES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS vehicles (
  id                INT AUTO_INCREMENT PRIMARY KEY,
  vin               VARCHAR(17) UNIQUE,
  nickname          VARCHAR(100),
  make              VARCHAR(60) NOT NULL,
  model             VARCHAR(60) NOT NULL,
  model_year        SMALLINT NOT NULL,
  trim              VARCHAR(60),
  engine            VARCHAR(80),
  transmission      VARCHAR(40),
  body_type         VARCHAR(40),
  current_mileage   INT NOT NULL DEFAULT 0,
  image_url         VARCHAR(500),
  estimated_value   DECIMAL(10,2) NULL,
  created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- USER / VEHICLE ACCESS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_vehicles (
  user_id     INT NOT NULL,
  vehicle_id  INT NOT NULL,
  role        VARCHAR(20) NOT NULL DEFAULT 'owner',
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, vehicle_id),
  CONSTRAINT fk_uv_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_uv_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- MAINTENANCE TYPES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS maintenance_types (
  id                       INT AUTO_INCREMENT PRIMARY KEY,
  name                     VARCHAR(100) NOT NULL UNIQUE,
  default_interval_miles   INT,
  default_interval_months  INT,
  created_at               TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- MAINTENANCE GUIDE
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS maintenance_guide_articles (
  id                    INT AUTO_INCREMENT PRIMARY KEY,
  maintenance_type_id   INT NOT NULL UNIQUE,
  title                 VARCHAR(150) NOT NULL,
  summary               VARCHAR(300),
  body_markdown         TEXT NOT NULL,
  risks_if_skipped      TEXT,
  updated_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_guide_type FOREIGN KEY (maintenance_type_id) REFERENCES maintenance_types(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- UPCOMING MAINTENANCE
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS vehicle_maintenance_schedule (
  id                    INT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id            INT NOT NULL,
  maintenance_type_id   INT NOT NULL,
  due_mileage           INT,
  due_date              DATE,
  status                VARCHAR(20) NOT NULL DEFAULT 'good',
  notes                 VARCHAR(255),
  created_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_sched_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE,
  CONSTRAINT fk_sched_type FOREIGN KEY (maintenance_type_id) REFERENCES maintenance_types(id),
  INDEX idx_schedule_vehicle (vehicle_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- MAINTENANCE HISTORY
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS maintenance_history (
  id                    INT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id            INT NOT NULL,
  maintenance_type_id   INT NOT NULL,
  service_date          DATE NOT NULL,
  mileage_at_service    INT NOT NULL,
  cost_cents            INT NOT NULL DEFAULT 0,
  shop_name             VARCHAR(150),
  notes                 VARCHAR(500),
  created_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_hist_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE,
  CONSTRAINT fk_hist_type FOREIGN KEY (maintenance_type_id) REFERENCES maintenance_types(id),
  INDEX idx_history_vehicle (vehicle_id),
  INDEX idx_history_date (service_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- REMINDERS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS reminders (
  id                INT AUTO_INCREMENT PRIMARY KEY,
  user_id           INT NOT NULL,
  schedule_id       INT NOT NULL,
  lead_time_miles   INT,
  lead_time_days    INT,
  channel           VARCHAR(20) NOT NULL DEFAULT 'email',
  sent_at           TIMESTAMP NULL,
  created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_rem_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_rem_schedule FOREIGN KEY (schedule_id) REFERENCES vehicle_maintenance_schedule(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- ------------------------------------------------------------
-- VEHICLE PHOTOS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS vehicle_photos (
  id INT(11) NOT NULL AUTO_INCREMENT,
  vehicle_id INT(11) NOT NULL,
  image_url VARCHAR(500) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  PRIMARY KEY (id),
  KEY vehicle_id (vehicle_id),
  CONSTRAINT vehicle_photos_ibfk_1 FOREIGN KEY (vehicle_id)
    REFERENCES vehicles (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- CUSTOM REMINDERS
-- Uses the composite user_vehicles key so a user can only create
-- custom reminders for a vehicle they have access to.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS custom_reminders (
  id INT(11) NOT NULL AUTO_INCREMENT,
  user_id INT(11) NOT NULL,
  vehicle_id INT(11) NOT NULL,
  name VARCHAR(100) NOT NULL,
  due_date DATE DEFAULT NULL,
  due_mileage INT(11) DEFAULT NULL,
  notes VARCHAR(255) DEFAULT NULL,
  completed_at TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP() ON UPDATE CURRENT_TIMESTAMP(),
  PRIMARY KEY (id),
  KEY idx_custom_reminders_user (user_id),
  KEY idx_custom_reminders_vehicle (vehicle_id),
  KEY fk_custom_reminders_user_vehicle (user_id, vehicle_id),
  CONSTRAINT fk_custom_reminders_user_vehicle FOREIGN KEY (user_id, vehicle_id)
    REFERENCES user_vehicles (user_id, vehicle_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- ============================================================
-- VIEWS
-- ============================================================
DROP VIEW IF EXISTS vehicle_next_service;
CREATE VIEW vehicle_next_service AS
SELECT
  vehicle_id,
  MIN(due_mileage) AS next_due_mileage
FROM vehicle_maintenance_schedule
WHERE status != 'completed'
GROUP BY vehicle_id;

DROP VIEW IF EXISTS vehicle_maintenance_this_year;
CREATE VIEW vehicle_maintenance_this_year AS
SELECT
  vehicle_id,
  COUNT(*) AS services_completed,
  SUM(cost_cents) AS total_cost_cents
FROM maintenance_history
WHERE YEAR(service_date) = YEAR(CURDATE())
GROUP BY vehicle_id;

DROP VIEW IF EXISTS vehicle_status;
CREATE VIEW vehicle_status AS
SELECT
  vehicle_id,
  CASE
    WHEN MAX(status = 'overdue') = 1 THEN 'overdue'
    WHEN MAX(status = 'soon') = 1 THEN 'soon'
    ELSE 'good'
  END AS overall_status
FROM vehicle_maintenance_schedule
WHERE status != 'completed'
GROUP BY vehicle_id;


-- ============================================================
-- MAINTENANCE TYPES (all 12)
-- ============================================================
INSERT INTO maintenance_types (id, name, default_interval_miles, default_interval_months) VALUES
(1, 'Oil Change', 5000, 6),
(2, 'Tire Rotation', 7500, 6),
(3, 'Brake Inspection', 12000, 12),
(4, 'Coolant Flush', 30000, 24),
(5, 'Battery Replacement', NULL, 48),
(6, 'Air Filter Replacement', 15000, 12),
(7, 'Transmission Fluid Service', 60000, 36),
(8, 'Spark Plug Replacement', 30000, 24),
(9, 'Brake Fluid Service', NULL, 24),
(10, 'Suspension and Steering Inspection', 15000, 12),
(11, 'Tire Pressure and Condition', NULL, 1),
(12, 'Belts and Hoses Inspection', 30000, 24);

-- ============================================================
-- USERS
-- Password hashes use bcrypt. Change these demo credentials before
-- exposing the database or app publicly.
-- ============================================================
INSERT INTO users (id, email, password_hash, full_name, avatar_url) VALUES
(1, 'sam.rivera@example.com', '$2y$12$0vKv6EY2c2EpNRA/JItsD.jrTHbajp3EyiZ7YFSxQNWLLANLgPp.e', 'Sam Rivera', NULL),
(2, 'jamie.chen@example.com', '$2y$12$riqwqSdkPkpshpWRTvrHH.MlcW2Z2huQGQm6cnzXC3YjuHA2d23Ya', 'Jamie Chen', NULL),
(3, 'alicia.gomez@example.com', '$2y$12$k9TSFYwNEHaURcULg7Emd.cQAdRxUuMgLKUmD8xlt6WbswjG66vPO', 'Alicia Gomez', NULL),
(4, 'marcus.webb@example.com', '$2y$12$g6BpfqN/n1zmKH2AUGCqG.YmfDXd0CgFudrB3ISQGwJIP4WgPodyi', 'Marcus Webb', NULL),
(5, 'priya.patel@example.com', '$2y$12$VYpOyQAYa5LrbN.pJVkfHuscaRwyRCDSZqbpPmljB9BhBzczxtknC', 'Priya Patel', NULL);

-- ============================================================
-- VEHICLES (9 total)
-- ============================================================
INSERT INTO vehicles
(id, vin, nickname, make, model, model_year, trim, engine, transmission, body_type, current_mileage, image_url, estimated_value)
VALUES
(1, '19UUA56603A012345', 'Blue', 'Acura', 'TL', 2003, 'Base', '3.2L V6', 'Automatic', 'Sedan', 142850, 'images/2003 Acura TL Base.webp', 4200.00),
(2, '2HGFC2F59JH123456', 'Civic', 'Honda', 'Civic', 2018, 'LX', '2.0L I4', 'CVT', 'Sedan', 61200, 'images/2018 Honda Civic LX.jpg', 13500.00),
(3, '2T3P1RFV0LC123456', 'RAV4', 'Toyota', 'RAV4', 2020, 'XLE', '2.5L I4', 'Automatic', 'SUV', 34500, 'images/2020 Toyota RAV4 XLE.webp', 22800.00),
(4, '1FTFW1ET5EFA12345', 'The Hauler', 'Ford', 'F-150', 2015, 'XLT', '5.0L V8', 'Automatic', 'Truck', 98750, 'images/2015 Ford F-150 XLT.jpg', 18900.00),
(5, '4S4BSANC5G3123456', 'Outback', 'Subaru', 'Outback', 2016, 'Premium', '2.5L H4', 'CVT', 'Wagon', 88000, 'images/2016 Subaru Outback Premium.jpg', 14200.00),
(6, 'KM8J3CA46NU123456', 'Tucson', 'Hyundai', 'Tucson', 2022, 'SEL', '2.5L I4', 'Automatic', 'SUV', 28600, 'images/2022 Hyundai Tucson SEL.jpg', 21800.00),
(7, 'JM3KFBCM5K0123456', 'CX-5', 'Mazda', 'CX-5', 2019, 'Touring', '2.5L I4', 'Automatic', 'SUV', 70400, 'images/2019 Mazda CX-5 Touring.jpg', 16900.00),
(8, '5XYPHDA55MG123456', 'Telluride', 'Kia', 'Telluride', 2021, 'EX', '3.8L V6', 'Automatic', 'SUV', 51200, 'images/2021 Kia Telluride EX.jpg', 25700.00),
(9, '1GCUYDED7HZ123456', 'Silverado', 'Chevrolet', 'Silverado 1500', 2017, 'LT', '5.3L V8', 'Automatic', 'Truck', 112300, 'images/2017 Chevrolet Silverado 1500 LT.webp', 20500.00);

-- ============================================================
-- USER / VEHICLE ACCESS
-- 2 users own 1 vehicle, 2 own 2 vehicles, 1 owns 3 vehicles.
-- ============================================================
INSERT INTO user_vehicles (user_id, vehicle_id, role) VALUES
(1, 1, 'owner'),
(2, 2, 'owner'),
(3, 3, 'owner'), (3, 4, 'owner'),
(4, 5, 'owner'), (4, 6, 'owner'),
(5, 7, 'owner'), (5, 8, 'owner'), (5, 9, 'owner');

/*
 * Upsert all 12 articles. The maintenance type is looked up by its name,
 * rather than assuming auto-increment IDs are identical on every install.
 */

/* 1. Oil Change */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Engine Oil and Filter Change',
    'Learn why engine oil and its filter need regular replacement to protect the engine and maintain reliable lubrication.',
    '## Why engine oil matters

Engine oil lubricates moving parts, helps carry heat away from internal components, and suspends dirt and combustion by-products so the oil filter can capture them.

## What the service includes

- Drain the old engine oil.
- Replace the oil filter with the correct part.
- Install the manufacturer-recommended oil type and viscosity.
- Check the oil level and inspect for leaks.
- Reset the maintenance reminder when applicable.

## When to schedule it

Follow the interval in the owner''s manual. The correct interval depends on the vehicle, engine, oil specification, driving conditions, and oil-life monitoring system. Severe conditions such as frequent short trips, towing, dusty roads, or extreme temperatures may require more frequent service.

## Helpful owner checks

Check the dipstick or electronic oil-level display as directed by the owner''s manual. If the oil-pressure warning light comes on, stop safely and follow the manual''s instructions; do not continue driving with an oil-pressure warning.',
    'Skipping oil changes can allow oil to become contaminated or break down. This increases friction and wear, can contribute to sludge buildup, and may lead to overheating or severe engine damage. Low oil level or oil-pressure problems can cause damage very quickly.'
FROM maintenance_types mt
WHERE mt.name = 'Oil Change'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 2. Tire Rotation */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Tire Rotation and Wear Inspection',
    'Understand how rotating tires helps promote even tread wear, extend tire life, and reveal developing tire problems.',
    '## Why tire rotation matters

Tires can wear at different rates depending on whether a vehicle is front-wheel drive, rear-wheel drive, or all-wheel drive. Steering, braking, weight distribution, and driving habits also affect wear.

## What the service includes

- Move each tire to the position specified by the vehicle and tire manufacturer.
- Inspect tread depth and look for uneven wear.
- Check for cuts, bulges, punctures, and other visible damage.
- Set tire pressures to the vehicle manufacturer''s recommended cold pressures.
- Confirm wheel fasteners are tightened to the specified torque.

## Rotation patterns

The correct pattern depends on tire type and drivetrain. Directional tires, staggered wheel setups, and some performance tires may have restrictions. Always use the pattern specified for the vehicle and tires.

## When to schedule it

Use the interval in the owner''s manual or tire manufacturer''s guidance. Rotate sooner if uneven wear is developing, after confirming the tires are suitable for rotation.',
    'Skipping rotations can cause uneven tread wear, shorten tire life, increase road noise, and reduce wet-weather traction. Rotation cannot correct alignment, suspension, or inflation problems, so persistent uneven wear should be inspected.'
FROM maintenance_types mt
WHERE mt.name = 'Tire Rotation'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 3. Brake Inspection */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Brake System Inspection',
    'Learn what technicians check to help ensure the vehicle can slow down and stop predictably.',
    '## Why brake inspections matter

The braking system is a critical safety system. Pads, shoes, rotors, drums, hydraulic components, hoses, and electronic controls all need to work together.

## What the service includes

- Inspect brake pad or shoe thickness.
- Check rotors and drums for wear, scoring, cracking, or heat damage.
- Inspect calipers, wheel cylinders, hoses, and visible brake lines for leaks or damage.
- Check brake fluid level and condition.
- Listen for abnormal noises and evaluate pedal feel.
- Scan for relevant ABS or brake-system faults when appropriate.

## Warning signs

Arrange an inspection promptly if you notice grinding, persistent squealing, vibration while braking, a soft or sinking pedal, pulling to one side, or a brake warning light. If braking performance changes significantly, stop driving when safe and arrange assistance.

## Service interval

Follow the inspection schedule in the owner''s manual. Have the system checked sooner whenever symptoms appear.',
    'Worn or damaged brakes can increase stopping distance and may cause loss of braking ability. Delayed repairs can also damage rotors, drums, calipers, or other expensive components.'
FROM maintenance_types mt
WHERE mt.name = 'Brake Inspection'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 4. Coolant Flush */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Engine Coolant Service',
    'Learn how coolant protects the engine from overheating, freezing, and internal corrosion.',
    '## What coolant does

Engine coolant transfers heat away from the engine and helps protect the cooling system against freezing and corrosion. Coolant chemistry degrades over time, and the correct formulation is specific to the vehicle.

## What the service includes

- Check coolant level when the engine is completely cool.
- Inspect the radiator, reservoir, hoses, clamps, and water pump area for leaks.
- Test coolant condition when appropriate.
- Drain and refill or flush the system according to the manufacturer''s procedure.
- Use the specified coolant type and correct mixture.
- Bleed trapped air from the system when required and verify operating temperature.

## Important safety note

Never remove a radiator or pressurized coolant cap while the engine is hot. Hot coolant can cause severe burns. Do not mix coolant types unless the manufacturer specifically permits it.

## When to schedule it

Use the time and mileage interval in the owner''s manual. Some vehicles use long-life coolant and have different service requirements.',
    'Old, contaminated, incorrect, or low coolant can contribute to corrosion, restricted coolant flow, overheating, freezing damage, and expensive engine repairs. Severe overheating can damage cylinder heads, head gaskets, and other engine components.'
FROM maintenance_types mt
WHERE mt.name = 'Coolant Flush'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 5. Battery Replacement */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Battery Testing and Replacement',
    'Understand how battery testing can identify a weak starting battery before it leaves you stranded.',
    '## What the battery does

The 12-volt battery supplies power to start the vehicle and supports electrical systems when the engine is off. Charging-system problems can also cause repeated battery failures.

## What the service includes

- Test battery state of charge and starting capability.
- Inspect the case for swelling, cracks, or leakage.
- Check terminals and cables for corrosion or looseness.
- Test the charging system when symptoms suggest a problem.
- Install the correct battery group size and specification when replacement is needed.
- Perform battery registration or electronic resets if the vehicle requires them.

## Warning signs

Slow cranking, dim lights, repeated jump-starts, battery warning messages, or a battery that is several years old may indicate a problem. Temperature extremes can shorten battery life.

## Care tips

Keep terminals clean and secure. If the vehicle will sit unused for an extended period, follow the manufacturer''s storage and battery-maintenance guidance.',
    'A weak battery can cause no-start situations and unreliable electrical operation. A failing battery or charging-system fault may also create warning messages and place additional strain on the starting and charging systems.'
FROM maintenance_types mt
WHERE mt.name = 'Battery Replacement'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 6. Air Filter Replacement */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Engine Air Filter Replacement',
    'Learn how the engine air filter keeps dust and debris out of the engine while allowing proper airflow.',
    '## Why the engine air filter matters

The engine air filter cleans incoming air before it enters the engine. A clean filter helps protect internal components from abrasive dust and supports the airflow the engine management system expects.

## What the service includes

- Locate the engine air-filter housing.
- Inspect the filter for dirt, damage, moisture, or improper fit.
- Check the housing and intake duct for debris or cracks.
- Install the correct replacement filter when needed.
- Ensure the housing is fully closed and sealed.

## When to replace it

Follow the maintenance schedule in the owner''s manual. Dusty roads, construction areas, and other dirty environments can require more frequent inspection or replacement.

## Engine air filter vs. cabin air filter

The engine air filter protects the engine. The cabin air filter cleans air entering the passenger compartment. They are separate parts with separate service intervals.',
    'A severely restricted filter can reduce airflow and may affect engine performance and fuel economy. A damaged or poorly fitted filter can allow abrasive dirt into the intake system, accelerating wear.'
FROM maintenance_types mt
WHERE mt.name = 'Air Filter Replacement'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 7. Transmission Fluid Service */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Transmission Fluid Inspection and Service',
    'Understand how transmission fluid lubricates, cools, and supports proper operation of the transmission.',
    '## What transmission fluid does

Transmission fluid lubricates internal components, helps control temperature, and in many transmissions provides the hydraulic pressure needed for shifting. Fluid requirements vary significantly by transmission design.

## What the service includes

- Check for leaks around the transmission, cooler lines, and seals.
- Inspect fluid condition where the vehicle provides an approved checking procedure.
- Use only the exact fluid specification required by the manufacturer.
- Perform a drain-and-fill or other specified service procedure when due.
- Set the fluid level using the manufacturer''s temperature and operating procedure.

## Important considerations

Some transmissions do not have a conventional dipstick. Certain designs require a specific fluid temperature and vehicle-level procedure to check the level. Do not add generic transmission fluid or use a universal flush procedure without confirming manufacturer guidance.

## When to schedule it

Follow the owner''s manual for the transmission type and driving conditions. Towing, heavy loads, and severe use may change the service interval.',
    'Degraded or incorrect fluid can contribute to overheating, poor lubrication, slipping, harsh or delayed shifts, and premature transmission wear. Transmission repairs can be costly, so investigate leaks or shifting symptoms promptly.'
FROM maintenance_types mt
WHERE mt.name = 'Transmission Fluid Service'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 8. Spark Plug Replacement */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Spark Plug Inspection and Replacement',
    'Learn how spark plugs ignite the air-fuel mixture and why worn plugs can cause drivability problems.',
    '## What spark plugs do

In gasoline engines, spark plugs create the electrical spark that ignites the compressed air-fuel mixture in each cylinder. Plug design and replacement intervals vary by engine.

## What the service includes

- Identify the specified spark plug type and gap.
- Inspect plugs for wear, deposits, damage, or abnormal coloration.
- Check ignition coils and boots when symptoms indicate a problem.
- Install the correct plugs using the specified torque.
- Follow any required procedures for accessing components and reconnecting ignition parts.

## Warning signs

Possible symptoms of worn or failing spark plugs include rough idling, hesitation, hard starting, reduced performance, or an illuminated check-engine light. Misfire symptoms should be diagnosed rather than assuming spark plugs are the cause.

## When to schedule it

Use the mileage or time interval specified by the vehicle manufacturer. Some long-life plugs last substantially longer than conventional plugs.',
    'Worn or damaged spark plugs can cause misfires, rough running, reduced fuel efficiency, and increased emissions. Continued misfiring can damage the catalytic converter and may cause further engine problems.'
FROM maintenance_types mt
WHERE mt.name = 'Spark Plug Replacement'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 9. Brake Fluid Service */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Brake Fluid Service',
    'Learn why brake fluid condition matters and how moisture contamination can affect braking performance.',
    '## Why brake fluid matters

Brake fluid transfers force from the brake pedal to the braking components at the wheels. Most brake fluids absorb moisture over time, which can lower the fluid''s boiling point and contribute to internal corrosion.

## What the service includes

- Inspect the reservoir level and check for signs of leaks.
- Identify the exact brake-fluid specification required by the vehicle.
- Test fluid condition when an approved test method is available.
- Replace fluid using the manufacturer''s bleeding procedure.
- Confirm the pedal feels firm and check for leaks after service.

## Important safety notes

Brake fluid can damage paint. Keep the correct fluid container sealed and avoid contaminating the system. Never use a fluid type that does not meet the vehicle specification.

## When to schedule it

Follow the time-based interval in the owner''s manual. Some manufacturers specify replacement by time even when the vehicle has low mileage.',
    'Moisture-contaminated fluid can boil under heavy braking, potentially causing a soft pedal or reduced braking. Contamination can also contribute to corrosion and damage to hydraulic brake components.'
FROM maintenance_types mt
WHERE mt.name = 'Brake Fluid Service'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 10. Suspension and Steering Inspection */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Suspension and Steering Inspection',
    'Understand how suspension and steering components affect handling, tire wear, comfort, and vehicle control.',
    '## Why these systems matter

Suspension components help keep the tires in contact with the road, while steering components allow the driver to control the vehicle''s direction. Wear or damage can affect stability and tire wear.

## What the inspection includes

- Check shocks and struts for leaks or damage.
- Inspect ball joints, control arms, and bushings.
- Check tie-rod ends and other steering linkage.
- Look for damaged springs, mounts, and related hardware.
- Inspect for uneven tire wear and listen for clunks or rattles.
- Recommend alignment checks when symptoms or repairs indicate they are needed.

## Warning signs

Pay attention to excessive bouncing, drifting, vibration, steering looseness, clunking noises, or uneven tire wear. A vehicle that suddenly becomes difficult to steer or control should not be driven until inspected.

## When to schedule it

Follow the manufacturer''s inspection schedule and request an inspection when symptoms develop, after a significant impact, or when uneven tire wear appears.',
    'Worn or damaged components can reduce handling stability, increase stopping distances in some conditions, cause uneven tire wear, and make the vehicle harder to control. A failed steering or suspension component can create a serious safety hazard.'
FROM maintenance_types mt
WHERE mt.name = 'Suspension and Steering Inspection'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 11. Tire Pressure and Condition */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Tire Pressure and Condition',
    'Learn how correct tire pressure and regular condition checks support safety, tire life, and fuel efficiency.',
    '## Why tire pressure matters

Tires lose air naturally over time. Incorrect pressure changes the tire''s contact with the road, affects handling, and can cause excessive heat or uneven wear.

## What to check

- Measure pressure when tires are cold.
- Use the pressure listed on the driver-door placard or in the owner''s manual, not the maximum pressure printed on the tire sidewall.
- Inspect tread depth and look for cuts, bulges, cracks, or embedded objects.
- Check the spare tire if the vehicle has one.
- Make sure valve caps are installed and investigate recurring pressure loss.

## Tire-pressure monitoring systems

A TPMS warning means at least one tire may be underinflated or the system needs attention. Check all tires with a gauge; do not rely solely on the dashboard display.

## When to check

Check pressure at least monthly and before long trips, and recheck after significant temperature changes. Follow the tire and vehicle manufacturers'' guidance.',
    'Underinflated tires can overheat, wear prematurely, reduce handling response, and increase the risk of tire failure. Overinflation can reduce the contact patch and contribute to uneven wear or a harsher ride. Damaged or excessively worn tires may not provide adequate traction.'
FROM maintenance_types mt
WHERE mt.name = 'Tire Pressure and Condition'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;

/* 12. Belts and Hoses Inspection */
INSERT INTO maintenance_guide_articles
    (maintenance_type_id, title, summary, body_markdown, risks_if_skipped)
SELECT
    mt.id,
    'Belts and Hoses Inspection',
    'Learn how routine inspection of engine belts and hoses can help prevent breakdowns and cooling-system problems.',
    '## Why belts and hoses matter

Accessory drive belts power components such as the alternator, water pump, or air-conditioning compressor, depending on the vehicle. Hoses carry coolant and other fluids through their respective systems.

## What the inspection includes

- Check drive belts for cracks, fraying, glazing, contamination, or missing ribs.
- Inspect belt tensioners and pulleys for noise, looseness, or misalignment.
- Check coolant hoses for swelling, soft spots, cracking, hardening, or leaks.
- Inspect clamps and connections for corrosion or seepage.
- Replace components according to the manufacturer''s schedule or when deterioration is found.

## Warning signs

Squealing noises, visible belt damage, coolant smell, low coolant level, or wet areas around hose connections deserve prompt attention. Never inspect moving belts with the engine running.

## When to schedule it

Follow the owner''s manual and have belts and hoses checked during routine service, especially as the vehicle ages.',
    'A failed drive belt can disable important accessories and may cause overheating or loss of charging, depending on the engine design. A failed coolant hose can cause rapid coolant loss and overheating, potentially resulting in severe engine damage.'
FROM maintenance_types mt
WHERE mt.name = 'Belts and Hoses Inspection'
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    summary = VALUES(summary),
    body_markdown = VALUES(body_markdown),
    risks_if_skipped = VALUES(risks_if_skipped),
    updated_at = CURRENT_TIMESTAMP;


-- ============================================================
-- VEHICLE MAINTENANCE SCHEDULE
-- ============================================================
INSERT INTO vehicle_maintenance_schedule
(id, vehicle_id, maintenance_type_id, due_mileage, due_date, status, notes)
VALUES
(1, 1, 1, 143500, '2026-12-15', 'soon', NULL),
(2, 1, 3, 146000, '2027-02-01', 'good', NULL),
(3, 2, 1, 63000, '2026-12-10', 'soon', NULL),
(4, 2, 2, 65000, '2027-01-20', 'good', NULL),
(5, 3, 1, 39500, '2027-01-10', 'good', NULL),
(6, 3, 11, NULL, '2026-12-05', 'overdue', 'Check pressure and tread condition'),
(7, 4, 3, 99000, '2026-10-15', 'overdue', 'Squeaking noticed during braking'),
(8, 4, 4, 105000, '2027-04-01', 'good', NULL),
(9, 5, 1, 90000, '2027-01-05', 'soon', NULL),
(10, 6, 10, 30000, '2027-03-01', 'good', NULL),
(11, 7, 2, 75000, '2027-02-15', 'good', NULL),
(12, 8, 9, NULL, '2026-12-20', 'soon', 'Time-based brake fluid service'),
(13, 9, 12, 120000, '2027-06-01', 'good', NULL);

-- ============================================================
-- MAINTENANCE HISTORY
-- ============================================================
INSERT INTO maintenance_history
(id, vehicle_id, maintenance_type_id, service_date, mileage_at_service, cost_cents, shop_name, notes)
VALUES
(1, 1, 1, '2026-08-02', 140000, 4800, 'Quick Lube Express', 'Full synthetic oil and filter'),
(2, 1, 3, '2026-04-18', 137500, 21000, 'Downtown Auto Care', 'Replaced front brake pads'),
(3, 2, 1, '2026-09-10', 58000, 4500, 'Honda of Elizabethtown', NULL),
(4, 2, 2, '2026-05-02', 55500, 2800, 'Honda of Elizabethtown', NULL),
(5, 3, 1, '2026-07-14', 32000, 5500, 'Toyota Certified Service', NULL),
(6, 4, 1, '2026-06-28', 95500, 6200, 'Webb Home Garage', 'Used synthetic blend'),
(7, 4, 5, '2025-12-01', 92000, 15900, 'AutoZone', 'Battery replacement'),
(8, 5, 2, '2026-03-12', 85000, 3200, 'Subaru Service Center', NULL),
(9, 6, 1, '2026-10-01', 25000, 6100, 'Hyundai Service', NULL),
(10, 7, 6, '2026-02-20', 65000, 3900, 'Mazda Service', 'Engine air filter replaced'),
(11, 8, 1, '2026-08-22', 48000, 6700, 'Kia Service Center', NULL),
(12, 9, 3, '2026-05-16', 108000, 18500, 'County Line Auto', 'Inspected brakes and replaced rear pads');

-- ============================================================
-- STANDARD REMINDERS
-- Each reminder user owns the vehicle associated with its schedule.
-- ============================================================
INSERT INTO reminders
(id, user_id, schedule_id, lead_time_miles, lead_time_days, channel, sent_at)
VALUES
(1, 1, 1, 500, NULL, 'email', NULL),
(2, 2, 3, 300, 14, 'email', NULL),
(3, 3, 6, NULL, 7, 'email', NULL),
(4, 3, 5, 500, NULL, 'email', NULL),
(5, 4, 7, NULL, 3, 'email', NULL),
(6, 5, 12, NULL, 14, 'email', NULL);

-- ============================================================
-- CUSTOM REMINDERS
-- ============================================================
INSERT INTO custom_reminders
(id, user_id, vehicle_id, name, due_date, due_mileage, notes, completed_at)
VALUES
(1, 1, 1, 'Renew vehicle registration', '2027-01-31', NULL, 'Check renewal notice before due date', NULL),
(2, 2, 2, 'Replace wiper blades', NULL, 65000, 'Inspect blades before winter weather', NULL),
(3, 3, 3, 'Annual inspection', '2027-03-15', NULL, 'Schedule state inspection', NULL),
(4, 4, 6, 'Clean and protect interior', '2026-12-18', NULL, 'Detail interior', NULL),
(5, 5, 8, 'Check roof rack hardware', NULL, 55000, 'Verify mounts are secure', NULL);

-- ============================================================
-- VEHICLE PHOTOS
-- ============================================================
INSERT INTO vehicle_photos (id, vehicle_id, image_url) VALUES
(1, 1, '../images/acura-tl.png'),
(2, 2, '../images/honda-civic.png'),
(3, 3, '../images/toyota-rav4.png'),
(4, 4, '../images/ford-f150.png'),
(5, 5, '../images/subaru-outback.png'),
(6, 6, '../images/hyundai-tucson.png'),
(7, 7, '../images/mazda-cx5.png'),
(8, 8, '../images/kia-telluride.png'),
(9, 9, '../images/chevrolet-silverado.png');

-- ============================================================
-- QUICK VERIFICATION
-- ============================================================
SELECT u.id, u.full_name, COUNT(uv.vehicle_id) AS vehicle_count
FROM users u
LEFT JOIN user_vehicles uv ON uv.user_id = u.id
GROUP BY u.id, u.full_name
ORDER BY u.id;

SELECT COUNT(*) AS total_users FROM users;
SELECT COUNT(*) AS total_vehicles FROM vehicles;
SELECT COUNT(*) AS maintenance_guide_articles FROM maintenance_guide_articles;

-- ============================================================
-- END OF ROADREADY FRESH DATABASE SETUP
-- ============================================================
