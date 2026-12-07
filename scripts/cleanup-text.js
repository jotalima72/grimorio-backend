import {resolve} from 'node:path';
import {openDatabase,root} from '../src/database.js';
import {sqliteAdapter} from '../src/db-adapter.js';
import {planTextCleanup,cleanupSummary,applyTextCleanup,restoreTextCleanup} from '../src/text-cleanup.js';
const args=process.argv.slice(2);
const restoreIndex=args.indexOf('--restore');
if(!((args.length===0)||(args.length===1&&['--apply','--dry-run'].includes(args[0]))||(args.length===2&&args[0]==='--restore'&&/^[a-f0-9-]{36}$/.test(args[1]))))throw new Error('Use --dry-run, --apply ou --restore UUID.');
let db;
try{
 db=process.env.DATABASE_URL?await (await import('../src/postgres.js')).openPostgres():sqliteAdapter(openDatabase(resolve(root,process.env.DATABASE_PATH??'data/magias.sqlite')));
 if(restoreIndex>=0){const restored=await restoreTextCleanup(db,args[restoreIndex+1]);console.log(JSON.stringify({mode:'restored',restoredFields:restored}));}
 else{
  const changes=await planTextCleanup(db);const summary=cleanupSummary(changes);
  console.log(JSON.stringify({mode:args.includes('--apply')?'apply':'dry-run',...summary}));
  if(args.includes('--apply')&&changes.length){
   const runId=await applyTextCleanup(db,changes,(done,total)=>console.log(JSON.stringify({updatedFields:done,total})));
   console.log(JSON.stringify({status:'complete',runId,...summary}));
  }
 }
}catch(error){console.error(JSON.stringify({status:'failed',code:error.code||'CLEANUP_ERROR',message:error.code?'Falha de banco de dados.':error.message}));process.exitCode=1;}
finally{await db?.close();}
