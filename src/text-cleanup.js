import { randomUUID } from 'node:crypto';

// Whitelist: source PDFs/JSON and names are intentionally kept intact.
export const textTargets = [
  { table: 'spells', columns: ['description_text','components_text','casting_time_text','range_text','duration_text'] },
  { table: 'subclasses', columns: ['description'] },
  { table: 'subclass_features', columns: ['description'] },
  { table: 'class_features', columns: ['description','note'] },
];
const articles = new Set(['a','as','o','os','de','da','das','do','dos','e','em','para','por','com','sem']);
const clitics = new Set(['se','me','te','lhe','lhes','nos','vos','lo','la','los','las','o','a','os','as']);
const compoundStarts = new Set(['arco','bem','mal','não','recém','sem','além','aquém','grã','grão','pós','pré','pró','ex','vice','urso','dragão','segunda','terça','quarta','quinta','sexta']);
const boundary = /[.!?:…][\s”’"')\]]*$/u;
function heading(line) {
  if (/^(?:[•●▪*]|[-–]\s|\d+[.)]\s)/u.test(line)) return true;
  if (/^(?:Nível\b|\d*d\d+\b|CA\s+\d|PV\s+\d|For\s+\d|Deslocamento\b|Componentes:|Duração:|Tempo de Conjuração:|Alcance:)/u.test(line)) return true;
  if (line.length > 90 || /[.!?;:,]/u.test(line)) return false;
  const words = line.match(/\p{L}+/gu) || [];
  return words.length > 0 && words.length <= 10 && words.every(w => articles.has(w.toLowerCase()) || /^\p{Lu}/u.test(w));
}
function label(line) {
  const match = line.match(/^([^.!?]{1,65})\.\s/u);
  return !!match && (heading(match[1]) && (match[1].trim().includes(' ') || /^(Combate|Truques|Ações|Reações|Ataques|Dano|Foco)$/u.test(match[1])));
}
function row(line) { return /^(?:\d+(?:[-–]\d+)?|[–—])\s+\S/u.test(line); }
function tableHeader(line) { return /^(?:\d*d\d+\b|Nível.*(?:Magias|Espaços|Características)|Magia Escola|Magias Preparadas|Diagrama|For\s+\d)/u.test(line); }
export function textLexicon(texts) {
  const words = new Set();
  for (const text of texts) {
    for (const word of text.match(/\p{L}+/gu) || []) words.add(word.toLowerCase());
    for (const word of text.match(/\p{L}+(?:-\p{L}+)+/gu) || []) words.add('compound:'+word.toLowerCase());
  }
  return words;
}
export function normalizeBookText(text, lexicon = new Set()) {
  if (!text || !/[\r\n]/.test(text)) return text;
  const lines = text.replace(/\r\n?/g,'\n').split('\n');
  let result = lines[0], previous = lines[0].trim(), table = tableHeader(previous), paragraph = false;
  for (let i=1; i<lines.length; i++) {
    const next = lines[i].trim();
    if (!next) { paragraph = true; continue; }
    if (!previous) { result = next; previous = next; paragraph = false; table = tableHeader(next); continue; }
    const split = previous.match(/(\p{L}+)([-\u00ad])$/u);
    const start = next.match(/^-?(\p{L}+)/u);
    if (!paragraph && split && start) {
      const left=split[1].toLowerCase(),right=start[1].toLowerCase();
      const compound=clitics.has(right)||compoundStarts.has(left)||lexicon.has('compound:'+left+'-'+right);
      const join=split[2]==='\u00ad'||next.startsWith('-')||(!compound&&(lexicon.has(left+right)||/^\p{Ll}/u.test(start[1])));
      result = result.replace(/[ \t]+$/u,'');
      if (join) result = result.slice(0,-1);
      result += next;
    } else {
      const preserve = paragraph || boundary.test(previous) || heading(previous) || heading(next) || label(next) || (table && row(next));
      result = result.replace(/[ \t]+$/u,'') + (paragraph ? '\n\n' : preserve ? '\n' : ' ') + next;
    }
    if (paragraph) table = false;
    table = table || tableHeader(next);
    previous = next; paragraph = false;
  }
  return result;
}
export async function planTextCleanup(db) {
  const records=[];
  for (const target of textTargets) {
    const rows=await db.all(`SELECT id,${target.columns.join(',')} FROM ${target.table} ORDER BY id`);
    for (const r of rows) for(const column of target.columns) if(typeof r[column]==='string') records.push({table:target.table,column,id:r.id,before:r[column]});
  }
  const lexicon=textLexicon(records.map(r=>r.before));
  return records.map(r=>({...r,after:normalizeBookText(r.before,lexicon)})).filter(r=>r.before!==r.after);
}
export function cleanupSummary(changes) {
  const tables={}; let beforeBreaks=0,afterBreaks=0;
  for(const c of changes){tables[c.table]=(tables[c.table]||0)+1;beforeBreaks+=(c.before.match(/\n/g)||[]).length;afterBreaks+=(c.after.match(/\n/g)||[]).length;}
  return {changedFields:changes.length,tables,beforeBreaks,afterBreaks,removedBreaks:beforeBreaks-afterBreaks};
}
export async function applyTextCleanup(db, changes, progress=()=>{}) {
  const runId=randomUUID();
  await db.transaction(async()=>{
    await db.run(`CREATE TABLE IF NOT EXISTS text_cleanup_backups (
      run_id TEXT NOT NULL, table_name TEXT NOT NULL, record_id INTEGER NOT NULL,column_name TEXT NOT NULL,
      before_text TEXT NOT NULL,after_text TEXT NOT NULL,created_at TEXT NOT NULL,
      PRIMARY KEY(run_id,table_name,record_id,column_name))`);
    for(let i=0;i<changes.length;i++){
      const c=changes[i];
      if(!textTargets.some(t=>t.table===c.table&&t.columns.includes(c.column)))throw new Error('Invalid cleanup target');
      await db.run('INSERT INTO text_cleanup_backups(run_id,table_name,record_id,column_name,before_text,after_text,created_at) VALUES(?,?,?,?,?,?,?)',runId,c.table,c.id,c.column,c.before,c.after,new Date().toISOString());
      const update=await db.run(`UPDATE ${c.table} SET ${c.column}=? WHERE id=? AND ${c.column}=?`,c.after,c.id,c.before);
      if(update.changes!==1)throw new Error('Concurrent text change: cleanup rolled back');
      if((i+1)%100===0)progress(i+1,changes.length);
    }
  });
  return runId;
}
export async function restoreTextCleanup(db,runId){
  return db.transaction(async()=>{
    const rows=await db.all('SELECT table_name AS tab,record_id AS id,column_name AS col,before_text AS before,after_text AS after FROM text_cleanup_backups WHERE run_id=?',runId);
    if(!rows.length)throw new Error('Backup not found');
    for(const r of rows){
      if(!textTargets.some(t=>t.table===r.tab&&t.columns.includes(r.col)))throw new Error('Invalid backup target');
      const update=await db.run(`UPDATE ${r.tab} SET ${r.col}=? WHERE id=? AND ${r.col}=?`,r.before,r.id,r.after);
      if(update.changes!==1)throw new Error('Text modified since cleanup: restore rolled back');
    }
    return rows.length;
  });
}
