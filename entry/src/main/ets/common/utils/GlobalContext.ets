import common from '@ohos.app.ability.common';

export class GlobalContext {
  private static context?: common.UIAbilityContext;
  private static avoidInset: number = 0;

  static setContext(ctx: common.UIAbilityContext): void {
    GlobalContext.context = ctx;
  }

  static getContext(): common.UIAbilityContext | undefined {
    return GlobalContext.context;
  }

  static setAvoidInset(top: number): void {
    GlobalContext.avoidInset = top;
  }

  static getAvoidInset(): number {
    return GlobalContext.avoidInset;
  }
}
