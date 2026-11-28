export const ROOM_IDS: string[] = ['foyer','works','archive','belfry'];
export const ROOM_NAMES: string[] = ['钟楼门厅','机芯室','档案室','钟面层'];
export const SYMBOLS: string[] = ['日','月','星'];
export const STRIPS: string[] = ['试鸣','校针','封印'];
export const PUZZLES: string[] = ['panel','cabinet','gears','sort','bell'];
export const FLAGS: string[] = ['drawer','plaque','overlay','power','cabinet','bench','aligned','ledger','sorted','letter','opened','master'];
export const MILESTONES: string[] = ['找到透明描片','抄下展签，取得格纸','拼合解码叠片','机芯室的门亮起绿灯','展柜打开，发现档案室入口','抄下刻度与后半段节拍','校准传动盘，取出铜轴','读到值班簿和前半段节拍','整理纸带，取出音片','找到未拆的来信','拆信，辨认出钟匠署名','装成报时轮'];
export class Edition {
  label: string; digits: number[]; order: number[]; gears: number[]; timeline: number[]; beat: string;
  constructor(label: string,digits: number[],order: number[],gears: number[],timeline: number[],beat: string) {
    this.label=label;this.digits=digits;this.order=order;this.gears=gears;this.timeline=timeline;this.beat=beat;
  }
  code(): string {return this.order.map((i: number)=>this.digits[i].toString()).join('');}
  legend(): string {return SYMBOLS.map((s: string,i: number)=>s+' = '+this.digits[i]).join('　');}
  ribbon(): string {return this.order.map((i: number)=>SYMBOLS[i]).join(' → ');}
  logbook(): string {return this.timeline.map((i: number,k: number)=>['17:10','17:24','17:42'][k]+'　'+STRIPS[i]).join('　／　');}
}
export const editions: Edition[] = [
  new Edition('黄铜票',[4,7,2],[1,0,2],[2,1,3],[0,1,2],'0101'),
  new Edition('青瓷票',[3,8,5],[2,1,0],[1,3,2],[1,2,0],'1001'),
  new Edition('赤陶票',[6,1,9],[0,2,1],[3,2,1],[2,0,1],'0110')
];
export function beatText(code: string): string {
  return code.split('').map((c: string)=>c==='0'?'短':'长').join(' · ');
}
export class Spot {
  id: string; title: string; x: number; y: number;
  constructor(id: string,title: string,x: number,y: number){this.id=id;this.title=title;this.x=x;this.y=y;}
}
export const sites: Spot[][] = [
  [new Spot('drawer','木抽屉',14,66),new Spot('plaque','展签',20,25),new Spot('cabinet','玻璃展柜',55,45),new Spot('panel','线路盘',84,39)],
  [new Spot('bench','工作台',17,66),new Spot('gears','传动盘',57,43),new Spot('stairs','螺旋楼梯',84,32)],
  [new Spot('ledger','值班簿',17,64),new Spot('sort','纸带柜',53,40),new Spot('letter','信封',84,64)],
  [new Spot('exit','楼梯门',13,70),new Spot('bell','报时钟',50,35),new Spot('mail','信件台',82,67)]
];
export function roomName(room: string): string {return ROOM_NAMES[ROOM_IDS.indexOf(room)];}
export function spots(room: string): Spot[]{return sites[ROOM_IDS.indexOf(room)];}
export function spotBy(room: string,id: string): Spot {
  const s=spots(room).find((p: Spot)=>p.id===id);if(!s){throw new Error('这件物品不在当前房间');}return s;
}
export class Item {
  id: string; title: string; source: string; text: string;
  constructor(id: string,title: string,source: string,text: string){this.id=id;this.title=title;this.source=source;this.text=text;}
}
export const items: Item[]=[
  new Item('film','透明描片','drawer','三个镂空的位置刚好可以对齐一张方格纸。'),
  new Item('paper','方格底纸','plaque','四角有定位点，中间印着重叠的日、月和星。'),
  new Item('overlay','解码叠片','overlay','按透出的符号顺序，从展签读取三位数字。'),
  new Item('axle','铜轴','aligned','轴端有一圈细榫，可以托住薄片。'),
  new Item('disc','打孔音片','sorted','纸带柜的夹层里藏着这张铜片，中心缺一根轴。'),
  new Item('master','报时轮','master','装进钟面层的报时钟后，可以重新输入钟声节拍。'),
  new Item('letter','钟匠来信','letter','档案室留下的信。拆开之后，就无法按原封寄回。')
];
export class Ending {
  id: string; title: string; hint: string; story: string;
  constructor(id: string,title: string,hint: string,story: string){this.id=id;this.title=title;this.hint=hint;this.story=story;}
}
export const endings: Ending[]=[
  new Ending('stairs','楼梯见光','让机芯恢复运转。','铜轴的刻线合在一起，楼梯门缓缓打开。你从最短的路线走出钟楼，身后还有一封未必被人读到的旧信。'),
  new Ending('sealed','原封寄回','把没有拆开的来信送到钟面层。','你把信放进寄回箱，在收件栏只写了“家人”。展览留下空白的署名，信封上的蜡印依旧完整。'),
  new Ending('named','找回署名','在档案室读信，再决定公开作者。','灯下浮出钟匠的名字。你把署名交给展览登记台，修复记录终于有了可以追溯的作者。'),
  new Ending('chime','整点再响','把两个房间的零件和半段节拍合在一起。','报时轮贴合铜轴。两段断开的节拍第一次连成完整的四声。门外有人停下脚步，抬头望向重新走动的钟。')
];
export function endingBy(id: string): Ending {
  const x=endings.find((e: Ending)=>e.id===id);if(!x){throw new Error('未知结局');}return x;
}
export function milestone(id: string): string {return MILESTONES[FLAGS.indexOf(id)];}
