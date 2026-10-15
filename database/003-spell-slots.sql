BEGIN;
CREATE TABLE character_spell_slots (
 character_id INTEGER NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
 level INTEGER NOT NULL CHECK(level BETWEEN 1 AND 9),
 total INTEGER NOT NULL DEFAULT 0 CHECK(total BETWEEN 0 AND 20),
 used INTEGER NOT NULL DEFAULT 0 CHECK(used BETWEEN 0 AND total),
 PRIMARY KEY(character_id,level)
);
PRAGMA user_version = 3;
COMMIT;
