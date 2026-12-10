import {Readable} from 'node:stream';
import {EventEmitter} from 'node:events';
import {openDatabase} from '../../src/database.js';
import {createApp} from '../../src/app.js';
export function inProcessApi(t,db=openDatabase(':memory:'),options={}){
 const errors=[];t.after(async()=>{await server.waitForPasswordResetEmails();await db.close();if(errors.length)throw new Error(JSON.stringify(errors));});const server=createApp({db,authLimit:1000,...options,logger:{error:e=>errors.push(e),...options.logger}});let token;
 async function request(url,method='GET',body,auth=token){const req=Readable.from(body?[Buffer.from(JSON.stringify(body))]:[]);Object.assign(req,{url,method,headers:{'content-type':'application/json',...(auth?{authorization:'Bearer '+auth}:{})},socket:{remoteAddress:'127.0.0.1'}});let payload;const res=new EventEmitter();Object.assign(res,{setHeader(){},end(value){payload=value;this.writableFinished=true;this.emit('finish');}});await server.listeners('request')[0](req,res);return {status:res.statusCode,...(payload?JSON.parse(payload):{})};}
 async function register(name){const r=await request('/api/auth/register','POST',{name,email:name+'@example.test',password:'UmaSenha123'},null);if(r.status!==201)throw Error(JSON.stringify(r));return r.data;}
 return {db,server,request,register,authenticate:async(name='powers')=>{token=(await register(name)).token;return token;}};
}
