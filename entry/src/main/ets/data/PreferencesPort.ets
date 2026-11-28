import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { TextPort } from '../domain/Store';
export class PreferencesPort implements TextPort {
  private context: common.UIAbilityContext;
  constructor(context: common.UIAbilityContext){this.context=context;}
  private async handle(): Promise<preferences.Preferences>{
    return preferences.getPreferences(this.context,{name:'clocktower_escape'});
  }
  async read(): Promise<string>{
    const h=await this.handle();const data=await h.get('museum_book','');
    if(typeof data!=='string'){throw new Error('存档内容类型错误');}return data;
  }
  async write(value: string): Promise<void>{const h=await this.handle();await h.put('museum_book',value);await h.flush();}
}
