import {readFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {openDatabase,root} from '../src/database.js';
import {sqliteAdapter} from '../src/db-adapter.js';
// A conexão aplica primeiro as migrações pendentes. O UPDATE é idempotente.
const db=process.env.DATABASE_URL
 ? await (await import('../src/postgres.js')).openPostgres()
 : sqliteAdapter(openDatabase(resolve(root,process.env.DATABASE_PATH??'data/magias.sqlite')));
try{
 const sql=readFileSync(new URL('../database/backfill-upcast.sql',import.meta.url),'utf8');
 const result=await db.transaction(()=>db.run(sql));
 const count=await db.get("SELECT COUNT(*) AS n FROM spells s JOIN sources src ON src.id=s.source_id WHERE s.can_upcast=1 AND src.kind='book'");
 console.log(`Atualizadas: ${result.changes}. Magias oficiais com aprimoramento habilitado: ${count.n}.`);
}finally{await db.close();}
