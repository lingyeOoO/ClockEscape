export const BG: string='#101B1C';
export const CARD: string='#192728';
export const INK: string='#F3EADD';
export const SUB: string='#B3BEB9';
export const GOLD: string='#EDBE78';
export const EDGE: string='#344644';
export const MINT: string='#77D6B5';

@Component
export struct Bar {
  @Prop title: string=''; back: ()=>void=()=>{};
  build(){Row(){Button('‹ 返回',{type:ButtonType.Normal}).fontSize(15).fontColor(GOLD).backgroundColor(BG).height(44).onClick(()=>this.back())
    Blank();Text(this.title).fontSize(16).fontWeight(FontWeight.Medium).fontColor(INK);Blank();Blank().width(60)
  }.width('100%').padding({left:3,right:6}).backgroundColor(BG)}
}
@Component
export struct Action {
  @Prop label: string='';@Prop detail: string='';@Prop locked: boolean=false;go:()=>void=()=>{};
  build(){Button({type:ButtonType.Normal}){
    Row({space:8}){Column({space:3}){Text(this.label).fontSize(16).fontColor(this.locked?SUB:INK).fontWeight(FontWeight.Medium)
      if(this.detail){Text(this.detail).fontSize(12).fontColor(SUB).lineHeight(17)}
    }.alignItems(HorizontalAlign.Start).layoutWeight(1)
    Text(this.locked?'—':'›').fontSize(21).fontColor(this.locked?SUB:GOLD)
    }.width('100%').padding({left:13,right:13,top:10,bottom:10})
  }.width('100%').height('auto').backgroundColor(CARD).borderRadius(9).border({width:1,color:EDGE}).enabled(!this.locked).opacity(1).onClick(()=>this.go())}
}
@Component
export struct StripButton {
  @Prop label: string='';@Prop active: boolean=false;@Prop locked: boolean=false;go:()=>void=()=>{};
  build(){Button(this.label,{type:ButtonType.Normal}).fontSize(14).fontWeight(FontWeight.Medium)
    .fontColor(this.locked?'#92A29C':(this.active?'#172321':INK))
    .backgroundColor(this.active&&!this.locked?GOLD:CARD).height(43).width('100%').borderRadius(7)
    .border({width:1,color:this.active&&!this.locked?GOLD:EDGE}).enabled(!this.locked).opacity(1).onClick(()=>this.go())}
}
@Component
export struct WireTile {
  @Prop ports: number=0;@Prop lit: boolean=false;@Prop locked: boolean=false;@Prop name: string='';turn:()=>void=()=>{};
  private ink(): string{return this.lit?MINT:'#8C9C99';}
  build(){Button({type:ButtonType.Normal}){
    Stack({alignContent:Alignment.TopStart}){
      if((this.ports&1)!==0){Rect().width(6).height('52%').fill(this.ink()).position({x:'50%',y:'0%'}).translate({x:-3})}
      if((this.ports&2)!==0){Rect().width('52%').height(6).fill(this.ink()).position({x:'50%',y:'50%'}).translate({y:-3})}
      if((this.ports&4)!==0){Rect().width(6).height('52%').fill(this.ink()).position({x:'50%',y:'50%'}).translate({x:-3})}
      if((this.ports&8)!==0){Rect().width('52%').height(6).fill(this.ink()).position({x:'0%',y:'50%'}).translate({y:-3})}
      Circle().width(12).height(12).fill(this.ink()).position({x:'50%',y:'50%'}).translate({x:-6,y:-6})
    }.width('100%').height('100%')
  }.width('100%').height(61).padding(0).backgroundColor(this.lit?'#214438':'#263435').borderRadius(5)
    .border({width:1,color:this.lit?'#497361':EDGE}).accessibilityText(this.name).enabled(!this.locked).opacity(1).onClick(()=>this.turn())}
}
