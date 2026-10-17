BEGIN;
ALTER TABLE characters ADD COLUMN spellcasting_ability TEXT DEFAULT NULL CHECK(spellcasting_ability IS NULL OR spellcasting_ability IN ('str','dex','con','int','wis','cha'));
ALTER TABLE characters ADD COLUMN spellcasting_score INTEGER DEFAULT NULL CHECK((spellcasting_ability IS NULL AND spellcasting_score IS NULL) OR (spellcasting_ability IS NOT NULL AND spellcasting_score IS NOT NULL AND spellcasting_score BETWEEN 1 AND 30));
PRAGMA user_version = 6;
COMMIT;
