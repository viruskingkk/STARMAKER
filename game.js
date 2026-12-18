/* STARMAKER browser edition: standalone, dependency-free simulation. */
(() => {
  'use strict';
  const SAVE_KEY = 'starmaker-web-v2-save';
  const BASE = 25, STEP = 5, POINT_LIMIT = 18, MAX_ARTISTS = 24;
  const SKILLS = [
    ['vocal','歌唱','🎤'], ['dance','舞蹈','💃'], ['acting','演技','🎬'],
    ['speech','口才','🎙️'], ['variety','綜藝','✨'], ['charm','魅力','💖'],
    ['creativity','創作','🎼'], ['fitness','體能','🏃']
  ];
  const CAREERS = [
    {id:'singer',name:'歌手／偶像',icon:'🎵',skills:['vocal','dance','charm'],train:'vocal',detail:'舞台演出・單曲・偶像活動',jobs:[
      {name:'Live House 小型演出',min:30,pay:17000,fans:140,energy:20},
      {name:'音樂節邀約',min:45,pay:42000,fans:420,energy:25},
      {name:'大型舞台專場',min:66,pay:110000,fans:1400,energy:33}]},
    {id:'actor',name:'演員',icon:'🎬',skills:['acting','charm','speech'],train:'acting',detail:'試鏡・短劇・電視與電影',jobs:[
      {name:'網路短劇客串',min:30,pay:19000,fans:160,energy:19},
      {name:'電視劇重要配角',min:45,pay:48000,fans:510,energy:26},
      {name:'電影主演試鏡',min:66,pay:125000,fans:1550,energy:35}]},
    {id:'host',name:'主持人',icon:'🎙️',skills:['speech','variety','charm'],train:'speech',detail:'綜藝・訪談・大型典禮',jobs:[
      {name:'活動訪談主持',min:30,pay:16000,fans:150,energy:19},
      {name:'綜藝節目代班',min:45,pay:44000,fans:480,energy:25},
      {name:'年度典禮主持',min:66,pay:115000,fans:1300,energy:34}]}
  ];
  const ROOMS = [
    {id:'office',name:'經紀辦公室',icon:'🏢',cost:0,desc:'公司運作中心',skill:null,eff:0},
    {id:'vocal',name:'聲樂室',icon:'🎤',cost:125000,desc:'歌唱訓練加成',skill:'vocal',eff:0.45},
    {id:'dance',name:'舞蹈室',icon:'💃',cost:125000,desc:'舞蹈訓練加成',skill:'dance',eff:0.45},
    {id:'acting',name:'演技教室',icon:'🎭',cost:150000,desc:'演技訓練加成',skill:'acting',eff:0.45},
    {id:'studio',name:'主持訓練室',icon:'🎙️',cost:145000,desc:'口才與綜藝加成',skill:'speech',eff:0.4},
    {id:'lounge',name:'休息室',icon:'🛋️',cost:95000,desc:'每日恢復體力',skill:'rest',eff:0.3},
    {id:'record',name:'錄音室',icon:'🎧',cost:220000,desc:'提高歌手通告品質',skill:'record',eff:0.2},
    {id:'camera',name:'攝影棚',icon:'📽️',cost:245000,desc:'提高演員通告品質',skill:'camera',eff:0.2},
    {id:'variety',name:'綜藝攝影棚',icon:'📺',cost:230000,desc:'提高主持工作品質',skill:'variety',eff:0.2}
  ];
  const FEATURES = {
    genders:['女','男','非二元'], personalities:['努力型','外向型','沉穩型','創意型','團隊型'],
    hair:['清爽短髮','俐落中髮','長直髮','蓬鬆捲髮'], hairColors:['#292535','#775038','#e6bd72','#cb78b8','#73b4db'],
    eyeColors:['#42352f','#ae6b37','#6d93c4','#8c63ab'],skinColors:['#f8dbbf','#eabd9f','#c89472','#946b50','#644b42'],
    clothes:['休閒風','偶像風','正裝風','街頭風'], outfitColors:['#6795dd','#db73a3','#6b7d9a','#72b5a6']
  };
  const NAV = [ ['home','🏢','公司總覽'], ['creator','✦','自訂角色'], ['roster','👥','旗下藝人'], ['career','🎭','職涯發展'], ['agency','🏗️','設施建設'], ['finance','📊','財務／紀錄'] ];
  const $ = (s) => document.querySelector(s);
  const e = (value) => String(value ?? '').replace(/[&<>"']/g, m => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m]));
  const money = (v) => '$' + Math.floor(v).toLocaleString('en-US');
  const between = (v,a,b) => Math.max(a,Math.min(b,v));
  const skillName = (id) => SKILLS.find(x=>x[0]===id)?.[1] || id;
  const career = (id) => CAREERS.find(x=>x.id===id) || CAREERS[0];
  const dayText = (day) => `第 ${Math.floor((day-1)/360)+1} 年・${Math.floor(((day-1)%360)/30)+1} 月・第 ${((day-1)%30)+1} 日`;
  const sKey = key => String(key||'');
  let page='home', modal='', draft=null, editId=null, selectedId=null, toastTimer=0;
  let state;
  function initialState(){ return {version:2,day:1,funds:1500000,reputation:0,nextId:1,artists:[],rooms:['office','vocal','dance'],history:[],feed:[{day:1,type:'開始營業',text:'歡迎來到星途製作人！招募藝人，培養歌手、演員與主持人。'}],seed:18433211,workCount:0,achievements:[]}; }
  function validateState(x){
    return !!(x && x.version===2 && Number.isInteger(x.day) && x.day>=1 && x.day<=1000000 && Number.isFinite(x.funds) && Array.isArray(x.artists) && x.artists.length<=MAX_ARTISTS && Array.isArray(x.rooms) && Array.isArray(x.feed) && Number.isInteger(x.nextId) && x.nextId>0 && Number.isInteger(x.seed) && Array.isArray(x.history));
  }
  function loadLocal(){try{const raw=localStorage.getItem(SAVE_KEY);if(raw){const s=JSON.parse(raw);if(validateState(s))return s;}}catch(err){console.warn('無法讀取本機存檔',err);}return initialState();}
  function save(){try{localStorage.setItem(SAVE_KEY,JSON.stringify(state));return true;}catch(err){console.warn('自動存檔失敗',err);return false;}}
  function addFeed(type,text){state.feed.unshift({day:state.day,type,text});state.feed=state.feed.slice(0,80);}
  function rand(){state.seed=(Math.imul(1664525,state.seed>>>0)+1013904223)|0;return (state.seed>>>0)/4294967296;}
  function newDraft(){return {name:'',stageName:'',gender:0,age:20,personality:0,hair:0,hairColor:0,eyeColor:0,skinColor:1,outfit:0,primaryCareer:'singer',secondaryCareer:'none',stats:Object.fromEntries(SKILLS.map(([k])=>[k,BASE]))};}
  function spent(stats){return SKILLS.reduce((n,[k])=>n+(Number(stats[k])-BASE)/STEP,0);}
  function makeArtist(d){const id='artist_'+String(state.nextId++).padStart(4,'0');return {...structuredClone(d),id,stats:{...d.stats},creationStats:{...d.stats},talents:Object.fromEntries(SKILLS.map(([k])=>[k,100])),careerTracks:Object.fromEntries(CAREERS.map(c=>[c.id,{exp:0,level:1,fame:0,credits:0,works:[]} ])),fatigue:0,morale:80,stress:0,fans:0,lastActivityDay:0,totalEarned:0};}
  function checkDraft(d){if(d.name.trim().length<2||d.name.trim().length>24)return '姓名需為 2～24 個字元';if(d.stageName.trim().length>24)return '藝名最多 24 字元';if(!Number.isInteger(d.age)||d.age<18||d.age>55)return '年齡須在 18～55 歲之間';if(!CAREERS.some(c=>c.id===d.primaryCareer))return '主要職涯無效';if(d.secondaryCareer!=='none' && (d.secondaryCareer===d.primaryCareer||!CAREERS.some(c=>c.id===d.secondaryCareer)))return '請選擇不同的副職涯';if(SKILLS.some(([k])=>d.stats[k]<25||d.stats[k]>65||d.stats[k]%5!==0))return '初始能力需為 25～65，每次加 5';if(spent(d.stats)>POINT_LIMIT)return '能力點數不足';return ''}
  function notify(msg){const t=$('#toast');t.textContent=msg;t.classList.remove('hidden');clearTimeout(toastTimer);toastTimer=setTimeout(()=>t.classList.add('hidden'),3600);}
  function findArtist(id){return state.artists.find(a=>a.id===id)}
  function chosen(){return findArtist(selectedId)||state.artists[0]||null;}
  function selectArtist(id){selectedId=id;render();}
  function createOrEdit(){
    if(!draft)return;draft.name=draft.name.trim();draft.stageName=draft.stageName.trim();const err=checkDraft(draft);if(err){notify(err);return;}
    if(editId){const a=findArtist(editId);if(!a)return;for(const [k,v] of Object.entries(draft)){if(k==='stats')continue;a[k]=v;}
      for(const [k] of SKILLS){a.stats[k]=between(a.stats[k]+draft.stats[k]-a.creationStats[k],25,a.talents[k]);}
      a.creationStats={...draft.stats};selectedId=a.id;addFeed('角色更新',`${a.stageName||a.name} 已更新人物設定`);notify('角色已更新');
    }else{if(state.artists.length>=MAX_ARTISTS){notify('角色已達 24 人上限');return;}
      const a=makeArtist(draft);state.artists.push(a);selectedId=a.id;addFeed('新人簽約',`歡迎 ${a.stageName||a.name} 加入經紀公司！`);notify('成功招募：'+(a.stageName||a.name));}
    checkAchievements();draft=null;editId=null;page='roster';save();render();
  }
  function editArtist(id){const a=findArtist(id);if(!a)return;draft={...newDraft(),...Object.fromEntries(Object.entries(newDraft()).filter(([k])=>k!=='stats').map(([k])=>[k,a[k]])),stats:{...a.creationStats}};editId=id;page='creator';render();}
  function restArtist(id){const a=findArtist(id);if(!a)return;if(a.lastActivityDay===state.day){notify('這位藝人今天已經有活動');return;}
    a.fatigue=between(a.fatigue-30-(state.rooms.includes('lounge')?10:0),0,100);a.morale=between(a.morale+12,0,100);a.lastActivityDay=state.day;addFeed('休息',`${a.stageName||a.name} 休息一天，恢復體力與心情`);save();render();notify('休息完成');}
  function train(id,skill){const a=findArtist(id);if(!a||!SKILLS.some(x=>x[0]===skill))return;if(a.lastActivityDay===state.day){notify('今天已經安排過活動，請推進一天');return;}
    if(state.funds<6000){notify('資金不足，訓練需要 $6,000');return;}if(a.fatigue>=85){notify('疲勞過高，請安排休息');return;}
    let room=ROOMS.find(r=>r.skill===skill&&state.rooms.includes(r.id));let bonus=room?room.eff:0;if(skill==='variety'&&state.rooms.includes('studio'))bonus=.27;
    let gain=Math.max(1,Math.round((3+rand()*2)*(1+bonus)*(1-a.stats[skill]/150)*(1-a.fatigue/210)));
    a.stats[skill]=between(a.stats[skill]+gain,25,a.talents[skill]);a.fatigue=between(a.fatigue+14,0,100);a.morale=between(a.morale-2,0,100);a.lastActivityDay=state.day;state.funds-=6000;
    let main=career(a.primaryCareer);if(main.skills.includes(skill))earnXp(a,main.id,5);
    addFeed('能力訓練',`${a.stageName||a.name} 訓練${skillName(skill)} +${gain}，花費 $6,000${room?'（設施加成）':''}`);save();render();notify(`訓練完成：${skillName(skill)} +${gain}`);
  }
  function earnXp(a,careerId,pts){const tr=a.careerTracks[careerId];if(!tr)return;tr.exp+=pts;tr.level=1+Math.floor(Math.sqrt(tr.exp/18));}
  function work(id,careerId,tier){const a=findArtist(id),c=CAREERS.find(x=>x.id===careerId);if(!a||!c)return;const job=c.jobs[Number(tier)];if(!job)return;
    if(a.lastActivityDay===state.day){notify('今天已經安排過活動');return;}if(a.fatigue>77){notify('疲勞過高，無法接通告');return;}
    let skill=Math.round(c.skills.reduce((n,k)=>n+a.stats[k],0)/c.skills.length);
    if(skill<job.min){notify(`此通告需要${c.name}綜合能力至少 ${job.min}，目前 ${skill}`);return;}
    const result=between(.78+((skill-job.min)/100)+(.15*rand())+((a.morale-50)/250)-(a.fatigue/250),.6,1.4);
    const bonus=(careerId==='singer'&&state.rooms.includes('record')||careerId==='actor'&&state.rooms.includes('camera')||careerId==='host'&&state.rooms.includes('variety'))?1.1:1;
    const pay=Math.round(job.pay*result*bonus),fans=Math.round(job.fans*result*bonus);
    state.funds+=pay;state.reputation+=Math.ceil(result*2);state.workCount++;
    a.fatigue=between(a.fatigue+job.energy,0,100);a.morale=between(a.morale+Math.ceil(result*3),0,100);a.lastActivityDay=state.day;a.fans+=fans;a.totalEarned+=pay;
    let tr=a.careerTracks[careerId];tr.fame+=fans;tr.credits++;tr.works.unshift({name:job.name,day:state.day,pay,fans});tr.works=tr.works.slice(0,32);earnXp(a,careerId,12+Number(tier)*6);
    addFeed('演藝通告',`${a.stageName||a.name} 完成「${job.name}」，獲得 ${money(pay)}、${fans.toLocaleString()} 粉絲`);checkAchievements();save();render();notify(`通告完成！收入 ${money(pay)}、粉絲 +${fans.toLocaleString()}`);
  }
  function buildRoom(roomId){const room=ROOMS.find(r=>r.id===roomId);if(!room||room.id==='office')return;if(state.rooms.includes(room.id)){notify('這間設施已經建成');return;}
    if(state.rooms.length>=9){notify('目前公司最多 9 個設施');return;}if(state.funds<room.cost){notify('資金不足，建造需要 '+money(room.cost));return;}
    state.funds-=room.cost;state.rooms.push(room.id);addFeed('公司擴建',`完成建設「${room.name}」，花費 ${money(room.cost)}`);modal='';save();render();notify('建設完成：'+room.name);
  }
  function nextDay(n=1){n=between(Number(n),1,30);for(let i=0;i<n;i++){
    state.day++;for(const a of state.artists){a.fatigue=between(a.fatigue-(state.rooms.includes('lounge')?16:11),0,100);a.morale=between(a.morale+(a.fatigue>60?0:2),0,100);a.stress=between(a.stress-3,0,100);}
    if(state.day%7===1){let spend=23000+state.artists.length*4500+state.rooms.length*3000;state.funds-=spend;addFeed('週營運結算',`租金、薪資與設施維護支出 ${money(spend)}`);}
    if(rand()<.13&&state.artists.length){const a=state.artists[Math.floor(rand()*state.artists.length)];const event=Math.floor(rand()*5);
      if(event===0){let plus=125+Math.ceil(rand()*250);a.fans+=plus;addFeed('自然曝光',`${a.stageName||a.name} 的舊影片被推薦，增加 ${plus} 位粉絲`);}
      if(event===1){let gift=1800+Math.round(rand()*2400);state.funds+=gift;addFeed('活動合作',`公司收到臨時小型合作收入 ${money(gift)}`);}
      if(event===2){a.morale=between(a.morale-9,0,100);addFeed('娛樂新聞',`${a.stageName||a.name} 遭遇輿論壓力，心情下降`);}
      if(event===3){a.fatigue=between(a.fatigue+5,0,100);addFeed('練習辛苦',`${a.stageName||a.name} 對近期行程感到疲累`);}
      if(event===4){a.morale=between(a.morale+7,0,100);addFeed('粉絲鼓勵',`${a.stageName||a.name} 收到粉絲來信，心情提升`);}
    }
    state.history.push(state.funds);state.history=state.history.slice(-42);
  }checkAchievements();save();render();notify(`已推進 ${n} 天，現在是 ${dayText(state.day)}`);}
  function checkAchievements(){const totalFans=state.artists.reduce((n,a)=>n+a.fans,0), candidates=[
    ['first','首次簽約',state.artists.length>0],['stage','第一次演藝工作',state.workCount>0],['fans','初具人氣：1,000 粉絲',totalFans>=1000],['career','多元經紀：三種職涯皆有作品',CAREERS.every(c=>state.artists.some(a=>a.careerTracks[c.id].credits>0))],['survive','公司經營滿 30 天',state.day>=30],['famous','明星工廠：10,000 粉絲',totalFans>=10000]
  ];for(const [id,name,ok] of candidates)if(ok&&!state.achievements.includes(id)){state.achievements.push(id);addFeed('達成目標',`🎉 ${name}`);}}
  function exportSave(){const blob=new Blob([JSON.stringify(state,null,2)],{type:'application/json'});const url=URL.createObjectURL(blob),a=document.createElement('a');a.href=url;a.download='STARMAKER_save_day'+state.day+'.json';document.body.appendChild(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),1000);notify('已匯出 JSON 存檔');}
  async function importSave(file){if(!file)return;try{if(file.size>3_000_000)throw Error('存檔超過 3 MB 上限');const incoming=JSON.parse(await file.text());if(!validateState(incoming))throw Error('存檔格式不相容，請選擇本網頁版匯出的 v2 JSON 檔');
    for(const a of incoming.artists){if(!a.id||!a.stats||!a.careerTracks||!a.creationStats)throw Error('藝人資料不完整');}
    state=incoming;selectedId=state.artists[0]?.id||null;page='home';save();render();notify('載入成功！');}catch(err){notify('無法匯入：'+err.message);}}
  function resetGame(){if(!confirm('確定刪除目前自動存檔並開啟新遊戲？建議先匯出 JSON 備份。'))return;state=initialState();page='home';selectedId=null;editId=null;draft=null;save();render();notify('新遊戲已開始');}
  function avatarSVG(a,uid='avatar'){
    if(!a)return '';
    const skin=FEATURES.skinColors[between(a.skinColor||0,0,4)],hair=FEATURES.hairColors[between(a.hairColor||0,0,4)],eyes=FEATURES.eyeColors[between(a.eyeColor||0,0,3)],coat=FEATURES.outfitColors[between(a.outfit||0,0,3)],style=a.hair||0;
    const longHair=style===2||style===3;
    return `<svg viewBox="0 0 210 245" role="img" aria-label="${e(a.stageName||a.name||'自訂藝人')}角色造型預覽" xmlns="http://www.w3.org/2000/svg"><rect x="0" y="0" width="210" height="245" rx="15" fill="#313759"/><circle cx="164" cy="47" r="57" fill="#8f78c0" opacity=".15"/><path d="M5 227Q105 116 205 227V245H5" fill="${coat}"/><path d="M95 151V183Q105 199 115 183V151" fill="${skin}"/><path d="M${longHair?'56':'65'} 104 Q52 38 105 37 Q158 36 ${longHair?'155':'145'} 100 L${longHair?'158':'148'} 194 Q134 204 127 178 L80 178 Q70 198 ${longHair?'51':'60'} 190Z" fill="${hair}"/><ellipse cx="105" cy="118" rx="45" ry="57" fill="${skin}"/><path d="M61 105Q55 48 103 54 Q142 49 149 102 Q120 79 108 68 Q86 95 61 105" fill="${hair}"/><path d="M73 114Q83 108 95 114M115 114Q125 108 137 114" stroke="#423843" stroke-width="2.7" fill="none" stroke-linecap="round"/><ellipse cx="85" cy="121" rx="5" ry="6.5" fill="${eyes}"/><ellipse cx="125" cy="121" rx="5" ry="6.5" fill="${eyes}"/><circle cx="86" cy="119" r="1.5" fill="#fff"/><circle cx="126" cy="119" r="1.5" fill="#fff"/><path d="M104 124l-2 14 5 1" stroke="#a26c63" stroke-width="1.6" fill="none"/><path d="M94 151Q105 160 116 151" stroke="#c26b7b" stroke-width="2.5" fill="none" stroke-linecap="round"/><path d="M76 184Q105 210 134 184" stroke="#fff" stroke-width="7" opacity=".28" fill="none"/>${style===1?`<path d="M60 85Q50 130 55 152M150 88Q159 129 149 156" stroke="${hair}" stroke-width="16" fill="none"/>`:''}${style===3?`<circle cx="61" cy="80" r="13" fill="${hair}"/><circle cx="149" cy="80" r="13" fill="${hair}"/>`:''}<text x="105" y="230" font-size="11" fill="#e4def4" text-anchor="middle" font-family="sans-serif">STARMAKER</text></svg>`;
  }
  const el = (id)=>document.getElementById(id);
  const badge=(str)=>`<span class="tag">${e(str)}</span>`;
  function statsPanel(a){return `<div class="skills">${SKILLS.map(([key,label])=>`<div><div class="keyval small"><span>${label}</span><b>${a.stats[key]}</b></div><div class="progress"><span style="width:${between(a.stats[key],0,100)}%"></span></div></div>`).join('')}</div>`;}
  function controlsRow(){return `<div class="buttonrow"><button class="btn sm" data-act="nextday">▶ 推進一天</button><button class="btn sm subtle" data-act="nextweek">▶▶ 推進七天</button></div>`;}
  function heading(title,desc,extra=''){return `<div class="heading"><div><h1>${title}</h1><p>${desc}</p></div>${extra}</div>`;}
  function home(){const totalFans=state.artists.reduce((n,a)=>n+a.fans,0),works=state.artists.reduce((n,a)=>n+Object.values(a.careerTracks).reduce((z,x)=>z+x.credits,0),0);
    return `${heading('我的演藝經紀公司','從自創藝人開始，逐步打造歌手、演員與主持人的星途。',controlsRow())}
    <div class="summary-grid"><div class="summary-box"><span>旗下藝人</span><strong>${state.artists.length} / ${MAX_ARTISTS}</strong><span>跨職涯發展</span></div><div class="summary-box"><span>累計粉絲</span><strong>${totalFans.toLocaleString()}</strong><span>作品／通告 ${works} 項</span></div><div class="summary-box"><span>已經營</span><strong>${state.day} 天</strong><span>聲望 ${state.reputation}</span></div></div>
    <h2 class="sectiontitle">公司園區</h2>${roomGrid(true)}
    <h2 class="sectiontitle">下一步做什麼？</h2><div class="cards"><div class="card"><div class="kicker">01 · 人才</div><h3>自訂你的第一位明星</h3><p class="muted">從外觀、性格到三種職涯，建立真正屬於你的角色。</p><button class="btn primary" data-act="newcreator">＋ 創建藝人</button></div>
    <div class="card"><div class="kicker">02 · 培育</div><h3>安排訓練與通告</h3><p class="muted">每日每人一次活動。能力成長、經營成本與粉絲成績互相影響。</p><button class="btn blue" data-nav="career">打開職涯中心</button></div>
    <div class="card"><div class="kicker">03 · 擴張</div><h3>打造專屬經紀公司</h3><p class="muted">建造演技室、錄音室、攝影棚，增加訓練效率與作品收益。</p><button class="btn" data-nav="agency">管理公司設施</button></div></div>`;
  }
  function roomGrid(isHome=false){return `<div class="workspace"><div class="buttonrow" style="justify-content:space-between;margin-bottom:15px"><span class="badge">🏙️ STARMAKER 工作室 · 1F</span><span class="small muted">${state.rooms.length}/9 間設施</span></div><div class="roomgrid">${Array.from({length:9},(_,i)=>{const id=state.rooms[i];const room=ROOMS.find(r=>r.id===id);if(!room)return `<button class="room empty" data-act="openbuild"><span class="emoji">＋</span><h4>空置空間</h4><div class="roomsub">點擊建造新設施</div></button>`;return `<button class="room" data-act="room" data-room="${room.id}"><span class="emoji">${room.icon}</span><h4>${room.name}</h4><div class="roomsub">${room.desc}</div><div class="roomlevel">Lv.1</div></button>`;}).join('')}</div><p class="agencyhelp">${isHome?'點擊房間可查看用途；未使用的空間可以擴建。':'建造後會提高特定能力訓練或通告收益；目前為示意建築地圖。'}</p></div>`;}
  function makeSelect(label,key,values){return `<div class="field"><label>${label}</label><select data-field="${key}">${values.map(([value,text])=>`<option value="${e(value)}" ${String(draft[key])===String(value)?'selected':''}>${e(text)}</option>`).join('')}</select></div>`;}
  function fieldChoices(label,key,arr){return makeSelect(label,key,arr.map((x,i)=>[i,x]));}
  function creator(){if(!draft)draft=newDraft();const pts=POINT_LIMIT-spent(draft.stats);return `${heading(editId?'編輯藝人':'角色創建器','自訂外觀、能力與職涯。初始能力配點會影響往後的訓練與通告。')}<div class="editor">
    <div class="card"><h3>基本資料</h3><div class="formgrid"><div class="field"><label for="charname">本名（必填）</label><input id="charname" maxlength="24" data-field="name" value="${e(draft.name)}" placeholder="例：林語晴"/></div><div class="field"><label for="stagename">藝名（可留白）</label><input id="stagename" maxlength="24" data-field="stageName" value="${e(draft.stageName)}" placeholder="例：Yuna"/></div>
    ${fieldChoices('性別','gender',FEATURES.genders)}<div class="field"><label for="age">年齡（18～55）</label><input type="number" min="18" max="55" id="age" data-field="age" value="${draft.age}"/></div>${fieldChoices('性格','personality',FEATURES.personalities)}${fieldChoices('髮型','hair',FEATURES.hair)}${fieldChoices('髮色','hairColor',['黑曜','栗棕','金茶','粉紫','冰藍'])}${fieldChoices('眼睛','eyeColor',['深棕','琥珀','灰藍','紫羅蘭'])}${fieldChoices('膚色','skinColor',['象牙','自然','小麥','古銅','深棕'])}${fieldChoices('服裝','outfit',FEATURES.clothes)}
    ${makeSelect('主要職涯','primaryCareer',CAREERS.map(c=>[c.id,c.name]))}${makeSelect('副職涯','secondaryCareer',[['none','暫不指定'],...CAREERS.map(c=>[c.id,c.name])])}</div>
    <div class="divider"></div><div class="buttonrow" style="justify-content:space-between"><h3>初始能力</h3><span class="badge">剩餘點數 <b id="remaining">${pts}</b> / ${POINT_LIMIT}</span></div><p class="small muted">每次分配 5 能力，耗費 1 點；日後仍可透過訓練成長。</p><div class="skills">${SKILLS.map(([key,label,icon])=>`<div class="skillrow"><span>${icon} ${label}</span><div class="buttonrow"><button class="step" data-act="statdown" data-skill="${key}" ${draft.stats[key]<=25?'disabled':''}>−</button><b>${draft.stats[key]}</b><button class="step" data-act="statup" data-skill="${key}" ${pts<=0||draft.stats[key]>=65?'disabled':''}>＋</button></div></div>`).join('')}</div>
    <div class="buttonrow" style="margin-top:22px"><button class="btn primary" data-act="create">${editId?'儲存角色修改':'簽約加入公司'}</button><button class="btn subtle" data-act="random">隨機產生外觀</button><button class="btn subtle" data-nav="roster">返回名單</button></div></div>
    <div><div class="card avatarbox"><div id="creator-avatar">${avatarSVG(draft)}</div><h3 id="preview-name">${e(draft.stageName||draft.name||'未命名新人')}</h3><div class="muted small">${career(draft.primaryCareer).icon} ${career(draft.primaryCareer).name} · ${e(FEATURES.personalities[draft.personality])}</div><div class="notice">原創 SVG 角色預覽；正式版可擴充更多五官、表情與服裝組合。</div></div><div class="card" style="margin-top:14px"><h3>職涯成長</h3><p class="muted small">所有角色共用八項能力與唯一 ID；歌手、演員、主持人分別保存作品、經驗、等級與人氣，允許跨界。</p>${CAREERS.map(c=>`<div class="keyval small"><span>${c.icon} ${c.name}</span><b>${c.skills.map(skillName).join('・')}</b></div>`).join('')}</div></div>
  </div>`;}
  function artistCard(a){const c=career(a.primaryCareer);return `<div class="artistcard ${selectedId===a.id?'active':''}" data-act="select" data-id="${a.id}"><div class="artisthead">${avatarSVG(a)}<div><div class="artistname">${e(a.stageName||a.name)}</div><div class="small muted">${e(a.name)} · ${a.age} 歲</div>${badge(c.icon+' '+c.name)}<div class="small muted" style="margin-top:8px">粉絲 ${a.fans.toLocaleString()} · ${a.lastActivityDay===state.day?'今日已活動':'可安排活動'}</div></div></div><div class="keyval small"><span>體力狀態</span><b>${100-a.fatigue}%</b></div><div class="progress ${a.fatigue>=70?'red':'teal'}"><span style="width:${100-a.fatigue}%"></span></div></div>`;}
  function roster(){const a=chosen();return `${heading('旗下藝人','管理自訂角色，查看個人成長、作品與跨界演藝紀錄。',`<button class="btn primary" data-act="newcreator">＋ 招募新人</button>`)}
    ${state.artists.length?`<div class="rosterlist">${state.artists.map(artistCard).join('')}</div>`:`<div class="emptytext"><h3>你的公司還沒有藝人</h3><p>先創造第一位歌手、演員或主持人吧！</p><button class="btn primary" data-act="newcreator">前往自訂角色</button></div>`}
    ${a?`<h2 class="sectiontitle">${e(a.stageName||a.name)} · 詳細資料</h2><div class="card"><div class="buttonrow"><button class="btn sm" data-act="edit" data-id="${a.id}">✎ 編輯外觀與配點</button><button class="btn sm blue" data-nav="career">前往訓練與通告</button><button class="btn sm" data-act="rest" data-id="${a.id}" ${a.lastActivityDay===state.day?'disabled':''}>安排休息</button></div><div class="divider"></div>${statsPanel(a)}<div class="divider"></div><div class="cards">${CAREERS.map(c=>{const tr=a.careerTracks[c.id];return `<div><div>${c.icon} ${c.name} ${a.primaryCareer===c.id?'<span class="badge">主職</span>':''}</div><div class="keyval"><span>等級</span><b>Lv.${tr.level}</b></div><div class="keyval"><span>通告／作品</span><b>${tr.credits}</b></div><div class="keyval"><span>人氣</span><b>${tr.fame.toLocaleString()}</b></div></div>`}).join('')}</div></div>`:''}`;}
  function careerPage(){const a=chosen();if(!a)return `${heading('職涯發展','訓練、試鏡、演出與主持通告') }<div class="emptytext"><p>尚未招募藝人，請先建立角色。</p><button class="btn primary" data-act="newcreator">自訂角色</button></div>`;
    return `${heading('職涯發展','選擇一名藝人，安排今日訓練或接下工作通告。',controlsRow())}
    <div class="card"><div class="buttonrow"><label class="muted" for="work-artist">目前操作角色</label><select id="work-artist" data-switch-artist style="padding:9px;background:#131b30;color:white;border:1px solid #566181;border-radius:9px">${state.artists.map(x=>`<option value="${x.id}" ${a.id===x.id?'selected':''}>${e(x.stageName||x.name)}</option>`).join('')}</select>${badge(a.lastActivityDay===state.day?'今天已活動':'今日可活動')}</div><div class="keyval"><span>疲勞</span><b>${a.fatigue}/100</b></div><div class="progress red"><span style="width:${a.fatigue}%"></span></div><div class="keyval"><span>心情</span><b>${a.morale}/100</b></div><div class="progress teal"><span style="width:${a.morale}%"></span></div></div>
    <h2 class="sectiontitle">能力訓練 <span class="small muted">每次 $6,000</span></h2><div class="cards">${SKILLS.map(([key,label,icon])=>`<div class="card"><div class="keyval"><strong>${icon} ${label}</strong><b>${a.stats[key]}</b></div><div class="progress"><span style="width:${a.stats[key]}%"></span></div><p class="tiny muted">${ROOMS.some(r=>r.skill===key&&state.rooms.includes(r.id))?'✓ 相關訓練室加成':'可建設專用訓練室增加效率'}</p><button class="btn sm blue" data-act="train" data-id="${a.id}" data-skill="${key}" ${a.lastActivityDay===state.day||a.fatigue>=85||state.funds<6000?'disabled':''}>安排訓練</button></div>`).join('')}</div>
    <h2 class="sectiontitle">演藝工作與通告</h2>${CAREERS.map(c=>`<div class="card" style="margin-bottom:14px"><div class="keyval"><div><h3>${c.icon} ${c.name}</h3><span class="muted small">${c.detail}</span></div><span class="badge">Lv.${a.careerTracks[c.id].level}</span></div>${c.jobs.map((job,i)=>{const skill=Math.round(c.skills.reduce((sum,k)=>sum+a.stats[k],0)/c.skills.length);return `<div class="jobcard"><div class="buttonrow"><div class="jobicon">${c.icon}</div><div><h3>${e(job.name)}</h3><p>需綜合能力 ${job.min} · 目前 ${skill} · 參考報酬 ${money(job.pay)}</p></div></div><button class="btn sm ${skill>=job.min?'primary':'subtle'}" data-act="job" data-id="${a.id}" data-career="${c.id}" data-tier="${i}" ${skill<job.min||a.lastActivityDay===state.day||a.fatigue>77?'disabled':''}>${skill>=job.min?'接下通告':'尚未達標'}</button></div>`}).join('')}</div>`).join('')}
    <div class="notice"><b>工作規則：</b>每天每位藝人僅能進行一個訓練、通告或休息；收入依能力、心情、疲勞和設施調整，作品會記錄到對應職涯中。</div>`;
  }
  function agency(){return `${heading('公司建設','將收入投入設施，提升歌唱、演技與主持能力，建立完整娛樂產業基地。')} ${roomGrid()}
    <h2 class="sectiontitle">設施建設清單</h2><div class="cards">${ROOMS.filter(r=>r.cost>0).map(r=>`<div class="card"><div class="buttonrow"><span style="font-size:35px">${r.icon}</span><div><h3>${r.name}</h3><p class="small muted" style="margin:0">${r.desc}</p></div></div><div class="keyval"><span>建設費用</span><b>${money(r.cost)}</b></div><button class="btn sm ${state.rooms.includes(r.id)?'subtle':'primary'}" data-act="build" data-room="${r.id}" ${state.rooms.includes(r.id)||state.funds<r.cost?'disabled':''}>${state.rooms.includes(r.id)?'已建造':'建造設施'}</button></div>`).join('')}</div>`;}
  function finance(){const totalFans=state.artists.reduce((n,a)=>n+a.fans,0), weekly=23000+state.artists.length*4500+state.rooms.length*3000,maxVal=Math.max(1,...state.history.map(n=>Math.max(0,n)));return `${heading('財務與經營紀錄','查看公司現金流、歷史事件與目前完成的遊戲成就。',`<button class="btn" data-act="export">匯出存檔 JSON</button>`)}
    <div class="summary-grid"><div class="summary-box"><span>公司資金</span><strong>${money(state.funds)}</strong><span>${state.funds<0?'⚠️ 已進入赤字':'目前餘額'}</span></div><div class="summary-box"><span>每週固定支出</span><strong>${money(weekly)}</strong><span>每七天扣款一次</span></div><div class="summary-box"><span>累積藝人粉絲</span><strong>${totalFans.toLocaleString()}</strong><span>演藝通告 ${state.workCount} 次</span></div></div>
    <div class="card" style="margin-top:16px"><h3>近 42 日資金走勢</h3><div class="chartrow">${state.history.map(n=>`<i title="${money(n)}" style="height:${between(Math.max(0,n)/maxVal*100,3,100)}%"></i>`).join('')||'<div class="muted">推進遊戲日期後會顯示走勢。</div>'}</div><div class="footnote">財務為平衡測試數值；本作 v0.2 尚未加入唱片銷售、票房與多年市場模擬。</div></div>
    <h2 class="sectiontitle">成就與里程碑</h2><div class="cards">${[['first','簽下第一名藝人'],['stage','首次完成演藝工作'],['fans','達到 1,000 粉絲'],['career','三種職涯都有作品'],['survive','經營 30 天'],['famous','累積 10,000 粉絲']].map(([id,text])=>`<div class="card">${state.achievements.includes(id)?'🏆':'🔒'} ${text}<div class="small muted" style="margin-top:8px">${state.achievements.includes(id)?'已達成':'尚未解鎖'}</div></div>`).join('')}</div>
    <h2 class="sectiontitle">事件紀錄</h2><div class="card">${state.feed.slice(0,30).map(f=>`<div class="feed-item"><b>第 ${f.day} 天 · ${e(f.type)}</b>${e(f.text)}</div>`).join('')}</div>`;}
  function sidebar(){const a=chosen(),total=state.artists.reduce((n,x)=>n+x.fans,0);return `<h3>🗓️ 遊戲資訊</h3><div class="card"><div class="kicker">公司狀態</div><div class="keyval"><span>日期</span><b>${state.day} 天</b></div><div class="keyval"><span>旗下藝人</span><b>${state.artists.length}</b></div><div class="keyval"><span>累計粉絲</span><b>${total.toLocaleString()}</b></div><div class="keyval"><span>聲望</span><b>${state.reputation}</b></div><div class="divider"></div>${controlsRow()}</div>
    ${a?`<h3>⭐ 當前藝人</h3><div class="card avatarbox">${avatarSVG(a)}<h3 style="text-align:center">${e(a.stageName||a.name)}</h3><div class="small muted" style="text-align:center">${career(a.primaryCareer).name}</div><div class="keyval"><span>疲勞</span><b>${a.fatigue}/100</b></div><div class="progress red"><span style="width:${a.fatigue}%"></span></div><div class="keyval"><span>粉絲</span><b>${a.fans.toLocaleString()}</b></div><button class="btn sm blue" data-nav="career" style="width:100%">安排工作</button></div>`:''}
    <h3>🔔 最新事件</h3><div class="card">${state.feed.slice(0,5).map(f=>`<div class="feed-item"><b>Day ${f.day} · ${e(f.type)}</b>${e(f.text)}</div>`).join('')}</div><div class="footnote">單機原型 v0.2 · Windows / macOS / Web<br/>自動儲存在目前瀏覽器，可匯出存檔備份。</div>`;}
  function modalHTML(){if(modal!=='build')return '';return `<div class="modalback" data-act="closemodal"><div class="modal" onclick="event.stopPropagation()"><div class="keyval"><h2>🏗️ 擴建公司</h2><button class="btn sm" data-act="closemodal">關閉</button></div><p class="muted">選擇一個尚未建造的設施。</p>${ROOMS.filter(r=>r.cost>0&&!state.rooms.includes(r.id)).map(r=>`<div class="jobcard"><div>${r.icon} <strong>${r.name}</strong><div class="muted small">${r.desc} · ${money(r.cost)}</div></div><button class="btn sm primary" data-act="build" data-room="${r.id}" ${state.funds<r.cost?'disabled':''}>建造</button></div>`).join('')||'設施已全部完成！'}</div></div>`;}
  function render(){if(!state)state=loadLocal();if(!selectedId||!findArtist(selectedId))selectedId=state.artists[0]?.id||null;
    el('brand-date').textContent=dayText(state.day);el('top-funds').textContent=money(state.funds);el('top-artists').textContent=state.artists.length;el('top-repute').textContent=state.reputation;
    el('side').innerHTML='<div class="side-title">管理選單</div>'+NAV.map(([id,icon,title])=>`<button class="navbtn ${page===id?'active':''}" data-nav="${id}"><span>${icon}</span>${title}</button>`).join('')+'<div class="side-footer">💾 自動儲存已開啟<br/>每個角色每天可安排一次活動。<br/>Web / Windows / Mac</div>';
    el('main').innerHTML=({home,creator,roster,career:careerPage,agency,finance}[page]||home)();el('aside').innerHTML=sidebar();el('modal-root').innerHTML=modalHTML();
  }
  function randomize(){if(!draft)draft=newDraft();for(const k of ['gender','personality','hair','hairColor','eyeColor','skinColor','outfit'])draft[k]=Math.floor(Math.random()*({gender:3,personality:5,hair:4,hairColor:5,eyeColor:4,skinColor:5,outfit:4}[k]));render();}
  function action(el){const act=el.dataset.act,id=el.dataset.id||selectedId;switch(act){
    case 'newcreator':editId=null;draft=newDraft();page='creator';render();break;
    case 'create':createOrEdit();break;
    case 'random':randomize();break;
    case 'statup': case 'statdown':{const k=el.dataset.skill,dir=act==='statup'?1:-1;if(!draft||!SKILLS.some(x=>x[0]===k))break;const v=draft.stats[k]+dir*5;if(v<25||v>65||dir>0&&spent(draft.stats)>=POINT_LIMIT)break;draft.stats[k]=v;render();break;}
    case 'select':selectArtist(id);break;
    case 'edit':editArtist(id);break;
    case 'train':train(id,el.dataset.skill);break;
    case 'job':work(id,el.dataset.career,el.dataset.tier);break;
    case 'rest':restArtist(id);break;
    case 'nextday':nextDay(1);break;
    case 'nextweek':nextDay(7);break;
    case 'room':{const r=ROOMS.find(x=>x.id===el.dataset.room);notify(r?`${r.icon} ${r.name}：${r.desc}`:'尚未解鎖');break;}
    case 'openbuild':modal='build';render();break;
    case 'closemodal':modal='';render();break;
    case 'build':buildRoom(el.dataset.room);break;
    case 'export':exportSave();break;
    case 'import':elBySafe('save-file').click();break;
    case 'reset':resetGame();break;
  }}
  function elBySafe(id){return document.getElementById(id);}
  document.addEventListener('click',evt=>{const nav=evt.target.closest('[data-nav]');if(nav){page=nav.dataset.nav;modal='';render();return;}const act=evt.target.closest('[data-act]');if(act)action(act);});
  document.addEventListener('input',evt=>{const t=evt.target;if(!t.dataset.field||!draft)return;const k=t.dataset.field;draft[k]=['age','gender','personality','hair','hairColor','eyeColor','skinColor','outfit'].includes(k)?Number(t.value):t.value;if(k==='name'||k==='stageName'){let name=el('preview-name');if(name)name.textContent=draft.stageName||draft.name||'未命名新人';}});
  document.addEventListener('change',evt=>{const t=evt.target;if(t.dataset.field&&draft){const k=t.dataset.field;draft[k]=['age','gender','personality','hair','hairColor','eyeColor','skinColor','outfit'].includes(k)?Number(t.value):t.value;if(k!=='name'&&k!=='stageName'&&k!=='age')render();}
    if(t.dataset.switchArtist){selectedId=t.value;render();}
  });
  document.getElementById('save-file').addEventListener('change',evt=>{importSave(evt.target.files?.[0]);evt.target.value='';});
  state=loadLocal();render();
  if('serviceWorker'in navigator&&location.protocol.startsWith('http')&&location.hostname!=='localhost'){navigator.serviceWorker.register('./sw.js').catch(()=>{});}
  window.STARMAKER_TEST={newDraft,checkDraft,spent,getState:()=>state,train,work,nextDay,buildRoom,makeArtist,career,SKILLS,CAREERS,resetInMemory:()=>{state=initialState();selectedId=null;render();}};
})();
