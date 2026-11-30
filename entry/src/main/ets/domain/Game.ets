import { MAIN_LOCKS, PUZZLES, ROOM_IDS, STRIPS, beatText, editions, endingBy, items, roomName, spotBy } from './Catalog';

import { DIRECTIONS, instruments, tones } from './Instruments';

export class Game {
  edition: number;
  room: string='foyer'; focus: string=''; first: string=''; ending: string='';
  flags: string[]=[]; wires: number[]=[0,0,1,2,0,1,3,0,2]; gears: number[]=[0,0,0];
  digits: string=''; strips: number[]=[]; beats: string=''; hints: number[]=PUZZLES.map(() => 0); errors: number=0;
  weights: number[]=[]; stars: number[]=[]; notes: number[]=[]; minute: number=-1;
  legacyReceipt: boolean=false;
  storyArchive: boolean=false;
  constructor(edition: number=-1){this.edition=edition;}
  has(flag: string): boolean {return this.flags.indexOf(flag)>=0;}
  grant(flag: string): void {if(!this.has(flag)){this.flags.push(flag);}}
  copy(): Game {
    const g=new Game(this.edition);g.room=this.room;g.focus=this.focus;g.first=this.first;g.ending=this.ending;
    g.flags=this.flags.slice();g.wires=this.wires.slice();g.gears=this.gears.slice();g.digits=this.digits;
    g.strips=this.strips.slice();g.beats=this.beats;g.hints=this.hints.slice();g.errors=this.errors;
    g.weights=this.weights.slice();g.stars=this.stars.slice();g.notes=this.notes.slice();g.minute=this.minute;g.legacyReceipt=this.legacyReceipt;g.storyArchive=this.storyArchive;return g;
  }
}
export class Move {
  game: Game; message: string;
  constructor(game: Game,message: string=''){this.game=game;this.message=message;}
}
export function permitted(ok: boolean,reason: string): void {if(!ok){throw new Error(reason);}}
export function isIndex(n: number,size: number): boolean {return Number.isInteger(n)&&n>=0&&n<size;}
export function openRoom(g: Game,room: string): boolean {
  switch(room){
    case 'foyer': return true;
    case 'works': return g.has('power');
    case 'archive': return g.has('cabinet');
    case 'well': return g.has('aligned');
    case 'observatory': return g.has('sorted');
    case 'resonance': return g.has('lowRoll') && g.has('highRoll');
    case 'regulator': return g.has('stamp');
    case 'belfry': return g.has('reconstructed') || (g.storyArchive && !!g.ending && (g.has('synced') || g.legacyReceipt));
    default: return false;
  }
}
export function roomGate(room: string): string {
  const gates: string[]=['从这里开始','接通门厅线路盘','解开门厅玻璃展柜','校准机芯室的传动盘','整理档案室的纸带',
    '从配重井和星图室各取一份谱带','完成六音共鸣并取出打孔卡','校准中枢，在检修门背核实停钟原因'];
  return gates[ROOM_IDS.indexOf(room)] || '';
}
export function mainCount(g: Game): number {return MAIN_LOCKS.filter((flag: string)=>g.has(flag)).length;}
export function nextTask(g: Game): string {
  if(g.has('reconstructed')){return '你已查明钟声的去向。去钟面层决定如何交接。';}
  if(g.has('synced')){return '点中枢右侧检修门，取出当夜存根，核对停钟的原因。';}
  if(g.has('stamp')){return '校时中枢已开放。三份齿轮余数都记在手记里。';}
  if(g.has('tuned')){return '共鸣已经停止。去打孔机取走最后一份读数。';}
  if(g.has('lowRoll')&&g.has('highRoll')){return '两卷谱带已经齐全，去共鸣室读谱并试奏。';}
  if(g.has('balanced')&&!g.has('lowRoll')){return '秤梁已稳，看看配重井右侧的谱匣。';}
  if(g.has('charted')&&!g.has('highRoll')){return '星环已对准，桌上的星谱卷松开了。';}
  if(g.has('aligned')&&!g.has('lowRoll')){return '配重井的门闩松开了，带上工作台的零偏记录。';}
  if(g.has('sorted')&&!g.has('highRoll')){return '档案柜后通往星图室。把值班簿的修正数记好。';}
  if(g.has('lowRoll')){return '你带回了井谱。沿门厅展柜后的路去找另一卷谱。';}
  if(g.has('highRoll')){return '你带回了星谱。门厅右墙上的线路通往另一条检修道。';}
  if(g.has('power')||g.has('cabinet')){return '中央拱门通往已经开启的检修道。两条支线都可以折返。';}
  return '墙上的线路与玻璃展柜各通往一处检修道。先开哪扇门，由你决定。';
}
export function paths(g: Game): string[] {return ROOM_IDS.filter((r: string)=>openRoom(g,r));}
export function stock(g: Game): string[]{return items.filter((x)=>g.has(x.source)).map((x)=>x.id);}
export function solved(g: Game,focus: string): boolean {
  const ix=PUZZLES.indexOf(focus);return ix>=0 && (focus==='bell' ? g.ending==='chime' : g.has(['power','cabinet','aligned','sorted','','balanced','charted','tuned','synced'][ix]));
}
const BASE: number[]=[3,5,3,3,5,3,3,5,3];
const BITS: number[]=[1,2,4,8]; const DX: number[]=[0,1,0,-1]; const DY: number[]=[-1,0,1,0];
export function maskAt(wires: number[],i: number): number {
  const r=wires[i];return ((BASE[i]<<r)|(BASE[i]>>(4-r)))&15;
}
export function litCells(wires: number[]): number[] {
  if((maskAt(wires,3)&8)===0){return [];}
  const reached: number[]=[3];
  for(let p=0;p<reached.length;p++){
    const i=reached[p];const mask=maskAt(wires,i);
    for(let d=0;d<4;d++){
      const x=i%3+DX[d];const y=Math.floor(i/3)+DY[d];
      if(x<0||x>2||y<0||y>2||(mask&BITS[d])===0){continue;}
      const j=y*3+x;
      if((maskAt(wires,j)&BITS[(d+2)%4])!==0 && reached.indexOf(j)<0){reached.push(j);}
    }
  }
  return reached;
}
export function connected(w: number[]): boolean {return litCells(w).indexOf(5)>=0&&(maskAt(w,5)&2)!==0;}
export function totalHints(g: Game): number {return g.hints.reduce((s: number,n: number)=>s+n,0);}
export function endLock(g: Game,id: string): string {
  if(!openRoom(g,'belfry')){return '先在校时中枢查明停钟原因';}
  if(id==='stairs'){return g.has('aligned')?'':'先校准机芯室的传动盘';}
  if(id==='sealed'){return !g.has('letter')?'先到档案室取信':g.has('opened')?'信封已经拆开':'';}
  if(id==='named'){return g.has('opened')?'':'先到档案室阅读来信';}
  if(id==='chime'){return !g.has('master')?'要先在背包组装报时轮':g.beats!==editions[g.edition].beat?'节拍与两份记录不符':'';}
  return '未知出口';
}
export function hintText(g: Game,id: string,level: number): string {
  const e=editions[g.edition];const kit=instruments[g.edition];const lists: string[][]=[
    ['光从左边中格进入，目标是右边中格。','相邻的两个开口必须面对面，亮色表示已接入。','一种走法是从入口向下，沿底行走到右端再向上、向右出盘。'],
    ['展签和抽屉里各有一件物品。','在背包把透明描片盖到方格底纸上，然后按顺序查展签。','这张票的顺序是 '+e.ribbon()+'，密码为 '+e.code()+'。'],
    ['工作台的图纸上记着三个目标值。','先调左盘，再调中盘，最后只调右盘。','目标依次是 '+e.gears.join(' / ')+'。每盘超过 3 回到 0。'],
    ['值班簿记下了三次操作的时刻。','先去左侧阅读桌，把三张纸带从早到晚放回去。','顺序为 '+e.timeline.map((i: number)=>STRIPS[i]).join(' → ')+'。'],
    ['两个房间各藏着半段钟声记录。','值班簿是前两拍，工作台图纸是后两拍。','完整节拍为 '+beatText(e.beat)+'。'],
    ['铭牌给总重和毛读数，工作台留有零偏。','先用总重排除一个砝码，再按臂长 1、2、3 相乘求和。','内、中、外依次挂 '+kit.weights.join('、')+' 格。'],
    ['展开手记，对照星图、叠片顺序和三项修正。','从外环开始，以北为 0，每一格是 45°。负数逆时针。','外、中、内依次为 '+kit.bearings(g.edition).map((n: number)=>DIRECTIONS[n]).join('、')+'。'],
    ['先把井谱、星谱抄到手记，再读共鸣室的总谱。','星谱从右往左读。两声部每次各取一音。','按 '+tones(kit.melody(g.first))+' 试奏。'],
    ['三齿、四齿、五齿轮的余数在两卷谱和打孔卡上。','先找符合五齿轮的分钟，每次加 5，再核对另外两个余数。','把分针拨到 '+kit.answerMinute()+' 分。']
  ];const i=PUZZLES.indexOf(id);return i<0||level<1?'':lists[i][Math.min(level,3)-1];
}
function objectAt(g: Game,id: string): void {permitted(g.focus===id,'请先检查对应的现场物件');}
function numberArg(v: string,size: number): number {
  permitted(/^[0-9]$/.test(v)&&isIndex(Number(v),size),'选择超出范围');return Number(v);
}
function failure(g: Game,s: string): Move {g.errors=Math.min(9999,g.errors+1);return new Move(g,s);}
function markRoute(g: Game,id: string): void {g.grant(id);if(!g.first){g.first=id;}}
export function move(old: Game,op: string,v: string=''): Move {
  permitted(old.edition>=0&&!old.ending,'本轮已结束或尚未开始');const g=old.copy();const e=editions[g.edition];
  switch(op){
    case 'travel':
      permitted(openRoom(g,v),roomGate(v)||'此房间尚未解锁');g.room=v;g.focus='';return new Move(g,'已到'+roomName(v));
    case 'look':
      spotBy(g.room,v);g.focus=v;
      if(['drawer','plaque','bench','ledger','plate','atlas','score','legend'].indexOf(v)>=0){g.grant(v);}
      if(v==='letter'&&g.has('sorted')){g.grant('letter');}
      if(v==='lowRoll'&&g.has('balanced')){g.grant(v);}
      if(v==='highRoll'&&g.has('charted')){g.grant(v);}
      if(v==='stamp'&&g.has('tuned')){g.grant(v);}
      return new Move(g);
    case 'back': g.focus='';return new Move(g);
    case 'testimony': {
      objectAt(g,'score');
      permitted(g.room==='resonance' && g.has('score'),'先在共鸣室拼好两半工单');
      permitted(v==='signed'||v==='private','请选择口述记录方式');
      permitted(!g.has('witnessSigned')&&!g.has('witnessPrivate'),'已经和许禾约定了记录方式');
      g.grant(v==='signed'?'witnessSigned':'witnessPrivate');
      return new Move(g,'口述已依约记入本轮调查。');
    }
    case 'infer': {
      objectAt(g,'hatch');
      permitted(g.room==='regulator' && g.has('synced'),'先校准三轮，取出门背的旧存根');
      permitted(!g.has('reconstructed'),'停钟原因已核实');
      if(v==='warning'){
        g.grant('reconstructed');return new Move(g,'许禾轻声说：“原来钟一直在干它该干的事。”');
      }
      permitted(v==='break'||v==='loss','未知的推断');
      const tag=v==='break'?'theoryBreak':'theoryLoss';
      const reason=v==='break'?'轴上是两道整齐的扳手印。断轴不会留下这样的对称压痕。':'工单上有完整配件的签收戳。缺少的钟锤被接去了别处。';
      if(g.has(tag)){return new Move(g,reason);}
      g.grant(tag);return failure(g,reason);
    }
    case 'mix': {
      const pair=v.split('+');const have=stock(g);permitted(pair.length===2&&pair[0]!==pair[1]&&pair.every((p: string)=>have.indexOf(p)>=0),'请选择两件已取得的不同道具');
      const key=pair.sort().join('+');const tag=key==='film+paper'?'overlay':key==='axle+disc'?'master':'';
      permitted(tag!=='','这两件物品的接口不吻合');permitted(!g.has(tag),'已经组装过这件道具');g.grant(tag);
      return new Move(g,tag==='overlay'?'叠片显出 '+e.ribbon():'铜轴嵌入音片，得到报时轮');
    }
    case 'rotate': {objectAt(g,'panel');permitted(!g.has('power'),'线路已经接通');const i=numberArg(v,9);g.wires[i]=(g.wires[i]+1)%4;return new Move(g);}
    case 'power':
      objectAt(g,'panel');permitted(!g.has('power'),'线路已经接通');if(!connected(g.wires)){return failure(g,'光没有到达右侧出口，再看看亮起的格子。');}
      markRoute(g,'power');return new Move(g,'机芯室已解锁');
    case 'digit':
      objectAt(g,'cabinet');permitted(!g.has('cabinet')&&g.digits.length<3,'数字格已满或展柜已开');numberArg(v,10);g.digits+=v;return new Move(g);
    case 'unlock':
      objectAt(g,'cabinet');permitted(!g.has('cabinet')&&g.has('overlay')&&g.digits.length===3,'先组合叠片，再输入三位数字');
      if(g.digits!==e.code()){g.digits='';return failure(g,'展柜没有打开，已清空数字。');}markRoute(g,'cabinet');return new Move(g,'展柜移开，档案室已解锁');
    case 'gear': {objectAt(g,'gears');permitted(!g.has('aligned'),'刻度已校准');const i=numberArg(v,3);g.gears[i]=(g.gears[i]+1)%4;if(i<2){g.gears[i+1]=(g.gears[i+1]+1)%4;}return new Move(g);}
    case 'align':
      objectAt(g,'gears');permitted(!g.has('aligned')&&g.has('bench'),'先读工作台图纸，或检查校准状态');
      if(g.gears.join('')!==e.gears.join('')){return failure(g,'三个窗口还没有同时对齐。');}g.grant('aligned');return new Move(g,'取出铜轴，通往配重井的铁梯已开放');
    case 'strip': {objectAt(g,'sort');const i=numberArg(v,3);permitted(!g.has('sorted')&&g.strips.indexOf(i)<0,'这张纸带已经入槽');g.strips.push(i);return new Move(g);}
    case 'sort':
      objectAt(g,'sort');permitted(!g.has('sorted')&&g.has('ledger')&&g.strips.length===3,'先读值班簿，再放入三张纸带');
      if(g.strips.join('')!==e.timeline.join('')){g.strips=[];return failure(g,'时序不对，三张纸带已弹回。');}g.grant('sorted');return new Move(g,'取得打孔音片，星图室和信封已开放');
    case 'unseal':objectAt(g,'letter');permitted(g.has('letter')&&!g.has('opened'),'需要一封尚未拆开的来信');g.grant('opened');return new Move(g,'信上写着钟匠的名字：周棠。');
    case 'beat':objectAt(g,'bell');permitted(g.has('master')&&g.beats.length<4,'先组装报时轮，且最多输入四拍');numberArg(v,2);g.beats+=v;return new Move(g);
    case 'weight': {
      objectAt(g,'beam');const n=numberArg(v,5);
      permitted(!g.has('balanced') && n>=1 && g.weights.length<3 && g.weights.indexOf(n)<0,'只能挂一次，每处一块砝码');
      g.weights.push(n);return new Move(g);
    }
    case 'weigh':
      objectAt(g,'beam');permitted(!g.has('balanced')&&g.has('plate')&&g.has('bench')&&g.weights.length===3,'需要铭牌、零偏和三块砝码');
      if(!instruments[g.edition].balanceCorrect(g.weights)){return failure(g,'秤梁偏斜。按总重和扣去零偏的力矩复核，可逐格撤回。');}
      g.grant('balanced');return new Move(g,'秤梁平衡，右侧谱匣开启');
    case 'star':
      objectAt(g,'astrolabe');permitted(!g.has('charted')&&g.stars.length<3,'三环都已定位');g.stars.push(numberArg(v,8));return new Move(g);
    case 'sight':
      objectAt(g,'astrolabe');permitted(!g.has('charted')&&g.has('atlas')&&g.has('overlay')&&g.has('ledger')&&g.stars.length===3,'先抄星图，取得叠片与值班簿，再定三环');
      if(g.stars.join()!==instruments[g.edition].bearings(g.edition).join()){return failure(g,'三道狭缝没有合光，检查每个环的符号和修正方向。');}
      g.grant('charted');return new Move(g,'星光穿过三环，桌上的谱卷松开了');
    case 'tone':
      objectAt(g,'organ');permitted(!g.has('tuned')&&g.notes.length<6,'六音已满');g.notes.push(numberArg(v,3));return new Move(g);
    case 'sound':
      objectAt(g,'organ');permitted(!g.has('tuned')&&g.has('score')&&g.notes.length===6,'先读总谱，再输入六音');
      if(g.notes.join()!==instruments[g.edition].melody(g.first).join()){return failure(g,'两声部没有合拍，可以撤回或清空重奏。');}
      g.grant('tuned');return new Move(g,'和弦响起，打孔机压下一张新卡');
    case 'minute': {
      objectAt(g,'dial');permitted(!g.has('synced')&&/^(0|[1-9][0-9]?)$/.test(v)&&isIndex(Number(v),60),'分针超出表盘');
      g.minute=Number(v);return new Move(g);
    }
    case 'syncTime':
      objectAt(g,'dial');permitted(!g.has('synced')&&g.has('legend')&&g.has('stamp')&&g.minute>=0,'先读刻度图例，再选择分钟');
      if(!instruments[g.edition].timeCorrect(g.minute)){return failure(g,'至少一组齿轮没有归位。对照手记的三种余数再试。');}
      g.grant('synced');return new Move(g,'三组齿轮咬合，检修门背的夹层松开了');
    case 'clear':
      if(g.focus==='organ'&&!g.has('tuned')){g.notes=[];}
      else if(g.focus==='astrolabe'&&!g.has('charted')){g.stars=[];}
      else if(g.focus==='beam'&&!g.has('balanced')){g.weights=[];}
      else{throw new Error('当前机关无法清空');}return new Move(g);
    case 'undo':
      if(g.focus==='beam'&&!g.has('balanced')){g.weights.pop();return new Move(g);}
      if(g.focus==='astrolabe'&&!g.has('charted')){g.stars.pop();return new Move(g);}
      if(g.focus==='organ'&&!g.has('tuned')){g.notes.pop();return new Move(g);}
      if(g.focus==='cabinet'&&!g.has('cabinet')){g.digits=g.digits.slice(0,-1);}
      else if(g.focus==='sort'&&!g.has('sorted')){g.strips.pop();}
      else if(g.focus==='bell'){g.beats=g.beats.slice(0,-1);}else{throw new Error('此处没有可撤回的输入');}return new Move(g);
    case 'hint':{const i=PUZZLES.indexOf(g.focus);permitted(i>=0&&!solved(g,g.focus)&&g.hints[i]<3,'此处没有下一条提示');g.hints[i]++;return new Move(g,hintText(g,g.focus,g.hints[i]));}
    case 'finish': {
      endingBy(v);objectAt(g,v==='stairs'?'exit':v==='chime'?'bell':'mail');
      if(v==='chime'&&g.has('master')&&g.beats.length===4&&g.beats!==e.beat){g.beats='';return failure(g,'钟锤停住了，重新输入四拍。');}
      const why=endLock(g,v);permitted(why==='',why);g.ending=v;return new Move(g,'已归档本次结局');
    }
    default:throw new Error('未知的操作');
  }
}
