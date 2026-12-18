// No external packages needed: runs domain/UI rendering smoke tests in Node.
const fs = require('fs');
const vm = require('vm');
const assert = require('assert');
const path = require('path');
const root=__dirname;
const dom=new Map();
function fake(id){if(!dom.has(id))dom.set(id,{innerHTML:'',textContent:'',style:{},classList:{add(){},remove(){}},addEventListener(){},click(){}});return dom.get(id);}
const listeners={};
const store=new Map();
const context={
  document:{querySelector:(selector)=>fake(selector),getElementById:fake,addEventListener:(name,fn)=>{listeners[name]=fn;},createElement:()=>({click(){},remove(){},set href(v){},set download(v){}}),body:{appendChild(){} }},
  window:{},localStorage:{getItem:k=>store.get(k)||null,setItem:(k,v)=>store.set(k,v)},
  navigator:{},location:{protocol:'file:',hostname:''},
  setTimeout:()=>1,clearTimeout:()=>{},confirm:()=>true,console,URL,Blob,structuredClone,Math
};
vm.runInNewContext(fs.readFileSync(path.join(root,'game.js'),'utf8'),vm.createContext(context));
const g=context.window.STARMAKER_TEST;
const s=g.getState();
const base=g.newDraft();base.name='測試藝人';base.primaryCareer='actor';base.secondaryCareer='host';base.stats.acting=35;base.stats.charm=35;base.stats.speech=35;
assert.equal(g.checkDraft(base),'');
assert.equal(g.spent(base.stats),6);
const bad={...base,age:17};assert.ok(g.checkDraft(bad));
const same={...base,secondaryCareer:'actor'};assert.ok(g.checkDraft(same));
const a=g.makeArtist(base);s.artists.push(a);assert.equal(Object.keys(a.careerTracks).length,3);
assert.ok(fake('main').innerHTML.includes('公司園區'));
const funds=s.funds;
g.train(a.id,'acting');
assert.ok(a.stats.acting>35);assert.equal(s.funds,funds-6000);
const spentAfter=s.funds;
g.train(a.id,'acting');assert.equal(s.funds,spentAfter,'same day duplicate training blocked');
g.nextDay(1);g.work(a.id,'actor',0);assert.equal(a.careerTracks.actor.credits,1);assert.equal(a.careerTracks.host.credits,0);assert.ok(a.fans>0);
assert.ok(s.funds>spentAfter,'job pays');
g.buildRoom('acting');assert.ok(s.rooms.includes('acting'));
const day=s.day;g.nextDay(30);assert.equal(s.day,day+30);assert.equal(s.history.length,31);
assert.ok(s.achievements.includes('stage'));assert.ok(s.feed.length>0);
assert.ok(fake('main').innerHTML.includes('公司園區'),'UI render main still valid');
assert.ok(store.size>0,'autosave is populated');
assert.ok(listeners.click && listeners.input && listeners.change,'UI handlers installed');
console.log('PASS: core model, career cross-tracking, edit validation, training, daily limit, job revenue, buildings, 30-day simulation, autosave, UI render');
