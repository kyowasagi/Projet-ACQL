process.env.SESSION_SECRET='test-secret-for-unit-tests-32-characters';
const {test}=require('node:test');const assert=require('node:assert/strict');const {hashPass,verifyPass}=require('../server');
test('password hashing verifies only the matching password',()=>{const h=hashPass('correct horse battery staple');assert.notEqual(h,'correct horse battery staple');assert.equal(verifyPass('correct horse battery staple',h),true);assert.equal(verifyPass('wrong password',h),false)});
