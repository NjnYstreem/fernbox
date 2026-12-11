import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import readline from 'node:readline/promises';
import { fileURLToPath } from 'node:url';
const app=path.dirname(fileURLToPath(import.meta.url));
const config=path.join(app,'config.json');
const root=process.argv[2]||'/var/lib/fernbox-data';
if(!path.isAbsolute(root)||path.resolve(root)!==root||root==='/'||fs.existsSync(root)||fs.existsSync(config)) throw Error('Fresh setup only: use a new absolute data directory and no existing config.');
if(fs.realpathSync(path.dirname(root))!==path.dirname(root))throw Error('Use a real parent directory, not a symlink.');
const rl=readline.createInterface({input:process.stdin,output:process.stdout});
try {
 const stat=fs.statfsSync(path.dirname(root));
 const reserve=10e9;
 const available=Math.floor(Math.max(0,stat.bavail*stat.bsize-Math.max(reserve,Math.ceil(stat.blocks*stat.bsize*.05)))/1e9);
 console.log('Fernbox fresh setup\nData: '+root+'\nMaximum suggested quota right now: '+available+' GB (protected disk reserve excluded).');
 const raw=(await rl.question('Cloud quota in whole GB: ')).trim();
 const gb=Number(raw); if(!/^\d+$/.test(raw)||!Number.isSafeInteger(gb)||gb<1||gb>available)throw Error('Quota exceeds available capacity or is invalid.');
 if(await rl.question('Create a NEW data directory and config? Type CREATE: ')!=='CREATE')throw Error('Cancelled.');
 const marker=crypto.randomUUID(),salt=crypto.randomBytes(16).toString('hex'),password=crypto.randomBytes(24).toString('base64url');
 fs.mkdirSync(root,{mode:0o700});
 fs.writeFileSync(path.join(root,'.fernbox'),marker,{flag:'wx',mode:0o600});
 for(const dir of ['Storage','Temp','Database'])fs.mkdirSync(path.join(root,dir),{mode:0o700});
 fs.writeFileSync(config,JSON.stringify({root,marker,salt,password:crypto.scryptSync(password,salt,64).toString('hex'),limit:gb*1e9,reserve,port:8766},null,2)+'\n',{flag:'wx',mode:0o600});
 console.log('\nYour generated Fernbox login password (save privately now):\n'+password+'\nThis is NOT your Linux password.');
}finally{rl.close()}
