const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const assert = require('node:assert/strict');
const { pathToFileURL } = require('node:url');
const { stripTypeScriptTypes } = require('node:module');
const { spawnSync } = require('node:child_process');
const root = path.resolve(__dirname,'..');
const tmp = fs.mkdtempSync(path.join(os.tmpdir(),'clock-escape-'));
for (const name of ['Catalog','Instruments','SceneHit','Game','Store','Story']) {
  const file=path.join(root,'entry/src/main/ets/domain',name+'.ets');
  const js=stripTypeScriptTypes(fs.readFileSync(file,'utf8'),{mode:'transform'})
    .replace(/from '([.][/][A-Za-z]+)'/g,"from '$1.mjs'");
  fs.writeFileSync(path.join(tmp,name+'.mjs'),js);
}
class Memory {
  raw=''; fail=false;
  async read(){return this.raw;}
  async write(data){if(this.fail)throw Error('disk full');this.raw=data;}
}
async function main(){
  const {Game,move,litCells,connected,endLock,totalHints}=await import(pathToFileURL(path.join(tmp,'Game.mjs')));
  const {Book,Session,decode}=await import(pathToFileURL(path.join(tmp,'Store.mjs')));
  const {editions, spots}=await import(pathToFileURL(path.join(tmp,'Catalog.mjs')));
  const {instruments,mass,moment}=await import(pathToFileURL(path.join(tmp,'Instruments.mjs')));
  const {sceneHit}=await import(pathToFileURL(path.join(tmp,'SceneHit.mjs')));
  const {foundTraces,roomStory,endingLead,nextMorning,witnessCredit,ORIGINAL_TIME}=await import(pathToFileURL(path.join(tmp,'Story.mjs')));
  let total=0;
  const t=async (id,fn)=>{const detail=await fn();total++;console.log('PASS '+id+'  '+detail);};
  const exec=(g,...commands)=>{for(const cmd of commands){const [op,v='']=cmd.split(':');g=move(g,op,v).game;}return g;};
  const inspect=(g,id)=>exec(g,'look:'+id);
  function grid(g,top=false){g=exec(g,'travel:foyer','look:panel');const goal=top?[1,1,2,3,0,0,3,0,2]:[0,0,1,2,0,1,0,1,3];
    for(let i=0;i<9;i++)while(g.wires[i]!==goal[i])g=exec(g,'rotate:'+i);
    return exec(g,'power','travel:works','look:bench','look:gears');
  }
  function machine(g,top=false){g=grid(g,top);const target=editions[g.edition].gears;
    for(let i=0;i<3;i++)while(g.gears[i]!==target[i])g=exec(g,'gear:'+i);
    return exec(g,'align');
  }
  function cabinet(g,reverse=false){g=exec(g,'travel:foyer','look:drawer','look:plaque',reverse?'mix:paper+film':'mix:film+paper','look:cabinet');
    for(const d of editions[g.edition].code())g=exec(g,'digit:'+d);
    return exec(g,'unlock','travel:archive','look:ledger','look:sort');
  }
  function archive(g){g=cabinet(g,true);for(const i of editions[g.edition].timeline)g=exec(g,'strip:'+i);
    return exec(g,'sort','look:letter');}
  function well(g) {
    g=exec(g,'travel:well','look:plate','look:beam');
    for(const n of instruments[g.edition].weights)g=exec(g,'weight:'+n);
    return exec(g,'weigh','look:lowRoll');
  }
  function sky(g) {
    g=exec(g,'travel:observatory','look:atlas','look:astrolabe');
    for(const n of instruments[g.edition].bearings(g.edition))g=exec(g,'star:'+n);
    return exec(g,'sight','look:highRoll');
  }
  function upper(g) {
    const k=instruments[g.edition];g=exec(g,'travel:resonance','look:score','look:organ');
    for(const n of k.melody(g.first))g=exec(g,'tone:'+n);
    return exec(g,'sound','look:stamp','travel:regulator','look:legend','look:dial','minute:'+k.answerMinute(),'syncTime','look:hatch','infer:warning');
  }
  function complete(i,reverse=false) {
    const g=new Game(i);
    const branches=reverse?well(machine(sky(archive(g)))):sky(archive(well(machine(g))));
    return upper(branches);
  }
  function record(g){const b=new Book();b.slots[0]=g;b.serial=1;if(g.ending)b.earned.push(g.ending);return JSON.stringify(b);}
  await t('N01 场景取物与双向组合',()=>{const g=exec(new Game(0),'look:drawer','look:plaque','mix:paper+film');assert.ok(g.has('overlay'));assert.equal(editions[0].code(),'742');return '透明描片 + 格纸 → 叠片，黄铜票读出 742';});
  await t('N02 两条光路均可通电',()=>{for(const top of [true,false]){const g=grid(new Game(0),top);assert.equal(g.first,'power');assert.ok(connected(g.wires));}return '上行与下行两种拓扑都解锁机芯室';});
  await t('B01 单向接口不可通电',()=>{const start=new Game(0);assert.equal(connected(start.wires),false);assert.deepEqual(litCells([0,0,0,0,0,0,0,0,0]),[]);const g=exec(start,'look:panel','power');assert.equal(g.errors,1);assert.equal(start.errors,0);return '断路不通，失败计数 1，原对象不变';});
  await t('N03 齿轮联动与回绕',()=>{let g=grid(new Game(0));g=exec(g,'gear:0','gear:0','gear:0','gear:0');assert.deepEqual(g.gears,[0,0,0]);g=exec(g,'gear:1');assert.deepEqual(g.gears,[0,1,1]);return '四转复位；中轮带动右轮';});
  await t('X01 开局越区及越权操作',()=>{const g=new Game(0);for(const cmd of ['travel:belfry','travel:archive','look:letter','rotate:2','finish:named','mix:axle+disc'])assert.throws(()=>exec(g,cmd));return '6 种未解锁或跨房间操作全部拒绝';});
  await t('B02 密码长度与乱序',()=>{let g=exec(new Game(0),'look:drawer','look:plaque','mix:film+paper','look:cabinet','digit:0');assert.throws(()=>exec(g,'unlock'));g=exec(g,'digit:0','digit:0');assert.throws(()=>exec(g,'digit:8'));g=exec(g,'unlock');assert.equal(g.errors,1);assert.equal(g.digits,'');return '不足三位不可提交；第四位拒绝；错误后清空';});
  await t('X02 纸带重复、撤回和错序',()=>{let g=cabinet(new Game(0));g=exec(g,'strip:2');assert.throws(()=>exec(g,'strip:2'));g=exec(g,'undo','strip:2','strip:1','strip:0','sort');assert.deepEqual(g.strips,[]);assert.equal(g.errors,1);return '重复不入槽，错误次序弹回三张';});
  await t('N04 拆信改变出口',()=>{let g=exec(complete(0),'travel:archive','look:letter');assert.equal(endLock(g,'sealed'),'');assert.ok(endLock(g,'named'));g=exec(g,'unseal');assert.ok(endLock(g,'sealed'));assert.equal(endLock(g,'named'),'');return '同一封信在拆封前后开放两个不同结局';});
  await t('N05 八室全路线与全部结局',()=>{let count=0;
    for(let i=0;i<3;i++){for(const reverse of [false,true]){
      const g=complete(i,reverse);assert.equal(g.first,reverse?'cabinet':'power');
      const a=exec(g,'travel:belfry','look:exit','finish:stairs');
      const b=exec(g,'travel:belfry','look:mail','finish:sealed');
      const c=exec(g,'travel:archive','look:letter','unseal','travel:belfry','look:mail','finish:named');
      let d=exec(g,'mix:disc+axle','travel:belfry','look:bell');
      for(const bit of editions[i].beat)d=exec(d,'beat:'+bit);d=exec(d,'finish:chime');
      assert.deepEqual([a,b,c,d].map(v=>v.ending),['stairs','sealed','named','chime']);
      [a,b,c,d].forEach(v=>assert.equal(decode(record(v)).slots[0].ending,v.ending));count+=4;
    }}return count+' 种票面、先行支线与结局组合全部可达且可读回';});
  await t('B03 三级提示边界',()=>{let g=exec(new Game(1),'look:panel','hint','hint','hint');assert.equal(totalHints(g),3);assert.throws(()=>exec(g,'hint'));g=exec(g,'look:cabinet','hint');assert.equal(totalHints(g),4);return '单题限三条，其他题独立计数';});
  await t('X03 伪造与坏档拒绝',()=>{const mutate=fn=>{const b=JSON.parse(record(new Game(0)));fn(b);return JSON.stringify(b);};
    const bad=['{','null',mutate(b=>b.schema=99),mutate(b=>b.slots[0].room='belfry'),mutate(b=>b.slots[0].wires[2]=4),mutate(b=>b.slots[0].flags=['cabinet']),mutate(b=>b.slots[0].hints=[-1,0,0,0,0]),mutate(b=>b.slots[0].ending='chime'),mutate(b=>b.slots[0].beats='01'),mutate(b=>b.slots[0].strips=[0]),mutate(b=>b.slots[0].gears=[1,0,0])];bad.forEach(x=>assert.throws(()=>decode(x),/校验/));return bad.length+' 种异常均被拒绝';});
  await t('N06 三槽隔离和轮换票面',async()=>{const p=new Memory();const s=new Session(p);await s.start(0);await s.action('look','drawer');await s.start(1);await s.start(2);assert.deepEqual(s.book.slots.map(g=>g.edition),[0,1,2]);await s.select(0);assert.equal(s.book.slots[0].focus,'drawer');assert.deepEqual(s.book.slots[1].flags,[]);return '三个版次独立，切回第一槽仍在抽屉';});
  await t('N07 跨进程恢复盘面草稿',()=>{const g=exec(new Game(1),'look:panel','rotate:4','hint');const f=path.join(tmp,'save.json');fs.writeFileSync(f,record(g));
    const child=spawnSync(process.execPath,['--input-type=module','-e',"import fs from 'node:fs';const {decode}=await import(process.argv[1]);const a=decode(fs.readFileSync(process.argv[2],'utf8')).slots[0];console.log([a.focus,a.wires[4],a.hints[0]].join('/'));",pathToFileURL(path.join(tmp,'Store.mjs')).href,f],{encoding:'utf8'});assert.equal(child.status,0);assert.equal(child.stdout.trim(),'panel/1/1');return child.stdout.trim();});
  await t('X04 写失败与重试',async()=>{const p=new Memory();const s=new Session(p);await s.start(0);p.fail=true;await assert.rejects(s.action('look','drawer'));assert.equal(s.book.slots[0].focus,'');p.fail=false;await s.action('look','drawer');assert.equal(s.book.slots[0].focus,'drawer');return '失败保留原现场，重试后才收下道具';});
  await t('B04 并发点击只提交一次',async()=>{const p=new Memory();const s=new Session(p);await s.start(0);let release;p.write=x=>new Promise(ok=>{release=()=>{p.raw=x;ok();};});const first=s.action('look','panel');await assert.rejects(s.action('look','drawer'),/正在存档/);release();await first;assert.equal(s.book.slots[0].focus,'panel');return '第二个并发写入被拒绝';});
  await t('N08 收藏跨槽去重',async()=>{const p=new Memory();const s=new Session(p);await s.start(0);const g=exec(complete(0),'travel:belfry','look:exit');p.raw=record(g);await s.open();await s.action('finish','stairs');await s.start(0);assert.deepEqual(s.book.earned,['stairs']);const b=JSON.parse(p.raw);b.slots[1]=g;b.selected=1;p.raw=JSON.stringify(b);await s.open();await s.action('finish','stairs');assert.deepEqual(s.book.earned,['stairs']);return '重开保留结局，重复通关不增加收藏数';});
  await t('U01 八幅原画的物件定位', () => {
    const rooms = {
      foyer: [['drawer',15,76],['plaque',12,29],['cabinet',69,43],['panel',92,22],['archway',42,48]],
      works: [['bench',18,76],['gears',64,38],['stairs',97,67]],
      archive: [['ledger',18,65],['sort',55,28],['letter',88,71]],
      well: [['plate',12,38],['beam',54,58],['lowRoll',91,46]],
      observatory: [['atlas',17,44],['astrolabe',51,38],['highRoll',85,72]],
      resonance: [['score',18,57],['organ',43,39],['stamp',80,56]],
      regulator: [['legend',12,33],['dial',49,32],['hatch',88,50]],
      belfry: [['exit',14,84],['bell',53,37],['mail',87,65]]
    };
    for (const width of [300, 620]) {
      const height = width / 1.53;
      for (const [room, objects] of Object.entries(rooms)) {
        for (const [id, x, y] of objects) {
          assert.equal(sceneHit(spots(room), x * width / 100, y * height / 100, width, height, 5)?.id, id);
        }
      }
    }
    return '两种画面宽度下 26 个物件均命中正确轮廓';
  });
  await t('U02 靠近轮廓、触屏余量和空白', () => {
    const room = spots('foyer');
    const paper = spots('archive').find(s => s.id === 'letter');
    const hit = (x, y, margin) => sceneHit([paper], x, y, 500, 300, margin)?.id;
    // Test one top vertex of the envelope, then move straight away from it.
    const x = 84.1 * 5;
    const y = 66.6 * 3;
    assert.equal(hit(x, y, 0), 'letter');
    assert.equal(hit(x, y - 4, 5), 'letter');
    assert.equal(hit(x, y - 8, 5), undefined);
    assert.equal(hit(x, y - 8, 10), 'letter');
    assert.equal(sceneHit(room, 196, 277, 500, 300, 10), undefined);
    assert.equal(sceneHit(room, -1, 2, 500, 300, 10), undefined);
    assert.equal(sceneHit(room, 0, 0, 0, 0, 10), undefined);
    return '鼠标 5 vp、触摸 10 vp，背景空白与画布外均不触发';
  });
  await t('P01 三套砝码与分钟答案唯一',()=>{
    for(const kit of instruments){
      const valid=[];for(let a=1;a<=4;a++)for(let b=1;b<=4;b++)for(let c=1;c<=4;c++){
        if(new Set([a,b,c]).size===3&&kit.balanceCorrect([a,b,c]))valid.push([a,b,c]);
      }assert.deepEqual(valid,[kit.weights]);
      assert.deepEqual(Array.from({length:60},(_,i)=>i).filter(n=>kit.timeCorrect(n)),[kit.answerMinute()]);
    }return '分别枚举 24 种互异挂法与 60 个分钟，三张票的两项答案均唯一';});
  await t('P02 前置与物理取物门槛',()=>{
    const g=machine(new Game(0));assert.throws(()=>exec(g,'travel:belfry'));
    const w=exec(g,'travel:well','look:lowRoll');assert.equal(w.has('lowRoll'),false);
    assert.throws(()=>exec(w,'travel:resonance'));assert.throws(()=>exec(w,'travel:regulator'));
    const h=well(g);assert.throws(()=>exec(h,'travel:resonance'));return '只校齿轮、单份谱或未试秤都不能跳关';});
  await t('P03 失败草稿可撤回',()=>{
    let w=exec(machine(new Game(0)),'travel:well','look:plate','look:beam','weight:1');assert.throws(()=>exec(w,'weight:1'));
    w=exec(w,'weight:2','weight:3','weigh');assert.equal(w.errors,1);assert.deepEqual(w.weights,[1,2,3]);
    w=exec(w,'undo','clear');assert.deepEqual(w.weights,[]);return '拒绝重复砝码，错解记一次并保留草稿，可撤回与清空';});
  await t('P04 声部由先行路线改变',()=>{
    for(let i=0;i<3;i++){const a=instruments[i];assert.notDeepEqual(a.melody('power'),a.melody('cabinet'));}
    let g=sky(archive(well(machine(new Game(0)))));g=exec(g,'travel:resonance','look:score','look:organ');
    for(const n of instruments[0].melody('cabinet'))g=exec(g,'tone:'+n);
    g=exec(g,'sound');assert.equal(g.has('tuned'),false);assert.equal(g.errors,1);assert.throws(()=>exec(g,'tone:1'));
    return '相同房间先后顺序不同会交换两声部，错误六音不能开启打孔机';});
  await t('P05 四类中途草稿可恢复',()=>{
    let w=exec(machine(new Game(0)),'travel:well','look:beam','weight:3');
    let a=exec(archive(new Game(0)),'travel:observatory','look:astrolabe','star:7');
    let m=exec(archive(well(machine(new Game(0)))),'travel:observatory','look:atlas','look:astrolabe');
    for(const n of instruments[0].bearings(0))m=exec(m,'star:'+n);
    m=exec(m,'sight','look:highRoll','travel:resonance','look:organ','tone:1');
    let k=exec(complete(0),'travel:regulator','look:dial');
    const before=JSON.parse(record(k));before.slots[0].flags=before.slots[0].flags.filter(f=>f!=='synced'&&f!=='reconstructed');before.slots[0].minute=12;
    assert.equal(decode(JSON.stringify(before)).slots[0].minute,12);
    for(const [game,key] of [[w,'weights'],[a,'stars'],[m,'notes']])assert.deepEqual(decode(record(game)).slots[0][key],game[key]);
    return '砝码、星位、六音与分钟分别从已写存档恢复';});
  await t('P06 旧版中途与回执迁移',()=>{
    function v1(g){const book=JSON.parse(record(g));book.schema=1;for(const slot of book.slots){
      for(const key of ['weights','stars','notes','minute','legacyReceipt'])delete slot[key];slot.hints=slot.hints.slice(0,5);
    }return book;}
    const g=machine(new Game(0));g.room='belfry';g.focus='bell';
    const from=v1(g);let b=decode(JSON.stringify(from));assert.equal(b.schema,3);assert.equal(b.slots[0].room,'foyer');assert.ok(b.slots[0].has('aligned'));assert.equal(b.slots[0].hints.length,9);
    from.slots[0].focus='exit';from.slots[0].ending='stairs';from.earned=['stairs'];
    b=decode(JSON.stringify(from));assert.equal(b.slots[0].legacyReceipt,true);assert.equal(decode(JSON.stringify(b)).slots[0].ending,'stairs');
    assert.throws(()=>exec(b.slots[0],'back'));return '旧钟面层中途回门厅并保留零件；旧回执收藏与再次读档通过';});
  await t('P07 错误分钟与伪造权限',()=>{
    let g=complete(1);const b=JSON.parse(record(g));b.slots[0].flags=b.slots[0].flags.filter(f=>f!=='synced'&&f!=='reconstructed');
    g=exec(decode(JSON.stringify(b)).slots[0],'look:dial');assert.throws(()=>exec(g,'minute:60'));g=exec(g,'minute:0','syncTime');
    assert.equal(g.has('synced'),false);assert.equal(g.minute,0);assert.throws(()=>exec(g,'travel:belfry'));
    const fake=JSON.parse(record(new Game(0)));fake.slots[0].flags=['stamp'];assert.throws(()=>decode(JSON.stringify(fake)));
    return '拒绝 60 分与越区打孔卡，错误分钟保留供微调';});
  await t('S01 证据随物件与路线出现',()=>{
    const fresh=new Game(1);assert.deepEqual(foundTraces(fresh),[]);
    const mech=exec(well(machine(fresh)),'travel:foyer');
    const paper=exec(sky(archive(fresh)),'travel:foyer');
    assert.match(roomStory(mech),/卸过钟轴/);assert.match(roomStory(paper),/谁动过钟/);
    for(const g of [mech,paper])assert.ok(foundTraces(g).every(t=>!['score','reconstructed','opened'].includes(t.flag)));
    assert.equal(foundTraces(exec(fresh,'look:drawer','look:drawer')).length,1);
    return '门厅随第一份工单改变，重看不重复，空档及单线无合谱、署名或结论剧透';});
  await t('S02 口述署名、匿名与留白',()=>{
    const base=exec(sky(archive(well(machine(new Game(1))))),'travel:resonance','look:score');
    const outcomes=new Set();
    for(const mode of ['signed','private','']){
      const g=mode?exec(base,'testimony:'+mode):base;
      if(mode)assert.throws(()=>exec(g,'testimony:'+(mode==='signed'?'private':'signed')));
      assert.equal(witnessCredit(decode(record(g)).slots[0]),witnessCredit(g));
      const done=exec(upper(g),'travel:belfry','look:exit','finish:stairs');
      outcomes.add(witnessCredit(done));
    }
    assert.equal(outcomes.size,3);assert.throws(()=>exec(new Game(0),'testimony:signed'));
    assert.throws(()=>exec(base,'testimony:no'));return '三种口述状态均可完成，许可不可覆盖，回执分别兑现';});
  await t('S03 门背推理与错误反证',()=>{
    const b=JSON.parse(record(complete(0)));b.slots[0].flags=b.slots[0].flags.filter(f=>f!=='reconstructed');
    let g=decode(JSON.stringify(b)).slots[0];assert.throws(()=>exec(g,'travel:belfry'));
    g=exec(g,'infer:break','infer:break','infer:loss');assert.equal(g.errors,2);
    assert.ok(g.has('theoryBreak')&&g.has('theoryLoss'));assert.throws(()=>exec(g,'infer:other'));
    g=exec(decode(record(g)).slots[0],'infer:warning','travel:belfry');assert.equal(g.room,'belfry');
    assert.throws(()=>exec(new Game(1),'infer:warning'));
    return '未核实不能进顶层，两种误判各计一次并保存，正确推断开放钟面';});
  await t('S04 四个翌日与三套检具',()=>{
    const mornings=new Set();const clocks=new Set();
    for(let i=0;i<3;i++){
      const g=complete(i);clocks.add(g.minute);
      assert.ok(foundTraces(g).find(t=>t.flag==='reconstructed').words.includes(ORIGINAL_TIME));
      const inTower=exec(g,'travel:belfry');
      const results=[exec(inTower,'look:exit','finish:stairs'),exec(inTower,'look:mail','finish:sealed'),
        exec(g,'travel:archive','look:letter','unseal','travel:belfry','look:mail','finish:named')];
      let bell=exec(inTower,'mix:axle+disc','look:bell');for(const b of editions[i].beat)bell=exec(bell,'beat:'+b);
      results.push(exec(bell,'finish:chime'));for(const r of results)mornings.add(nextMorning(r));
      assert.match(endingLead(results[3]),/蜡封完好/);assert.match(nextMorning(results[2]),/周棠/);
    }
    assert.equal(clocks.size,3);assert.equal(mornings.size,4);return '三张票检具读数不同，史实时刻始终 18:17，四个决定各有次日回响';});
  await t('S05 八室旧进度及回执的兼容',()=>{
    function old(g){const b=JSON.parse(record(g));b.schema=2;for(const s of b.slots){s.flags=s.flags.filter(f=>f!=='reconstructed');delete s.storyArchive;}return b;}
    const active=old(exec(complete(1),'travel:belfry','look:bell'));let g=decode(JSON.stringify(active)).slots[0];
    assert.equal(g.room,'regulator');assert.equal(g.focus,'hatch');assert.ok(g.has('synced'));assert.equal(g.storyArchive,false);
    assert.equal(exec(g,'infer:warning','travel:belfry').room,'belfry');
    const ended=old(exec(complete(1),'travel:belfry','look:exit','finish:stairs'));g=decode(JSON.stringify(ended)).slots[0];
    assert.ok(g.storyArchive);assert.match(endingLead(g),/铜轴的刻线/);assert.equal(decode(record(g)).slots[0].ending,'stairs');
    const bad=JSON.parse(record(new Game(1)));bad.slots[0].flags=['witnessSigned'];assert.throws(()=>decode(JSON.stringify(bad)));
    ended.slots[0].flags.push('witnessSigned');assert.throws(()=>decode(JSON.stringify(ended)));
    return '旧顶层续档回到存根，旧回执保留原文，伪造口述和新版标记均拒绝';});
  console.log('TOTAL '+total+' / '+total+' PASS');
}
main().catch(e=>{console.error(e);process.exitCode=1;}).finally(()=>fs.rmSync(tmp,{recursive:true,force:true}));
