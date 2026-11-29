import { common } from '@kit.AbilityKit';
import { PreferencesPort } from '../data/PreferencesPort';
import { Book, Session } from '../domain/Store';
import { Game, endLock, hintText, litCells, maskAt, openRoom, solved, stock, totalHints } from '../domain/Game';
import { Ending, Item, PUZZLES, ROOM_IDS, STRIPS, Spot, beatText, editions, endingBy, endings, items, milestone, roomName, spotBy, spots } from '../domain/Catalog';
import { Action, Bar, StripButton, WireTile, BG, CARD, EDGE, GOLD, INK, MINT, SUB } from '../components/Kit';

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

  aboutToAppear(): void {
    this.session=new Session(new PreferencesPort(this.getUIContext().getHostContext() as common.UIAbilityContext));this.load();
  }
  private sync(): void {if(this.session){this.book=this.session.book;this.game=this.book.slots[this.book.selected];this.rev++;this.ready=true;}}
  private async load(): Promise<void>{
    if(this.busy||!this.session){return;}this.busy=true;
    try{await this.session.open();this.sync();this.msg='';}catch(e){this.ready=false;this.msg=(e as Error).message;}finally{this.busy=false;}
  }
  private navigate(page: string): void {this.msg='';this.selectedItem='';this.nav.pushPathByName(page,null);}
  private close(): void {this.selectedItem='';this.msg='';this.nav.pop();}
  private async command(op: string,v: string=''): Promise<void>{
    if(this.busy||!this.session||!this.ready){return;}this.busy=true;
    try{this.msg=await this.session.action(op,v);this.sync();
      if(op==='look'||op==='back'||op==='travel'||op==='finish'){this.scroll.scrollEdge(Edge.Top);}
      if(op==='travel'){this.nav.clear();this.nav.pushPathByName('play',null);}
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
    if(this.pending==='unseal'){return '阅读后能公开署名，同时失去原封寄回的机会。';}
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
    if(room==='belfry'){return $r('app.media.belfry');}return $r('app.media.foyer');
  }
  private intro(room: string): string{
    if(room==='works'){return '相邻的齿轮咬在一起。工作台上有一张留下刻度的图纸。';}
    if(room==='archive'){return '旧信压在纸带柜旁。还原交接顺序，才能取出柜内的音片。';}
    if(room==='belfry'){return '楼梯、信件台和报时钟通向不同结局。未完成的房间仍可返回。';}
    return '门厅里藏着两条路。你可以先让线路盘通电，也可以找东西解开展柜。';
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
      Column({space:7}){Text('钟楼博物馆　/　闭馆夜场').fontSize(13).fontColor(GOLD)
        Text('钟楼密室逃脱').fontSize(36).fontWeight(FontWeight.Bold).fontColor(INK)
        Text('解开机关，决定最后一封信的归宿。').fontSize(14).fontColor('#DCDACD')
      }.alignItems(HorizontalAlign.Start).padding(17)
    }.width('100%').height(213).borderRadius(12).clip(true)
  }
  @Builder home(){
    Scroll(){Column({space:13}){
      this.cover()
      ForEach([this.rev],(k: number)=>{
        this.label('展馆开放记录');this.title(this.game.edition<0?'领取你的入场票':'存档 '+(this.book.selected+1)+'　'+(this.game.ending?endingBy(this.game.ending).title:roomName(this.game.room)))
        this.body(this.game.edition<0?'在实景画面中点选物件，也可以使用下方的现场清单。每一步操作都会自动保存。':
          editions[this.game.edition].label+'　·　已记 '+this.game.flags.length+' 项发现　·　已收藏 '+this.book.earned.length+' / 4 结局')
        if(this.ready){
          this.btn(this.game.edition<0?'开始逃脱':(this.game.ending?'查看通关回执':'继续探索'),()=>{if(this.game.edition<0){this.openSlot(this.book.selected);}else{this.navigate('play');}})
          Action({label:'存档管理',detail:'三个独立位置，可另开路线',go:()=>this.navigate('slots')})
          Action({label:'结局收藏',detail:'已解锁 '+this.book.earned.length+' / 4',go:()=>this.navigate('album')})
        }else if(!this.busy){
          this.btn('重新读取',()=>this.load());Action({label:'重置全部记录',go:()=>{this.pending='reset';}})
        }
      },(n: number)=>n.toString())
      this.feedback()
    }.padding(16).width('100%').alignItems(HorizontalAlign.Start)}.height('100%').width('100%').backgroundColor(BG).align(Alignment.TopStart)
  }
  @Builder roomArt(){
    Stack({alignContent:Alignment.TopStart}){
      Image(this.img(this.game.room)).width('100%').height('100%').objectFit(ImageFit.Fill)
      Row().width('100%').height('100%').backgroundColor(this.lamp?'#24101822':'#70101C26')
      ForEach(spots(this.game.room),(p: Spot,i: number)=>{
        Button((i+1).toString(),{type:ButtonType.Circle}).width(34).height(34).fontSize(15).fontWeight(FontWeight.Bold)
          .fontColor('#FFE0AB').backgroundColor('#D5202824').border({width:1.7,color:'#E8BC77'})
          .position({x:p.x+'%',y:p.y+'%'}).translate({x:-17,y:-17}).accessibilityText('检查'+p.title).onClick(()=>this.command('look',p.id))
      },(p: Spot)=>p.id)
    }.aspectRatio(1.53).width('100%').borderRadius(10).clip(true)
  }
  @Builder room(){
    Row(){Text(roomName(this.game.room)).fontSize(28).fontWeight(FontWeight.Bold).fontColor(INK).layoutWeight(1)
      Button(this.lamp?'收起提灯':'点亮提灯',{type:ButtonType.Normal}).height(36).fontSize(12).fontColor(GOLD)
        .backgroundColor(CARD).borderRadius(6).onClick(()=>{this.lamp=!this.lamp;this.rev++;})
    }.width('100%')
    this.roomArt();this.body(this.intro(this.game.room));this.label('现场物件')
    ForEach(spots(this.game.room),(p: Spot,i: number)=>{
      Action({label:(i+1)+'　'+p.title,detail:this.game.has(p.id)?'已有调查记录':'',go:()=>this.command('look',p.id)})
    },(p: Spot)=>p.id)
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
    if(this.game.has('aligned')){this.body('你从轮毂取出一根铜轴。');this.btn('登上钟面层',()=>this.command('travel','belfry'))}
    else{this.btn('校准刻度',()=>this.command('align'),!this.game.has('bench'))}
  }
  @Builder archivePuzzle(){
    this.body('把三张纸带按值班簿上的时间从早到晚放回柜槽。')
    this.readout(this.game.strips.map((i: number)=>STRIPS[i]).join(' · ')||'—　—　—')
    Row({space:5}){ForEach([2,0,1],(i: number)=>{this.cell(STRIPS[i],()=>this.command('strip',i.toString()),false,this.game.strips.indexOf(i)>=0||this.game.has('sorted'))},(i: number)=>i.toString())}.width('100%')
    if(this.game.has('sorted')){this.body('夹层露出打孔音片，桌上的信也可以取下了。');this.btn('登上钟面层',()=>this.command('travel','belfry'))}
    else{Row({space:6}){this.cell('撤回一张',()=>this.command('undo'),false,!this.game.strips.length);this.cell('锁定顺序',()=>this.command('sort'),true,!this.game.has('ledger')||this.game.strips.length!==3)}.width('100%')}
  }
  @Builder endButton(id: string,label: string){
    Action({label:label,detail:endLock(this.game,id)||'确认后，本轮结束',locked:endLock(this.game,id)!=='',go:()=>{this.pending='end:'+id;}})
  }
  @Builder focus(){
    this.label(roomName(this.game.room));this.title(spotBy(this.game.room,this.game.focus).title)
    if(this.game.focus==='drawer'){this.body('抽屉底压着一张透明描片，三处镂空还沾着铜粉。你把它收进背包。');this.btn('查看背包',()=>this.navigate('bag'))}
    else if(this.game.focus==='plaque'){this.body('展签上有三个刻着数值的图案，背面夹着一张方格底纸。你收下了格纸。');this.readout(editions[this.game.edition].legend());this.btn('查看背包',()=>this.navigate('bag'))}
    else if(this.game.focus==='panel'){this.circuit()}
    else if(this.game.focus==='cabinet'){this.keypad()}
    else if(this.game.focus==='bench'){this.body('图纸边缘写着三个检修窗口的目标刻度。背面还有报时钟后来补上的最后两拍。');this.readout(editions[this.game.edition].gears.join(' / '));this.label('后半段　'+beatText(editions[this.game.edition].beat.slice(2)))}
    else if(this.game.focus==='gears'){this.gearPuzzle()}
    else if(this.game.focus==='stairs'){this.body('一架铸铁旋梯通向表盘背面。传动盘需要先对齐。');this.btn('登上钟面层',()=>this.command('travel','belfry'),!openRoom(this.game,'belfry'))}
    else if(this.game.focus==='ledger'){this.body('旧值班簿夹着三张登记条，墨迹旁留有报时用的前两拍。');this.readout(editions[this.game.edition].logbook());this.label('前半段　'+beatText(editions[this.game.edition].beat.slice(0,2)))}
    else if(this.game.focus==='sort'){this.archivePuzzle()}
    else if(this.game.focus==='letter'){
      this.body(!this.game.has('letter')?'信封被纸带柜的黄铜压条扣着。先整理三张纸带。':this.game.has('opened')?'“我修过这座钟。若它还能走，请替我写上名字。”落款是周棠。':'你取得一封盖着蜡印的来信。可以原封寄回，也可以拆开寻找作者。')
      if(this.game.has('letter')&&!this.game.has('opened')){this.btn('拆开来信',()=>{this.pending='unseal';})}
    }
    else if(this.game.focus==='exit'){this.body('这扇楼梯门由机芯联动开启。穿过它，就能完成这场逃脱。');this.endButton('stairs','从楼梯离场')}
    else if(this.game.focus==='mail'){this.body('展览有两个收件处。家属收信箱保留来信的原貌；署名登记台会将作者写入公开展签。');this.endButton('sealed','原封寄回家属');this.endButton('named','登记并公开署名')}
    else if(this.game.focus==='bell'){
      this.body(this.game.has('master')?'报时轮已就位。根据值班簿和工作台的两半记录，依次输入四拍。':'钟架少了一套报时轮。分别探索机芯室和档案室，取得可组装的两个零件。')
      this.readout(beatText(this.game.beats)||'—　—　—　—')
      Row({space:6}){this.cell('短拍',()=>this.command('beat','0'),false,!this.game.has('master')||this.game.beats.length>=4);this.cell('长拍',()=>this.command('beat','1'),false,!this.game.has('master')||this.game.beats.length>=4);this.cell('退一拍',()=>this.command('undo'),false,!this.game.beats.length)}.width('100%')
      this.btn('敲响报时钟',()=>{this.pending='end:chime';},!this.game.has('master')||this.game.beats.length!==4)
    }
    this.feedback();this.hint()
    Action({label:'回到现场',go:()=>this.command('back')})
  }
  @Builder receipt(){
    this.label('钟楼通关回执　/　'+editions[this.game.edition].label);this.title(endingBy(this.game.ending).title)
    this.body(endingBy(this.game.ending).story);this.readout('提示 '+totalHints(this.game)+'　·　试错 '+this.game.errors)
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
    this.title('楼层地图');this.body('机芯室和档案室从门厅分叉，两条路线都能抵达钟面层。已开放的房间可以随时往返。')
    ForEach(ROOM_IDS,(r: string)=>{
      Action({label:roomName(r)+(r===this.game.room?'　·　当前位置':''),detail:openRoom(this.game,r)?'可前往':
        (r==='works'?'解开门厅线路盘':r==='archive'?'解开门厅玻璃展柜':'完成传动盘或整理纸带'),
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
    if(this.game.has('plaque')){this.label('展签');this.body(editions[this.game.edition].legend())}
    if(this.game.has('overlay')){this.label('透明叠片');this.body(editions[this.game.edition].ribbon())}
    if(this.game.has('bench')){this.label('工作台图纸');this.body('刻度 '+editions[this.game.edition].gears.join(' / ')+'　后两拍 '+beatText(editions[this.game.edition].beat.slice(2)))}
    if(this.game.has('ledger')){this.label('值班簿');this.body(editions[this.game.edition].logbook()+'　前两拍 '+beatText(editions[this.game.edition].beat.slice(0,2)))}
    Divider().color(EDGE);this.label('发现顺序')
    if(!this.game.flags.length){this.body('检查现场后，这里会自动记录发现。')}
    ForEach(this.game.flags,(f: string,i: number)=>{this.body((i+1)+'　'+milestone(f))},(f: string)=>f)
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
          ForEach([this.rev+'/'+this.selectedItem+'/'+this.msg],(k: string)=>{
            if(name==='map'){this.map()}else if(name==='bag'){this.bag()}else if(name==='notes'){this.notes()}else if(name==='slots'){this.slots()}else{this.album()}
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
