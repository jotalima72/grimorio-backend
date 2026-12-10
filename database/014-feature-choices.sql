BEGIN;
CREATE TABLE character_feature_choices (
 character_id INTEGER NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
 feature_kind TEXT NOT NULL CHECK(feature_kind IN ('class','subclass')),
 feature_id INTEGER NOT NULL,
 choices_json TEXT NOT NULL DEFAULT '{}',
 revision INTEGER NOT NULL DEFAULT 1 CHECK(revision>=1),
 PRIMARY KEY(character_id,feature_kind,feature_id)
);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page)
SELECT (SELECT COALESCE(MAX(id),0) FROM class_features)+ROW_NUMBER() OVER(ORDER BY f.id,levels.level),f.class_id,f.source_id,levels.level,f.name,f.description,f.note,f.source_page
FROM class_features f JOIN sources src ON src.id=f.source_id JOIN classes cl ON cl.id=f.class_id
CROSS JOIN (SELECT 6 AS level UNION ALL SELECT 8 UNION ALL SELECT 10 UNION ALL SELECT 12 UNION ALL SELECT 14 UNION ALL SELECT 16) levels
WHERE f.name='Aumento no Valor de Atributo' AND f.level=4 AND src.reference='5.5-Livro do Jogador.pdf' AND src.owner_user_id IS NULL
AND (levels.level IN (8,12,16) OR (cl.name='Guerreiro' AND levels.level IN (6,14)) OR (cl.name='Ladino' AND levels.level=10))
AND NOT EXISTS(SELECT 1 FROM class_features existing WHERE existing.class_id=f.class_id AND existing.source_id=f.source_id AND existing.name=f.name AND existing.level=levels.level);
PRAGMA user_version=14;
COMMIT;
