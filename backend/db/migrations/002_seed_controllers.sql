INSERT INTO controllers (name, manufacturer, processor_family, compatibility)
SELECT 'NIC Controller', 'NIC Technology', NULL, 'NOT_TESTED'
WHERE NOT EXISTS (SELECT 1 FROM controllers WHERE name = 'NIC Controller');

INSERT INTO controllers (name, processor_family, compatibility)
SELECT 'ESP32', 'ESP32', 'NOT_TESTED'
WHERE NOT EXISTS (SELECT 1 FROM controllers WHERE name = 'ESP32');

INSERT INTO controllers (name, processor_family, compatibility)
SELECT 'ESP32-S3', 'ESP32-S3', 'NOT_TESTED'
WHERE NOT EXISTS (SELECT 1 FROM controllers WHERE name = 'ESP32-S3');

INSERT INTO controllers (name, processor_family, compatibility)
SELECT 'STM32', 'STM32', 'NOT_TESTED'
WHERE NOT EXISTS (SELECT 1 FROM controllers WHERE name = 'STM32');

INSERT INTO controllers (name, processor_family, compatibility)
SELECT 'Arduino', 'Arduino', 'NOT_TESTED'
WHERE NOT EXISTS (SELECT 1 FROM controllers WHERE name = 'Arduino');

INSERT INTO controllers (name, processor_family, compatibility)
SELECT 'RP2040', 'RP2040', 'NOT_TESTED'
WHERE NOT EXISTS (SELECT 1 FROM controllers WHERE name = 'RP2040');
