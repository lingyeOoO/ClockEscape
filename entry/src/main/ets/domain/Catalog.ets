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
  readonly id: string;
  readonly title: string;
  // Alternating x and y values, in percentages of the full room illustration.
  readonly outline: number[];
  left: number = 100;
  right: number = 0;
  top: number = 100;
  bottom: number = 0;

  constructor(id: string, title: string, outline: number[]) {
    this.id = id;
    this.title = title;
    this.outline = outline;
    for (let i = 0; i < outline.length; i += 2) {
      this.left = Math.min(this.left, outline[i]);
      this.right = Math.max(this.right, outline[i]);
      this.top = Math.min(this.top, outline[i + 1]);
      this.bottom = Math.max(this.bottom, outline[i + 1]);
    }
  }
}
export const sites: Spot[][] = [
  [
    new Spot('drawer', '木抽屉', [1,59, 26.8,57.5, 27,85.5, 4.8,94.5, 1,92.5]),
    new Spot('plaque', '展签', [3.4,2.6, 21.8,12.2, 21.8,49.6, 3.3,50.1]),
    new Spot('cabinet', '玻璃展柜', [57.8,15.7, 61.1,14.1, 64.4,10.5, 69.8,8.9, 74.5,10, 78.2,14, 81.8,14.4, 81.6,77.4, 59.1,78.3, 57.8,74.3]),
    new Spot('panel', '线路盘', [85.2,13.4, 99.2,7.6, 99.2,34.3, 85.4,36.9])
  ],
  [
    new Spot('bench', '工作台', [1,72.9, 23.6,62.1, 36.6,64.7, 44.8,68.1, 43,73.1, 42.4,98.7, 36,98.7, 36.1,79.5, 13.8,90.3, 13.6,99, 4,99, 4.4,88.5, 1,86.2]),
    new Spot('gears', '传动盘', [51.5,28, 55,22.5, 60.1,18, 65,17.6, 70.5,19.6, 75,24.8, 77.6,32.6, 78,40.4, 76.2,48.3, 72.6,54.7, 67.2,59.1, 59.2,59, 54.2,55, 50.5,48.3, 49,40, 49.2,33.2]),
    new Spot('stairs', '螺旋楼梯', [90.1,24.9, 94.1,20, 95.9,34.8, 99.3,53.3, 99.4,77.6, 90.4,79, 90.4,69.1, 94.6,57.1, 92.3,42.3, 90.2,34.9])
  ],
  [
    new Spot('ledger', '值班簿', [2.5,59.5, 8.8,57.1, 15.9,55.6, 19.3,56.7, 23.7,55.9, 29.5,67.7, 20.7,70.6, 11.2,74.4]),
    new Spot('sort', '纸带柜', [34.5,1.2, 80.7,1.2, 80.8,61.9, 33.9,62.1]),
    new Spot('letter', '信封', [79.5,72.2, 84.1,66.6, 95.1,68.7, 91.8,75.4])
  ],
  [
    new Spot('exit', '楼梯门', [1.5,67.4, 8.4,69, 13.6,74.5, 24.3,73, 26,75.1, 25.8,94.4, 1.6,94.7]),
    new Spot('bell', '报时钟', [49.5,11.7, 54.2,11.7, 55.8,15.6, 58.9,17.4, 60.3,21.3, 60.8,30.6, 62.1,36.8, 65.7,44.5, 66.6,48.3, 61.7,51.4, 53.4,52, 53.5,55, 54.2,56.7, 53.3,58.6, 51.7,58.6, 50.8,56.8, 51.6,54.9, 51.4,52, 44.3,51, 38.8,48.4, 39.4,45.3, 42.6,37.2, 43.7,30.5, 44.7,21, 46,17.6, 49.4,15.9]),
    new Spot('mail', '信件台', [74.6,63.5, 82.6,62.1, 83,56.5, 88.8,54.7, 90.6,56.7, 90.6,62.2, 93.2,62.2, 93.5,51.7, 95.6,46.2, 97.8,49.8, 98.6,52, 98.7,63.4, 99.5,63.8, 99.4,69.4, 93.8,70.5, 92.7,96.5, 91.4,96.4, 91.5,70.9, 79.3,68.3, 78.7,87.5, 77.2,87.3, 77,68, 74.6,66.6])
  ]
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
