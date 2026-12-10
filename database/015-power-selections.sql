BEGIN;
CREATE TABLE character_power_selections (
 character_id INTEGER NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
 item_kind TEXT NOT NULL CHECK(item_kind IN ('class','subclass','species','feat')),
 item_id INTEGER NOT NULL,
 values_json TEXT NOT NULL DEFAULT '{}',
 revision INTEGER NOT NULL DEFAULT 1 CHECK(revision>=1),
 PRIMARY KEY(character_id,item_kind,item_id)
);
PRAGMA user_version=15;
COMMIT;
