import {randomBytes} from 'node:crypto';
import {hashPassword,tokenHash} from './auth.js';
import {resetUrl} from './password-reset-mail.js';
export const resetResponse='Se houver uma conta com esse e-mail, enviaremos um link para redefinir a senha. Confira também a caixa de spam.';
export function passwordResetService({db,get,run,fail,logger,config}){
 const pending=new Set(),now=config?.now||Date.now,minutes=30;
 const destination=config?resetUrl(config.resetUrl):null;
 function warn(){try{logger.warn?.(JSON.stringify({level:'warn',event:'password_reset_delivery_failed',code:'PASSWORD_RESET_DELIVERY_FAILED'}));}catch{}}
 async function request(address){if(!config?.send)fail(503,'PASSWORD_RESET_UNAVAILABLE','A recuperação de senha está temporariamente indisponível. Tente novamente mais tarde.');
  const token=randomBytes(32).toString('hex'),hash=tokenHash(token),started=performance.now();
  const user=await get('SELECT id,email FROM users WHERE email=?',address);
  let issued=false;
  if(user)issued=await db.transaction(async()=>{await run('UPDATE users SET password_hash=password_hash WHERE id=?',user.id);const time=now();await run('DELETE FROM password_reset_tokens WHERE expires_at<=?',time);const attempts=await get('SELECT COUNT(*) AS n,MAX(created_at) AS latest FROM password_reset_tokens WHERE user_id=? AND created_at>?',user.id,time-900000);if(attempts.n>=3||(attempts.latest!==null&&time-attempts.latest<60000))return false;await run('INSERT INTO password_reset_tokens(token_hash,user_id,expires_at,created_at) VALUES(?,?,?,?)',hash,user.id,time+minutes*60000,time);return true;});
  if(issued){const url=new URL(destination);url.hash=new URLSearchParams({token}).toString();const task=Promise.resolve().then(()=>config.send({to:user.email,link:url.href,minutes})).catch(async()=>{try{await run('DELETE FROM password_reset_tokens WHERE token_hash=?',hash);}catch{}warn();});pending.add(task);void task.finally(()=>pending.delete(task));}
  await new Promise(resolve=>setTimeout(resolve,Math.max(0,200-(performance.now()-started))));
  return {message:resetResponse};
 }
 async function confirm(token,newPassword){if(typeof token!=='string'||! /^[a-f0-9]{64}$/.test(token))fail(400,'INVALID_RESET_LINK','O link é inválido, expirou ou já foi utilizado. Solicite um novo link.');const hash=tokenHash(token),newHash=await hashPassword(newPassword);
  await db.transaction(async()=>{const entry=await get('SELECT user_id AS userId FROM password_reset_tokens WHERE token_hash=? AND expires_at>?',hash,now());if(!entry)fail(400,'INVALID_RESET_LINK','O link é inválido, expirou ou já foi utilizado. Solicite um novo link.');await run('UPDATE users SET password_hash=password_hash WHERE id=?',entry.userId);const consumed=await run('DELETE FROM password_reset_tokens WHERE token_hash=? AND user_id=? AND expires_at>?',hash,entry.userId,now());if(!consumed.changes)fail(400,'INVALID_RESET_LINK','O link é inválido, expirou ou já foi utilizado. Solicite um novo link.');await run('UPDATE users SET password_hash=? WHERE id=?',newHash,entry.userId);await run('DELETE FROM sessions WHERE user_id=?',entry.userId);await run('DELETE FROM password_reset_tokens WHERE user_id=?',entry.userId);});
  return {message:'Senha alterada. Entre novamente com sua nova senha.'};
 }
 return {request,confirm,drain:()=>Promise.allSettled([...pending])};
}
