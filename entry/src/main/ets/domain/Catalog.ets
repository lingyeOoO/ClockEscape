export const ROOM_IDS: string[] = ['foyer','works','archive','well','observatory','resonance','regulator','belfry'];
export const ROOM_NAMES: string[] = ['钟楼门厅','机芯室','档案室','配重井','星图室','共鸣室','校时中枢','钟面层'];
export const SYMBOLS: string[] = ['日','月','星'];
export const STRIPS: string[] = ['试鸣','校针','封印'];
export const PUZZLES: string[] = ['panel','cabinet','gears','sort','bell','beam','astrolabe','organ','dial'];
export const MAIN_LOCKS: string[] = ['power','cabinet','aligned','sorted','balanced','charted','tuned','synced'];
export const FLAGS: string[] = ['drawer','plaque','overlay','power','cabinet','bench','aligned','ledger','sorted','letter','opened','master',
  'plate','balanced','lowRoll','atlas','charted','highRoll','score','tuned','stamp','legend','synced',
  'witnessSigned','witnessPrivate','theoryBreak','theoryLoss','reconstructed'];
export const MILESTONES: string[] = ['找到透明描片','抄下展签，取得格纸','拼合解码叠片','机芯室的门亮起绿灯','展柜打开，发现档案室入口','抄下刻度与后半段节拍','校准传动盘，取出铜轴','读到值班簿和前半段节拍','整理纸带，取出音片','找到未拆的来信','拆信，辨认出钟匠署名','装成报时轮',
  '抄下配重铭牌的两个读数','三臂秤托住闸门','取得井谱与三齿轮读数','记录日、月、星的方位','三重星环对准方位','取得星谱与四齿轮读数','读懂双声部演奏次序','六音引发共鸣','取到五齿轮打孔卡','读懂三组轮的归零规则','校准检具，露出原始调拨存根',
  '得到许禾的具名口述许可','约定匿名保留口述','用轴端扳手印排除断裂','用完整配件签收排除遗失','核实停钟是为了给下街示警'];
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
const WELL_SITES: Spot[]=[
  new Spot('plate','配重铭牌',[3.0,27.4, 21.5,30.8, 23.4,50.8, 3.1,50.8]),
  new Spot('beam','三臂配重秤',[27,59, 29,56, 30,45, 31,43.5, 51.2,41.5, 53.6,34.5, 55.8,40.6, 72.4,46, 73.3,47, 73,54, 75.9,59, 76.5,70.4, 74.1,73.3, 68.8,73.1, 66.7,69.7, 67.3,60.5, 70.8,55, 71.3,49, 56.6,49.4, 57.5,68, 60.5,73.8, 63.4,82.5, 47,84, 48.1,75.6, 50.8,67.1, 51.5,49.5, 46,48.7, 45.8,54.2, 49.8,59, 50.4,72.5, 46.2,75, 40.2,73.2, 39.5,60.3, 42.7,55, 44.3,48.1, 32.2,47.7, 32.1,54.2, 35,59.8, 35.6,75.1, 33.3,77.3, 27.1,76.1]),
  new Spot('lowRoll','井谱匣',[80.0,43.7, 82.7,40.4, 95.4,38.6, 98.2,39.6, 99.1,48.8, 96,51.5, 81.4,52.5])
];
const SKY_SITES: Spot[]=[
  new Spot('atlas','星位图',[4.5,41, 5.8,33, 9,27.3, 14.9,23.5, 19.6,23.4, 25,28, 28.4,36.4, 29,47, 26.8,57, 22.7,63, 17.8,65.2, 12.4,63.3, 7.5,57.4, 5,49]),
  new Spot('astrolabe','三重星环',[32,37.4, 34.9,25, 39,19.4, 46.7,15, 49.6,7, 51.2,7.5, 52.3,14.8, 58.9,18.4, 62.7,24, 66.7,36.8, 66.7,40.3, 63.8,49.4, 59.1,57.6, 52.3,62, 54.3,66.1, 60.9,67.4, 60.4,70, 37.3,70, 37.3,66.5, 45.7,64, 47.8,61, 40.4,56.4, 35.8,50, 32.5,40.2]),
  new Spot('highRoll','星谱卷',[70,74.1, 76.5,62.0, 97.4,63.4, 99.6,64.8, 95.2,79.3, 92.3,80.5, 72.4,77.2])
];
const SOUND_SITES: Spot[]=[
  new Spot('score','双声部总谱',[1.8,40.1, 30.2,42.1, 37,69.2, 35.6,71.4, 6.2,72.6]),
  new Spot('organ','三声部音管',[38,4.3, 40.2,1.8, 45.2,1.8, 47,3.9, 47.1,65, 47.9,65, 47.8,16, 50,13.8, 54,13.6, 55.3,15.5, 55.5,65.3, 56.5,65, 56.6,26.6, 58,24.8, 61.7,24.5, 62.8,26, 62.7,68.7, 38.3,69.2]),
  new Spot('stamp','校时打孔机',[68.4,75.8, 70.3,70.1, 74.8,69.5, 74.7,50.2, 78.2,44.8, 81,44.2, 91.3,38.7, 94.5,34.6, 97.4,35.7, 97.3,39.5, 94.6,41.5, 83.3,46, 82,50, 87.6,50.5, 92.1,54.4, 92.9,69.7, 96,70.1, 97.7,75.3, 93,78.4, 68.5,76.4])
];
const CLOCK_SITES: Spot[]=[
  new Spot('legend','校时图例',[3.8,14, 22.1,18.7, 22.3,48.4, 3.6,47.1]),
  new Spot('dial','三轮校时盘',[30.4,28.7, 31.8,18.8, 35.8,10.9, 40.7,6.4, 46.5,3.5, 51.9,3.9, 58.5,7.1, 63.4,13.8, 66,22, 67.5,31.3, 66.2,42, 61.8,50.3, 55.1,55.5, 49.4,56.8, 42.2,55.2, 36.3,50.8, 32.3,42.7]),
  new Spot('hatch','钟面检修门',[78,30.3, 79.8,22.4, 84.1,15.2, 88.8,11.5, 93.1,15.1, 96.6,19.3, 98.3,26.4, 98.5,83.5, 78.4,81.4])
];
export const sites: Spot[][] = [
  [
    new Spot('drawer', '木抽屉', [1,59, 26.8,57.5, 27,85.5, 4.8,94.5, 1,92.5]),
    new Spot('plaque', '展签', [3.4,2.6, 21.8,12.2, 21.8,49.6, 3.3,50.1]),
    new Spot('cabinet', '玻璃展柜', [57.8,15.7, 61.1,14.1, 64.4,10.5, 69.8,8.9, 74.5,10, 78.2,14, 81.8,14.4, 81.6,77.4, 59.1,78.3, 57.8,74.3]),
    new Spot('panel', '线路盘', [85.2,13.4, 99.2,7.6, 99.2,34.3, 85.4,36.9]),
    new Spot('archway', '中央拱门', [32,56, 32,31, 35,26, 39,23, 46,23, 50,27, 52,33, 52,72, 32,73])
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
  // The remaining rooms use the same coordinate system as their paintings.
  WELL_SITES, SKY_SITES, SOUND_SITES, CLOCK_SITES,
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
  new Ending('stairs','楼梯见光','让机芯恢复运转。','铜轴的刻线合在一起，楼梯门缓缓打开。你从检修楼梯走出钟楼，身后还有一封未必被人读到的旧信。'),
  new Ending('sealed','原封寄回','把没有拆开的来信送到钟面层。','你把信放进寄回箱，在收件栏只写了“家人”。展览留下空白的署名，信封上的蜡印依旧完整。'),
  new Ending('named','找回署名','在档案室读信，再决定公开作者。','灯下浮出钟匠的名字。你把署名交给展览登记台，修复记录终于有了可以追溯的作者。'),
  new Ending('chime','整点再响','把两个房间的零件和半段节拍合在一起。','报时轮贴合铜轴。两段断开的节拍第一次连成完整的四声。门外有人停下脚步，抬头望向重新走动的钟。')
];
export function endingBy(id: string): Ending {
  const x=endings.find((e: Ending)=>e.id===id);if(!x){throw new Error('未知结局');}return x;
}
export function milestone(id: string): string {return MILESTONES[FLAGS.indexOf(id)];}
