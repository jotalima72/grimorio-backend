import nodemailer from 'nodemailer';
export function resetUrl(value,production=false){const url=new URL(value);if(url.username||url.password||url.search||url.hash||url.pathname!=='/redefinir-senha'||(url.protocol!=='https:'&&!(url.protocol==='http:'&&!production&&['localhost','127.0.0.1','[::1]'].includes(url.hostname))))throw new Error('PASSWORD_RESET_URL deve ser a URL pública HTTPS /redefinir-senha, sem parâmetros ou credenciais.');return url.href;}
export function passwordResetMail(env=process.env,createTransport=nodemailer.createTransport){
 const names=['SMTP_HOST','SMTP_PORT','SMTP_USER','SMTP_PASSWORD','SMTP_FROM','PASSWORD_RESET_URL'];if(!names.some(name=>env[name]))return null;
 if(names.some(name=>!env[name]?.trim()))throw new Error('Configure SMTP_HOST, SMTP_PORT, SMTP_USER, SMTP_PASSWORD, SMTP_FROM e PASSWORD_RESET_URL para recuperar senhas.');
 const port=Number(env.SMTP_PORT);if(!Number.isInteger(port)||port<1||port>65535)throw new Error('SMTP_PORT inválida.');
 if(!/^[^\s@<>]+@[^\s@<>]+\.[^\s@<>]+$/.test(env.SMTP_FROM)||/[\r\n/]/.test(env.SMTP_HOST))throw new Error('SMTP_FROM ou SMTP_HOST inválido.');
 if(env.SMTP_SECURE!==undefined&&!['true','false'].includes(env.SMTP_SECURE))throw new Error('SMTP_SECURE deve ser true ou false.');
 const url=resetUrl(env.PASSWORD_RESET_URL,env.NODE_ENV==='production'),secure=env.SMTP_SECURE===undefined?port===465:env.SMTP_SECURE==='true';
 const transport=createTransport({host:env.SMTP_HOST,port,secure,requireTLS:!secure,tls:{minVersion:'TLSv1.2'},auth:{user:env.SMTP_USER,pass:env.SMTP_PASSWORD},connectionTimeout:15000,greetingTimeout:10000,socketTimeout:20000,disableFileAccess:true,disableUrlAccess:true,logger:false,debug:false});
 return {resetUrl:url,send:async({to,link,minutes})=>{const result=await transport.sendMail({from:{name:'Grimório',address:env.SMTP_FROM},to,subject:'Redefinir sua senha do Grimório',text:`Recebemos uma solicitação para alterar a senha da sua conta no Grimório.\n\nAbra o link para escolher uma nova senha:\n${link}\n\nEste link expira em ${minutes} minutos e pode ser usado uma única vez. Se você não solicitou esta alteração, ignore este e-mail. Sua senha continua a mesma.`,headers:{'Auto-Submitted':'auto-generated'}});if(!result.accepted?.length)throw new Error('Mensagem não aceita pelo SMTP.');}};
}

