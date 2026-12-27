const test=require('node:test'),a=require('node:assert/strict'),M=require('./model.js');
test('joint limit clamp and invalid values',()=>{a.deepEqual(M.sanitize([-100,100,-150,80]),[-85,85,-110,60]);a.throws(()=>M.sanitize([0,0,NaN,0]));});
test('PWM exact endpoints and 20ms duty',()=>{for(let i=0;i<4;i++){a.equal(M.pulse(M.limits[i][0],i),1000);a.equal(M.pulse(M.limits[i][1],i),2000);}a.equal(M.pwmAt(1499,1500),true);a.equal(M.pwmAt(1500,1500),false);a.equal(M.pwmAt(20000,1500),true);a.equal(M.pwmAt(0,1500,false),false);});
test('link lengths and base rotation preserve geometry',()=>{let p=M.kinematics([45,40,-55,20]);for(let i=0;i<3;i++)a.ok(Math.abs(Math.hypot(...p[i+2].map((v,j)=>v-p[i+1][j]))-M.lengths[i])<1e-8);let p0=M.kinematics([0,40,-55,20]).at(-1),p45=p.at(-1);a.ok(Math.abs(Math.hypot(...p0.slice(0,2))-Math.hypot(...p45.slice(0,2)))<1e-8);});
test('rate limited motion and no overshoot',()=>{a.deepEqual(M.advance([0,0,0,0],[80,60,-60,30],.1),[7,7,-7,7]);a.deepEqual(M.advance([0,0,0,0],[1,1,-1,1],.1),[1,1,-1,1]);});
test('electrical model increases current with motion',()=>{let still=M.electrical(M.home,M.home,.1),moving=M.electrical([1,45,-65,24],M.home,.1);a.ok(moving.current>still.current);a.ok(moving.voltage<still.voltage);});
test('mission commands remain inside all joint limits',()=>{for(const p of M.poses)a.deepEqual(M.sanitize(p.q),p.q);});
