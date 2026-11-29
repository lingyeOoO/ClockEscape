import { Spot, spotBy } from '../domain/Catalog';

@Component
export struct ObjectDetail {
  @Prop artwork: Resource = $r('app.media.foyer');
  @Prop roomId: string = 'foyer';
  @Prop objectId: string = 'drawer';
  @State private widthVp: number = 0;
  private readonly heightVp: number = 105;
  private target(): Spot { return spotBy(this.roomId,this.objectId); }
  private imageWidth(): number {
    const box=this.target();
    return Math.max(this.widthVp,Math.min(this.widthVp*2.8,
      Math.min(this.widthVp*85/Math.max(1,box.right-box.left),this.heightVp*1.51*100/Math.max(1,box.bottom-box.top))));
  }
  private cropOffset(horizontal: boolean): number {
    const spot=this.target();const view=horizontal?this.widthVp:this.heightVp;
    const size=horizontal?this.imageWidth():this.imageWidth()/1.51;
    const center=horizontal?(spot.right+spot.left)/200:(spot.bottom+spot.top)/200;
    return Math.max(view-size,Math.min(0,view/2-size*center));
  }
  build(){
    Stack({alignContent:Alignment.TopStart}){
      if(this.widthVp>0){Image(this.artwork).width(this.imageWidth()).height(this.imageWidth()/1.51)
        .objectFit(ImageFit.Fill).position({x:this.cropOffset(true),y:this.cropOffset(false)})
        .accessibilityText(this.target().title+'局部')}
    }.height(this.heightVp).width('100%').clip(true).borderRadius(7)
     .onSizeChange((oldSize: SizeOptions,newSize: SizeOptions)=>{const w=Number(newSize.width);if(w>0&&w!==this.widthVp){this.widthVp=w;}})
  }
}
