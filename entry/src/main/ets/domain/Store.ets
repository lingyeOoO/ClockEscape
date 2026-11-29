import { FLAGS, PUZZLES, ROOM_IDS, editions, endings, spots } from './Catalog';
import { Game, Move, connected, endLock, isIndex, move, openRoom, permitted } from './Game';

export interface TextPort {read(): Promise<string>;write(value: string): Promise<void>;}
export class Book {
  schema: number=1; selected: number=0; serial: number=0;
  slots: Game[]=[new Game(),new Game(),new Game()]; earned: string[]=[];
  copy(): Book {const n=new Book();n.selected=this.selected;n.serial=this.serial;n.slots=this.slots.slice();n.earned=this.earned.slice();return n;}
}
function distinct(values: string[]): boolean {return values.every((s: string,i: number)=>values.indexOf(s)===i);}
function nums(v: number[],length: number,max: number): boolean {
  return Array.isArray(v)&&v.length===length&&v.every((n: number)=>isIndex(n,max));
}
function checked(source: Game): Game {
  permitted(!!source&&Number.isInteger(source.edition)&&source.edition>=-1&&source.edition<editions.length,'票号异常');
  const g=new Game(source.edition);
  permitted(ROOM_IDS.indexOf(source.room)>=0&&typeof source.focus==='string'&&typeof source.first==='string'&&typeof source.ending==='string','房间异常');
  permitted(Array.isArray(source.flags)&&distinct(source.flags)&&source.flags.every((f: string)=>FLAGS.indexOf(f)>=0),'进度标记异常');
  permitted(nums(source.wires,9,4)&&nums(source.gears,3,4)&&nums(source.hints,PUZZLES.length,4)&&isIndex(source.errors,10000),'数值异常');
  permitted(typeof source.digits==='string'&&/^[0-9]{0,3}$/.test(source.digits)&&typeof source.beats==='string'&&/^[01]{0,4}$/.test(source.beats),'输入异常');
  permitted(Array.isArray(source.strips)&&source.strips.length<=3&&source.strips.every((n: number,i: number)=>isIndex(n,3)&&source.strips.indexOf(n)===i),'纸带异常');
  g.room=source.room;g.focus=source.focus;g.first=source.first;g.ending=source.ending;g.flags=source.flags.slice();
  g.wires=source.wires.slice();g.gears=source.gears.slice();g.hints=source.hints.slice();g.errors=source.errors;
  g.digits=source.digits;g.beats=source.beats;g.strips=source.strips.slice();
  if(g.edition===-1){
    const untouched=new Game();permitted(JSON.stringify(g)===JSON.stringify(untouched),'空槽含有记录');return g;
  }
  const e=editions[g.edition];
  permitted(openRoom(g,g.room)&&(!g.focus||spots(g.room).some((s)=>s.id===g.focus)),'房间尚未开放');
  const routes=g.flags.filter((f: string)=>f==='power'||f==='cabinet');
  permitted(g.first===(routes[0]||''),'首条路线不一致');
  permitted(!g.has('overlay')||(g.has('drawer')&&g.has('plaque')),'叠片缺材料');
  permitted(!g.has('power')||connected(g.wires),'线路未连通');
  permitted(!g.has('cabinet')||(g.has('overlay')&&g.digits===e.code()),'展柜证据缺失');
  permitted(!g.has('bench')||g.has('power'),'工作台不可达');
  permitted(!g.has('ledger')||g.has('cabinet'),'值班簿不可达');
  permitted(!g.has('aligned')||(g.has('bench')&&g.gears.join('')===e.gears.join('')),'刻度不符');
  permitted(!g.has('sorted')||(g.has('ledger')&&g.strips.join('')===e.timeline.join('')),'纸带不符');
  permitted(!g.has('letter')||g.has('sorted'),'来信来源异常');permitted(!g.has('opened')||g.has('letter'),'缺少来信');
  permitted(!g.has('master')||(g.has('aligned')&&g.has('sorted')),'报时轮缺零件');
  permitted(!g.beats||g.has('master'),'节拍缺少报时轮');
  permitted(!g.strips.length||g.has('cabinet'),'纸带柜不可达');
  permitted(g.gears.every((n: number)=>n===0)||g.has('power'),'传动盘不可达');
  const exit=g.ending==='stairs'?'exit':g.ending==='chime'?'bell':'mail';
  permitted(!g.ending||(g.room==='belfry'&&g.focus===exit&&endLock(g,g.ending)===''),'结局条件异常');
  return g;
}
export function decode(raw: string): Book {
  if(raw===''){return new Book();}
  try {
    const src=JSON.parse(raw) as Book;
    permitted(!!src&&src.schema===1&&isIndex(src.selected,3)&&Number.isSafeInteger(src.serial)&&src.serial>=0,'存档头异常');
    permitted(Array.isArray(src.slots)&&src.slots.length===3&&Array.isArray(src.earned)&&src.earned.length<=endings.length&&distinct(src.earned),'存档结构异常');
    permitted(src.earned.every((id: string)=>endings.some((e)=>e.id===id)),'未知的成就');
    const b=new Book();b.selected=src.selected;b.serial=src.serial;b.earned=src.earned.slice();b.slots=src.slots.map(checked);
    permitted(b.slots.every((g: Game)=>!g.ending||b.earned.indexOf(g.ending)>=0),'结局未归档');return b;
  }catch(_){throw new Error('存档校验未通过，请重读或确认重置。');}
}
export class Session {
  book: Book=new Book();private writing: boolean=false;private port: TextPort;
  constructor(port: TextPort){this.port=port;}
  async open(): Promise<void>{this.book=decode(await this.port.read());}
  async start(slot: number): Promise<void>{
    permitted(isIndex(slot,3),'存档位错误');const b=this.book.copy();b.slots[slot]=new Game(b.serial%editions.length);
    b.selected=slot;b.serial++;await this.save(b);
  }
  async select(slot: number): Promise<void>{
    permitted(isIndex(slot,3)&&this.book.slots[slot].edition>=0,'空存档');const b=this.book.copy();b.selected=slot;await this.save(b);
  }
  async action(op: string,v: string=''): Promise<string> {
    const b=this.book.copy();const result: Move=move(b.slots[b.selected],op,v);b.slots[b.selected]=result.game;
    if(result.game.ending&&b.earned.indexOf(result.game.ending)<0){b.earned.push(result.game.ending);}
    await this.save(b);return result.message;
  }
  async reset(): Promise<void>{await this.save(new Book());}
  private async save(b: Book): Promise<void>{
    permitted(!this.writing,'正在存档');this.writing=true;
    try{await this.port.write(JSON.stringify(b));this.book=b;}finally{this.writing=false;}
  }
}
