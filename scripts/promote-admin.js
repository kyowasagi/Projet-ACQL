const {Pool}=require('pg');
const email=process.argv[2];if(!email){console.error('Usage: node scripts/promote-admin.js user@example.com');process.exit(2)}
const pool=new Pool({connectionString:process.env.DATABASE_URL,ssl:process.env.PGSSL==='true'?{rejectUnauthorized:true}:undefined});
(async()=>{const r=await pool.query("UPDATE app_user SET role='admin' WHERE email=lower($1) RETURNING email",[email]);if(!r.rowCount)throw new Error('No account found. Register this user first.');console.log(`Administrator role granted to ${r.rows[0].email}`);await pool.end()})().catch(async e=>{console.error(e.message);await pool.end();process.exitCode=1});
