const name='grimorio_session';
export function readSessionCookie(header='') {
  const value=header.split(';').map(part=>part.trim()).find(part=>part.startsWith(name+'='))?.slice(name.length+1);
  return /^[a-f0-9]{64}$/.test(value??'')?value:null;
}
export function sessionCookie(token,expiresAt,secure=false) {
  const expiry=token?new Date(expiresAt):new Date(0);
  const age=token?Math.max(0,Math.floor((expiry.getTime()-Date.now())/1000)):0;
  return `${name}=${token??''}; Path=/api; HttpOnly; SameSite=Lax; Max-Age=${age}; Expires=${expiry.toUTCString()}${secure?'; Secure':''}`;
}
