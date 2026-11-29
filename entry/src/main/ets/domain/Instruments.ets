import { SYMBOLS, editions } from './Catalog';

export const DIRECTIONS: string[] = ['北','东北','东','东南','南','西南','西','西北'];
export const TONES: string[] = ['低','中','高'];
export const PERIODS: number[] = [3,4,5];
export const RINGS: string[] = ['外环','中环','内环'];

export function mass(values: number[]): number {
  return values.reduce((sum: number, n: number) => sum + n, 0);
}
export function moment(values: number[]): number {
  return values.reduce((sum: number, n: number, i: number) => sum + n * (i + 1), 0);
}
export function tones(values: number[]): string {
  return values.map((n: number) => TONES[n]).join(' · ');
}

export class Instruments {
  weights: number[];
  zero: number;
  sky: number[];
  shifts: number[];
  lowRoll: number[];
  starRoll: number[];
  marks: number[];
  constructor(weights: number[], zero: number, sky: number[], shifts: number[],
    lowRoll: number[], starRoll: number[], marks: number[]) {
    this.weights = weights; this.zero = zero; this.sky = sky; this.shifts = shifts;
    this.lowRoll = lowRoll; this.starRoll = starRoll; this.marks = marks;
  }
  balanceCorrect(values: number[]): boolean {
    return values.length === 3 && mass(values) === mass(this.weights) && moment(values) === moment(this.weights);
  }
  plateText(): string {
    return '总重 '+mass(this.weights)+' 格　·　力矩表毛读数 '+(moment(this.weights)+this.zero);
  }
  atlasText(): string {
    return SYMBOLS.map((glyph: string,i: number) => glyph+'在'+DIRECTIONS[this.sky[i]]).join('　');
  }
  offsetsText(): string {
    return RINGS.map((ring: string,i: number) => ring+(this.shifts[i]>0?' +':' ')+this.shifts[i]).join('　');
  }
  bearings(edition: number): number[] {
    return editions[edition].order.map((glyph: number,i: number) => (this.sky[glyph]+this.shifts[i]+8)%8);
  }
  melody(first: string): number[] {
    const sequence: number[]=[];
    for(let i=0;i<3;i++){
      const low=this.lowRoll[i];const high=this.starRoll[2-i];
      if(first==='power'){sequence.push(low,high);}else{sequence.push(high,low);}
    }
    return sequence;
  }
  scoreText(first: string): string {
    return '井谱从左读，星谱从右读。每一列各取一音。先开的检修门决定领奏：本轮每列先'+
      (first==='power'?'井音，后星音。':'星音，后井音。');
  }
  timeCorrect(minute: number): boolean {
    return Number.isInteger(minute) && minute>=0 && minute<60 &&
      PERIODS.every((cycle: number,i: number) => minute%cycle===this.marks[i]);
  }
  answerMinute(): number {
    for(let minute=0;minute<60;minute++){if(this.timeCorrect(minute)){return minute;}}
    return -1;
  }
}
export const instruments: Instruments[]=[
  new Instruments([3,1,4],2,[1,4,6],[1,-2,2],[0,2,1],[2,0,1],[2,3,2]),
  new Instruments([2,4,1],3,[6,0,3],[-1,2,1],[1,0,2],[0,2,1],[1,2,4]),
  new Instruments([4,1,3],4,[3,6,1],[2,-1,-2],[2,1,0],[1,0,2],[0,1,1])
];
