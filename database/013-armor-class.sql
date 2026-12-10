BEGIN;
ALTER TABLE character_sheets ADD COLUMN armor_class_base INTEGER CHECK(armor_class_base BETWEEN 1 AND 99);
ALTER TABLE character_sheets ADD COLUMN shield_magic_bonus INTEGER NOT NULL DEFAULT 0 CHECK(shield_magic_bonus BETWEEN 0 AND 99);
PRAGMA user_version=13;
COMMIT;
