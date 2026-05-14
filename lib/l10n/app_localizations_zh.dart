// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'CampusTodo';

  @override
  String get commonSave => '保存';

  @override
  String get commonCancel => '取消';

  @override
  String get commonClose => '关闭';

  @override
  String get commonDelete => '删除';

  @override
  String get commonHide => '收起';

  @override
  String get commonShow => '展开';

  @override
  String get commonToday => '今天';

  @override
  String get commonTomorrow => '明天';

  @override
  String get commonYesterday => '昨天';

  @override
  String get authUnknownError => '操作失败，请稍后重试。';

  @override
  String get authInvalidCredentials => '邮箱或密码不正确。';

  @override
  String get authEmailNotConfirmed => '邮箱尚未完成验证，请先检查邮件。';

  @override
  String get authUserAlreadyRegistered => '该邮箱已注册，请直接登录。';

  @override
  String get authWeakPassword => '密码强度不足，请至少输入 6 位字符。';

  @override
  String get authInvalidEmail => '请输入有效的邮箱地址。';

  @override
  String get authNetworkError => '网络异常，请检查连接后重试。';

  @override
  String get loginTagline => '用 AI 帮你掌控校园截止日期';

  @override
  String get loginEmailLabel => '邮箱';

  @override
  String get loginEmailHint => 'your.name@university.edu';

  @override
  String get loginEmailRequired => '请输入邮箱。';

  @override
  String get loginEmailInvalid => '请输入有效的邮箱地址。';

  @override
  String get loginPasswordLabel => '密码';

  @override
  String get loginPasswordHint => '请输入密码';

  @override
  String get loginPasswordRequired => '请输入密码。';

  @override
  String get loginPasswordTooShort => '密码至少需要 6 位字符。';

  @override
  String get loginForgotPassword => '忘记密码？';

  @override
  String get loginSubmit => '登录';

  @override
  String get loginDivider => '或';

  @override
  String get loginJoinClass => '加入班级';

  @override
  String get loginNoAccount => '还没有账号？';

  @override
  String get loginCreateAccount => '创建账号';

  @override
  String get loginPrivacyNotice => '继续即表示你同意我们的 AI 隐私政策';

  @override
  String get registerTitle => '创建账号';

  @override
  String get registerSubtitle => '设置你的 CampusTodo 资料';

  @override
  String get registerNameLabel => '姓名';

  @override
  String get registerNameHint => '你的显示名称';

  @override
  String get registerNameRequired => '请输入姓名。';

  @override
  String get registerEmailLabel => '邮箱';

  @override
  String get registerEmailHint => 'your.name@university.edu';

  @override
  String get registerEmailRequired => '请输入邮箱。';

  @override
  String get registerEmailInvalid => '请输入有效的邮箱地址。';

  @override
  String get registerPasswordLabel => '密码';

  @override
  String get registerPasswordHint => '至少 6 位字符';

  @override
  String get registerPasswordRequired => '请输入密码。';

  @override
  String get registerPasswordTooShort => '密码至少需要 6 位字符。';

  @override
  String get registerSubmit => '创建账号';

  @override
  String get registerHasAccount => '已有账号？去登录';

  @override
  String get registerSuccessPendingConfirmation => '注册成功，请先完成邮箱验证后再登录。';

  @override
  String get onboardingTitle => '掌控你的校园节奏';

  @override
  String get onboardingSubtitle => '更聪明地捕获、整理并同步你的校园任务。';

  @override
  String get onboardingGetStarted => '开始使用';

  @override
  String get onboardingSignIn => '登录';

  @override
  String get onboardingTermsNotice => '继续即表示你同意我们的服务条款';

  @override
  String get onboardingFeatureCaptureTitle => 'AI 任务捕获';

  @override
  String get onboardingFeatureCaptureSubtitle => '把群消息、截图和课程通知快速转成待办。';

  @override
  String get onboardingFeatureSpacesTitle => '共享空间';

  @override
  String get onboardingFeatureSpacesSubtitle => '加入班级或学习小组，与同学同步截止日期。';

  @override
  String get onboardingFeatureReminderTitle => '不错过任何截止日期';

  @override
  String get onboardingFeatureReminderSubtitle => '智能提醒和逾期预警帮你盯住每场考试与作业。';

  @override
  String get todayOverdue => '逾期';

  @override
  String get todayNoOverdueTasks => '当前没有逾期任务';

  @override
  String get todayAddTask => '添加任务';

  @override
  String get todayNoTasksToday => '今天暂无任务';

  @override
  String get todayCapture => '捕获任务';

  @override
  String get todayNoCompletedTasks => '还没有已完成任务';

  @override
  String todayCompletedCount(Object count) {
    return '已完成（$count）';
  }

  @override
  String todaySharedPending(Object count) {
    return '还有 $count 条共享任务待处理';
  }

  @override
  String get todaySharedPendingSubtitle => '来自班级与设计小组的新任务';

  @override
  String get captureTitle => '捕获任务';

  @override
  String get captureSubtitle => '选择你希望的录入方式';

  @override
  String get capturePhoto => '拍照';

  @override
  String get captureGallery => '相册';

  @override
  String get capturePasteText => '粘贴文本';

  @override
  String get capturePasteTextSubtitle => '从 QQ、微信或网页内容中提取任务';

  @override
  String get captureVoiceInput => '语音输入';

  @override
  String get captureVoiceInputSubtitle => '直接说出任务内容';

  @override
  String get captureManualEntry => '手动录入';

  @override
  String get captureManualEntrySubtitle => '自行填写任务详情';

  @override
  String get capturePrivacyNotice => '你的输入会交由 AI 提取标题与截止时间，未经确认不会保存个人内容。';

  @override
  String get captureQuickAddHint => '快速添加，例如：明天交数学作业';

  @override
  String get captureEmptyQuickAdd => '请先输入任务内容。';

  @override
  String get captureMockOcrStarted => '已开始模拟 OCR 识别';

  @override
  String get captureMockVoiceStarted => '已开始模拟语音识别';

  @override
  String get captureTagExam => '考试';

  @override
  String get captureTagAssignment => '作业';

  @override
  String get captureTagMeeting => '会议';

  @override
  String calendarTaskCount(Object count) {
    return '$count 项任务';
  }

  @override
  String get calendarNoTasks => '当天没有任务';

  @override
  String get calendarPickAnotherDay => '换一天看看';

  @override
  String get calendarRescheduleHint => '长按任务可改期到其他日期';

  @override
  String get calendarMonthView => '月视图';

  @override
  String get draftsTitle => '确认草稿';

  @override
  String draftsDetectedCount(Object count) {
    return 'AI 从文本中识别出 $count 项任务';
  }

  @override
  String get draftsNeedsConfirmation => '待确认';

  @override
  String get draftsHighConfidence => '高置信度';

  @override
  String get draftsSourceSummary => '原始内容摘要';

  @override
  String get draftsAddToMyTodo => '加入我的待办';

  @override
  String get draftsPostToSpace => '发布到空间';

  @override
  String get draftsConfirmAll => '确认并全部保存';

  @override
  String get draftsTaskTitle => '任务标题';

  @override
  String get draftsDueDate => '截止日期';

  @override
  String get draftsTime => '时间';

  @override
  String get draftsImportant => '重要';

  @override
  String get draftsNoSourceText => '暂无原始文本。';

  @override
  String get editTaskTitle => '编辑任务';

  @override
  String get editTaskCourse => '课程';

  @override
  String get editTaskImportant => '重要';

  @override
  String get editTaskCompleted => '已完成';

  @override
  String get editTaskPending => '待完成';

  @override
  String get editTaskDeadline => '截止时间';

  @override
  String get editTaskReminders => '提醒';

  @override
  String get editTaskReminderValue => '提前 1 天、提前 2 小时';

  @override
  String get editTaskNotes => '备注';

  @override
  String get editTaskNoNotes => '暂无备注';

  @override
  String get editTaskSourceContext => '来源上下文';

  @override
  String get editTaskSourceLabel => '提取自 QQ 群通知';

  @override
  String get editTaskNoSourceText => '暂无原始文本。';
}
