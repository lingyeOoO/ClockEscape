import { Game } from './Game';
import { endingBy } from './Catalog';

export const COMMISSION: string = '你是负责旧钟交接的修复员。明早拆展，馆里只给这座钟留了一行字：“汛夜，机件损坏。”许禾把夜班钥匙递给你：“可它停了以后，我明明听见了四声。你能替我查一查吗？”';
export const ORIGINAL_TIME: string = '18:17';
export const LETTER_TEXT: string = '小满，答应给你煮的面，今晚又要迟了。下街还有一班孩子。我把整点轮卸下来，借钟锤叫他们上坡。往后有人问起来，把我的名字给他就好。这张沾着葱油的纸，留给你。\n爸　周棠';

export class Trace {
  flag: string;
  place: string;
  title: string;
  words: string;
  constructor(flag: string, place: string, title: string, words: string) {
    this.flag=flag; this.place=place; this.title=title; this.words=words;
  }
}

// The order follows the historical night. Visibility follows the evidence actually found.
const TRACES: Trace[] = [
  new Trace('plaque','门厅展签','一句沿用至今的说明','旧馆藏卡只写着“汛夜，机件损坏”，故障栏没有检验人的签字。明早印刷厂就要照抄这句话。'),
  new Trace('drawer','门厅抽屉','饭盒上的禾字','描片下压着一只蓝边搪瓷饭盒。盒底用圆规尖刻了个歪斜的“禾”。许禾隔着对讲机说：“我妈找了它好多年。”'),
  new Trace('bench','机芯室工作台','成对的扳手印','旧轴两侧各有一道平整的扳手印。断口应当是毛的，这两道印子却连深浅都一样。有人仔细地卸过它。'),
  new Trace('ledger','档案室值班簿','点名簿的最后一格','检修页后贴着一张夜校点名纸，十三个墨点，末尾又补了一个。页角写着“饭盒落在塔里了”。'),
  new Trace('lowRoll','配重井谱匣','从整点轮卸下','井谱的纸芯竟是半张旧工单，撕口旁能读出“从整点轮卸下”。背面印着报时轮完好的验收戳。'),
  new Trace('atlas','星图室星位图','屋顶能看见什么','星位图下还垫着一张屋顶测绘纸。沿观测缝看下去，正好是夜校的后门和上坡的小路。'),
  new Trace('highRoll','星图室谱卷','接往下街','卷尾粘着另一半工单，上面写着“接往下街”。纸背有孩子的铅笔字：“老师说，听见四下就往高处走。”'),
  new Trace('score','共鸣室总谱','撕口合在一起','两卷纸芯的毛边一丝不差。两半拼出“从整点轮卸下，接往下街”。上方留下的压痕还缺一张签收联来印证。'),
  new Trace('stamp','共鸣室打孔机','全班的回条','六音使卡匣松开。一张旧回条跟着滑出来：“夜校十四名，坡顶实到十四名。”末尾那个墨点终于有了去处。'),
  new Trace('reconstructed','中枢门背','消失的一分钟','原始存根记下了 '+ORIGINAL_TIME+' 的转接。钟匠有意停了整点轮，让同一把钟锤把撤离信号送到下街。'),
  new Trace('opened','档案室来信','只抄我的名字','钟匠周棠在家书中同意留下名字。他最后惦记的，是答应给女儿小满煮的一碗面。')
];

export function foundTraces(g: Game): Trace[] {
  return TRACES.filter((t: Trace)=>g.has(t.flag));
}
export function objectTrace(g: Game): string {
  const note=TRACES.find((t: Trace)=>t.flag===g.focus && g.has(t.flag));
  return note ? note.words : '';
}
export function roomStory(g: Game): string {
  switch(g.room){
    case 'foyer':
      if(g.has('lowRoll')&&g.has('highRoll')){return '两截工单的撕口像是同一道。许禾把共鸣室的灯打开了。';}
      if(g.has('lowRoll')){return '你知道有人卸过钟轴，却还不知道他把钟锤借给了谁。玻璃展柜后的路通向档案。';}
      if(g.has('highRoll')){return '夜校听得到四下钟声，可谁动过钟？墙上老线路尽头就是机芯室。';}
      return '明早，这张旧展签就要送印。馆员许禾记得停针以后还有四声钟。抽屉里，什么东西轻轻磕了一下木板。';
    case 'works': return '轴窝里没有碎屑。许禾说她站在下街，隔着雨，看不见塔上的人。这里的东西只能由你替她看。';
    case 'archive': return '纸带柜旁有一封没寄出的家书，收件人叫小满。信角一块半透明的油印，把信纸和桌面粘在了一起。';
    case 'well': return '井底的链条分成两股。一股通向头顶的表盘，另一股斜穿墙壁，朝着下街。';
    case 'observatory': return '从窄缝望出去，夜校早已改成商店。窗框下沿还留着小孩踩上来时蹭掉的一块蓝漆。';
    case 'resonance': return '这一间离外墙最近。你把两卷摊开，对讲机里传来许禾推椅子起身的声音。';
    case 'regulator': return g.has('synced')?'三轮咬住，右侧检修门的夹层弹开。一张当夜的蓝色复写联露了出来。':'房间里有一股复写纸的蜡味。旧式检修门会把每次切换钟路的记录压进门背。';
    default: return '楼梯下，送印的人还在等。信件台有一盏灯，钟锤就在你手边。现在轮到你决定，明早人们会拿到什么。';
  }
}
export function witnessReply(g: Game): string {
  if(g.has('witnessSigned')){return '许禾：“可以，写许禾。队尾那个是我。我听到第四下，才把饭盒扔在台阶上，抓住前面同学的手。”';}
  if(g.has('witnessPrivate')){return '许禾：“那就写‘一名夜校生’吧。我只想让人知道，第四下响完，前面那个同学一直伸着手等我。”';}
  return '';
}
export function witnessCredit(g: Game): string {
  if(g.has('witnessSigned')){return '口述页落款“许禾”。她在自己的名字上按了一下，把当年补上的第十四个墨点圈给你看。';}
  if(g.has('witnessPrivate')){return '口述页依约只写“一名夜校生”。那句“有人伸着手等我”进了档案，队尾孩子的姓名留在你们之间。';}
  return '交接册收了工单和点名回条，口述栏留白。许禾接过那只蓝边饭盒，用衣袖慢慢擦掉盒底的铜粉。';
}
export function nextMorning(g: Game): string {
  switch(g.ending){
    case 'stairs': return '天亮时，你把两半工单和存根摊在收件桌上，请馆方复核。印刷师傅划掉“机件损坏”，在空位贴上“原始工单核对中”。许禾给那张纸压上一角，风再也吹不动它。';
    case 'sealed': return '第二天，小满在馆里亲手揭开蜡封。读到最后，她把纸折回去，问许禾：“这附近还有卖葱油面的吗？我爸那天说好了要煮的。”两个人关上展厅的灯，一起下了街。';
    case 'named': return '第一张新展签从打印机里出来：“周棠，值班钟匠。汛夜手动切换钟路，向下街示警。”你只录下他准许公开的那一行。小满把有油印的那页折好，放进贴身的口袋。';
    default: return '次日上午，馆内试听的四下钟声传过空展厅。前三下，许禾一直攥着饭盒提手。第四下落定，她松开手，说：“就是这个。那天有人回头，等我跑上去。”';
  }
}
export function endingLead(g: Game): string {
  if(g.storyArchive){return endingBy(g.ending).story;}
  if(g.ending==='stairs'){return '你拉开楼梯门，把交接夹带下塔。里面的原件足够让馆方撤下那张草率的旧签。';}
  if(g.ending==='sealed'){return '你把蜡印完整的信装入家属专袋，在收件人处照抄了“小满”。馆里留下工单的副本。';}
  if(g.ending==='named'){return '你在展签校样上写下周棠的名字。信里的家常话没有上展墙。';}
  if(g.has('opened')){return '你把家书重新折好，留给小满，再将报时轮装回轴心。试奏码走完，旧钟锤落了四下。';}
  if(g.has('letter')){return '你把蜡封完好的信放进待领夹，再把报时轮装回轴心。试奏码走完，旧钟锤落了四下。';}
  return '你把报时轮装回轴心。试奏码走完，旧钟锤落了四下。档案室里的家书仍等着收件人。';
}
