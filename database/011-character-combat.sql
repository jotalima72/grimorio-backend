BEGIN;
CREATE TABLE character_combat (
 character_id INTEGER PRIMARY KEY REFERENCES characters(id) ON DELETE CASCADE,
 max_hp INTEGER CHECK(max_hp BETWEEN 1 AND 9999),
 current_hp INTEGER CHECK(current_hp BETWEEN -9999 AND 9999),
 temporary_hp INTEGER NOT NULL DEFAULT 0 CHECK(temporary_hp BETWEEN 0 AND 9999),
 shield INTEGER NOT NULL DEFAULT 0 CHECK(shield IN(0,1)),
 inspiration INTEGER NOT NULL DEFAULT 0 CHECK(inspiration IN(0,1)),
 death_successes INTEGER NOT NULL DEFAULT 0 CHECK(death_successes BETWEEN 0 AND 3),
 death_failures INTEGER NOT NULL DEFAULT 0 CHECK(death_failures BETWEEN 0 AND 3),
 revision INTEGER NOT NULL DEFAULT 1 CHECK(revision>0),
 CHECK((max_hp IS NULL AND current_hp IS NULL) OR (max_hp IS NOT NULL AND current_hp IS NOT NULL AND current_hp<=max_hp)),
 CHECK(death_successes<3 OR death_failures<3)
);
PRAGMA user_version=11;
COMMIT;
