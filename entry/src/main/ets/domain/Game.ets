import { FLAGS, PUZZLES, ROOM_IDS, STRIPS, beatText, editions, endingBy, items, roomName, spotBy } from './Catalog';

export class Game {
  edition: number;
  room: string='foyer'; focus: string=''; first: string=''; ending: string='';
  flags: string[]=[]; wires: number[]=[0,0,1,2,0,1,3,0,2]; gears: number[]=[0,0,0];
  digits: string=''; strips: number[]=[]; beats: string=''; hints: number[]=[0,0,0,0,0]; errors: number=0;
  constructor(edition: number=-1){this.edition=edition;}
  has(flag: string): boolean {return this.flags.indexOf(flag)>=0;}
  grant(flag: string): void {if(!this.has(flag)){this.flags.push(flag);}}
  copy(): Game {
    const g=new Game(this.edition);g.room=this.room;g.focus=this.focus;g.first=this.first;g.ending=this.ending;
    g.flags=this.flags.slice();g.wires=this.wires.slice();g.gears=this.gears.slice();g.digits=this.digits;
    g.strips=this.strips.slice();g.beats=this.beats;g.hints=this.hints.slice();g.errors=this.errors;return g;
  }
}
export class Move {
  game: Game; message: string;
  constructor(game: Game,message: string=''){this.game=game;this.message=message;}
}
export function permitted(ok: boolean,reason: string): void {if(!ok){throw new Error(reason);}}
export function isIndex(n: number,size: number): boolean {return Number.isInteger(n)&&n>=0&&n<size;}
export function openRoom(g: Game,room: string): boolean {
  if(room==='foyer'){return true;} if(room==='works'){return g.has('power');}
  if(room==='archive'){return g.has('cabinet');}return room==='belfry'&&(g.has('aligned')||g.has('sorted'));
}
export function paths(g: Game): string[] {return ROOM_IDS.filter((r: string)=>openRoom(g,r));}
export function stock(g: Game): string[]{return items.filter((x)=>g.has(x.source)).map((x)=>x.id);}
export function solved(g: Game,focus: string): boolean {
  const ix=PUZZLES.indexOf(focus);return ix>=0 && (ix===4 ? g.ending==='chime' : g.has(['power','cabinet','aligned','sorted'][ix]));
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
  if(id==='stairs'){return g.has('aligned')?'':'先校准机芯室的传动盘';}
  if(id==='sealed'){return !g.has('letter')?'先到档案室取信':g.has('opened')?'信封已经拆开':'';}
  if(id==='named'){return g.has('opened')?'':'先到档案室阅读来信';}
  if(id==='chime'){return !g.has('master')?'要先在背包组装报时轮':g.beats!==editions[g.edition].beat?'节拍与两份记录不符':'';}
  return '未知出口';
}
export function hintText(g: Game,id: string,level: number): string {
  const e=editions[g.edition];const lists: string[][]=[
    ['光从左边中格进入，目标是右边中格。','相邻的两个开口必须面对面，亮色表示已接入。','一种走法是从入口向下，沿底行走到右端再向上、向右出盘。'],
    ['展签和抽屉里各有一件物品。','在背包把透明描片盖到方格底纸上，然后按顺序查展签。','这张票的顺序是 '+e.ribbon()+'，密码为 '+e.code()+'。'],
    ['工作台的图纸上记着三个目标值。','先调左盘，再调中盘，最后只调右盘。','目标依次是 '+e.gears.join(' / ')+'。每盘超过 3 回到 0。'],
    ['值班簿记下了三次操作的时刻。','先去左侧阅读桌，把三张纸带从早到晚放回去。','顺序为 '+e.timeline.map((i: number)=>STRIPS[i]).join(' → ')+'。'],
    ['两个房间各藏着半段钟声记录。','值班簿是前两拍，工作台图纸是后两拍。','完整节拍为 '+beatText(e.beat)+'。']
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
      permitted(openRoom(g,v),'此房间尚未解锁');g.room=v;g.focus='';return new Move(g,'已到'+roomName(v));
    case 'look':
      spotBy(g.room,v);g.focus=v;
      if(['drawer','plaque','bench','ledger'].indexOf(v)>=0){g.grant(v);}
      if(v==='letter'&&g.has('sorted')){g.grant('letter');}
      return new Move(g);
    case 'back': g.focus='';return new Move(g);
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
      if(g.gears.join('')!==e.gears.join('')){return failure(g,'三个窗口还没有同时对齐。');}g.grant('aligned');return new Move(g,'取出铜轴，通往钟面层的楼梯已开放');
    case 'strip': {objectAt(g,'sort');const i=numberArg(v,3);permitted(!g.has('sorted')&&g.strips.indexOf(i)<0,'这张纸带已经入槽');g.strips.push(i);return new Move(g);}
    case 'sort':
      objectAt(g,'sort');permitted(!g.has('sorted')&&g.has('ledger')&&g.strips.length===3,'先读值班簿，再放入三张纸带');
      if(g.strips.join('')!==e.timeline.join('')){g.strips=[];return failure(g,'时序不对，三张纸带已弹回。');}g.grant('sorted');return new Move(g,'取得打孔音片，钟面层和信封已开放');
    case 'unseal':objectAt(g,'letter');permitted(g.has('letter')&&!g.has('opened'),'需要一封尚未拆开的来信');g.grant('opened');return new Move(g,'信上写着钟匠的名字：周棠。');
    case 'beat':objectAt(g,'bell');permitted(g.has('master')&&g.beats.length<4,'先组装报时轮，且最多输入四拍');numberArg(v,2);g.beats+=v;return new Move(g);
    case 'undo':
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
