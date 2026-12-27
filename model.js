(function (root, factory) {
 const api = factory(); if (typeof module !== 'undefined') module.exports = api; else root.ArmModel = api;
})(typeof globalThis !== 'undefined' ? globalThis : this, function () {
 const limits = [[-85,85],[-20,85],[-110,25],[0,60]], home=[0,45,-65,24], lengths=[105,95,47];
 const rad = a=>a*Math.PI/180;
 const clamp=(v,min,max)=>Math.min(max,Math.max(min,v));
 function sanitize(q){if(!Array.isArray(q)||q.length!==4||q.some(x=>!Number.isFinite(x)))throw Error('Four finite joint angles required');return q.map((x,i)=>clamp(x,...limits[i]));}
 function pulse(a,i){const [lo,hi]=limits[i];return Math.round(1000+1000*(clamp(a,lo,hi)-lo)/(hi-lo));}
 function kinematics(q){q=sanitize(q);const [b,s,e]=q.map(rad);let r=0,z=44;const pts=[[0,0,0],[0,0,z]];for(const [l,t] of [[lengths[0],s],[lengths[1],s+e],[lengths[2],s+e]]){r+=l*Math.cos(t);z+=l*Math.sin(t);pts.push([r*Math.cos(b),r*Math.sin(b),z]);}return pts;}
 function advance(q,target,dt){return sanitize(q.map((x,i)=>x+clamp(target[i]-x,-70*dt,70*dt)));}
 function electrical(q,prev,dt){const speed=q.reduce((a,x,i)=>a+Math.abs(x-prev[i])/Math.max(dt,.001),0);const current=.28+.009*speed;return {current,voltage:Math.max(4.2,5.1-.16*current),power:current*Math.max(4.2,5.1-.16*current)};}
 const poses=[{name:'Home',q:home},{name:'Approach',q:[-42,35,-75,52]},{name:'Grip',q:[-42,19,-53,12]},{name:'Lift',q:[-42,58,-85,12]},{name:'Transfer',q:[47,58,-85,12]},{name:'Place',q:[47,19,-53,12]},{name:'Release',q:[47,19,-53,54]},{name:'Return',q:home}];
 function pwmAt(us,width,enabled=true){return enabled && ((us%20000+20000)%20000)<clamp(width,1000,2000);}
 return {limits,home,lengths,clamp,sanitize,pulse,kinematics,advance,electrical,poses,pwmAt};
});
