import { Spot, spots } from '../domain/Catalog';
import { sceneHit } from '../domain/SceneHit';

@Component
export struct RoomScene {
  @Prop roomId: string = 'foyer';
  @Prop artwork: Resource = $r('app.media.foyer');
  @Prop lampOn: boolean = false;
  inspect: (id: string) => void = () => {};
  private canvas: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));
  @State private stageWidth: number = 0;
  @State private enlarged: boolean = false;
  private pan: Scroller = new Scroller();
  private available: boolean = false;
  private active?: Spot;

  private paint(): void {
    if (!this.available) {
      return;
    }
    const ctx = this.canvas;
    const width = ctx.width;
    const height = ctx.height;
    ctx.clearRect(0, 0, width, height);
    const object = this.active;
    if (!object || width <= 0 || height <= 0) {
      return;
    }
    const outline = object.outline;
    ctx.save();
    ctx.beginPath();
    ctx.moveTo(outline[0] * width / 100, outline[1] * height / 100);
    for (let i = 2; i < outline.length; i += 2) {
      ctx.lineTo(outline[i] * width / 100, outline[i + 1] * height / 100);
    }
    ctx.closePath();
    ctx.fillStyle = 'rgba(254, 197, 103, 0.19)';
    ctx.fill();
    ctx.lineJoin = 'round';
    ctx.shadowColor = '#FFC87A';
    ctx.shadowBlur = 5;
    ctx.lineWidth = 1.5;
    ctx.strokeStyle = '#FFDA98';
    ctx.stroke();
    ctx.restore();

    // Place the name on the picture, away from the object and inside the frame.
    ctx.save();
    ctx.font = '14px sans-serif';
    const tagWidth = Math.min(width - 8, Math.ceil(ctx.measureText(object.title).width) + 18);
    const tagHeight = 24;
    const center = (object.left + object.right) * width / 200;
    const x = Math.max(4, Math.min(center - tagWidth / 2, width - tagWidth - 4));
    const above = object.top * height / 100 - tagHeight - 4;
    const y = above >= 4 ? above : Math.min(height - tagHeight - 4, object.bottom * height / 100 + 4);
    ctx.fillStyle = '#17201E';
    ctx.fillRect(x, y, tagWidth, tagHeight);
    ctx.fillStyle = '#F2C887';
    ctx.fillRect(x, y, 2, tagHeight);
    ctx.fillStyle = '#FFEDCB';
    ctx.textBaseline = 'middle';
    ctx.textAlign = 'center';
    ctx.fillText(object.title, x + tagWidth / 2 + 1, y + tagHeight / 2);
    ctx.restore();
  }

  private pointAt(x: number, y: number, reach: number): Spot | undefined {
    if (!this.available) {
      return undefined;
    }
    return sceneHit(spots(this.roomId), x, y, this.canvas.width, this.canvas.height, reach);
  }

  private highlight(object?: Spot): void {
    if (this.active !== object) {
      this.active = object;
      this.paint();
    }
  }

  private touch(event: TouchEvent): void {
    if (event.source === SourceType.Mouse) {
      return;
    }
    if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      this.highlight();
    } else if (event.touches.length > 0) {
      this.highlight(this.pointAt(event.touches[0].x, event.touches[0].y, 10));
    }
  }

  @Builder picture() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image(this.artwork).width('100%').height('100%').objectFit(ImageFit.Fill)
        .hitTestBehavior(HitTestMode.None)
      Row().width('100%').height('100%').backgroundColor(this.lampOn ? '#24101822' : '#70101C26')
        .hitTestBehavior(HitTestMode.None)
      Canvas(this.canvas).width('100%').height('100%')
        .onReady(() => {
          this.available = true;
          this.paint();
        })
        .onSizeChange(() => this.paint())
        .hoverEffect(HoverEffect.None)
        .onHover((entered: boolean, event: HoverEvent) => {
          if (!entered) {
            this.highlight();
          } else if (event.x !== undefined && event.y !== undefined) {
            this.highlight(this.pointAt(event.x, event.y, 5));
          }
        })
        .onMouse((event: MouseEvent) => this.highlight(this.pointAt(event.x, event.y, 5)))
        .onTouch((event: TouchEvent) => this.touch(event))
        .onClick((event: ClickEvent) => {
          const object = this.pointAt(event.x, event.y, event.source === SourceType.Mouse ? 5 : 10);
          if (object) {
            this.highlight();
            this.inspect(object.id);
          }
        })
        .accessibilityText('可调查的房间原画。文字调查位于手记。')
    }.width(this.stageWidth*(this.enlarged?1.60:1)).height(this.stageWidth*(this.enlarged?1.60:1)/1.51).clip(true)
  }
  build() {
    Column({space:4}){
      if(this.stageWidth>0){
        Scroll(this.pan){this.picture()}.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)
          .width('100%').height(this.stageWidth*(this.enlarged?1.60:1)/1.51).align(Alignment.Start)
          .borderRadius(9).clip(true).edgeEffect(EdgeEffect.None)
      }
      Row(){
        Text(this.enlarged?'横向拖动画面，点物件调查':'点击画中物件调查').fontSize(12).fontColor('#A8B7B1').layoutWeight(1)
        Button(this.enlarged?'还原全景':'放大观察',{type:ButtonType.Normal}).height(36).fontSize(13)
          .fontColor('#EDBE78').backgroundColor('#192728').borderRadius(6).onClick(()=>{
            this.highlight();this.enlarged=!this.enlarged;
            if(!this.enlarged){this.pan.scrollEdge(Edge.Start);}
          })
      }.width('100%')
    }.width('100%').onSizeChange((oldSize: SizeOptions,newSize: SizeOptions)=>{
      const width=Number(newSize.width);
      if(width>0&&Math.abs(width-this.stageWidth)>0.5){this.stageWidth=width;}
    })
  }
}
