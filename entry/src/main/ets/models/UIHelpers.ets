import { ToneStyle } from './AppState';

/**
 * UI 辅助工具类
 */
export class UIHelpers {
  
  /**
   * 获取正面色调样式
   */
  static getTonePositive(): ToneStyle {
    return { text: '#1E9D65', background: '#E6F7EF' };
  }
  
  /**
   * 获取警告色调样式
   */
  static getToneWarning(): ToneStyle {
    return { text: '#FF944D', background: '#FFF0E5' };
  }
  
  /**
   * 获取危险色调样式
   */
  static getToneDanger(): ToneStyle {
    return { text: '#E74C3C', background: '#FDEEEF' };
  }
  
  /**
   * 获取信息色调样式
   */
  static getToneInfo(): ToneStyle {
    return { text: '#4F6EF7', background: '#EEF2FF' };
  }
  
  /**
   * 根据状态获取色调样式
   */
  static getStatusTone(status: string | undefined): ToneStyle {
    if (!status || status.length === 0) {
      return UIHelpers.getToneInfo();
    }
    
    const normalized = status.toLowerCase();
    if (normalized === 'online' || normalized === 'enabled' || normalized === 'active') {
      return UIHelpers.getTonePositive();
    }
    if (normalized === 'offline' || normalized === 'disabled') {
      return UIHelpers.getToneDanger();
    }
    if (normalized === 'paused') {
      return UIHelpers.getToneWarning();
    }
    
    return UIHelpers.getToneInfo();
  }
  
  /**
   * 根据警告级别获取色调样式
   */
  static getAlertTone(level: string): ToneStyle {
    const normalized = level ? level.toLowerCase() : '';
    if (normalized === 'critical' || normalized === 'high') {
      return UIHelpers.getToneDanger();
    }
    if (normalized === 'warning' || normalized === 'medium') {
      return UIHelpers.getToneWarning();
    }
    if (normalized === 'info' || normalized === 'low') {
      return UIHelpers.getToneInfo();
    }
    return UIHelpers.getToneInfo();
  }
  
  /**
   * 格式化状态标签
   */
  static formatStatusLabel(status: string | undefined): string {
    if (!status || status.length === 0) {
      return '未知状态';
    }
    
    const normalized = status.toLowerCase();
    const statusMap: Record<string, string> = {
      'online': '在线',
      'offline': '离线',
      'enabled': '启用',
      'disabled': '禁用',
      'active': '活跃',
      'inactive': '非活跃',
      'paused': '已暂停'
    };
    
    return statusMap[normalized] || UIHelpers.capitalizeWords(status);
  }
  
  /**
   * 格式化警告级别标签
   */
  static formatAlertLevelLabel(level: string): string {
    if (!level || level.length === 0) {
      return '提醒';
    }
    
    const normalized = level.toLowerCase();
    const levelMap: Record<string, string> = {
      'critical': '高优先级',
      'high': '高优先级',
      'warning': '警告',
      'medium': '警告',
      'info': '提醒',
      'low': '提醒'
    };
    
    return levelMap[normalized] || UIHelpers.capitalizeWords(level);
  }
  
  /**
   * 格式化任务状态标签
   */
  static formatTaskStatusLabel(status: string): string {
    if (!status || status.length === 0) {
      return '未知';
    }
    
    const normalized = status.toLowerCase();
    const statusMap: Record<string, string> = {
      'pending': '待执行',
      'running': '执行中',
      'completed': '已完成',
      'failed': '失败',
      'cancelled': '已取消'
    };
    
    return statusMap[normalized] || UIHelpers.capitalizeWords(status);
  }
  
  /**
   * 格式化医疗状态标签
   */
  static formatMedicalStatusLabel(status: string): string {
    if (!status || status.length === 0) {
      return '正常';
    }
    
    const normalized = status.toLowerCase();
    const statusMap: Record<string, string> = {
      'normal': '正常',
      'warning': '注意',
      'critical': '紧急',
      'recovered': '已恢复'
    };
    
    return statusMap[normalized] || UIHelpers.capitalizeWords(status);
  }
  
  /**
   * 美化键名
   */
  static beautifyKey(value: string | undefined): string {
    if (!value || value.length === 0) {
      return '未知';
    }
    const replaced = value.replace(/[_-]/g, ' ');
    return UIHelpers.capitalizeWords(replaced);
  }
  
  /**
   * 首字母大写
   */
  static capitalize(str: string): string {
    if (!str || str.length === 0) return str;
    return str.charAt(0).toUpperCase() + str.slice(1).toLowerCase();
  }
  
  /**
   * 单词首字母大写
   */
  static capitalizeWords(value: string): string {
    return value.split(/\s+/).map((part: string) => UIHelpers.capitalize(part)).join(' ');
  }
  
  /**
   * 格式化计划克数标签
   */
  static formatPlanGramLabel(grams: number | undefined): string {
    if (!grams || grams <= 0) {
      return '未设置';
    }
    return `${grams}g`;
  }

  // 添加视图中使用的方法别名
  static formatStatus = UIHelpers.formatStatusLabel;
  static getToneByStatus = UIHelpers.getStatusTone;
  static getToneByAlertLevel = UIHelpers.getAlertTone;
  static formatAlertLevel = UIHelpers.formatAlertLevelLabel;
  static formatPlanGram = UIHelpers.formatPlanGramLabel;
  static formatMedicalStatus = UIHelpers.formatMedicalStatusLabel;
  static getToneByMedicalStatus = UIHelpers.getStatusTone;
  static getToneStyleByAlertLevel = UIHelpers.getAlertTone;
}