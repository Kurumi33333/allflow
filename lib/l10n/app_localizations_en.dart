// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'allflow';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonHide => 'Hide';

  @override
  String get commonShow => 'Show';

  @override
  String get commonMore => 'More';

  @override
  String get commonToday => 'Today';

  @override
  String get navToday => 'Inbox';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get inboxWeekPlanTitle => 'Next 7 days';

  @override
  String get inboxWeekReview => 'Weekly review';

  @override
  String get inboxOverdueReview => 'Review overdue';

  @override
  String get inboxOverdueReviewTooltip => 'View and reschedule overdue tasks';

  @override
  String get inboxOverdueReviewFirstUseHint =>
      'Move overdue tasks to a new date or push them to tomorrow.';

  @override
  String get inboxQuickCaptureFirstUseHint => 'Tap here to jot down a task';

  @override
  String get inboxSelectTasks => 'Select';

  @override
  String inboxSelectTask(String title) {
    return 'Select task $title';
  }

  @override
  String inboxDeselectTask(String title) {
    return 'Deselect task $title';
  }

  @override
  String inboxSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get inboxSelectAllTasks => 'Select all';

  @override
  String get inboxClearTaskSelection => 'Clear selection';

  @override
  String get inboxBatchComplete => 'Complete';

  @override
  String get inboxBatchReschedule => 'Reschedule';

  @override
  String get inboxBatchDelete => 'Delete';

  @override
  String inboxBatchCompleteSuccess(int count) {
    return 'Completed $count tasks.';
  }

  @override
  String inboxBatchRescheduleSuccess(int count) {
    return 'Rescheduled $count tasks.';
  }

  @override
  String inboxBatchDeleteSuccess(int count) {
    return 'Deleted $count tasks.';
  }

  @override
  String inboxBatchPartial(int success, int failed) {
    return 'Processed $success; $failed failed. You can retry.';
  }

  @override
  String inboxBatchUndoSuccess(int count) {
    return 'Undid completion for $count tasks.';
  }

  @override
  String inboxBatchUndoPartial(int restored, int failed) {
    return 'Fully undid $restored; $failed could not be fully undone.';
  }

  @override
  String get inboxBatchDeleteConfirmTitle => 'Delete selected tasks?';

  @override
  String inboxBatchDeleteConfirmMessage(int count) {
    return 'This will delete $count tasks and can\'t be undone.';
  }

  @override
  String get overdueReviewProcessing => 'Working…';

  @override
  String get overdueReviewAllTomorrow => 'All tomorrow';

  @override
  String get overdueReviewTomorrow => 'Move to tomorrow';

  @override
  String get overdueReviewNoTasks => 'No overdue tasks need review today.';

  @override
  String overdueReviewPendingHint(int count) {
    return '$count overdue tasks. Reschedule individually or move all to tomorrow.';
  }

  @override
  String get overdueReviewReminderHint =>
      'Rescheduling keeps the original reminder times.';

  @override
  String get overdueReviewSelectToReschedule => 'Select';

  @override
  String get overdueReviewSelectionHint =>
      'Move selected tasks to one date while keeping each original time and reminder.';

  @override
  String overdueReviewSelectedCount(int count) {
    return 'Selected $count';
  }

  @override
  String get overdueReviewSelectAll => 'Select all';

  @override
  String get overdueReviewDeselectAll => 'Clear';

  @override
  String overdueReviewMoveSelected(int count) {
    return 'Choose date · $count';
  }

  @override
  String overdueReviewSelectTask(String title) {
    return 'Select task $title';
  }

  @override
  String overdueReviewMoveSuccess(int count) {
    return 'Rescheduled $count tasks.';
  }

  @override
  String overdueReviewMovePartial(int success, int failed) {
    return 'Moved $success; $failed remain overdue. You can retry.';
  }

  @override
  String get overdueReviewMoveFailed =>
      'Could not reschedule tasks. Try again.';

  @override
  String get inboxTasksLoading => 'Loading tasks';

  @override
  String get inboxTasksLoadError => 'Tasks couldn\'t be loaded';

  @override
  String get inboxTasksRetry => 'Try again';

  @override
  String get inboxTasksEmpty => 'No tasks yet';

  @override
  String get inboxSearchEmpty => 'No matching tasks';

  @override
  String get inboxCategoryEmpty => 'No tasks in this category';

  @override
  String get navCapture => 'Capture';

  @override
  String get captureQuickAddTooltip => 'Quick add a task';

  @override
  String get navSpaces => 'Spaces';

  @override
  String get navProfile => 'Profile';

  @override
  String get commonTomorrow => 'Tomorrow';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get authUnknownError =>
      'Something went wrong. Please try again later.';

  @override
  String get authInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authEmailNotConfirmed =>
      'Your email is not confirmed yet. Please check your inbox.';

  @override
  String get authUserAlreadyRegistered =>
      'This email is already registered. Please sign in instead.';

  @override
  String get authWeakPassword =>
      'Password is too weak. Please use at least 6 characters.';

  @override
  String get authInvalidEmail => 'Please enter a valid email address.';

  @override
  String get authNetworkError =>
      'Network error. Please check your connection and try again.';

  @override
  String get loginTagline => 'Use AI to stay on top of every deadline';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailHint => 'name@example.com';

  @override
  String get loginEmailRequired => 'Email is required.';

  @override
  String get loginEmailInvalid => 'Enter a valid email address.';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginPasswordRequired => 'Password is required.';

  @override
  String get loginPasswordTooShort => 'Password must be at least 6 characters.';

  @override
  String get loginForgotPassword => 'Forgot Password?';

  @override
  String get loginSubmit => 'Sign In';

  @override
  String get loginDivider => 'OR';

  @override
  String get loginJoinClass => 'Join Space';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginCreateAccount => 'Create Account';

  @override
  String get loginPrivacyNotice =>
      'By continuing, you agree to our AI Privacy Policy';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Set up your allflow profile';

  @override
  String get registerNameLabel => 'Name';

  @override
  String get registerNameHint => 'Your display name';

  @override
  String get registerNameRequired => 'Name is required.';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerEmailHint => 'name@example.com';

  @override
  String get registerEmailRequired => 'Email is required.';

  @override
  String get registerEmailInvalid => 'Enter a valid email address.';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerPasswordHint => 'At least 6 characters';

  @override
  String get registerPasswordRequired => 'Password is required.';

  @override
  String get registerPasswordTooShort =>
      'Password must be at least 6 characters.';

  @override
  String get registerSubmit => 'Create Account';

  @override
  String get registerHasAccount => 'Already have an account? Sign In';

  @override
  String get registerSuccessPendingConfirmation =>
      'Registration succeeded. Please confirm your email before signing in.';

  @override
  String get onboardingTitle => 'Master Your Work and Life Flow';

  @override
  String get onboardingSubtitle =>
      'The smarter way to capture, organize, and sync every task.';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingSignIn => 'Sign In';

  @override
  String get onboardingTermsNotice =>
      'By continuing, you agree to our Terms of Service';

  @override
  String get policyDraftNotice =>
      'Product information draft (2026-10-15). Prepared from the current code and service configuration; deployment details and legal wording still need review before publication.';

  @override
  String get privacyTitle => 'Privacy and data';

  @override
  String get privacyIntroHeading => 'Scope';

  @override
  String get privacyIntro =>
      'Allflow supports personal task management and group collaboration. When you sign in, your email, profile, tasks, courses, reminders, sources, and collaboration records sync through Supabase. Data is also stored in the local database on this device for offline use.';

  @override
  String get privacyAccountHeading => 'Account and product data';

  @override
  String get privacyAccountBody =>
      'Tasks, courses, reminders, sources, space memberships, and shared tasks are stored as you use these features. Support feedback submits its category, message, app version, and platform. Local notifications are scheduled by the notification service on your device.';

  @override
  String get privacyProcessingHeading => 'Text, images, voice, and AI';

  @override
  String get privacyProcessingBody =>
      'Image capture first uses Google ML Kit on this device to recognize text. Voice input uses the on-device sherpa-onnx model. When you submit content for smart parsing, the parsing input is sent through Allflow\'s ai-parse service to the currently configured DeepSeek provider; parsing flows that accept images may also send the image. AI results are task suggestions for you to review. The source-text setting controls whether task records retain the original text; it does not change parsing requests or the local parse cache.';

  @override
  String get privacyLocalHeading => 'On-device caches';

  @override
  String get privacyLocalBody =>
      'The app caches OCR text and AI parsing input/results on this device to reduce repeated recognition and requests. You can clear the AI parse cache in Settings. Deleting your account also clears local tasks, space data, and recognition caches.';

  @override
  String get privacySharingHeading => 'Space collaboration';

  @override
  String get privacySharingBody =>
      'Tasks and templates in a shared space are available to members with access to that space. Leaving or deleting an account does not revoke data access other members already have through the space.';

  @override
  String get privacyControlsHeading => 'Export and deletion';

  @override
  String get privacyControlsBody =>
      'The Account Data page in Settings can export JSON or request account deletion. Before exporting, the app tries to sync and stops if changes are still unsynced. Account deletion requests server-side deletion and clears this device; some shared tasks may remain for active space members and be attributed to a deleted account.';

  @override
  String get termsTitle => 'Terms of service';

  @override
  String get termsUseHeading => 'What the service does';

  @override
  String get termsUseBody =>
      'Allflow provides task capture, organization, calendar, reminders, and space collaboration. You can share text, links, or images from other apps into capture and review the content before saving it.';

  @override
  String get termsContentHeading => 'Accounts and shared content';

  @override
  String get termsContentBody =>
      'Review the task content you submit and publish shared content only in spaces where you are authorized to use it. Space members may view and work with shared tasks and templates in that space. Some shared tasks may remain for active members after account deletion and be attributed to a deleted account.';

  @override
  String get termsAiHeading => 'Smart parsing';

  @override
  String get termsAiBody =>
      'AI parsing can miss or misread tasks, dates, and reminders. Review and correct suggestions before saving; AI results enter a confirmation flow and do not confirm task details for you.';

  @override
  String get termsOfflineHeading => 'Sync and reminders';

  @override
  String get termsOfflineBody =>
      'Changes made offline are saved on this device first and sync when a network is available. Export stops while changes remain unsynced to avoid creating an incomplete file. System permissions and device settings can affect notification delivery.';

  @override
  String get termsAccountHeading => 'Account controls';

  @override
  String get termsAccountBody =>
      'You can export account data or request account deletion in Settings. Deletion clears personal account data and local data; shared content still used by space members may remain as described in the privacy information.';

  @override
  String get onboardingFeatureCaptureTitle => 'AI Task Capture';

  @override
  String get onboardingFeatureCaptureSubtitle =>
      'Turn messages, screenshots, and notices into todo items instantly.';

  @override
  String get onboardingFeatureSpacesTitle => 'Shared Spaces';

  @override
  String get onboardingFeatureSpacesSubtitle =>
      'Join teams or groups to sync deadlines with members.';

  @override
  String get onboardingFeatureReminderTitle => 'Never Miss a Deadline';

  @override
  String get onboardingFeatureReminderSubtitle =>
      'Smart reminders and overdue alerts keep every key moment on track.';

  @override
  String get todayOverdue => 'Overdue';

  @override
  String get todayUpcoming => 'Upcoming';

  @override
  String get todayNoOverdueTasks => 'No overdue tasks';

  @override
  String get todayAddTask => 'Add task';

  @override
  String get todayNoTasksToday => 'No tasks today';

  @override
  String get todayCapture => 'Capture';

  @override
  String get todayNoCompletedTasks => 'No completed tasks yet';

  @override
  String todayCompletedCount(Object count) {
    return 'Completed ($count)';
  }

  @override
  String todaySharedPending(Object count) {
    return '$count shared tasks pending';
  }

  @override
  String get todaySharedPendingSubtitle => 'New items from teams and groups';

  @override
  String get todayPending => 'pending';

  @override
  String todayPendingCount(Object count) {
    return '$count pending';
  }

  @override
  String get captureTitle => 'Capture Task';

  @override
  String get captureSubtitle => 'How would you like to add it?';

  @override
  String get capturePhoto => 'Photo';

  @override
  String get captureGallery => 'Gallery';

  @override
  String get capturePasteText => 'Paste Text';

  @override
  String get capturePasteTextSubtitle =>
      'Extract tasks from QQ, WeChat, or web content';

  @override
  String get captureVoiceInput => 'Voice Input';

  @override
  String get captureVoiceInputSubtitle => 'Quickly dictate a task';

  @override
  String get captureManualEntry => 'Manual Entry';

  @override
  String get captureManualEntrySubtitle => 'Fill in the details yourself';

  @override
  String get capturePrivacyNotice =>
      'Your input is processed by AI to identify titles and deadlines. Nothing is stored without your confirmation.';

  @override
  String get captureQuickAddHint => 'Quick add a task…';

  @override
  String get captureQuickAddExpand => 'Expand editor';

  @override
  String get captureQuickAddEditorTitle => 'Edit captured text';

  @override
  String get captureQuickAddEditorClose => 'Done editing';

  @override
  String get captureEmptyQuickAdd => 'Please enter a task first.';

  @override
  String captureInputTooLong(Object maxLength) {
    return 'Content is too long, kept the first $maxLength characters.';
  }

  @override
  String get captureMockOcrStarted => 'Mock OCR started';

  @override
  String get captureMockVoiceStarted => 'Mock voice input started';

  @override
  String get captureTagExam => 'Milestone';

  @override
  String get captureTagAssignment => 'Deliverable';

  @override
  String get captureTagMeeting => 'Meeting';

  @override
  String get captureSourceTextDisabled =>
      'Raw source text saving is off. Only structured results will be kept.';

  @override
  String get captureQuickAddSubmit => 'Create Task';

  @override
  String calendarTaskCount(Object count) {
    return '$count tasks';
  }

  @override
  String calendarTimelineSemantics(Object count) {
    return 'Timeline for the selected day, $count tasks';
  }

  @override
  String get calendarTimelineTitle => 'Day timeline';

  @override
  String get calendarAgendaOpen => 'View schedule';

  @override
  String calendarAgendaTitle(String date) {
    return 'Schedule for $date';
  }

  @override
  String get calendarAgendaHint =>
      'Tap a task to edit or an open time to add one.';

  @override
  String get calendarAgendaNow => 'Now';

  @override
  String calendarAgendaAddAt(String time) {
    return 'Add a task at $time';
  }

  @override
  String calendarAgendaTaskAt(String title, String time) {
    return '$title, $time';
  }

  @override
  String get calendarNoTasks => 'No tasks for this day';

  @override
  String get calendarScheduleTask => 'Plan this day';

  @override
  String get calendarScheduleTaskHint => 'New tasks will default to this date';

  @override
  String calendarPlanTitle(String date) {
    return 'Plan for $date';
  }

  @override
  String get calendarPlanHint =>
      'Choose existing tasks to add to this day. Their times will be preserved.';

  @override
  String get calendarPlanEmptyHint =>
      'Move existing tasks here, or create a new task.';

  @override
  String get calendarPlanNoCandidates => 'No other tasks to schedule';

  @override
  String get calendarPlanNewTask => 'New task';

  @override
  String get calendarPlanChooseTasks => 'Choose tasks to schedule';

  @override
  String calendarPlanSaveSelected(int count) {
    return 'Schedule $count';
  }

  @override
  String calendarPlanOriginalDue(String date) {
    return 'Currently $date';
  }

  @override
  String calendarPlanPartialFailure(int success, int failed) {
    return 'Scheduled $success; $failed failed. You can retry.';
  }

  @override
  String get calendarPlanScheduleAction => 'Schedule tasks for this day';

  @override
  String calendarPlanSaved(int count) {
    return 'Scheduled $count tasks';
  }

  @override
  String get calendarPickAnotherDay => 'Pick another day';

  @override
  String get calendarRescheduleHint =>
      'Long press a task to move it to another date';

  @override
  String get taskRescheduleTitle => 'Reschedule task';

  @override
  String taskReschedulePreserveTime(String time) {
    return 'Keep the original due time · $time';
  }

  @override
  String get taskRescheduleChooseDate => 'Choose a date';

  @override
  String get taskRescheduleChooseDateHint => 'Pick a date from the calendar';

  @override
  String get taskRescheduleSuccess => 'Due date updated';

  @override
  String get calendarMonthView => 'Month View';

  @override
  String get calendarSwitchMonth => 'Switch month';

  @override
  String get draftsTitle => 'Review Drafts';

  @override
  String draftsDetectedCount(Object count) {
    return 'AI identified $count tasks from your text';
  }

  @override
  String get draftsNeedsConfirmation => 'Needs Confirmation';

  @override
  String get draftsHighConfidence => 'High Confidence';

  @override
  String get draftsSourceSummary => 'Original Source Summary';

  @override
  String get draftsAddToMyTodo => 'Add to My Todo';

  @override
  String get draftsPostToSpace => 'Post to Space';

  @override
  String draftsPostToTargetSpace(String spaceName) {
    return 'Post to $spaceName';
  }

  @override
  String get draftsConfirmAll => 'Confirm & Save All';

  @override
  String get draftsTaskTitle => 'Task Title';

  @override
  String get draftsDueDate => 'Due Date';

  @override
  String get draftsTime => 'Time';

  @override
  String get draftsImportant => 'Important';

  @override
  String get draftsNoSourceText => 'No source text available.';

  @override
  String get editTaskTitle => 'Edit Task';

  @override
  String get editTaskCourse => 'Category';

  @override
  String get editTaskImportant => 'Important';

  @override
  String get editTaskCompleted => 'Completed';

  @override
  String get editTaskPending => 'Pending';

  @override
  String get editTaskDeadline => 'Deadline';

  @override
  String get editTaskReminders => 'Reminders';

  @override
  String get editTaskReminderPastDueHint =>
      'The deadline has passed, so an advance reminder can\'t be set. Adjust the deadline to add one.';

  @override
  String get editTaskReminderValue => '1 day before, 2 hours before';

  @override
  String get editTaskNotes => 'Notes';

  @override
  String get editTaskNoNotes => 'No notes';

  @override
  String get editTaskSourceContext => 'Source Context';

  @override
  String get editTaskSourceLabel => 'Extracted from QQ group notification';

  @override
  String get editTaskNoSourceText => 'No source text available.';

  @override
  String get editTaskUnsavedChangesTitle => 'Discard unsaved changes?';

  @override
  String get editTaskUnsavedChangesMessage =>
      'Your changes will not be saved if you leave.';

  @override
  String get editTaskContinueEditing => 'Continue editing';

  @override
  String get editTaskDiscardChanges => 'Discard changes';

  @override
  String get coursesTitle => 'Categories';

  @override
  String get coursesAddNew => 'Add New Category';

  @override
  String get coursesEdit => 'Edit Category';

  @override
  String get coursesNameLabel => 'Category Name';

  @override
  String get coursesNameHint => 'Enter category name';

  @override
  String get coursesCreate => 'Create Category';

  @override
  String get coursesSaveChanges => 'Save Changes';

  @override
  String get coursesDeleteTitle => 'Delete Category';

  @override
  String coursesDeleteConfirm(Object courseName) {
    return 'Delete $courseName?';
  }

  @override
  String get coursesIntro =>
      'Categories help organize tasks, and AI can suggest them from your input.';

  @override
  String get coursesYourCourses => 'Your Categories';

  @override
  String get coursesEmpty => 'No categories yet';

  @override
  String get coursesCreateCategory => 'Create New Category';

  @override
  String coursesActiveTasks(Object count) {
    return '$count active tasks';
  }

  @override
  String get spacesTitle => 'Spaces';

  @override
  String get spacesSubtitle =>
      'Collaborate with members to stay aligned on deadlines';

  @override
  String get spacesYourSpaces => 'Your Spaces';

  @override
  String get spacesJoinSpace => 'Join Space';

  @override
  String get spacesJoinCode => 'Invite Code';

  @override
  String get spacesCreateSpace => 'Create Space';

  @override
  String get spacesSharedPool => 'Shared Pool';

  @override
  String get spacesNewBadge => 'NEW';

  @override
  String get spacesViewAll => 'View All';

  @override
  String get spacesEmptyTitle => 'You have not joined any spaces yet';

  @override
  String get spacesEmptySubtitle =>
      'Join a team or group to start receiving shared tasks';

  @override
  String get spacesSharedPoolEmpty => 'No shared tasks right now';

  @override
  String get spacesSharedTasksLoading => 'Loading shared tasks';

  @override
  String get spacesSharedTasksLoadFailedRetry =>
      'Couldn\'t load shared tasks. Tap to retry.';

  @override
  String spacesPendingTasksAccessibilityLabel(int count) {
    return 'Pending shared tasks: $count';
  }

  @override
  String get sharedPoolFilterAll => 'All';

  @override
  String get sharedPoolFilterUnclaimed => 'Unclaimed';

  @override
  String get sharedPoolFilterMine => 'Mine';

  @override
  String get sharedPoolNoUnclaimedTasks => 'No unclaimed tasks right now';

  @override
  String get sharedPoolNoMineTasks => 'No tasks assigned to you right now';

  @override
  String get sharedPoolUnknownSpace => 'Unnamed space';

  @override
  String sharedPoolSpaceTaskCount(int count) {
    return '$count tasks';
  }

  @override
  String spacesSummaryNoSharedTasks(Object spacesCount) {
    return '$spacesCount spaces · No shared tasks right now';
  }

  @override
  String spacesSummaryWithSharedTasks(
      Object spacesCount, Object sharedTaskCount) {
    return '$spacesCount spaces · $sharedTaskCount shared tasks';
  }

  @override
  String spacesMembers(Object count) {
    return '$count members';
  }

  @override
  String get spacesTypeClass => 'Team';

  @override
  String get spacesTypeGroup => 'Group';

  @override
  String spacesPostedBy(Object name) {
    return 'Posted by $name';
  }

  @override
  String get spacesIgnore => 'Ignore';

  @override
  String get spacesIgnoredTasks => 'Ignored';

  @override
  String get spacesNoIgnoredTasks => 'No ignored tasks';

  @override
  String get spacesRestoreTask => 'Restore Task';

  @override
  String get spacesAddToMyTodo => 'Add to My Todo';

  @override
  String get spacesDetailSharedTasks => 'Shared Tasks';

  @override
  String get spacesManage => 'Manage Space';

  @override
  String get spacesActivityEmptyTitle => 'Invite someone to collaborate';

  @override
  String get spacesActivityEmptyHint => 'Member updates appear here.';

  @override
  String get spacesInviteMember => 'Invite a member';

  @override
  String get spacesInvitePickerTitle => 'Choose a space to invite to';

  @override
  String get spacesInvitePickerHint =>
      'Choose a space to open the system share sheet with its invite code.';

  @override
  String get spacesShareInvite => 'Share invite';

  @override
  String spacesInviteShareMessage(String spaceName, String inviteCode) {
    return 'Join my “$spaceName” space on Allflow. Open Allflow, go to “Spaces → Join space,” and enter invite code: $inviteCode.';
  }

  @override
  String get spacesInviteShareFallbackCopied =>
      'The share sheet could not open, so the invite code was copied for you to send manually.';

  @override
  String get spacesCopyInviteCode => 'Copy Invite Code';

  @override
  String get spacesInviteCodeCopied => 'Invite code copied';

  @override
  String get spacesJoinRequestSubmitted =>
      'Request sent. Waiting for owner or admin approval.';

  @override
  String get spacesInviteCodeInvalid => 'Invalid invite code';

  @override
  String get spacesJoinNeedLogin =>
      'Please sign in first before joining a space';

  @override
  String get spacesManageMembers => 'Manage Members';

  @override
  String get spacesJoinRequests => 'Join Requests';

  @override
  String get spacesMembersList => 'Members';

  @override
  String get spacesNoJoinRequests => 'No requests';

  @override
  String get spacesNoMembers => 'No members';

  @override
  String get spacesRoleOwner => 'Owner';

  @override
  String get spacesRoleAdmin => 'Admin';

  @override
  String get spacesRoleMember => 'Member';

  @override
  String get spacesStatusPending => 'Pending';

  @override
  String get spacesApprove => 'Approve';

  @override
  String get spacesReject => 'Reject';

  @override
  String get spacesMemberActions => 'Manage Member';

  @override
  String get spacesMakeAdmin => 'Make Admin';

  @override
  String get spacesRevokeAdmin => 'Revoke Admin';

  @override
  String get spacesTransferOwner => 'Transfer Owner';

  @override
  String get spacesTransferOwnerTitle => 'Transfer Owner';

  @override
  String spacesTransferOwnerConfirm(Object name) {
    return 'Transfer ownership to $name?';
  }

  @override
  String get spacesRemoveMember => 'Remove Member';

  @override
  String get spacesRemoveMemberTitle => 'Remove Member';

  @override
  String spacesRemoveMemberConfirm(Object name) {
    return 'Remove $name from this space?';
  }

  @override
  String get spacesRename => 'Edit Name';

  @override
  String get spacesNameLabel => 'Space Name';

  @override
  String get spacesDeleteTitle => 'Delete Space';

  @override
  String get spacesDeleteConfirm =>
      'After deletion, this space will be removed from this device and synced to other members.';

  @override
  String get sharedTaskCreateTitle => 'New Shared Task';

  @override
  String get sharedTaskEditTitle => 'Edit Shared Task';

  @override
  String get sharedTaskViewDetails => 'View task details';

  @override
  String get sharedTaskNoteLabel => 'Note';

  @override
  String get sharedTaskSourceLabel => 'Source text';

  @override
  String get sharedTaskTitleRequired => 'Please enter a task title.';

  @override
  String get sharedTaskSaveFailed =>
      'Couldn\'t save the shared task. Please try again.';

  @override
  String get sharedTaskDeleteTitle => 'Delete Shared Task';

  @override
  String get sharedTaskDeleteConfirm =>
      'Delete this shared task? This will sync to all members.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsDiagnosticsSupport => 'Diagnostics & Support';

  @override
  String get settingsDiagnosticsNotificationTest => 'Notification test';

  @override
  String get settingsDiagnosticsTest => 'Test';

  @override
  String get settingsDiagnosticsSync => 'Sync diagnostics';

  @override
  String get settingsDiagnosticsDiagnose => 'Diagnostics';

  @override
  String get settingsDiagnosticsRunLog => 'Runtime log';

  @override
  String get settingsDiagnosticsView => 'View';

  @override
  String get settingsDiagnosticsSendTestNotification =>
      'Send test notification';

  @override
  String get settingsDiagnosticsTestNotificationSubmitted =>
      'Test notification requested. Check your notification shade.';

  @override
  String get settingsDiagnosticsNotificationPermissionDenied =>
      'Notifications are disabled. Allow Allflow to send notifications.';

  @override
  String get settingsDiagnosticsNotificationServiceUnavailable =>
      'Notification service is unavailable. Check the runtime log.';

  @override
  String get settingsDiagnosticsNotificationReadFailed =>
      'Could not load notification diagnostics';

  @override
  String get settingsDiagnosticsSystemCapabilities => 'System capabilities';

  @override
  String get settingsDiagnosticsReminderQueue => 'Reminder queue';

  @override
  String get settingsDiagnosticsDeviceAndRecentActions =>
      'Device & recent activity';

  @override
  String get settingsDiagnosticsNotificationPermission => 'Notifications';

  @override
  String get settingsDiagnosticsScheduleMode => 'Scheduling mode';

  @override
  String get settingsDiagnosticsExactAlarmPermission =>
      'Exact-alarm permission';

  @override
  String get settingsDiagnosticsDeliveryTiming => 'Delivery timing';

  @override
  String get settingsDiagnosticsEnabled => 'Enabled';

  @override
  String get settingsDiagnosticsDisabled => 'Disabled';

  @override
  String get settingsDiagnosticsGranted => 'Granted';

  @override
  String get settingsDiagnosticsNotGranted => 'Not granted';

  @override
  String get settingsDiagnosticsReady => 'Ready';

  @override
  String get settingsDiagnosticsNotGuaranteedTimely => 'Timing not guaranteed';

  @override
  String get settingsDiagnosticsExactAlarmWhileIdle => 'Exact alarm while idle';

  @override
  String get settingsDiagnosticsEnableExactAlarm => 'Enable exact-alarm access';

  @override
  String get settingsDiagnosticsSystemPending => 'Pending in system';

  @override
  String settingsDiagnosticsItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get settingsDiagnosticsFutureLocalReminders =>
      'Future local reminders';

  @override
  String get settingsDiagnosticsNextReminder => 'Next reminder';

  @override
  String get settingsDiagnosticsNextNotificationId => 'Next notification ID';

  @override
  String get settingsDiagnosticsBackgroundRestrictions =>
      'Background restrictions';

  @override
  String get settingsDiagnosticsCheckManually => 'Check manually';

  @override
  String get settingsDiagnosticsMostRecentAction => 'Most recent action';

  @override
  String get settingsDiagnosticsActionResult => 'Action result';

  @override
  String get settingsDiagnosticsActionTask => 'Action task';

  @override
  String get settingsDiagnosticsActionTime => 'Action time';

  @override
  String get settingsDiagnosticsActionError => 'Action error';

  @override
  String get settingsDiagnosticsNoValue => 'None';

  @override
  String get settingsDiagnosticsBackgroundGuidanceTitle =>
      'Background reminders';

  @override
  String get settingsDiagnosticsBackgroundGuidanceMessage =>
      'If reminders arrive only while Allflow is open, allow background activity, exclude Allflow from battery optimization, and enable auto-start in system settings.';

  @override
  String get settingsDiagnosticsRefresh => 'Refresh diagnostics';

  @override
  String get settingsDiagnosticsReadAgain => 'Try again';

  @override
  String get settingsDiagnosticsExactAlarmEnabled =>
      'Exact-alarm access is enabled';

  @override
  String get settingsDiagnosticsExactAlarmNotGranted =>
      'Exact-alarm access was not granted. Delivery may be late.';

  @override
  String get settingsNotificationActionCompleted => 'Completed successfully';

  @override
  String get settingsNotificationActionSnoozed => 'Snoozed successfully';

  @override
  String get settingsNotificationActionIgnored => 'Ignored';

  @override
  String get settingsNotificationActionInvalidPayload => 'Invalid payload';

  @override
  String get settingsNotificationActionUnsupported => 'Unsupported action';

  @override
  String get settingsNotificationActionFailed => 'Action failed';

  @override
  String get settingsSyncRetryNow => 'Retry sync now';

  @override
  String get settingsSyncReadFailed => 'Could not load sync diagnostics';

  @override
  String get settingsSyncCurrentStatus => 'Current status';

  @override
  String get settingsSyncPendingUpload => 'Pending upload';

  @override
  String get settingsSyncFailedQueue => 'Failed queue';

  @override
  String get settingsSyncRecentSuccess => 'Most recent success';

  @override
  String get settingsSyncRecentFailure => 'Most recent failure';

  @override
  String get settingsSyncRecentError => 'Most recent error';

  @override
  String get settingsSyncWaiting => 'Waiting to sync';

  @override
  String get settingsSyncIdle => 'Idle';

  @override
  String get settingsSyncUploading => 'Uploading';

  @override
  String get settingsSyncPulling => 'Downloading';

  @override
  String get settingsAppTheme => 'App Theme';

  @override
  String get settingsFollowSystem => 'Follow system';

  @override
  String get settingsThemeLight => 'Light Mode';

  @override
  String get settingsThemeDark => 'Dark Mode';

  @override
  String get settingsChange => 'Change';

  @override
  String get settingsDefaultReminders => 'Default Reminders';

  @override
  String settingsReminderCount(Object count) {
    return '$count reminders';
  }

  @override
  String get settingsDefaultReminderValue => '1 day before, 2 hours before';

  @override
  String get settingsReduceMotion => 'Reduce Motion';

  @override
  String get settingsHighRefreshRate => 'High refresh rate';

  @override
  String get settingsDailySummary => 'Daily Summary';

  @override
  String get settingsDailySummaryTime => '8:00 AM';

  @override
  String get settingsAiPrivacy => 'AI & Privacy';

  @override
  String get settingsSaveSourceText => 'Save source text to tasks';

  @override
  String get settingsAiParsingPrivacy => 'AI Parsing Privacy';

  @override
  String get settingsPrivacyProvider => 'Provider';

  @override
  String get settingsAiPrivacyDataHeading => 'Data used for parsing';

  @override
  String get settingsAiPrivacyDataDescription =>
      'When parsing a task, its text and images are sent to DeepSeek through Allflow\'s parsing service. The source-text setting only affects task records; it does not change parsing or the on-device cache.';

  @override
  String get settingsAiParseCache => 'On-device parse cache';

  @override
  String settingsAiParseCacheDescription(int count) {
    return 'Up to $count recent text inputs and results are cached on this device to avoid duplicate requests.';
  }

  @override
  String get settingsClearAiParseCache => 'Clear on-device parse cache';

  @override
  String get settingsClearAiParseCacheConfirmTitle => 'Clear parse cache?';

  @override
  String get settingsClearAiParseCacheConfirmButton => 'Clear';

  @override
  String get settingsClearAiParseCacheConfirmMessage =>
      'This removes only the parse cache on this device. Saved tasks are unaffected; the same input will be parsed again.';

  @override
  String get settingsClearAiParseCacheDone => 'On-device parse cache cleared';

  @override
  String get settingsSpaces => 'Spaces';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountData => 'Account data';

  @override
  String get settingsAccountDetails => 'Account Details';

  @override
  String get settingsProfileDetails => 'Profile Details';

  @override
  String get settingsEditProfile => 'Edit Profile';

  @override
  String get settingsProfileName => 'allflow User';

  @override
  String get settingsProfileEmail => 'hello@allflow.app';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileMajor => 'Focused task manager';

  @override
  String get profileSectionSpaces => 'Spaces & Collaboration';

  @override
  String get profileSectionTools => 'Tools';

  @override
  String get profileSectionOther => 'Other';

  @override
  String get profileMenuMySpaces => 'My Spaces';

  @override
  String get profileMenuMySpacesSubtitle => 'View joined collaboration spaces';

  @override
  String get profileMenuJoinSpace => 'Create or Join Space';

  @override
  String get profileMenuJoinSpaceSubtitle => 'Join a space with an invite code';

  @override
  String get profileMenuCalendar => 'Calendar View';

  @override
  String get profileMenuCalendarSubtitle => 'Browse tasks by week or month';

  @override
  String get profileMenuCourses => 'Category Management';

  @override
  String get profileMenuCoursesSubtitle => 'Customize your task categories';

  @override
  String get profileMenuHelp => 'Help & Feedback';

  @override
  String get profileMenuHelpSubtitle => 'FAQ and suggestions';

  @override
  String get profileMenuAbout => 'About allflow';

  @override
  String profileMenuAboutSubtitle(String version) {
    return 'Version $version';
  }

  @override
  String get profileLogout => 'Sign Out';

  @override
  String get profileLogoutMessage =>
      'Demo logout only. No real auth action is performed.';

  @override
  String get profileHelpTitle => 'Help & Feedback';

  @override
  String get helpFeedbackIntro =>
      'Browse common questions or send us a problem or suggestion.';

  @override
  String get helpFaqTitle => 'Frequently asked questions';

  @override
  String get helpFaqCaptureTitle => 'How do I create a task quickly?';

  @override
  String get helpFaqCaptureBody =>
      'Capture text, speech, or an image from Home. Recognized items go to drafts first and become tasks only after you confirm them.';

  @override
  String get helpFaqReminderTitle => 'Why didn\'t I receive a reminder?';

  @override
  String get helpFaqReminderBody =>
      'Check that system notifications are enabled. On Android, open Settings to review notification diagnostics and exact-alarm access.';

  @override
  String get helpFaqSyncTitle => 'When do tasks sync?';

  @override
  String get helpFaqSyncBody =>
      'Tasks are saved on this device first and sync when the network returns. You can also retry sync and view diagnostics in Settings.';

  @override
  String get helpFaqDataTitle => 'How can I export or delete my account data?';

  @override
  String get helpFaqDataBody =>
      'Open Account data in Settings to export a JSON file or permanently delete your account.';

  @override
  String get helpFeedbackTitle => 'Send feedback';

  @override
  String get helpFeedbackBug => 'Report a problem';

  @override
  String get helpFeedbackIdea => 'Suggest a feature';

  @override
  String get helpFeedbackOther => 'Other';

  @override
  String get helpFeedbackHint =>
      'Describe the problem or idea (at least 5 characters)';

  @override
  String get helpFeedbackSubmit => 'Send feedback';

  @override
  String get helpFeedbackSent => 'Feedback sent. Thank you.';

  @override
  String get helpFeedbackFailed =>
      'Couldn\'t send feedback. Check your connection and try again.';

  @override
  String get helpFeedbackTooShort => 'Enter at least 5 characters.';

  @override
  String get accountDataTitle => 'Account data';

  @override
  String get accountDataExportTitle => 'Export data';

  @override
  String get accountDataExportBody =>
      'When online, Allflow syncs first and creates a JSON file with your tasks, categories, reminders, spaces, and collaboration content visible to you.';

  @override
  String get accountDataExportButton => 'Export JSON';

  @override
  String get accountDataExportShareText => 'Allflow account data export';

  @override
  String get accountDataExportSyncRequired =>
      'Some changes are still waiting to sync. Connect to the internet and finish syncing before exporting.';

  @override
  String get accountDataExportFailed =>
      'Export failed. Check your connection and sync status, then try again.';

  @override
  String get accountDataDeleteTitle => 'Delete account';

  @override
  String get accountDataDeleteBody =>
      'This permanently deletes your account and personal cloud data. Spaces with active members transfer to another member; spaces without active members and their shared tasks are deleted. This can\'t be undone.';

  @override
  String get accountDataDeleteButton => 'Delete account';

  @override
  String get accountDataDeleteConfirmTitle =>
      'Permanently delete your account?';

  @override
  String get accountDataDeleteConfirmBody =>
      'Type the text below to confirm deletion.';

  @override
  String get accountDataDeleteConfirmPhrase => 'DELETE';

  @override
  String get accountDataDeleteFailed =>
      'Couldn\'t delete the account. Check your connection and try again.';

  @override
  String get accountDataDeleteLocalCleanupFailed =>
      'The cloud account was deleted, but some data could not be cleared from this device. Reopen the app to check.';

  @override
  String get profileAboutTitle => 'About allflow';

  @override
  String profileAboutMessage(String version, String buildNumber) {
    return 'Version $version\nBuild $buildNumber';
  }

  @override
  String get profileMockAction => 'Demo action only.';

  @override
  String get permissionGuideTitle => 'Enable Notifications';

  @override
  String get permissionGuideDescription =>
      'allflow needs notification permission to remind you of upcoming task deadlines. Once enabled, you will receive:';

  @override
  String get permissionGuideFeature1 => '1 day before deadline';

  @override
  String get permissionGuideFeature2 => '2 hours before deadline';

  @override
  String get permissionGuideFeature3 => 'Daily reminder after overdue';

  @override
  String get permissionGuideButton => 'Enable Notifications';

  @override
  String get permissionGuideButtonDone => 'Enabled';

  @override
  String get permissionGuideSkip => 'Maybe Later';

  @override
  String get loginInviteCodeLabel => 'Invite Code';

  @override
  String get loginJoinSuccess => 'Joined space. Check your Spaces tab.';

  @override
  String get loginJoinNeedLogin =>
      'Please sign in first before joining a space.';

  @override
  String get loginInviteCodeInvalid => 'Invalid invite code.';

  @override
  String get loginPasswordResetSent =>
      'Password reset email sent. Check your inbox.';

  @override
  String get captureSmartCreate => 'Smart Create Task';

  @override
  String get captureVoiceTaskCreated => 'Voice task created. Opening details.';

  @override
  String get captureTaskCreated => 'Task created. Opening details.';

  @override
  String captureQuickAddTasksCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Created # tasks.',
      one: 'Created # task.',
    );
    return '$_temp0';
  }

  @override
  String get captureRuleFallback =>
      'Rule-based creation failed, switching to AI parsing.';

  @override
  String get captureAiNoTaskFallback =>
      'AI detected no reliable tasks, converted to manual drafts.';

  @override
  String get captureAiParseFallback =>
      'AI parsing failed, converted to manual drafts.';

  @override
  String get capturePendingDraftsReviewFirst =>
      'Review or discard the existing drafts before parsing another capture.';

  @override
  String get captureVoiceInitFailed =>
      'Voice input couldn\'t start. Allow Allflow to use the microphone and try again.';

  @override
  String get captureVoiceStartTooltip => 'Start voice input';

  @override
  String get captureVoiceCancelTooltip => 'Cancel voice startup';

  @override
  String get captureVoiceStopTooltip => 'Stop voice input';

  @override
  String get captureVoiceNoSpeech => 'No speech detected. Try again.';

  @override
  String get captureVoiceRecognitionFailed =>
      'Local voice recognition stopped unexpectedly. Try again.';

  @override
  String get captureProcessingTitle => 'Parsing tasks';

  @override
  String get captureProcessingSubtitle => 'Usually takes just a few seconds';

  @override
  String captureTimeRecognized(String time) {
    return 'Time recognized: $time';
  }

  @override
  String captureCalendarDefaultDate(Object date) {
    return 'Default date: $date. Add a time in your description.';
  }

  @override
  String get capturePhotoComingSoon => 'Photo capture coming soon';

  @override
  String get captureGalleryComingSoon => 'Gallery feature coming soon';

  @override
  String get captureImagePickFailed => 'Could not read the image. Try again.';

  @override
  String get captureImagePluginMissing =>
      'Image picker is not ready. Restart the app.';

  @override
  String get captureCameraUnsupported =>
      'This device does not support camera capture. Use Gallery instead.';

  @override
  String get captureGalleryUnsupported =>
      'This device does not support gallery selection.';

  @override
  String get captureOcrEmpty => 'No text recognized';

  @override
  String get captureOcrFailed => 'Image recognition failed. Try again.';

  @override
  String taskCompletedMessage(String title) {
    return '\"$title\" completed';
  }

  @override
  String get taskUndo => 'Undo';

  @override
  String taskRescheduleUndoSuccess(int count) {
    return 'Restored the original time for $count tasks.';
  }

  @override
  String taskRescheduleUndoPartial(int restored, int failed) {
    return 'Restored $restored; couldn\'t restore $failed.';
  }

  @override
  String get taskRescheduleUndoFailed =>
      'Couldn\'t restore the original task times.';

  @override
  String get taskReminderSchedulingFailed =>
      'Task saved, but the reminder could not be scheduled. Check notification and exact alarm permissions.';

  @override
  String get notificationScheduleModeUnavailable => 'Unavailable';

  @override
  String get editTaskDeleteTitle => 'Delete Task';

  @override
  String get editTaskDeleteConfirm =>
      'Are you sure you want to delete this task? This cannot be undone.';

  @override
  String get draftsViewAiResponse => 'AI';

  @override
  String get draftsViewSource => 'Source';

  @override
  String get draftsDetectedPrefix => 'AI identified';

  @override
  String get draftsDetectedSuffix => 'tasks from your text';

  @override
  String get draftsDeleteTitle => 'Delete Task';

  @override
  String get draftsDeleteConfirm =>
      'Are you sure you want to delete this task? This cannot be undone.';

  @override
  String get draftsLocalFallbackHint =>
      'Local fallback draft — no AI raw response recorded.';

  @override
  String get draftsJoinSpaceFirst => 'Please create or join a space first';

  @override
  String get draftsNoPublishPermission =>
      'No space is available for publishing';

  @override
  String draftsPostedTo(String spaceName) {
    return 'Posted to $spaceName';
  }

  @override
  String get navBack => 'Back';

  @override
  String get spaceTaskTemplatesMenu => 'Task templates';

  @override
  String get spaceTaskTemplatesApply => 'Apply a template';

  @override
  String get spaceTaskTemplatesSavePersonal => 'Save as personal template';

  @override
  String get spaceTaskTemplatesSaveToSpace => 'Save to this space';

  @override
  String get spaceTaskTemplatesPickerTitle => 'Choose a task template';

  @override
  String get spaceTaskTemplatesSpaceSection => 'Shared in this space';

  @override
  String get spaceTaskTemplatesPersonalSection => 'My templates';

  @override
  String get spaceTaskTemplatesBuiltInSection => 'Quick start';

  @override
  String get spaceTaskTemplatesNoShared =>
      'No shared templates yet. Save this task to make it available to space members.';

  @override
  String get spaceTaskTemplatesDelete => 'Delete template';

  @override
  String get spaceTaskTemplatesSavePersonalTitle => 'Save personal template';

  @override
  String get spaceTaskTemplatesSaveSpaceTitle => 'Save to space';

  @override
  String get spaceTaskTemplatesNameLabel => 'Template name';

  @override
  String get spaceTaskTemplatesTitleRequired =>
      'Enter a task title before saving a template';

  @override
  String get spaceTaskTemplatesSavedPersonal => 'Personal template saved';

  @override
  String get spaceTaskTemplatesSavedSpace =>
      'Saved to the space; members will see it when you\'re online';

  @override
  String get spaceTaskTemplatesSaveFailed => 'Couldn\'t save the template';

  @override
  String get taskChecklistTitle => 'Steps';

  @override
  String get taskChecklistAddHint => 'Add a step';

  @override
  String get taskChecklistRemove => 'Remove step';

  @override
  String taskChecklistProgress(int completed, int total) {
    return '$completed of $total steps complete';
  }

  @override
  String get captureClipboardDetected => 'Copied text found';

  @override
  String get captureClipboardAdd => 'Add as task';

  @override
  String get captureClipboardEmpty => 'No text on the clipboard';

  @override
  String get shortcutPasteTask => 'Paste as task';

  @override
  String get shortcutNewTask => 'New task';

  @override
  String get shortcutScanTask => 'Scan to task';
}
