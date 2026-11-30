import { common } from '@kit.AbilityKit';
import { PreferencesPort } from '../data/PreferencesPort';
import { Book, Session } from '../domain/Store';
import { Game, endLock, hintText, litCells, mainCount, maskAt, nextTask, openRoom, roomGate, solved, stock, totalHints } from '../domain/Game';
import { Ending, Item, PUZZLES, ROOM_IDS, STRIPS, Spot, beatText, editions, endingBy, endings, items, milestone, roomName, spotBy, spots } from '../domain/Catalog';
import { Action, Bar, StripButton, WireTile, BG, CARD, EDGE, GOLD, INK, MINT, SUB } from '../components/Kit';
import { PuzzleStation } from '../components/PuzzleStation';
import { ObjectDetail } from '../components/ObjectDetail';
import { instruments, tones } from '../domain/Instruments';
import { RoomScene } from '../components/RoomScene';
import { COMMISSION, LETTER_TEXT, ORIGINAL_TIME, Trace, endingLead, foundTraces, nextMorning, objectTrace, roomStory, witnessCredit, witnessReply } from '../domain/Story';

@Entry
@Component
struct Index {
  private nav: NavPathStack=new NavPathStack();
  private scroll: Scroller=new Scroller();
  private session?: Session;
  @State book: Book=new Book();
  @State game: Game=new Game();
  @State rev: number=0;
  @State busy: boolean=false;
  @State ready: boolean=false;
  @State msg: string='';
  @State selectedItem: string='';
  @State pending: string='';
  @State lamp: boolean=false;
  @State textExplore: boolean=false;

  aboutToAppear(): void {
    this.session=new Session(new PreferencesPort(this.getUIContext().getHostContext() as common.UIAbilityContext));this.load();
  }
  private sync(): void {if(this.session){this.book=this.session.book;this.game=this.book.slots[this.book.selected];this.rev++;this.ready=true;}}
  private async load(): Promise<void>{
    if(this.busy||!this.session){return;}this.busy=true;
    try{await this.session.open();this.sync();this.msg='';}catch(e){this.ready=false;this.msg=(e as Error).message;}finally{this.busy=false;}
  }
  private navigate(page: string): void {this.msg='';this.selectedItem='';this.textExplore=false;this.nav.pushPathByName(page,null);}
  private close(): void {this.selectedItem='';this.msg='';this.nav.pop();}
  private async command(op: string,v: string=''): Promise<void>{
    if(this.busy||!this.session||!this.ready){return;}this.busy=true;
    try{this.msg=await this.session.action(op,v);this.sync();
      if(op==='look'||op==='back'||op==='travel'||op==='finish'){this.scroll.scrollEdge(Edge.Top);}
      if(op==='travel'||(op==='look'&&this.nav.getAllPathName().slice(-1)[0]==='notes')){this.textExplore=false;this.nav.clear();this.nav.pushPathByName('play',null);}
    }catch(e){this.msg=(e as Error).message;}finally{this.busy=false;}
  }
  private async slotOp(op: string,index: number): Promise<void>{
    if(this.busy||!this.session){return;}this.busy=true;
    try{if(op==='reset'){await this.session.reset();}else if(op==='start'){await this.session.start(index);}else{await this.session.select(index);}
      this.sync();this.msg='';this.selectedItem='';this.nav.clear();if(op!=='reset'){this.nav.pushPathByName('play',null);}
    }catch(e){this.msg=(e as Error).message;}finally{this.busy=false;}
  }
  private openSlot(i: number): void{if(this.book.slots[i].edition>=0){this.pending='new'+i;}else{this.slotOp('start',i);}}
  private approve(): void{const p=this.pending;this.pending='';
    if(p.startsWith('new')){this.slotOp('start',Number(p.slice(3)));}
    else if(p==='reset'){this.slotOp('reset',0);}
    else if(p==='unseal'){this.command('unseal');}
    else if(p.startsWith('end:')){this.command('finish',p.slice(4));}
  }
  private confirmText(): string {
    if(this.pending==='reset'){return '三个存档和已收藏的结局都会清空。';}
    if(this.pending.startsWith('new')){return '覆盖这个槽的本轮进度，已收藏的结局仍会保留。';}
    if(this.pending==='unseal'){return '信封上写着“小满亲启”。揭开后可以查明寄信人，但小满收到的就不再是一封原封的家书。';}
    return '提交后本轮结束并归档。你可以先返回，继续探索其他房间。';
  }
  private playBack(): void{if(this.game.focus&&!this.game.ending){this.command('back');}else{this.close();}}
  onBackPress(): boolean{
    if(this.pending){this.pending='';return true;}
    const stack=this.nav.getAllPathName();if(stack.length&&stack[stack.length-1]==='play'&&this.game.focus&&!this.game.ending){this.command('back');return true;}
    return false;
  }
  private img(room: string): Resource{
    if(room==='works'){return $r('app.media.works');}if(room==='archive'){return $r('app.media.archive');}
    if(room==='well'){return $r('app.media.well');}if(room==='observatory'){return $r('app.media.observatory');}
    if(room==='resonance'){return $r('app.media.resonance');}if(room==='regulator'){return $r('app.media.regulator');}
    if(room==='belfry'){return $r('app.media.belfry');}return $r('app.media.foyer');
  }
  private station(): boolean {return ['beam','astrolabe','organ','dial'].indexOf(this.game.focus)>=0;}
  @Builder passage(room: string){
    if(openRoom(this.game,room)){this.btn('穿过门道 · '+roomName(room),()=>this.command('travel',room))}
    else{this.body(roomGate(room))}
  }
  private chooseItem(item: Item): void{
    if(!this.selectedItem){this.selectedItem=item.id;this.msg='已选'+item.title+'，再点一件道具尝试组合。';return;}
    if(this.selectedItem===item.id){this.selectedItem='';this.msg='';return;}
    const pair=this.selectedItem+'+'+item.id;this.selectedItem='';this.command('mix',pair);
  }
  @Builder title(s: string){Text(s).fontSize(26).fontWeight(FontWeight.Bold).fontColor(INK).width('100%')}
  @Builder label(s: string){Text(s).fontSize(13).fontWeight(FontWeight.Medium).fontColor(GOLD).width('100%')}
  @Builder body(s: string){Text(s).fontSize(15).lineHeight(23).fontColor(SUB).width('100%')}
  @Builder btn(s: string,go:()=>void,off: boolean=false){
    Button(s,{type:ButtonType.Normal}).width('100%').height(47).fontSize(16).fontWeight(FontWeight.Bold)
      .fontColor(off?SUB:'#22251C').backgroundColor(off?EDGE:GOLD).borderRadius(8).enabled(!off&&!this.busy).opacity(1).onClick(()=>go())
  }
  @Builder cell(s: string,go:()=>void,active: boolean=false,off: boolean=false){
    Column(){StripButton({label:s,active:active,locked:off,go:go})}.layoutWeight(1)
  }
  @Builder feedback(){if(this.msg){Text(this.msg).fontSize(13).lineHeight(19).fontColor(MINT).width('100%').padding(10).backgroundColor('#203B32').borderRadius(6)}}
  @Builder cover(){
    Stack({alignContent:Alignment.BottomStart}){
      Image($r('app.media.belfry')).width('100%').height('100%').objectFit(ImageFit.Cover)
      Column().width('100%').height('100%').linearGradient({angle:180,colors:[['#1A10171D',0],['#AF0C1417',0.64],['#F5101919',1]]})
      Column({space:7}){Text('钟楼博物馆　/　撤展前夜').fontSize(13).fontColor(GOLD)
        Text('钟楼密室逃脱').fontSize(36).fontWeight(FontWeight.Bold).fontColor(INK)
        Text('停针以后，下街为什么还听见四声钟？').fontSize(14).fontColor('#DCDACD')
      }.alignItems(HorizontalAlign.Start).padding(17)
    }.width('100%').height(213).borderRadius(12).clip(true)
  }
  @Builder home(){
    Scroll(){Column({space:13}){
      this.cover()
      ForEach([this.rev],(k: number)=>{
        this.label(this.game.edition<0?'许禾的委托':'夜班交接');this.title(this.game.edition<0?'最后一张旧展签':'存档 '+(this.book.selected+1)+'　'+(this.game.ending?endingBy(this.game.ending).title:roomName(this.game.room)))
        this.body(this.game.edition<0?COMMISSION:
          editions[this.game.edition].label+'　·　已记 '+this.game.flags.length+' 项发现　·　已收藏 '+this.book.earned.length+' / 4 结局')
        if(this.ready){
          this.btn(this.game.edition<0?'接过钥匙，进塔':(this.game.ending?'查看通关回执':'继续探索'),()=>{if(this.game.edition<0){this.openSlot(this.book.selected);}else{this.navigate('play');}})
          Action({label:'存档管理',detail:'三个独立位置，可另开路线',go:()=>this.navigate('slots')})
          Action({label:'结局收藏',detail:'已解锁 '+this.book.earned.length+' / 4',go:()=>this.navigate('album')})
        }else if(!this.busy){
          this.btn('重新读取',()=>this.load());Action({label:'重置全部记录',go:()=>{this.pending='reset';}})
        }
      },(n: number)=>n.toString())
      this.feedback()
    }.padding(16).width('100%').alignItems(HorizontalAlign.Start)}.height('100%').width('100%').backgroundColor(BG).align(Alignment.TopStart)
  }
  @Builder room(){
    Row(){Text(roomName(this.game.room)).fontSize(28).fontWeight(FontWeight.Bold).fontColor(INK).layoutWeight(1)
      Button(this.lamp?'收起提灯':'点亮提灯',{type:ButtonType.Normal}).height(36).fontSize(12).fontColor(GOLD)
        .backgroundColor(CARD).borderRadius(6).onClick(()=>{this.lamp=!this.lamp;this.rev++;})
    }.width('100%')
    RoomScene({roomId:this.game.room,artwork:this.img(this.game.room),lampOn:this.lamp,inspect:(id: string)=>this.command('look',id)})
    this.body(roomStory(this.game))
    Row(){Text('检修进度').fontSize(13).fontColor(SUB).layoutWeight(1)
      Text(mainCount(this.game)+' / 8').fontSize(14).fontWeight(FontWeight.Medium).fontColor(GOLD)
    }.width('100%')
    Progress({value:mainCount(this.game),total:8,type:ProgressType.Linear}).width('100%').color(GOLD).backgroundColor(EDGE)
    this.body(nextTask(this.game))
  }
  @Builder hint(){
    if(PUZZLES.indexOf(this.game.focus)>=0&&!solved(this.game,this.game.focus)){
      if(this.game.hints[PUZZLES.indexOf(this.game.focus)]>0){this.body(hintText(this.game,this.game.focus,this.game.hints[PUZZLES.indexOf(this.game.focus)]))}
      Action({label:'查看提示　'+this.game.hints[PUZZLES.indexOf(this.game.focus)]+' / 3',detail:'每读一条记入回执',locked:this.game.hints[PUZZLES.indexOf(this.game.focus)]>=3,go:()=>this.command('hint')})
    }
  }
  @Builder circuit(){
    this.body('点方块顺时针旋转。光从中排左边进入，必须从中排右边流出。亮色是目前已连通的线路。')
    Column({space:4}){ForEach([0,1,2],(row: number)=>{
      Row({space:4}){ForEach([0,1,2],(col: number)=>{
        Column(){WireTile({ports:maskAt(this.game.wires,row*3+col),lit:litCells(this.game.wires).indexOf(row*3+col)>=0,
          locked:this.game.has('power'),name:'旋转第'+(row*3+col+1)+'格',turn:()=>this.command('rotate',(row*3+col).toString())})}.layoutWeight(1)
      },(n: number)=>n.toString())}.width('100%')
    },(n: number)=>n.toString())}.padding(8).width('100%').backgroundColor('#101718').borderRadius(9)
    this.label('入光口　→　　　　　　　　　→　出光口')
    if(this.game.has('power')){this.btn('进入机芯室',()=>this.command('travel','works'))}
    else{this.btn('通电检验',()=>this.command('power'))}
  }
  @Builder keypad(){
    if(this.game.has('cabinet')){this.body('玻璃柜已移开，后面是通往档案室的门。');this.btn('进入档案室',()=>this.command('travel','archive'))}
    else{
      this.body(this.game.has('overlay')?'按叠片顺序查展签，再输入三位数字。':'展柜需要三位密码。试试把抽屉和展签里的物品带到背包。')
      this.readout(this.game.digits.padEnd(3,'·').split('').join('     '))
      ForEach([0,1],(row: number)=>{Row({space:4}){ForEach([0,1,2,3,4],(col: number)=>{
        this.cell((row*5+col).toString(),()=>this.command('digit',(row*5+col).toString()),false,this.game.digits.length>=3)
      },(n: number)=>n.toString())}.width('100%')},(n: number)=>n.toString())
      Row({space:6}){this.cell('退一格',()=>this.command('undo'),false,!this.game.digits.length);this.cell('核对密码',()=>this.command('unlock'),true,!this.game.has('overlay')||this.game.digits.length!==3)}.width('100%')
    }
  }
  @Builder readout(s: string){Text(s).fontSize(23).fontWeight(FontWeight.Bold).fontColor(GOLD).textAlign(TextAlign.Center)
    .width('100%').padding(13).backgroundColor('#24312D').borderRadius(8)}
  @Builder gearPuzzle(){
    this.body('每个刻度从 0 转到 3。左轮同时带动中轮，中轮同时带动右轮，右轮独立。')
    this.readout(this.game.gears.join('       '))
    Row({space:7}){ForEach(['转左轮','转中轮','转右轮'],(s: string,i: number)=>{
      this.cell(s,()=>this.command('gear',i.toString()),false,this.game.has('aligned'))
    },(s: string)=>s)}.width('100%')
    if(this.game.has('aligned')){this.body('轮毂里留下一根铜轴。井下的门闩松开了。');this.passage('well')}
    else{this.btn('校准刻度',()=>this.command('align'),!this.game.has('bench'))}
  }
  @Builder archivePuzzle(){
    this.body('把三张纸带按值班簿上的时间从早到晚放回柜槽。')
    this.readout(this.game.strips.map((i: number)=>STRIPS[i]).join(' · ')||'—　—　—')
    Row({space:5}){ForEach([2,0,1],(i: number)=>{this.cell(STRIPS[i],()=>this.command('strip',i.toString()),false,this.game.strips.indexOf(i)>=0||this.game.has('sorted'))},(i: number)=>i.toString())}.width('100%')
    if(this.game.has('sorted')){this.body('夹层弹出音片，通往星图室的木门敞开了。桌上那封信也可以取了。');this.passage('observatory')}
    else{Row({space:6}){this.cell('撤回一张',()=>this.command('undo'),false,!this.game.strips.length);this.cell('锁定顺序',()=>this.command('sort'),true,!this.game.has('ledger')||this.game.strips.length!==3)}.width('100%')}
  }
  @Builder endButton(id: string,label: string){
    Action({label:label,detail:endLock(this.game,id)||'确认后，本轮结束',locked:endLock(this.game,id)!=='',go:()=>{this.pending='end:'+id;}})
  }
  @Builder testimony(){
    this.label('对讲机　·　值班室')
    if(witnessReply(this.game)){this.body(witnessReply(this.game))}
    else{
      this.body('许禾：“我就是队伍最后面那个孩子。你打算怎样记这一段？”')
      Action({label:'问她愿不愿意署名',go:()=>this.command('testimony','signed')})
      Action({label:'答应只记“一名夜校生”',go:()=>this.command('testimony','private')})
    }
  }
  @Builder evidenceSlip(){
    Column({space:5}){
      Text('旧渡口钟楼　调拨存根').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#26383D')
      Divider().color('#829597')
      Text('汛夜　'+ORIGINAL_TIME+'　／　原件').fontSize(14).fontColor('#304D56')
      Text('整点轮停　　钟锤转下街索').fontSize(16).fontColor('#253942')
      Text('配件齐全　　接收处盖讫').fontSize(14).fontColor('#3B565A')
    }.width('100%').alignItems(HorizontalAlign.Start).padding(13).backgroundColor('#C8D9D7').borderRadius(4)
  }
  @Builder inference(){
    if(!this.game.has('synced')){this.body('门背夹层还夹在三轮之间。先把校时盘调到检具读数。')}
    else{
      this.evidenceSlip()
      if(this.game.has('reconstructed')){this.body('整点轮停下，钟锤才腾得出来。下街听到的四下，是给夜校的撤离信号。');this.passage('belfry')}
      else{
        this.label('你会怎样改写旧展签？')
        Action({label:'钟轴在汛夜自行折断',detail:this.game.has('theoryBreak')?'扳手印已排除自然断裂':'',go:()=>this.command('infer','break')})
        Action({label:'有人卸下钟锤给下街示警',go:()=>this.command('infer','warning')})
        Action({label:'报时配件在交接时遗失',detail:this.game.has('theoryLoss')?'签收戳表明配件齐全':'',go:()=>this.command('infer','loss')})
      }
    }
  }
  @Builder focus(){
    this.label(roomName(this.game.room));this.title(spotBy(this.game.room,this.game.focus).title)
    if(PUZZLES.indexOf(this.game.focus)<0){ObjectDetail({artwork:this.img(this.game.room),roomId:this.game.room,objectId:this.game.focus})}
    if(this.station()){PuzzleStation({game:this.game,send:(op: string,v: string)=>this.command(op,v)})}
    else if(this.game.focus==='archway'){this.body('两枚黄铜门闩各连着一条走廊。');this.passage('works');this.passage('archive')}
    else if(this.game.focus==='drawer'){this.body('抽屉底压着一张透明描片，三处镂空还沾着铜粉。你把它收进背包。');this.btn('查看背包',()=>this.navigate('bag'))}
    else if(this.game.focus==='plaque'){this.body('展签上有三个刻着数值的图案，背面夹着一张方格底纸。你收下了格纸。');this.readout(editions[this.game.edition].legend());this.btn('查看背包',()=>this.navigate('bag'))}
    else if(this.game.focus==='panel'){this.circuit()}
    else if(this.game.focus==='cabinet'){this.keypad()}
    else if(this.game.focus==='bench'){this.body('复刻检具的图纸给出了检修刻度，角上记着这套报时轮试奏码的后两拍。');this.readout(editions[this.game.edition].gears.join(' / '));this.label('后半段　'+beatText(editions[this.game.edition].beat.slice(2)));this.body('井下力矩表的空载零偏为 '+instruments[this.game.edition].zero+' 格，算净力矩时从毛读数扣除。')}
    else if(this.game.focus==='gears'){this.gearPuzzle()}
    else if(this.game.focus==='stairs'){this.body('铁梯绕过轮轴，沿井壁一直向下。');this.passage('well')}
    else if(this.game.focus==='ledger'){this.body('值班簿夹着复刻检具的三张检修条和这套报时轮试奏码的前两拍。');this.readout(editions[this.game.edition].logbook());this.label('前半段　'+beatText(editions[this.game.edition].beat.slice(0,2)));this.body('星环修正　'+instruments[this.game.edition].offsetsText())}
    else if(this.game.focus==='sort'){this.archivePuzzle()}
    else if(this.game.focus==='letter'){
      this.body(!this.game.has('letter')?'信封被纸带柜的黄铜压条扣着。先整理三张纸带。':this.game.has('opened')?LETTER_TEXT:'收件栏只有“小满亲启”四个字。蜡印没动过。你可以把它原样带下去，也可以揭开，看看是谁没能按时回家。')
      if(this.game.has('letter')&&!this.game.has('opened')){this.btn('拆开来信',()=>{this.pending='unseal';})}
    }
    else if(this.game.focus==='plate'){this.body('力矩等于重量乘以距轴心的距离，再将三项相加。内、中、外挂钩距轴心一、二、三格。把工作台的零偏从毛读数扣去。');this.readout(instruments[this.game.edition].plateText())}
    else if(this.game.focus==='atlas'){this.body('图顶为北，八方相隔一格。叠片上的三个符号分别分配给外、中、内环。');this.readout(instruments[this.game.edition].atlasText())}
    else if(this.game.focus==='lowRoll'||this.game.focus==='highRoll'){
      if(this.game.has(this.game.focus)){
        if(this.game.focus==='lowRoll'){this.body('卷筒上刻有三音和一枚三齿轮压痕。');this.readout(tones(instruments[this.game.edition].lowRoll));this.label('三齿轮 · 余 '+instruments[this.game.edition].marks[0])}
        else{this.body('卷边的月牙指向谱尾。星谱和四齿轮的位置已抄进手记。');this.readout(tones(instruments[this.game.edition].starRoll));this.label('四齿轮 · 余 '+instruments[this.game.edition].marks[1])}
        if(openRoom(this.game,'resonance')){this.passage('resonance')}else{this.btn('返回钟楼门厅',()=>this.command('travel','foyer'))}
      }else{this.body(this.game.focus==='lowRoll'?'谱匣被井闸压住。先调平三臂秤。':'光栓扣着谱卷。先让三环合光。')}
    }
    else if(this.game.focus==='score'){this.body(instruments[this.game.edition].scoreText(this.game.first));this.body(objectTrace(this.game));this.testimony()}
    else if(this.game.focus==='stamp'){
      if(this.game.has('stamp')){this.body('卡片带着一排新切出的孔。');this.readout('五齿轮 · 余 '+instruments[this.game.edition].marks[2]);this.passage('regulator')}
      else{this.body('滑块尚未落下。六音吻合后，打孔机会切出最后一份读数。')}
    }
    else if(this.game.focus==='legend'){this.body('三套展教检具各有零位。三轮每分钟各进一齿，分别逢三、四、五归零。拨到三份读数同时吻合的位置，门背就会放出原始记录。');this.label('检具刻度　00 至 59 分')}
    else if(this.game.focus==='hatch'){this.inference()}
    else if(this.game.focus==='exit'){this.body('送印的师傅在楼梯下等你。你可以带原件去复核，让馆方先撤掉旧展签。');this.endButton('stairs','带工单下楼复核')}
    else if(this.game.focus==='mail'){this.body('左边是寄给小满的家属专袋，右边是明早送印的展签校样。家书和公共记录，各有各的收件人。');this.endButton('sealed','把原封家书交给小满');this.endButton('named','把钟匠署名写上展签')}
    else if(this.game.focus==='bell'){
      this.body(this.game.has('master')?'报时轮已就位。根据值班簿和工作台的两半记录，依次输入四拍。':'钟架少了一套报时轮。分别探索机芯室和档案室，取得可组装的两个零件。')
      this.readout(beatText(this.game.beats)||'—　—　—　—')
      Row({space:6}){this.cell('短拍',()=>this.command('beat','0'),false,!this.game.has('master')||this.game.beats.length>=4);this.cell('长拍',()=>this.command('beat','1'),false,!this.game.has('master')||this.game.beats.length>=4);this.cell('退一拍',()=>this.command('undo'),false,!this.game.beats.length)}.width('100%')
      this.btn('敲响报时钟',()=>{this.pending='end:chime';},!this.game.has('master')||this.game.beats.length!==4)
    }
    if(this.game.focus!=='score'&&objectTrace(this.game)){this.label('现场留下的痕迹');this.body(objectTrace(this.game))}
    this.feedback();this.hint()
    Action({label:'回到现场',go:()=>this.command('back')})
  }
  @Builder receipt(){
    this.label('钟楼通关回执　/　'+editions[this.game.edition].label);this.title(endingBy(this.game.ending).title)
    this.body(endingLead(this.game))
    if(!this.game.storyArchive){
      this.label('第二天');this.body(nextMorning(this.game))
      this.label('交接册里的口述页');this.body(witnessCredit(this.game))
    }
    this.readout('提示 '+totalHints(this.game)+'　·　试错 '+this.game.errors)
    this.body('先开启'+(this.game.first==='power'?'机芯室':'档案室')+'，共留下 '+this.game.flags.length+' 项发现。')
    this.btn('查看结局收藏',()=>this.navigate('album'));Action({label:'另开一轮',detail:'进入存档管理',go:()=>this.navigate('slots')})
  }
  @Builder play(){
    Column(){
      Bar({title:'钟楼现场',back:()=>this.playBack()})
      Scroll(this.scroll){Column({space:11}){
        ForEach([this.rev],(k: number)=>{if(this.game.ending){this.receipt()}else if(this.game.focus){this.focus()}else{this.room();this.feedback()}},(k: number)=>k.toString())
      }.width('100%').padding({left:15,right:15,top:6,bottom:20}).alignItems(HorizontalAlign.Start)}.layoutWeight(1).align(Alignment.TopStart)
      if(!this.game.ending){
        ForEach([stock(this.game).length],(count: number)=>{
          Row({space:6}){this.cell('地图',()=>this.navigate('map'));this.cell('背包 '+count,()=>this.navigate('bag'));this.cell('手记',()=>this.navigate('notes'))}.width('100%').padding(9).backgroundColor('#152222')
        },(n: number)=>n.toString())
      }
    }.height('100%').width('100%').backgroundColor(BG)
  }
  @Builder map(){
    this.title('楼层地图');this.body('机芯室通配重井，档案室通星图室。两卷谱在共鸣室汇合，再经校时中枢进入钟面层。可随时返回已开放房间。')
    ForEach(ROOM_IDS,(r: string)=>{
      Action({label:roomName(r)+(r===this.game.room?'　·　当前位置':''),detail:openRoom(this.game,r)?'可前往':
        roomGate(r),
        locked:!openRoom(this.game,r),go:()=>this.command('travel',r)})
    },(r: string)=>r)
  }
  @Builder bag(){
    this.title('随身背包');this.body('先点一件，再点另一件尝试组合。点同一件可取消选择。')
    this.feedback()
    if(stock(this.game).length===0){this.body('背包还是空的，先去门厅检查抽屉或展签。')}
    ForEach(items.filter((i: Item)=>this.game.has(i.source)),(item: Item)=>{
      Action({label:(this.selectedItem===item.id?'已选　':'')+item.title,
        detail:item.id==='overlay'?editions[this.game.edition].ribbon():item.id==='letter'&&this.game.has('opened')?'署名为周棠的旧信':item.text,go:()=>this.chooseItem(item)})
    },(i: Item)=>i.id)
  }
  @Builder notes(){
    this.title('调查手记');this.body('入场票　'+editions[this.game.edition].label+'　·　提示 '+totalHints(this.game)+'　·　试错 '+this.game.errors)
    Action({label:'那一夜的证据',detail:'已记 '+foundTraces(this.game).length+' 条　·　查看许禾的委托和口述',go:()=>this.navigate('casefile')})
    if(this.game.has('plaque')){this.label('展签');this.body(editions[this.game.edition].legend())}
    if(this.game.has('overlay')){this.label('透明叠片');this.body(editions[this.game.edition].ribbon())}
    if(this.game.has('bench')){this.label('工作台图纸');this.body('刻度 '+editions[this.game.edition].gears.join(' / ')+'　后两拍 '+beatText(editions[this.game.edition].beat.slice(2)))}
    if(this.game.has('ledger')){this.label('值班簿');this.body(editions[this.game.edition].logbook()+'　前两拍 '+beatText(editions[this.game.edition].beat.slice(0,2)))}
    if(this.game.has('bench')){this.label('井下空载零偏');this.body('从力矩毛读数扣 '+instruments[this.game.edition].zero+' 格。')}
    if(this.game.has('ledger')){this.label('星环修正');this.body(instruments[this.game.edition].offsetsText())}
    if(this.game.has('plate')){this.label('配重铭牌');this.body(instruments[this.game.edition].plateText())}
    if(this.game.has('atlas')){this.label('星位图');this.body(instruments[this.game.edition].atlasText())}
    if(this.game.has('lowRoll')){this.label('井谱卷');this.body(tones(instruments[this.game.edition].lowRoll)+'　｜　三齿轮余 '+instruments[this.game.edition].marks[0])}
    if(this.game.has('highRoll')){this.label('星谱卷');this.body(tones(instruments[this.game.edition].starRoll)+'　｜　四齿轮余 '+instruments[this.game.edition].marks[1])}
    if(this.game.has('score')){this.label('总谱');this.body(instruments[this.game.edition].scoreText(this.game.first))}
    if(this.game.has('stamp')){this.label('校时打孔卡');this.body('五齿轮余 '+instruments[this.game.edition].marks[2])}
    if(this.game.has('legend')){this.body('自零点起每分钟各进一齿，分别按三、四、五循环。')}
    Action({label:this.textExplore?'收起文字调查':'辅助 · 文字调查',go:()=>{this.textExplore=!this.textExplore;}})
    if(this.textExplore){
      ForEach(spots(this.game.room),(spot: Spot)=>{Action({label:spot.title,go:()=>this.command('look',spot.id)})},(spot: Spot)=>spot.id)
    }
    Divider().color(EDGE);this.label('发现顺序')
    if(!this.game.flags.length){this.body('检查现场后，这里会自动记录发现。')}
    ForEach(this.game.flags,(f: string,i: number)=>{this.body((i+1)+'　'+milestone(f))},(f: string)=>f)
  }
  @Builder casefile(){
    this.label('撤展交接　／　调查手记');this.title('那一夜的证据');this.body(COMMISSION)
    if(foundTraces(this.game).length===0){this.body('纸页还是空的。先从门厅的一件实物开始。')}
    ForEach(foundTraces(this.game),(t: Trace)=>{
      Divider().color(EDGE);this.label(t.place+'　／　'+t.title);this.body(t.words)
    },(t: Trace)=>t.flag)
    if(witnessReply(this.game)){Divider().color(EDGE);this.label('经本人确认的口述');this.body(witnessReply(this.game))}
  }
  @Builder slots(){
    this.title('存档管理');this.body('三个位置分别保存。新入场票会轮换谜面，已获得的结局跨槽保留。')
    ForEach([0,1,2],(i: number)=>{
      this.label('存档 '+(i+1));if(this.book.slots[i].edition<0){this.btn('在这里开始',()=>this.openSlot(i))}
      else{Action({label:this.book.slots[i].ending?endingBy(this.book.slots[i].ending).title:roomName(this.book.slots[i].room),
        detail:editions[this.book.slots[i].edition].label+'　·　点此载入',go:()=>this.slotOp('select',i)})
        Action({label:'覆盖此槽，领取新票',go:()=>this.openSlot(i)})}
    },(i: number)=>i.toString())
  }
  @Builder album(){
    this.title('结局收藏　'+this.book.earned.length+' / 4')
    ForEach(endings,(e: Ending,i: number)=>{
      Column({space:7}){this.label('回执 0'+(i+1));Text(this.book.earned.indexOf(e.id)>=0?e.title:'待发现').fontSize(20).fontWeight(FontWeight.Bold).fontColor(INK)
        this.body(this.book.earned.indexOf(e.id)>=0?e.story:e.hint)
      }.padding(14).backgroundColor(CARD).width('100%').alignItems(HorizontalAlign.Start).borderRadius(9)
    },(e: Ending)=>e.id)
  }
  @Builder destination(name: string){
    NavDestination(){if(name==='play'){this.play()}else{
      Column(){Bar({title:'钟楼档案',back:()=>this.close()})
        Scroll(){Column({space:12}){
          ForEach([this.rev+'/'+this.selectedItem+'/'+this.msg+'/'+this.textExplore],(k: string)=>{
            if(name==='map'){this.map()}else if(name==='bag'){this.bag()}else if(name==='notes'){this.notes()}else if(name==='casefile'){this.casefile()}else if(name==='slots'){this.slots()}else{this.album()}
          },(k: string)=>k)
          if(name!=='bag'){this.feedback()}
        }.width('100%').padding(15).alignItems(HorizontalAlign.Start)}.layoutWeight(1).align(Alignment.TopStart)
      }.width('100%').height('100%').backgroundColor(BG)
    }}.hideTitleBar(true).backgroundColor(BG)
  }
  build(){
    Stack(){Navigation(this.nav){this.home()}.mode(NavigationMode.Stack).hideTitleBar(true).hideToolBar(true).navDestination(this.destination).height('100%').width('100%').backgroundColor(BG)
      if(this.pending){
        Stack(){Row().width('100%').height('100%').backgroundColor('#B8091010').onClick(()=>{this.pending='';})
          Column({space:14}){this.title(this.pending==='unseal'?'拆开蜡封？':this.pending.startsWith('end:')?'确认本轮选择？':'确认更新存档？');this.body(this.confirmText())
            Row({space:7}){this.cell('再想想',()=>{this.pending='';});this.cell('确认',()=>this.approve(),true)}.width('100%')
          }.width('86%').constraintSize({maxWidth:420}).backgroundColor(CARD).borderRadius(12).padding(18)
        }.width('100%').height('100%')
      }
    }.width('100%').height('100%').backgroundColor(BG)
  }
}
