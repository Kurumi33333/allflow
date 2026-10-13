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
  String get commonToday => 'Today';

  @override
  String get navToday => 'Inbox';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navCapture => 'Capture';

  @override
  String get navSpaces => 'Spaces';

  @override
  String get navProfile => 'Profile';

  @override
  String get commonTomorrow => 'Tomorrow';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get authUnknownError => 'Something went wrong. Please try again later.';

  @override
  String get authInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authEmailNotConfirmed => 'Your email is not confirmed yet. Please check your inbox.';

  @override
  String get authUserAlreadyRegistered => 'This email is already registered. Please sign in instead.';

  @override
  String get authWeakPassword => 'Password is too weak. Please use at least 6 characters.';

  @override
  String get authInvalidEmail => 'Please enter a valid email address.';

  @override
  String get authNetworkError => 'Network error. Please check your connection and try again.';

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
  String get loginPrivacyNotice => 'By continuing, you agree to our AI Privacy Policy';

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
  String get registerPasswordTooShort => 'Password must be at least 6 characters.';

  @override
  String get registerSubmit => 'Create Account';

  @override
  String get registerHasAccount => 'Already have an account? Sign In';

  @override
  String get registerSuccessPendingConfirmation => 'Registration succeeded. Please confirm your email before signing in.';

  @override
  String get onboardingTitle => 'Master Your Work and Life Flow';

  @override
  String get onboardingSubtitle => 'The smarter way to capture, organize, and sync every task.';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingSignIn => 'Sign In';

  @override
  String get onboardingTermsNotice => 'By continuing, you agree to our Terms of Service';

  @override
  String get onboardingFeatureCaptureTitle => 'AI Task Capture';

  @override
  String get onboardingFeatureCaptureSubtitle => 'Turn messages, screenshots, and notices into todo items instantly.';

  @override
  String get onboardingFeatureSpacesTitle => 'Shared Spaces';

  @override
  String get onboardingFeatureSpacesSubtitle => 'Join teams or groups to sync deadlines with members.';

  @override
  String get onboardingFeatureReminderTitle => 'Never Miss a Deadline';

  @override
  String get onboardingFeatureReminderSubtitle => 'Smart reminders and overdue alerts keep every key moment on track.';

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
  String get capturePasteTextSubtitle => 'Extract tasks from QQ, WeChat, or web content';

  @override
  String get captureVoiceInput => 'Voice Input';

  @override
  String get captureVoiceInputSubtitle => 'Quickly dictate a task';

  @override
  String get captureManualEntry => 'Manual Entry';

  @override
  String get captureManualEntrySubtitle => 'Fill in the details yourself';

  @override
  String get capturePrivacyNotice => 'Your input is processed by AI to identify titles and deadlines. Nothing is stored without your confirmation.';

  @override
  String get captureQuickAddHint => 'Quick add a task…';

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
  String get captureSourceTextDisabled => 'Raw source text saving is off. Only structured results will be kept.';

  @override
  String get captureQuickAddSubmit => 'Create Task';

  @override
  String calendarTaskCount(Object count) {
    return '$count tasks';
  }

  @override
  String get calendarNoTasks => 'No tasks for this day';

  @override
  String get calendarPickAnotherDay => 'Pick another day';

  @override
  String get calendarRescheduleHint => 'Long press a task to move it to another date';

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
  String get coursesIntro => 'Categories help organize tasks, and AI can suggest them from your input.';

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
  String get spacesSubtitle => 'Collaborate with members to stay aligned on deadlines';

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
  String get spacesEmptySubtitle => 'Join a team or group to start receiving shared tasks';

  @override
  String get spacesSharedPoolEmpty => 'No shared tasks right now';

  @override
  String spacesSummaryNoSharedTasks(Object spacesCount) {
    return '$spacesCount spaces · No shared tasks right now';
  }

  @override
  String spacesSummaryWithSharedTasks(Object spacesCount, Object sharedTaskCount) {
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
  String get spacesCopyInviteCode => 'Copy Invite Code';

  @override
  String get spacesInviteCodeCopied => 'Invite code copied';

  @override
  String get spacesJoinRequestSubmitted => 'Request sent. Waiting for owner or admin approval.';

  @override
  String get spacesInviteCodeInvalid => 'Invalid invite code';

  @override
  String get spacesJoinNeedLogin => 'Please sign in first before joining a space';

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
  String get spacesDeleteConfirm => 'After deletion, this space will be removed from this device and synced to other members.';

  @override
  String get sharedTaskCreateTitle => 'New Shared Task';

  @override
  String get sharedTaskEditTitle => 'Edit Shared Task';

  @override
  String get sharedTaskDeleteTitle => 'Delete Shared Task';

  @override
  String get sharedTaskDeleteConfirm => 'Delete this shared task? This will sync to all members.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPreferences => 'Preferences';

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
  String get settingsSaveSourceText => 'Save Source Text';

  @override
  String get settingsAiParsingPrivacy => 'AI Parsing Privacy';

  @override
  String get settingsPrivacyProvider => 'Provider';

  @override
  String get settingsSpaces => 'Spaces';

  @override
  String get settingsAccount => 'Account';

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
  String get profileMenuAboutSubtitle => 'Version v2.0';

  @override
  String get profileLogout => 'Sign Out';

  @override
  String get profileLogoutMessage => 'Demo logout only. No real auth action is performed.';

  @override
  String get profileHelpTitle => 'Help & Feedback';

  @override
  String get profileHelpMessage => 'Demo help center. FAQ and feedback entry can be connected later.';

  @override
  String get profileAboutTitle => 'About allflow';

  @override
  String get profileAboutMessage => 'Demo about dialog. Version v2.0.';

  @override
  String get profileMockAction => 'Demo action only.';

  @override
  String get permissionGuideTitle => 'Enable Notifications';

  @override
  String get permissionGuideDescription => 'allflow needs notification permission to remind you of upcoming task deadlines. Once enabled, you will receive:';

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
  String get loginJoinNeedLogin => 'Please sign in first before joining a space.';

  @override
  String get loginInviteCodeInvalid => 'Invalid invite code.';

  @override
  String get loginPasswordResetSent => 'Password reset email sent. Check your inbox.';

  @override
  String get captureSmartCreate => 'Smart Create Task';

  @override
  String get captureVoiceTaskCreated => 'Voice task created. Opening details.';

  @override
  String get captureTaskCreated => 'Task created. Opening details.';

  @override
  String get captureRuleFallback => 'Rule-based creation failed, switching to AI parsing.';

  @override
  String get captureAiNoTaskFallback => 'AI detected no reliable tasks, converted to manual drafts.';

  @override
  String get captureAiParseFallback => 'AI parsing failed, converted to manual drafts.';

  @override
  String get captureVoiceInitFailed => 'System voice recognition is not installed or enabled on this device';

  @override
  String get captureVoiceStarting => 'Starting voice recognition...';

  @override
  String get captureVoiceListening => 'Listening, please speak...';

  @override
  String get captureVoiceStartTooltip => 'Start voice input';
  @override
  String get captureVoiceCancelTooltip => 'Cancel voice startup';
  @override
  String get captureVoiceStopTooltip => 'Stop voice input';

  @override
  String get captureVoiceNoSpeech => 'No speech detected. Try again.';

  @override
  String get captureVoiceRecognitionFailed => 'Voice recognition could not start. Check Allflow and the system speech engine microphone permissions.';

  @override
  String get captureProcessingTitle => 'Parsing tasks';

  @override
  String get captureProcessingSubtitle => 'Usually takes just a few seconds';

  @override
  String captureTimeRecognized(String time) {
    return 'Time recognized: $time';
  }

  @override
  String get captureNoTimeHint => 'No clear time detected, will send to AI for parsing';

  @override
  String get capturePhotoComingSoon => 'Photo capture coming soon';

  @override
  String get captureGalleryComingSoon => 'Gallery feature coming soon';

  @override
  String get captureImagePickFailed => 'Could not read the image. Try again.';

  @override
  String get captureImagePluginMissing => 'Image picker is not ready. Restart the app.';

  @override
  String get captureCameraUnsupported => 'This device does not support camera capture. Use Gallery instead.';

  @override
  String get captureGalleryUnsupported => 'This device does not support gallery selection.';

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
  String get editTaskDeleteTitle => 'Delete Task';

  @override
  String get editTaskDeleteConfirm => 'Are you sure you want to delete this task? This cannot be undone.';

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
  String get draftsDeleteConfirm => 'Are you sure you want to delete this task? This cannot be undone.';

  @override
  String get draftsLocalFallbackHint => 'Local fallback draft — no AI raw response recorded.';

  @override
  String get draftsJoinSpaceFirst => 'Please create or join a space first';

  @override
  String get draftsNoPublishPermission => 'No space is available for publishing';

  @override
  String draftsPostedTo(String spaceName) {
    return 'Posted to $spaceName';
  }

  @override
  String get navBack => 'Back';
}
