const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const assert = require('node:assert/strict');
const { pathToFileURL } = require('node:url');
const { stripTypeScriptTypes } = require('node:module');
const { spawnSync } = require('node:child_process');
const root = path.resolve(__dirname,'..');
const tmp = fs.mkdtempSync(path.join(os.tmpdir(),'clock-escape-'));
for (const name of ['Catalog','SceneHit','Game','Store']) {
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
  const {sceneHit}=await import(pathToFileURL(path.join(tmp,'SceneHit.mjs')));
  let total=0;
  const t=async (id,fn)=>{const detail=await fn();total++;console.log('PASS '+id+'  '+detail);};
  const exec=(g,...commands)=>{for(const cmd of commands){const [op,v='']=cmd.split(':');g=move(g,op,v).game;}return g;};
  const inspect=(g,id)=>exec(g,'look:'+id);
  function grid(g,top=false){g=inspect(g,'panel');const goal=top?[1,1,2,3,0,0,3,0,2]:[0,0,1,2,0,1,0,1,3];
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
  function record(g){const b=new Book();b.slots[0]=g;b.serial=1;if(g.ending)b.earned.push(g.ending);return JSON.stringify(b);}
  await t('N01 场景取物与双向组合',()=>{const g=exec(new Game(0),'look:drawer','look:plaque','mix:paper+film');assert.ok(g.has('overlay'));assert.equal(editions[0].code(),'742');return '透明描片 + 格纸 → 叠片，黄铜票读出 742';});
  await t('N02 两条光路均可通电',()=>{for(const top of [true,false]){const g=grid(new Game(0),top);assert.equal(g.first,'power');assert.ok(connected(g.wires));}return '上行与下行两种拓扑都解锁机芯室';});
  await t('B01 单向接口不可通电',()=>{const start=new Game(0);assert.equal(connected(start.wires),false);assert.deepEqual(litCells([0,0,0,0,0,0,0,0,0]),[]);const g=exec(start,'look:panel','power');assert.equal(g.errors,1);assert.equal(start.errors,0);return '断路不通，失败计数 1，原对象不变';});
  await t('N03 齿轮联动与回绕',()=>{let g=grid(new Game(0));g=exec(g,'gear:0','gear:0','gear:0','gear:0');assert.deepEqual(g.gears,[0,0,0]);g=exec(g,'gear:1');assert.deepEqual(g.gears,[0,1,1]);return '四转复位；中轮带动右轮';});
  await t('X01 开局越区及越权操作',()=>{const g=new Game(0);for(const cmd of ['travel:belfry','travel:archive','look:letter','rotate:2','finish:named','mix:axle+disc'])assert.throws(()=>exec(g,cmd));return '6 种未解锁或跨房间操作全部拒绝';});
  await t('B02 密码长度与乱序',()=>{let g=exec(new Game(0),'look:drawer','look:plaque','mix:film+paper','look:cabinet','digit:0');assert.throws(()=>exec(g,'unlock'));g=exec(g,'digit:0','digit:0');assert.throws(()=>exec(g,'digit:8'));g=exec(g,'unlock');assert.equal(g.errors,1);assert.equal(g.digits,'');return '不足三位不可提交；第四位拒绝；错误后清空';});
  await t('X02 纸带重复、撤回和错序',()=>{let g=cabinet(new Game(0));g=exec(g,'strip:2');assert.throws(()=>exec(g,'strip:2'));g=exec(g,'undo','strip:2','strip:1','strip:0','sort');assert.deepEqual(g.strips,[]);assert.equal(g.errors,1);return '重复不入槽，错误次序弹回三张';});
  await t('N04 拆信改变出口',()=>{let g=archive(new Game(0));assert.equal(endLock(g,'sealed'),'');assert.ok(endLock(g,'named'));g=exec(g,'unseal');assert.ok(endLock(g,'sealed'));assert.equal(endLock(g,'named'),'');return '同一封信在拆封前后开放两个不同结局';});
  await t('N05 三套谜面与全部结局',()=>{let endings=0;for(let i=0;i<3;i++){
    const e=editions[i];let mach=machine(new Game(i),i===1);let arch=archive(new Game(i));
    const a=exec(mach,'travel:belfry','look:exit','finish:stairs');
    const b=exec(arch,'travel:belfry','look:mail','finish:sealed');
    const c=exec(arch,'unseal','travel:belfry','look:mail','finish:named');
    let d=archive(mach);d=exec(d,'mix:disc+axle','travel:belfry','look:bell');
    for(const bit of e.beat)d=exec(d,'beat:'+bit);d=exec(d,'finish:chime');
    assert.deepEqual([a,b,c,d].map(x=>x.ending),['stairs','sealed','named','chime']);
    [a,b,c,d].forEach(x=>assert.equal(decode(record(x)).slots[0].ending,x.ending));endings+=4;
  }return endings+' 种票面与结局组合全部可达，可验证读回';});
  await t('B03 三级提示边界',()=>{let g=exec(new Game(1),'look:panel','hint','hint','hint');assert.equal(totalHints(g),3);assert.throws(()=>exec(g,'hint'));g=exec(g,'look:cabinet','hint');assert.equal(totalHints(g),4);return '单题限三条，其他题独立计数';});
  await t('X03 伪造与坏档拒绝',()=>{const mutate=fn=>{const b=JSON.parse(record(new Game(0)));fn(b);return JSON.stringify(b);};
    const bad=['{','null',mutate(b=>b.schema=99),mutate(b=>b.slots[0].room='belfry'),mutate(b=>b.slots[0].wires[2]=4),mutate(b=>b.slots[0].flags=['cabinet']),mutate(b=>b.slots[0].hints=[-1,0,0,0,0]),mutate(b=>b.slots[0].ending='chime'),mutate(b=>b.slots[0].beats='01'),mutate(b=>b.slots[0].strips=[0]),mutate(b=>b.slots[0].gears=[1,0,0])];bad.forEach(x=>assert.throws(()=>decode(x),/校验/));return bad.length+' 种异常均被拒绝';});
  await t('N06 三槽隔离和轮换票面',async()=>{const p=new Memory();const s=new Session(p);await s.start(0);await s.action('look','drawer');await s.start(1);await s.start(2);assert.deepEqual(s.book.slots.map(g=>g.edition),[0,1,2]);await s.select(0);assert.equal(s.book.slots[0].focus,'drawer');assert.deepEqual(s.book.slots[1].flags,[]);return '三个版次独立，切回第一槽仍在抽屉';});
  await t('N07 跨进程恢复盘面草稿',()=>{const g=exec(new Game(1),'look:panel','rotate:4','hint');const f=path.join(tmp,'save.json');fs.writeFileSync(f,record(g));
    const child=spawnSync(process.execPath,['--input-type=module','-e',"import fs from 'node:fs';const {decode}=await import(process.argv[1]);const a=decode(fs.readFileSync(process.argv[2],'utf8')).slots[0];console.log([a.focus,a.wires[4],a.hints[0]].join('/'));",pathToFileURL(path.join(tmp,'Store.mjs')).href,f],{encoding:'utf8'});assert.equal(child.status,0);assert.equal(child.stdout.trim(),'panel/1/1');return child.stdout.trim();});
  await t('X04 写失败与重试',async()=>{const p=new Memory();const s=new Session(p);await s.start(0);p.fail=true;await assert.rejects(s.action('look','drawer'));assert.equal(s.book.slots[0].focus,'');p.fail=false;await s.action('look','drawer');assert.equal(s.book.slots[0].focus,'drawer');return '失败保留原现场，重试后才收下道具';});
  await t('B04 并发点击只提交一次',async()=>{const p=new Memory();const s=new Session(p);await s.start(0);let release;p.write=x=>new Promise(ok=>{release=()=>{p.raw=x;ok();};});const first=s.action('look','panel');await assert.rejects(s.action('look','drawer'),/正在存档/);release();await first;assert.equal(s.book.slots[0].focus,'panel');return '第二个并发写入被拒绝';});
  await t('N08 收藏跨槽去重',async()=>{const p=new Memory();const s=new Session(p);await s.start(0);const g=exec(machine(new Game(0)),'travel:belfry','look:exit');p.raw=record(g);await s.open();await s.action('finish','stairs');await s.start(0);assert.deepEqual(s.book.earned,['stairs']);const b=JSON.parse(p.raw);b.slots[1]=g;b.selected=1;p.raw=JSON.stringify(b);await s.open();await s.action('finish','stairs');assert.deepEqual(s.book.earned,['stairs']);return '重开保留结局，重复通关不增加收藏数';});
  await t('U01 四幅原画的物件定位', () => {
    const rooms = {
      foyer: [['drawer',15,76],['plaque',12,29],['cabinet',69,43],['panel',92,22]],
      works: [['bench',18,76],['gears',64,38],['stairs',97,67]],
      archive: [['ledger',18,65],['sort',55,28],['letter',88,71]],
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
    return '两种画面宽度下 13 个物件均命中正确轮廓';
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
    assert.equal(sceneHit(room, 225, 160, 500, 300, 10), undefined);
    assert.equal(sceneHit(room, -1, 2, 500, 300, 10), undefined);
    assert.equal(sceneHit(room, 0, 0, 0, 0, 10), undefined);
    return '鼠标 5 vp、触摸 10 vp，背景空白与画布外均不触发';
  });
  console.log('TOTAL '+total+' / '+total+' PASS');
}
main().catch(e=>{console.error(e);process.exitCode=1;}).finally(()=>fs.rmSync(tmp,{recursive:true,force:true}));
