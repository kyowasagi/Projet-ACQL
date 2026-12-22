const {test,before,after}=require('node:test');const assert=require('node:assert/strict');const {server,state}=require('../server');
let base;
before(async()=>{await new Promise(r=>server.listen(0,r));base=`http://127.0.0.1:${server.address().port}`});after(()=>server.close());
const call=(url,method='GET',body)=>fetch(base+url,{method,headers:{'content-type':'application/json'},body:body?JSON.stringify(body):undefined});
test('lists seeded parking spaces and distance',async()=>{const r=await call('/api/spots');const x=await r.json();assert.equal(r.status,200);assert.ok(x.length);assert.ok(Number.isFinite(x[0].distanceMeters))});
test('reserves, demo pays and cancellation restores availability',async()=>{const s=state.spots[0],before=s.available;let r=await call('/api/reservations','POST',{spotId:s.id,minutes:60});assert.equal(r.status,201);const reservation=await r.json();assert.equal(s.available,before-1);r=await call(`/api/reservations/${reservation.id}/pay`,'POST');assert.match((await r.json()).status,/paid/);await call(`/api/reservations/${reservation.id}/cancel`,'POST');assert.equal(s.available,before)});
test('rejects invalid duration and missing resident fields',async()=>{assert.equal((await call('/api/reservations','POST',{spotId:state.spots[0].id,minutes:4})).status,400);assert.equal((await call('/api/resident-requests','POST',{name:'A'})).status,400)});
