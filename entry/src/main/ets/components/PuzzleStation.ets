import { DIRECTIONS, RINGS, TONES, instruments, mass, moment, tones } from '../domain/Instruments';
import { Game } from '../domain/Game';
import { CARD, GOLD, EDGE, INK, SUB, StripButton } from './Kit';

@Component
struct MinuteDial {
  @Prop minute: number = -1;
  @Prop locked: boolean = false;
  choose: (n: number) => void = () => {};
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));
  private draw(): void {
    const c=this.ctx;const cx=c.width/2;const cy=c.height/2;const r=Math.min(cx,cy)-9;
    if(r<8){return;}
    c.clearRect(0,0,c.width,c.height);c.beginPath();c.arc(cx,cy,r,0,Math.PI*2);
    c.fillStyle='#233330';c.fill();c.strokeStyle='#AE905C';c.lineWidth=2;c.stroke();
    c.textAlign='center';c.textBaseline='middle';c.font='11px sans-serif';
    for(let i=0;i<60;i++){
      const angle=i*Math.PI/30-Math.PI/2;const dx=Math.cos(angle);const dy=Math.sin(angle);const major=i%5===0;
      c.beginPath();c.moveTo(cx+dx*(r-2),cy+dy*(r-2));c.lineTo(cx+dx*(r-(major?11:5)),cy+dy*(r-(major?11:5)));
      c.lineWidth=major?2:1;c.strokeStyle=major?'#E4C38A':'#738D82';c.stroke();
      if(major){c.fillStyle='#F3EADD';c.fillText(i.toString().padStart(2,'0'),cx+dx*(r-21),cy+dy*(r-21));}
    }
    if(this.minute>=0){
      const a=this.minute*Math.PI/30-Math.PI/2;c.beginPath();c.moveTo(cx,cy);c.lineTo(cx+Math.cos(a)*(r-13),cy+Math.sin(a)*(r-13));
      c.lineWidth=3;c.strokeStyle='#F8CA80';c.stroke();
    }
    c.beginPath();c.arc(cx,cy,5,0,Math.PI*2);c.fillStyle='#EDBE78';c.fill();
  }
  build(){
    Canvas(this.ctx).width('100%').height(170).onReady(()=>this.draw()).onSizeChange(()=>this.draw())
      .accessibilityText('校时分针，可点表盘或使用下方微调键')
      .onClick((e: ClickEvent)=>{
        const dx=e.x-this.ctx.width/2;const dy=e.y-this.ctx.height/2;const r=Math.min(this.ctx.width,this.ctx.height)/2-9;
        if(!this.locked&&Math.hypot(dx,dy)>r*0.47&&Math.hypot(dx,dy)<=r+6){
          this.choose((Math.round(Math.atan2(dx,-dy)*30/Math.PI)+60)%60);
        }
      })
  }
}

@Component
export struct PuzzleStation {
  @Prop game: Game = new Game();
  send: (op: string,value: string) => void = () => {};
  @Builder textLine(value: string){Text(value).fontSize(15).lineHeight(22).fontColor(SUB).width('100%')}
  @Builder caption(value: string){Text(value).fontSize(13).fontWeight(FontWeight.Medium).fontColor(GOLD).width('100%')}
  @Builder choiceKey(value: string,op: string,arg: string='',off: boolean=false,lit: boolean=false){
    Column(){StripButton({label:value,locked:off,active:lit,go:()=>this.send(op,arg)})}.layoutWeight(1)
  }
  @Builder go(value: string,op: string,arg: string='',off: boolean=false){
    Button(value,{type:ButtonType.Normal}).width('100%').height(45).borderRadius(7).fontSize(16).fontWeight(FontWeight.Medium)
      .backgroundColor(off?EDGE:GOLD).fontColor(off?SUB:'#202820').enabled(!off).onClick(()=>this.send(op,arg))
  }
  @Builder edits(count: number){
    Row({space:6}){this.choiceKey('撤回一格','undo','',count===0);this.choiceKey('清空','clear','',count===0)}.width('100%')
  }
  @Builder slots(values: number[],labels: string[],names: string[]){
    Row({space:5}){ForEach(labels,(s: string,i: number)=>{
      Column({space:4}){Text(s).fontSize(12).fontColor(SUB)
        Text(i<values.length?(names.length?names[values[i]]:values[i].toString()):'—')
          .fontSize(19).fontWeight(FontWeight.Medium).fontColor(i<values.length?GOLD:SUB)
      }.padding(7).layoutWeight(1).borderRadius(6).backgroundColor('#25332E')
    },(s: string)=>s)}.width('100%')
  }
  @Builder balancePuzzle(){
    this.textLine('三只挂钩距轴心分别为 1、2、3 格。每枚砝码只可用一次，按内、中、外依次挂入。')
    this.slots(this.game.weights,['内钩 ×1','中钩 ×2','外钩 ×3'],[])
    this.caption('当前总重 '+mass(this.game.weights)+'　净力矩 '+moment(this.game.weights))
    if(this.game.has('balanced')){this.textLine('秤梁已稳。右侧谱匣可以打开了。');this.go('返回井室','back')}
    else{
      Row({space:5}){ForEach([1,2,3,4],(n: number)=>{
        this.choiceKey(n+' 格','weight',n.toString(),this.game.weights.indexOf(n)>=0||this.game.weights.length>=3)
      },(n: number)=>n.toString())}.width('100%')
      this.edits(this.game.weights.length)
      this.go('松闸试秤','weigh','',!this.game.has('plate')||this.game.weights.length!==3)
      this.textLine(this.game.has('plate')?instruments[this.game.edition].plateText():'先检查左侧铭牌。')
    }
  }
  @Builder sky(){
    this.textLine('按叠片上的符号依次定位外、中、内环。以北为零，顺时针每过一个方位加一格。值班簿记录了三环修正。')
    this.slots(this.game.stars,RINGS,DIRECTIONS)
    if(this.game.has('charted')){this.textLine('三环合光，桌上的谱卷已经松开。');this.go('返回星图室','back')}
    else{
      ForEach([[7,0,1],[6,-1,2],[5,4,3]],(row: number[])=>{
        Row({space:5}){ForEach(row,(n: number)=>{
          if(n<0){Text(this.game.stars.length===3?'定向完毕':RINGS[this.game.stars.length]).fontSize(13).textAlign(TextAlign.Center).fontColor(GOLD).layoutWeight(1)}
          else{this.choiceKey(DIRECTIONS[n],'star',n.toString(),this.game.stars.length>=3)}
        },(n: number)=>n.toString())}.width('100%')
      },(row: number[])=>row.join())
      this.edits(this.game.stars.length);this.go('对准星光','sight','',!this.game.has('atlas')||this.game.stars.length!==3)
      if(!this.game.has('atlas')){this.textLine('先查看左墙上的星位图。')}
    }
  }
  @Builder pipes(){
    this.textLine('将两份谱带交织成六个音，依次点按音管。两份原谱可以在手记里对照。')
    Text(tones(this.game.notes)||'—　—　—　—　—　—').width('100%').padding(10).textAlign(TextAlign.Center).fontSize(17).fontColor(GOLD).backgroundColor(CARD).borderRadius(6)
    if(this.game.has('tuned')){this.textLine('和声吻合。打孔机上多了一张卡片。');this.go('返回共鸣室','back')}
    else{
      Row({space:8}){ForEach([0,1,2],(i: number)=>{
        Button({type:ButtonType.Normal}){
          Column({space:3}){Row().width(26).height(5).backgroundColor('#F3CE93').borderRadius(2)
            Column().width(19).height(49-i*12).linearGradient({angle:90,colors:[['#806744',0],['#D0AC72',0.45],['#64563F',1]]})
            Text(TONES[i]+'音').fontSize(14).fontColor(INK)
          }.width('100%').justifyContent(FlexAlign.End)
        }.layoutWeight(1).height(94).padding(7).backgroundColor(CARD).borderRadius(7).enabled(this.game.notes.length<6)
         .accessibilityText(TONES[i]+'音管').onClick(()=>this.send('tone',i.toString()))
      },(n: number)=>n.toString())}.width('100%')
      this.edits(this.game.notes.length);this.go('试奏六音','sound','',!this.game.has('score')||this.game.notes.length!==6)
      if(!this.game.has('score')){this.textLine('先读左侧谱架上的总谱。')}
    }
  }
  @Builder clock(){
    this.textLine('点表盘选分钟，或用微调键修正。选定的时刻要同时满足三份齿轮读数。')
    MinuteDial({minute:this.game.minute,locked:this.game.has('synced'),choose:(n: number)=>this.send('minute',n.toString())})
    this.caption('当前分针　'+(this.game.minute<0?'未设置':this.game.minute.toString().padStart(2,'0')+' 分'))
    if(this.game.has('synced')){this.textLine('三轮已归位。去右侧检修门看夹层中的原始存根。');this.go('返回中枢','back')}
    else{
      Row({space:5}){this.choiceKey('−1 分','minute',((Math.max(0,this.game.minute)+59)%60).toString());
        this.choiceKey('归零','minute','0');this.choiceKey('+1 分','minute',((Math.max(0,this.game.minute)+1)%60).toString())}.width('100%')
      this.go('锁定时刻','syncTime','',!this.game.has('legend')||this.game.minute<0)
      if(!this.game.has('legend')){this.textLine('先抄下左侧墙上的校时图例。')}
    }
  }
  build(){Column({space:9}){
    if(this.game.focus==='beam'){this.balancePuzzle()}else if(this.game.focus==='astrolabe'){this.sky()}
    else if(this.game.focus==='organ'){this.pipes()}else{this.clock()}
  }.width('100%').alignItems(HorizontalAlign.Start)}
}
