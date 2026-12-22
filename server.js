const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const { URL } = require('node:url');
const { randomUUID } = require('node:crypto');

const staticDir = path.join(__dirname, 'public');
const demo = [
  {id:'street-1',name:'Rue des Écoles',kind:'street',lat:36.7111,lon:4.0459,capacity:12,available:5,pricePerHour:80},
  {id:'street-2',name:'Boulevard principal',kind:'street',lat:36.7130,lon:4.0470,capacity:18,available:2,pricePerHour:100},
  {id:'garage-1',name:'Parking mairie',kind:'garage',lat:36.7099,lon:4.0436,capacity:40,available:14,pricePerHour:120},
  {id:'garage-2',name:'Parking du marché',kind:'garage',lat:36.7141,lon:4.0418,capacity:25,available:0,pricePerHour:90}
];
const state = {spots: structuredClone(demo), reservations: [], residentRequests: []};
const json = (res, status, data) => { res.writeHead(status, {'content-type':'application/json; charset=utf-8','access-control-allow-origin':'*'}); res.end(JSON.stringify(data)); };
const distance = (a,b) => { const r=6371000, rad=x=>x*Math.PI/180, dLat=rad(b.lat-a.lat), dLon=rad(b.lon-a.lon); const h=Math.sin(dLat/2)**2+Math.cos(rad(a.lat))*Math.cos(rad(b.lat))*Math.sin(dLon/2)**2; return 2*r*Math.asin(Math.sqrt(h)); };
function body(req){return new Promise((resolve,reject)=>{let s='';req.on('data',c=>s+=c);req.on('end',()=>{try{resolve(s?JSON.parse(s):{});}catch{reject(Error('Invalid JSON'));}});});}
const server = http.createServer(async (req,res)=>{
  const u=new URL(req.url,'http://localhost');
  if(req.method==='OPTIONS'){res.writeHead(204,{'access-control-allow-origin':'*','access-control-allow-methods':'GET,POST,PATCH,OPTIONS','access-control-allow-headers':'content-type'});return res.end();}
  try {
    if(u.pathname==='/api/spots'&&req.method==='GET'){
      const lat=Number(u.searchParams.get('lat')||36.711),lon=Number(u.searchParams.get('lon')||4.045),radius=Number(u.searchParams.get('radius')||5000);
      return json(res,200,state.spots.map(s=>({...s,distanceMeters:Math.round(distance({lat,lon},s))})).filter(s=>s.distanceMeters<=radius).sort((a,b)=>a.distanceMeters-b.distanceMeters));
    }
    if(u.pathname==='/api/reservations'&&req.method==='GET')return json(res,200,state.reservations);
    if(u.pathname==='/api/reservations'&&req.method==='POST'){
      const b=await body(req),spot=state.spots.find(s=>s.id===b.spotId),minutes=Number(b.minutes);
      if(!spot)return json(res,404,{error:'Parking location not found'});
      if(!Number.isInteger(minutes)||minutes<15||minutes>480)return json(res,400,{error:'Duration must be 15 to 480 minutes'});
      if(spot.available<1)return json(res,409,{error:'No spaces currently available'});
      const item={id:randomUUID(),spotId:spot.id,spotName:spot.name,minutes,amount:Math.ceil(spot.pricePerHour*minutes/60),status:'reserved',createdAt:new Date().toISOString()};
      spot.available--;state.reservations.unshift(item);return json(res,201,item);
    }
    if(u.pathname.startsWith('/api/reservations/')&&req.method==='POST'){
      const id=u.pathname.split('/')[3],item=state.reservations.find(x=>x.id===id);
      if(!item)return json(res,404,{error:'Reservation not found'});
      if(u.pathname.endsWith('/pay')){item.status='paid (demo)';return json(res,200,{...item,payment:'Mock payment only; no card data was collected'});}
      if(u.pathname.endsWith('/cancel')){if(item.status!=='cancelled'){item.status='cancelled';const s=state.spots.find(x=>x.id===item.spotId);if(s)s.available++;}return json(res,200,item);}
    }
    if(u.pathname==='/api/resident-requests'&&req.method==='POST'){
      const b=await body(req);if(!b.name||!b.email||!b.address)return json(res,400,{error:'Name, email, and address are required'});
      const item={id:randomUUID(),name:b.name,email:b.email,address:b.address,status:'pending review'};state.residentRequests.push(item);return json(res,201,item);
    }
    if(u.pathname==='/api/resident-requests'&&req.method==='GET')return json(res,200,state.residentRequests);
    if(u.pathname.startsWith('/api/resident-requests/')&&req.method==='PATCH'){
      const item=state.residentRequests.find(x=>x.id===u.pathname.split('/')[3]),b=await body(req);if(!item)return json(res,404,{error:'Request not found'});
      if(!['approved','rejected'].includes(b.status))return json(res,400,{error:'Status must be approved or rejected'});item.status=b.status;return json(res,200,item);
    }
    if(u.pathname.startsWith('/api/'))return json(res,404,{error:'API route not found'});
    const requested=u.pathname==='/'?'index.html':decodeURIComponent(u.pathname.slice(1)),file=path.resolve(staticDir,requested);
    if(!file.startsWith(staticDir+path.sep))return json(res,403,{error:'Forbidden'});
    if(!fs.existsSync(file)||!fs.statSync(file).isFile())return json(res,404,{error:'Not found'});
    const type={'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'text/javascript; charset=utf-8','.svg':'image/svg+xml'}[path.extname(file)]||'application/octet-stream';
    res.writeHead(200,{'content-type':type});fs.createReadStream(file).pipe(res);
  } catch(e){json(res,400,{error:e.message});}
});
if(require.main===module)server.listen(process.env.PORT||3000,()=>console.log(`Smart Park: http://localhost:${process.env.PORT||3000}`));
module.exports={server,state,demo,distance};
