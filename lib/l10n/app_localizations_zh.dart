// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'allflow';

  @override
  String get commonSave => '保存';

  @override
  String get commonCancel => '取消';

  @override
  String get commonClose => '关闭';

  @override
  String get commonDelete => '删除';

  @override
  String get commonConfirm => '确认';

  @override
  String get commonSearch => '搜索';

  @override
  String get commonHide => '收起';

  @override
  String get commonShow => '展开';

  @override
  String get commonMore => '更多';

  @override
  String get commonToday => '今天';

  @override
  String get navToday => '收集箱';

  @override
  String get navCalendar => '日历';

  @override
  String get inboxWeekPlanTitle => '接下来 7 天';

  @override
  String get inboxWeekReview => '本周回顾';

  @override
  String get inboxOverdueReview => '逾期整理';

  @override
  String get inboxOverdueReviewTooltip => '查看并重新安排逾期任务';

  @override
  String get inboxOverdueReviewFirstUseHint => '可将逾期任务改到新日期或顺延到明天。';

  @override
  String get inboxQuickCaptureFirstUseHint => '点此快速记下任务';

  @override
  String get inboxSelectTasks => '选择';

  @override
  String inboxSelectTask(String title) {
    return '选择任务 $title';
  }

  @override
  String inboxDeselectTask(String title) {
    return '取消选择任务 $title';
  }

  @override
  String inboxSelectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get inboxSelectAllTasks => '全选';

  @override
  String get inboxClearTaskSelection => '取消全选';

  @override
  String get inboxBatchComplete => '完成';

  @override
  String get inboxBatchReschedule => '改期';

  @override
  String get inboxBatchDelete => '删除';

  @override
  String inboxBatchCompleteSuccess(int count) {
    return '已完成 $count 项任务。';
  }

  @override
  String inboxBatchRescheduleSuccess(int count) {
    return '已改期 $count 项任务。';
  }

  @override
  String inboxBatchDeleteSuccess(int count) {
    return '已删除 $count 项任务。';
  }

  @override
  String inboxBatchPartial(int success, int failed) {
    return '成功处理 $success 项，$failed 项失败，可重试。';
  }

  @override
  String inboxBatchUndoSuccess(int count) {
    return '已撤销 $count 项任务的完成操作。';
  }

  @override
  String inboxBatchUndoPartial(int restored, int failed) {
    return '已完整撤销 $restored 项，$failed 项未能完整撤销。';
  }

  @override
  String get inboxBatchDeleteConfirmTitle => '删除所选任务？';

  @override
  String inboxBatchDeleteConfirmMessage(int count) {
    return '将删除 $count 项任务，此操作无法撤销。';
  }

  @override
  String get overdueReviewProcessing => '处理中';

  @override
  String get overdueReviewAllTomorrow => '全部顺延';

  @override
  String get overdueReviewTomorrow => '顺延到明天';

  @override
  String get overdueReviewNoTasks => '今天没有需要整理的逾期任务。';

  @override
  String overdueReviewPendingHint(int count) {
    return '有 $count 项待处理，可逐项改期或全部顺延到明天。';
  }

  @override
  String get overdueReviewReminderHint => '顺延会保留原来的提醒时间。';

  @override
  String get overdueReviewSelectToReschedule => '批量改期';

  @override
  String get overdueReviewSelectionHint => '选中多项改到同一天；每项原定时刻和提醒都会保留。';

  @override
  String overdueReviewSelectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get overdueReviewSelectAll => '全选';

  @override
  String get overdueReviewDeselectAll => '取消全选';

  @override
  String overdueReviewMoveSelected(int count) {
    return '改到日期 · $count';
  }

  @override
  String overdueReviewSelectTask(String title) {
    return '选择任务 $title';
  }

  @override
  String overdueReviewMoveSuccess(int count) {
    return '已将 $count 项任务改期。';
  }

  @override
  String overdueReviewMovePartial(int success, int failed) {
    return '已改期 $success 项，$failed 项仍逾期，可重试。';
  }

  @override
  String get overdueReviewMoveFailed => '改期失败，请重试。';

  @override
  String get inboxTasksLoading => '正在加载任务';

  @override
  String get inboxTasksLoadError => '任务暂时无法加载';

  @override
  String get inboxTasksRetry => '重新加载';

  @override
  String get inboxTasksEmpty => '暂无待办';

  @override
  String get inboxSearchEmpty => '没有找到相关任务';

  @override
  String get inboxCategoryEmpty => '这个分类还没有任务';

  @override
  String get navCapture => '捕获';

  @override
  String get captureQuickAddTooltip => '快速添加任务';

  @override
  String get navSpaces => '空间';

  @override
  String get navProfile => '我的';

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
  String get loginTagline => '用 AI 帮你掌控所有截止事项';

  @override
  String get loginEmailLabel => '邮箱';

  @override
  String get loginEmailHint => 'name@example.com';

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
  String get loginJoinClass => '加入空间';

  @override
  String get loginNoAccount => '还没有账号？';

  @override
  String get loginCreateAccount => '创建账号';

  @override
  String get loginPrivacyNotice => '继续即表示你同意我们的 AI 隐私政策';

  @override
  String get registerTitle => '创建账号';

  @override
  String get registerSubtitle => '设置你的 allflow 资料';

  @override
  String get registerNameLabel => '姓名';

  @override
  String get registerNameHint => '你的显示名称';

  @override
  String get registerNameRequired => '请输入姓名。';

  @override
  String get registerEmailLabel => '邮箱';

  @override
  String get registerEmailHint => 'name@example.com';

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
  String get onboardingTitle => '掌控你的工作与生活节奏';

  @override
  String get onboardingSubtitle => '更聪明地捕获、整理并同步你的所有任务。';

  @override
  String get onboardingGetStarted => '开始使用';

  @override
  String get onboardingSignIn => '登录';

  @override
  String get onboardingTermsNotice => '继续即表示你同意我们的服务条款';

  @override
  String get policyDraftNotice =>
      '产品说明草稿（2026-10-15）。内容根据当前代码和服务配置整理，正式发布前仍需核对实际部署与法律文本。';

  @override
  String get privacyTitle => '隐私与数据说明';

  @override
  String get privacyIntroHeading => '说明范围';

  @override
  String get privacyIntro =>
      'Allflow 面向个人任务管理和小组协作。登录后，邮箱、个人资料、任务、课程、提醒、来源和空间协作记录会通过 Supabase 同步；数据也会保存在此设备的本地数据库，供离线使用。';

  @override
  String get privacyAccountHeading => '账户与产品数据';

  @override
  String get privacyAccountBody =>
      '你创建的任务、课程、提醒、来源、空间成员关系和共享任务会随功能使用而保存。应用内的支持反馈会提交类别、反馈内容、应用版本和平台信息。系统通知由设备上的本地通知服务安排。';

  @override
  String get privacyProcessingHeading => '文字、图片、语音与 AI';

  @override
  String get privacyProcessingBody =>
      '图片捕获先由设备上的 Google ML Kit 识别文字；语音输入使用设备上的 sherpa-onnx 模型转写。你主动提交智能解析时，解析内容会经 Allflow 的 ai-parse 服务发送给当前配置的 DeepSeek；支持图像输入的解析入口也可能发送图像。AI 结果是待检查的任务建议。原文保存开关只控制任务记录是否保存原文，不改变解析请求或本机解析缓存。';

  @override
  String get privacyLocalHeading => '设备上的缓存';

  @override
  String get privacyLocalBody =>
      '应用会在本机缓存 OCR 文字和 AI 解析原文/结果，以减少重复识别或请求。设置中可以清除 AI 解析缓存；删除账号时应用也会清理本机任务、空间数据和识别缓存。';

  @override
  String get privacySharingHeading => '空间协作';

  @override
  String get privacySharingBody =>
      '共享空间中的任务和模板会提供给有权访问该空间的成员。退出或删除账号不会撤销其他成员已经获得的空间数据访问权。';

  @override
  String get privacyControlsHeading => '导出与删除';

  @override
  String get privacyControlsBody =>
      '设置中的账号数据页面可以导出 JSON 或发起账号删除。导出前应用会尝试同步，并在仍有未同步修改时停止导出。删除账号会请求服务端删除账户并清理此设备的数据；为保留仍在使用的空间，部分共享任务可能继续保留，并显示为已注销用户。';

  @override
  String get termsTitle => '服务条款';

  @override
  String get termsUseHeading => '服务用途';

  @override
  String get termsUseBody =>
      'Allflow 提供任务捕获、整理、日历、提醒和空间协作功能。你可以从其他应用分享文字、链接或图片进入捕获流程，并在保存前检查内容。';

  @override
  String get termsContentHeading => '账号与共享内容';

  @override
  String get termsContentBody =>
      '请检查你提交的任务内容，并仅在你有权使用的空间中发布共享内容。空间成员可能查看并处理该空间中的共享任务和模板。删除账号后，为保留仍在使用的空间，部分共享任务可能保留并以已注销用户标记。';

  @override
  String get termsAiHeading => '智能解析';

  @override
  String get termsAiBody =>
      'AI 解析可能遗漏或误读任务、日期和提醒信息。请在保存前核对并修正建议；AI 解析结果会进入待确认流程，不替你确认任务内容。';

  @override
  String get termsOfflineHeading => '同步与提醒';

  @override
  String get termsOfflineBody =>
      '离线期间的修改先保存在本机，网络可用时再同步。导出功能会在仍有未同步修改时停止，以避免生成不完整的数据文件。通知是否按时显示也会受到系统权限和设备设置影响。';

  @override
  String get termsAccountHeading => '账号管理';

  @override
  String get termsAccountBody =>
      '你可以在设置中导出账号数据或发起账号删除。账号删除会清理个人账户数据和本机数据；仍被空间成员使用的共享内容可能按隐私说明保留。';

  @override
  String get onboardingFeatureCaptureTitle => 'AI 任务捕获';

  @override
  String get onboardingFeatureCaptureSubtitle => '把消息、截图和通知快速转成待办。';

  @override
  String get onboardingFeatureSpacesTitle => '共享空间';

  @override
  String get onboardingFeatureSpacesSubtitle => '加入团队或小组，与成员同步截止事项。';

  @override
  String get onboardingFeatureReminderTitle => '不错过任何截止日期';

  @override
  String get onboardingFeatureReminderSubtitle => '智能提醒和逾期预警帮你盯住每个关键节点。';

  @override
  String get todayOverdue => '逾期';

  @override
  String get todayUpcoming => '即将到来';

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
  String get todaySharedPendingSubtitle => '来自团队与小组的新任务';

  @override
  String get todayPending => '待完成';

  @override
  String todayPendingCount(Object count) {
    return '$count 待完成';
  }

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
  String get captureQuickAddHint => '快速添加任务…';

  @override
  String get captureQuickAddExpand => '展开编辑';

  @override
  String get captureQuickAddEditorTitle => '编辑识别内容';

  @override
  String get captureQuickAddEditorClose => '完成编辑';

  @override
  String get captureEmptyQuickAdd => '请先输入任务内容。';

  @override
  String captureInputTooLong(Object maxLength) {
    return '内容过长，已保留前 $maxLength 字。';
  }

  @override
  String get captureMockOcrStarted => '已开始模拟 OCR 识别';

  @override
  String get captureMockVoiceStarted => '已开始模拟语音识别';

  @override
  String get captureTagExam => '节点';

  @override
  String get captureTagAssignment => '交付';

  @override
  String get captureTagMeeting => '会议';

  @override
  String get captureSourceTextDisabled => '已关闭原始文本保存，系统只保留结构化结果。';

  @override
  String get captureQuickAddSubmit => '创建任务';

  @override
  String calendarTaskCount(Object count) {
    return '$count 项任务';
  }

  @override
  String calendarTimelineSemantics(Object count) {
    return '所选日期的任务时间轴，共 $count 项';
  }

  @override
  String get calendarTimelineTitle => '时间分布';

  @override
  String get calendarAgendaOpen => '查看日程';

  @override
  String calendarAgendaTitle(String date) {
    return '$date日程';
  }

  @override
  String get calendarAgendaHint => '点击任务编辑；点击空档按时刻新建。';

  @override
  String get calendarAgendaNow => '现在';

  @override
  String calendarAgendaAddAt(String time) {
    return '在 $time 添加任务';
  }

  @override
  String calendarAgendaTaskAt(String title, String time) {
    return '$title，$time';
  }

  @override
  String get calendarNoTasks => '当天没有任务';

  @override
  String get calendarScheduleTask => '安排这一天';

  @override
  String get calendarScheduleTaskHint => '新建任务会默认安排在这一天';

  @override
  String calendarPlanTitle(String date) {
    return '安排到$date';
  }

  @override
  String get calendarPlanHint => '从其他待办中选择，加入这一天；原定时刻会保留。';

  @override
  String get calendarPlanEmptyHint => '可以把已有待办安排到这一天，也可以新建任务。';

  @override
  String get calendarPlanNoCandidates => '没有其他待办';

  @override
  String get calendarPlanNewTask => '新建任务';

  @override
  String get calendarPlanChooseTasks => '选择要安排的待办';

  @override
  String calendarPlanSaveSelected(int count) {
    return '安排$count项';
  }

  @override
  String calendarPlanOriginalDue(String date) {
    return '原定$date';
  }

  @override
  String calendarPlanPartialFailure(int success, int failed) {
    return '已安排$success项，$failed项未成功，可重试。';
  }

  @override
  String get calendarPlanScheduleAction => '安排待办到这一天';

  @override
  String calendarPlanSaved(int count) {
    return '已安排$count项任务';
  }

  @override
  String get calendarPickAnotherDay => '换一天看看';

  @override
  String get calendarRescheduleHint => '长按任务可改期到其他日期';

  @override
  String get taskRescheduleTitle => '快速改期';

  @override
  String taskReschedulePreserveTime(String time) {
    return '保留原截止时间 · $time';
  }

  @override
  String get taskRescheduleChooseDate => '选择日期';

  @override
  String get taskRescheduleChooseDateHint => '在日历中挑选新日期';

  @override
  String get taskRescheduleSuccess => '截止时间已调整';

  @override
  String get calendarMonthView => '月视图';

  @override
  String get calendarSwitchMonth => '切换月份';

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
  String draftsPostToTargetSpace(String spaceName) {
    return '发布到 $spaceName';
  }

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
  String get editTaskCourse => '分类';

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
  String get editTaskReminderPastDueHint => '截止时间已过，无法设置提前提醒。调整截止时间后即可添加。';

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

  @override
  String get editTaskUnsavedChangesTitle => '放弃未保存的更改？';

  @override
  String get editTaskUnsavedChangesMessage => '返回后，这些更改将不会保存。';

  @override
  String get editTaskContinueEditing => '继续编辑';

  @override
  String get editTaskDiscardChanges => '放弃更改';

  @override
  String get coursesTitle => '分类';

  @override
  String get coursesAddNew => '新增分类';

  @override
  String get coursesEdit => '编辑分类';

  @override
  String get coursesNameLabel => '分类名称';

  @override
  String get coursesNameHint => '输入分类名称';

  @override
  String get coursesCreate => '创建分类';

  @override
  String get coursesSaveChanges => '保存修改';

  @override
  String get coursesDeleteTitle => '删除分类';

  @override
  String coursesDeleteConfirm(Object courseName) {
    return '确认删除 $courseName？';
  }

  @override
  String get coursesIntro => '分类可以帮助你整理任务，AI 也会根据输入内容自动推荐对应分类。';

  @override
  String get coursesYourCourses => '我的分类';

  @override
  String get coursesEmpty => '还没有分类';

  @override
  String get coursesCreateCategory => '创建新分类';

  @override
  String coursesActiveTasks(Object count) {
    return '$count 个进行中任务';
  }

  @override
  String get spacesTitle => '空间';

  @override
  String get spacesSubtitle => '与成员协作同步任务与截止事项';

  @override
  String get spacesYourSpaces => '我的空间';

  @override
  String get spacesJoinSpace => '加入空间';

  @override
  String get spacesJoinCode => '邀请码';

  @override
  String get spacesCreateSpace => '创建空间';

  @override
  String get spacesSharedPool => '共享池';

  @override
  String get spacesNewBadge => '新任务';

  @override
  String get spacesViewAll => '查看全部';

  @override
  String get spacesEmptyTitle => '还没有加入任何空间';

  @override
  String get spacesEmptySubtitle => '加入团队或小组后，就能看到共享任务';

  @override
  String get spacesSharedPoolEmpty => '当前没有共享任务';

  @override
  String get spacesSharedTasksLoading => '正在加载共享任务';

  @override
  String get spacesSharedTasksLoadFailedRetry => '共享任务加载失败，点击重试';

  @override
  String spacesPendingTasksAccessibilityLabel(int count) {
    return '待我处理，$count 项空间共享任务';
  }

  @override
  String get sharedPoolFilterAll => '全部';

  @override
  String get sharedPoolFilterUnclaimed => '待认领';

  @override
  String get sharedPoolFilterMine => '我负责';

  @override
  String get sharedPoolNoUnclaimedTasks => '当前没有待认领任务';

  @override
  String get sharedPoolNoMineTasks => '当前没有分配给你的任务';

  @override
  String get sharedPoolUnknownSpace => '未命名空间';

  @override
  String sharedPoolSpaceTaskCount(int count) {
    return '$count 项任务';
  }

  @override
  String spacesSummaryNoSharedTasks(Object spacesCount) {
    return '$spacesCount 个空间 · 当前没有共享任务';
  }

  @override
  String spacesSummaryWithSharedTasks(
      Object spacesCount, Object sharedTaskCount) {
    return '$spacesCount 个空间 · $sharedTaskCount 条共享任务';
  }

  @override
  String spacesMembers(Object count) {
    return '$count 位成员';
  }

  @override
  String get spacesTypeClass => '团队';

  @override
  String get spacesTypeGroup => '小组';

  @override
  String spacesPostedBy(Object name) {
    return '发布者：$name';
  }

  @override
  String get spacesIgnore => '忽略';

  @override
  String get spacesIgnoredTasks => '已忽略';

  @override
  String get spacesNoIgnoredTasks => '没有已忽略任务';

  @override
  String get spacesRestoreTask => '找回任务';

  @override
  String get spacesAddToMyTodo => '加入我的待办';

  @override
  String get spacesDetailSharedTasks => '共享任务';

  @override
  String get spacesManage => '管理空间';

  @override
  String get spacesActivityEmptyTitle => '邀请成员，开始协作';

  @override
  String get spacesActivityEmptyHint => '成员动态会显示在这里。';

  @override
  String get spacesInviteMember => '邀请成员';

  @override
  String get spacesInvitePickerTitle => '选择要邀请的空间';

  @override
  String get spacesInvitePickerHint => '选择空间后，会打开系统分享面板发送邀请码。';

  @override
  String get spacesShareInvite => '分享邀请';

  @override
  String spacesInviteShareMessage(String spaceName, String inviteCode) {
    return '来加入我在 Allflow 的「$spaceName」空间吧！打开 Allflow，进入“空间 → 加入空间”，输入邀请码：$inviteCode。';
  }

  @override
  String get spacesInviteShareFallbackCopied => '分享面板未打开，邀请码已复制，可以手动发送。';

  @override
  String get spacesCopyInviteCode => '复制邀请码';

  @override
  String get spacesInviteCodeCopied => '邀请码已复制';

  @override
  String get spacesJoinRequestSubmitted => '申请已提交，等待群主或管理员审核。';

  @override
  String get spacesInviteCodeInvalid => '邀请码无效';

  @override
  String get spacesJoinNeedLogin => '请先登录后再加入空间';

  @override
  String get spacesManageMembers => '成员管理';

  @override
  String get spacesJoinRequests => '申请审核';

  @override
  String get spacesMembersList => '成员';

  @override
  String get spacesNoJoinRequests => '暂无申请';

  @override
  String get spacesNoMembers => '暂无成员';

  @override
  String get spacesRoleOwner => '群主';

  @override
  String get spacesRoleAdmin => '管理员';

  @override
  String get spacesRoleMember => '成员';

  @override
  String get spacesStatusPending => '申请中';

  @override
  String get spacesApprove => '通过';

  @override
  String get spacesReject => '拒绝';

  @override
  String get spacesMemberActions => '管理成员';

  @override
  String get spacesMakeAdmin => '设为管理员';

  @override
  String get spacesRevokeAdmin => '撤销管理员';

  @override
  String get spacesTransferOwner => '移交群主';

  @override
  String get spacesTransferOwnerTitle => '移交群主';

  @override
  String spacesTransferOwnerConfirm(Object name) {
    return '确认将群主移交给 $name？';
  }

  @override
  String get spacesRemoveMember => '踢出成员';

  @override
  String get spacesRemoveMemberTitle => '踢出成员';

  @override
  String spacesRemoveMemberConfirm(Object name) {
    return '确认将 $name 移出空间？';
  }

  @override
  String get spacesRename => '编辑名称';

  @override
  String get spacesNameLabel => '空间名称';

  @override
  String get spacesDeleteTitle => '删除空间';

  @override
  String get spacesDeleteConfirm => '删除后，这个空间会从本机移除，并同步给其他成员。';

  @override
  String get sharedTaskCreateTitle => '新建协同任务';

  @override
  String get sharedTaskEditTitle => '编辑协同任务';

  @override
  String get sharedTaskViewDetails => '查看任务说明';

  @override
  String get sharedTaskNoteLabel => '备注';

  @override
  String get sharedTaskSourceLabel => '来源文本';

  @override
  String get sharedTaskTitleRequired => '请先填写任务标题。';

  @override
  String get sharedTaskSaveFailed => '协同任务保存失败，请重试。';

  @override
  String get sharedTaskDeleteTitle => '删除协同任务';

  @override
  String get sharedTaskDeleteConfirm => '确定删除此协同任务？此操作会同步给所有成员。';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsPreferences => '偏好设置';

  @override
  String get settingsDiagnosticsSupport => '诊断与支持';

  @override
  String get settingsDiagnosticsNotificationTest => '通知测试';

  @override
  String get settingsDiagnosticsTest => '测试';

  @override
  String get settingsDiagnosticsSync => '同步诊断';

  @override
  String get settingsDiagnosticsDiagnose => '诊断';

  @override
  String get settingsDiagnosticsRunLog => '运行日志';

  @override
  String get settingsDiagnosticsView => '查看';

  @override
  String get settingsDiagnosticsSendTestNotification => '发送测试通知';

  @override
  String get settingsDiagnosticsTestNotificationSubmitted =>
      '已请求系统显示测试通知，请到通知栏确认';

  @override
  String get settingsDiagnosticsNotificationPermissionDenied =>
      '通知权限未开启，请允许 Allflow 发送通知';

  @override
  String get settingsDiagnosticsNotificationServiceUnavailable =>
      '通知服务不可用，请查看运行日志';

  @override
  String get settingsDiagnosticsNotificationReadFailed => '诊断读取失败';

  @override
  String get settingsDiagnosticsSystemCapabilities => '系统能力';

  @override
  String get settingsDiagnosticsReminderQueue => '提醒队列';

  @override
  String get settingsDiagnosticsDeviceAndRecentActions => '设备与最近操作';

  @override
  String get settingsDiagnosticsNotificationPermission => '通知权限';

  @override
  String get settingsDiagnosticsScheduleMode => '调度模式';

  @override
  String get settingsDiagnosticsExactAlarmPermission => '精确闹钟权限';

  @override
  String get settingsDiagnosticsDeliveryTiming => '准时性';

  @override
  String get settingsDiagnosticsEnabled => '已开启';

  @override
  String get settingsDiagnosticsDisabled => '未开启';

  @override
  String get settingsDiagnosticsGranted => '已授权';

  @override
  String get settingsDiagnosticsNotGranted => '未授权';

  @override
  String get settingsDiagnosticsReady => '正常';

  @override
  String get settingsDiagnosticsNotGuaranteedTimely => '不保证准时';

  @override
  String get settingsDiagnosticsExactAlarmWhileIdle => '精确闹钟（允许待机）';

  @override
  String get settingsDiagnosticsEnableExactAlarm => '开启精确闹钟权限';

  @override
  String get settingsDiagnosticsSystemPending => '系统待触发';

  @override
  String settingsDiagnosticsItemCount(int count) {
    return '$count 条';
  }

  @override
  String get settingsDiagnosticsFutureLocalReminders => '本地未来提醒';

  @override
  String get settingsDiagnosticsNextReminder => '下个提醒';

  @override
  String get settingsDiagnosticsNextNotificationId => '下个通知 ID';

  @override
  String get settingsDiagnosticsBackgroundRestrictions => '后台限制';

  @override
  String get settingsDiagnosticsCheckManually => '需手动检查';

  @override
  String get settingsDiagnosticsMostRecentAction => '最近动作';

  @override
  String get settingsDiagnosticsActionResult => '动作结果';

  @override
  String get settingsDiagnosticsActionTask => '动作任务';

  @override
  String get settingsDiagnosticsActionTime => '动作时间';

  @override
  String get settingsDiagnosticsActionError => '动作错误';

  @override
  String get settingsDiagnosticsNoValue => '无';

  @override
  String get settingsDiagnosticsBackgroundGuidanceTitle => '后台提醒排查';

  @override
  String get settingsDiagnosticsBackgroundGuidanceMessage =>
      '若任务只在打开 allflow 后才提醒，请在系统设置中允许后台运行、电池优化白名单和自启动。';

  @override
  String get settingsDiagnosticsRefresh => '刷新诊断';

  @override
  String get settingsDiagnosticsReadAgain => '重新读取';

  @override
  String get settingsDiagnosticsExactAlarmEnabled => '精确闹钟权限已开启';

  @override
  String get settingsDiagnosticsExactAlarmNotGranted => '未获得精确闹钟权限，不保证准时';

  @override
  String get settingsNotificationActionCompleted => '完成成功';

  @override
  String get settingsNotificationActionSnoozed => '稍后提醒成功';

  @override
  String get settingsNotificationActionIgnored => '已忽略';

  @override
  String get settingsNotificationActionInvalidPayload => '无效负载';

  @override
  String get settingsNotificationActionUnsupported => '未知动作';

  @override
  String get settingsNotificationActionFailed => '处理失败';

  @override
  String get settingsSyncRetryNow => '立即重试同步';

  @override
  String get settingsSyncReadFailed => '同步诊断读取失败';

  @override
  String get settingsSyncCurrentStatus => '当前状态';

  @override
  String get settingsSyncPendingUpload => '待上传';

  @override
  String get settingsSyncFailedQueue => '失败队列';

  @override
  String get settingsSyncRecentSuccess => '最近成功';

  @override
  String get settingsSyncRecentFailure => '最近失败';

  @override
  String get settingsSyncRecentError => '最近错误';

  @override
  String get settingsSyncWaiting => '等待同步';

  @override
  String get settingsSyncIdle => '空闲';

  @override
  String get settingsSyncUploading => '上传中';

  @override
  String get settingsSyncPulling => '拉取中';

  @override
  String get settingsAppTheme => '应用主题';

  @override
  String get settingsFollowSystem => '跟随系统';

  @override
  String get settingsThemeLight => '浅色模式';

  @override
  String get settingsThemeDark => '深色模式';

  @override
  String get settingsChange => '修改';

  @override
  String get settingsDefaultReminders => '默认提醒';

  @override
  String settingsReminderCount(Object count) {
    return '$count 个提醒';
  }

  @override
  String get settingsDefaultReminderValue => '提前 1 天、提前 2 小时';

  @override
  String get settingsReduceMotion => '减少动态效果';

  @override
  String get settingsHighRefreshRate => '高刷新率';

  @override
  String get settingsDailySummary => '每日摘要';

  @override
  String get settingsDailySummaryTime => '08:00';

  @override
  String get settingsAiPrivacy => 'AI 与隐私';

  @override
  String get settingsSaveSourceText => '保存原文到任务';

  @override
  String get settingsAiParsingPrivacy => 'AI 解析隐私';

  @override
  String get settingsPrivacyProvider => '服务提供方';

  @override
  String get settingsAiPrivacyDataHeading => '解析时会发送什么';

  @override
  String get settingsAiPrivacyDataDescription =>
      '任务解析时，文字和图片会通过 Allflow 解析服务提交给 DeepSeek。保存原文开关只影响任务记录，不影响解析或本机缓存。';

  @override
  String get settingsAiParseCache => '本机解析缓存';

  @override
  String settingsAiParseCacheDescription(int count) {
    return '最近最多 $count 条文字解析的原文和结果缓存在此设备，用于避免重复请求。';
  }

  @override
  String get settingsClearAiParseCache => '清除本机解析缓存';

  @override
  String get settingsClearAiParseCacheConfirmTitle => '清除解析缓存？';

  @override
  String get settingsClearAiParseCacheConfirmButton => '清除';

  @override
  String get settingsClearAiParseCacheConfirmMessage =>
      '只删除此设备上的解析缓存，不影响已保存的任务。之后相同输入需要重新解析。';

  @override
  String get settingsClearAiParseCacheDone => '本机解析缓存已清除';

  @override
  String get settingsSpaces => '空间';

  @override
  String get settingsAccount => '账号';

  @override
  String get settingsAccountData => '账号数据';

  @override
  String get settingsAccountDetails => '账号资料';

  @override
  String get settingsProfileDetails => '个人资料';

  @override
  String get settingsEditProfile => '编辑资料';

  @override
  String get settingsProfileName => 'allflow 用户';

  @override
  String get settingsProfileEmail => 'hello@allflow.app';

  @override
  String get profileTitle => '我的';

  @override
  String get profileMajor => '高效任务管理者';

  @override
  String get profileSectionSpaces => '空间与协作';

  @override
  String get profileSectionTools => '工具';

  @override
  String get profileSectionOther => '其他';

  @override
  String get profileMenuMySpaces => '我的空间';

  @override
  String get profileMenuMySpacesSubtitle => '查看已加入的协同空间';

  @override
  String get profileMenuJoinSpace => '创建或加入空间';

  @override
  String get profileMenuJoinSpaceSubtitle => '使用邀请码加入空间';

  @override
  String get profileMenuCalendar => '日历视图';

  @override
  String get profileMenuCalendarSubtitle => '按月/周查看任务分布';

  @override
  String get profileMenuCourses => '分类管理';

  @override
  String get profileMenuCoursesSubtitle => '自定义你的任务分类';

  @override
  String get profileMenuHelp => '帮助与反馈';

  @override
  String get profileMenuHelpSubtitle => '常见问题及建议';

  @override
  String get profileMenuAbout => '关于 allflow';

  @override
  String profileMenuAboutSubtitle(String version) {
    return '版本 $version';
  }

  @override
  String get profileLogout => '退出登录';

  @override
  String get profileLogoutMessage => '当前仅为演示退出，不会执行真实登录态操作。';

  @override
  String get profileHelpTitle => '帮助与反馈';

  @override
  String get helpFeedbackIntro => '查看常见问题，或把问题和建议直接发给我们。';

  @override
  String get helpFaqTitle => '常见问题';

  @override
  String get helpFaqCaptureTitle => '怎么快速创建任务？';

  @override
  String get helpFaqCaptureBody => '在首页使用文字、语音或图片捕获。识别结果会先进入草稿，确认后才保存为任务。';

  @override
  String get helpFaqReminderTitle => '为什么没有收到提醒？';

  @override
  String get helpFaqReminderBody =>
      '请确认系统通知权限已开启。Android 设备仍未提醒时，可在设置页查看通知诊断和精确闹钟权限。';

  @override
  String get helpFaqSyncTitle => '任务什么时候会同步？';

  @override
  String get helpFaqSyncBody => '任务先保存在本机，网络恢复后自动同步。你也可以在设置页手动重试并查看同步诊断。';

  @override
  String get helpFaqDataTitle => '如何导出或删除账号数据？';

  @override
  String get helpFaqDataBody => '打开设置中的“账号数据”，可以导出 JSON 数据或永久删除账号。';

  @override
  String get helpFeedbackTitle => '发送反馈';

  @override
  String get helpFeedbackBug => '问题反馈';

  @override
  String get helpFeedbackIdea => '功能建议';

  @override
  String get helpFeedbackOther => '其他';

  @override
  String get helpFeedbackHint => '请描述你遇到的问题或想法（至少 5 个字）';

  @override
  String get helpFeedbackSubmit => '提交反馈';

  @override
  String get helpFeedbackSent => '反馈已提交，谢谢。';

  @override
  String get helpFeedbackFailed => '提交失败，请检查网络后重试。';

  @override
  String get helpFeedbackTooShort => '请至少输入 5 个字。';

  @override
  String get accountDataTitle => '账号数据';

  @override
  String get accountDataExportTitle => '导出数据';

  @override
  String get accountDataExportBody =>
      '联网后会先同步，再生成 JSON 文件，包含个人任务、分类、提醒，以及你加入的空间和其中可见的协作内容。';

  @override
  String get accountDataExportButton => '导出 JSON';

  @override
  String get accountDataExportShareText => 'Allflow 账号数据导出';

  @override
  String get accountDataExportSyncRequired => '还有数据未同步。联网并完成同步后再导出，避免遗漏本机修改。';

  @override
  String get accountDataExportFailed => '导出失败，请检查网络和同步状态后重试。';

  @override
  String get accountDataDeleteTitle => '删除账号';

  @override
  String get accountDataDeleteBody =>
      '这会永久删除账号和云端个人数据。仍有活跃成员的空间会转让给其他成员；没有其他活跃成员的空间及其共享任务会删除。此操作无法撤销。';

  @override
  String get accountDataDeleteButton => '删除账号';

  @override
  String get accountDataDeleteConfirmTitle => '确认永久删除账号？';

  @override
  String get accountDataDeleteConfirmBody => '请输入下方文字以确认删除。';

  @override
  String get accountDataDeleteConfirmPhrase => '删除';

  @override
  String get accountDataDeleteFailed => '账号删除失败，请检查网络后重试。';

  @override
  String get accountDataDeleteLocalCleanupFailed =>
      '云端账号已删除，但本机数据未能全部清理。请重新打开应用检查。';

  @override
  String get profileAboutTitle => '关于 allflow';

  @override
  String profileAboutMessage(String version, String buildNumber) {
    return '版本：$version\n构建号：$buildNumber';
  }

  @override
  String get profileMockAction => '当前为演示操作。';

  @override
  String get permissionGuideTitle => '开启通知提醒';

  @override
  String get permissionGuideDescription =>
      'allflow 需要通知权限来提醒你即将到来的任务截止事项。开启后，你将收到：';

  @override
  String get permissionGuideFeature1 => '截止前 1 天提醒';

  @override
  String get permissionGuideFeature2 => '截止前 2 小时提醒';

  @override
  String get permissionGuideFeature3 => '逾期后每日提醒';

  @override
  String get permissionGuideButton => '开启通知权限';

  @override
  String get permissionGuideButtonDone => '已开启';

  @override
  String get permissionGuideSkip => '稍后再说';

  @override
  String get loginInviteCodeLabel => '邀请码';

  @override
  String get loginJoinSuccess => '已加入空间，请返回空间页查看。';

  @override
  String get loginJoinNeedLogin => '请先登录后再加入空间。';

  @override
  String get loginInviteCodeInvalid => '邀请码无效。';

  @override
  String get loginPasswordResetSent => '重置邮件已发送，请检查邮箱。';

  @override
  String get captureSmartCreate => '智能创建任务';

  @override
  String get captureVoiceTaskCreated => '语音任务已创建，已打开详情。';

  @override
  String get captureTaskCreated => '任务已创建，已打开详情。';

  @override
  String captureQuickAddTasksCreated(int count) {
    return '已创建 $count 个任务。';
  }

  @override
  String get captureRuleFallback => '规则创建失败，已切换到 AI 解析流程。';

  @override
  String get captureAiNoTaskFallback => 'AI 未识别到可靠任务，已转为手动草稿。';

  @override
  String get captureAiParseFallback => 'AI 解析失败，已转为手动草稿。';

  @override
  String get capturePendingDraftsReviewFirst => '还有识别草稿未处理，请先确认或删除后再继续解析。';

  @override
  String get captureVoiceInitFailed => '语音输入无法启动，请允许 Allflow 使用麦克风后重试。';

  @override
  String get captureVoiceStartTooltip => '开始语音输入';

  @override
  String get captureVoiceCancelTooltip => '取消启动';

  @override
  String get captureVoiceStopTooltip => '停止语音输入';

  @override
  String get captureVoiceNoSpeech => '没有听到语音，请再试一次';

  @override
  String get captureVoiceRecognitionFailed => '本地语音识别中断，请再试一次。';

  @override
  String get captureProcessingTitle => '正在解析任务';

  @override
  String get captureProcessingSubtitle => '通常只需要几秒钟，请稍候';

  @override
  String captureTimeRecognized(String time) {
    return '已识别时间：$time';
  }

  @override
  String captureCalendarDefaultDate(Object date) {
    return '默认安排在 $date，可在描述里指定时间';
  }

  @override
  String get capturePhotoComingSoon => '拍照功能即将上线';

  @override
  String get captureGalleryComingSoon => '相册功能即将上线';

  @override
  String get captureImagePickFailed => '无法读取图片，请重试';

  @override
  String get captureImagePluginMissing => '图片选择器未就绪，请重启应用';

  @override
  String get captureCameraUnsupported => '当前设备不支持拍照，请改用相册';

  @override
  String get captureGalleryUnsupported => '当前设备不支持相册选择';

  @override
  String get captureOcrEmpty => '未识别到文字';

  @override
  String get captureOcrFailed => '图片识别失败，请重试';

  @override
  String taskCompletedMessage(String title) {
    return '「$title」已完成';
  }

  @override
  String get taskUndo => '撤销';

  @override
  String taskRescheduleUndoSuccess(int count) {
    return '已恢复 $count 项任务的原定时间。';
  }

  @override
  String taskRescheduleUndoPartial(int restored, int failed) {
    return '已恢复 $restored 项，$failed 项未能恢复。';
  }

  @override
  String get taskRescheduleUndoFailed => '撤销失败，任务时间未能恢复。';

  @override
  String get taskReminderSchedulingFailed => '任务已保存，但系统提醒未能安排，请检查通知和精确闹钟权限。';

  @override
  String get notificationScheduleModeUnavailable => '不可用';

  @override
  String get editTaskDeleteTitle => '删除任务';

  @override
  String get editTaskDeleteConfirm => '确定删除此任务？此操作无法撤销。';

  @override
  String get draftsViewAiResponse => '返回值';

  @override
  String get draftsViewSource => '原始';

  @override
  String get draftsDetectedPrefix => 'AI 从文本中识别出';

  @override
  String get draftsDetectedSuffix => '项任务';

  @override
  String get draftsDeleteTitle => '删除任务';

  @override
  String get draftsDeleteConfirm => '确定删除此任务？此操作无法撤销。';

  @override
  String get draftsLocalFallbackHint => '当前为本地兜底草稿，未记录 AI 原始返回。';

  @override
  String get draftsJoinSpaceFirst => '请先创建或加入一个空间';

  @override
  String get draftsNoPublishPermission => '当前没有可发布的空间';

  @override
  String draftsPostedTo(String spaceName) {
    return '已发布到 $spaceName';
  }

  @override
  String get navBack => '返回';

  @override
  String get spaceTaskTemplatesMenu => '任务模板';

  @override
  String get spaceTaskTemplatesApply => '从模板套用';

  @override
  String get spaceTaskTemplatesSavePersonal => '保存为个人模板';

  @override
  String get spaceTaskTemplatesSaveToSpace => '保存到当前空间';

  @override
  String get spaceTaskTemplatesPickerTitle => '选择任务模板';

  @override
  String get spaceTaskTemplatesSpaceSection => '本空间共享';

  @override
  String get spaceTaskTemplatesPersonalSection => '我的模板';

  @override
  String get spaceTaskTemplatesBuiltInSection => '快速开始';

  @override
  String get spaceTaskTemplatesNoShared => '本空间还没有共享模板。保存当前任务后，空间成员都可以复用。';

  @override
  String get spaceTaskTemplatesDelete => '删除模板';

  @override
  String get spaceTaskTemplatesSavePersonalTitle => '保存个人模板';

  @override
  String get spaceTaskTemplatesSaveSpaceTitle => '保存到空间';

  @override
  String get spaceTaskTemplatesNameLabel => '模板名称';

  @override
  String get spaceTaskTemplatesTitleRequired => '先填写任务标题，再保存模板';

  @override
  String get spaceTaskTemplatesSavedPersonal => '已保存个人模板';

  @override
  String get spaceTaskTemplatesSavedSpace => '已保存到空间，联网后会同步给成员';

  @override
  String get spaceTaskTemplatesSaveFailed => '保存模板失败';

  @override
  String get taskChecklistTitle => '执行步骤';

  @override
  String get taskChecklistAddHint => '添加一个步骤';

  @override
  String get taskChecklistRemove => '移除步骤';

  @override
  String taskChecklistProgress(int completed, int total) {
    return '已完成 $completed/$total 项';
  }

  @override
  String get captureClipboardDetected => '识别到复制的文字';

  @override
  String get captureClipboardAdd => '添加为任务';

  @override
  String get captureClipboardEmpty => '剪贴板里没有文字';

  @override
  String get shortcutPasteTask => '粘贴为任务';

  @override
  String get shortcutNewTask => '新建任务';

  @override
  String get shortcutScanTask => '拍照识别';
}
