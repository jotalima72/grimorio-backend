BEGIN;
CREATE TABLE character_casting (
 character_id INTEGER PRIMARY KEY REFERENCES characters(id) ON DELETE CASCADE,
 concentration_spell_id INTEGER REFERENCES spells(id) ON DELETE SET NULL,
 last_use TEXT
);
PRAGMA user_version = 4;
COMMIT;
