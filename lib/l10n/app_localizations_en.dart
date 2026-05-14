// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CampusTodo';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonHide => 'Hide';

  @override
  String get commonShow => 'Show';

  @override
  String get commonToday => 'Today';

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
  String get loginTagline => 'Master your campus deadlines with AI';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailHint => 'your.name@university.edu';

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
  String get loginJoinClass => 'Join Class';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginCreateAccount => 'Create Account';

  @override
  String get loginPrivacyNotice => 'By continuing, you agree to our AI Privacy Policy';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Set up your CampusTodo profile';

  @override
  String get registerNameLabel => 'Name';

  @override
  String get registerNameHint => 'Your display name';

  @override
  String get registerNameRequired => 'Name is required.';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerEmailHint => 'your.name@university.edu';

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
  String get onboardingTitle => 'Master Your Campus Life';

  @override
  String get onboardingSubtitle => 'The smartest way to capture, organize, and sync your university tasks.';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingSignIn => 'Sign In';

  @override
  String get onboardingTermsNotice => 'By continuing, you agree to our Terms of Service';

  @override
  String get onboardingFeatureCaptureTitle => 'AI Task Capture';

  @override
  String get onboardingFeatureCaptureSubtitle => 'Turn group chats, screenshots, and syllabi into todo items instantly.';

  @override
  String get onboardingFeatureSpacesTitle => 'Shared Spaces';

  @override
  String get onboardingFeatureSpacesSubtitle => 'Join your class or study group to sync deadlines with classmates.';

  @override
  String get onboardingFeatureReminderTitle => 'Never Miss a Deadline';

  @override
  String get onboardingFeatureReminderSubtitle => 'Smart reminders and overdue alerts keep you on track for every exam.';

  @override
  String get todayOverdue => 'Overdue';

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
  String get todaySharedPendingSubtitle => 'New items from class and design group';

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
  String get captureQuickAddHint => 'Quick add, for example: math homework due tomorrow';

  @override
  String get captureEmptyQuickAdd => 'Please enter a task first.';

  @override
  String get captureMockOcrStarted => 'Mock OCR started';

  @override
  String get captureMockVoiceStarted => 'Mock voice input started';

  @override
  String get captureTagExam => 'Exam';

  @override
  String get captureTagAssignment => 'Assignment';

  @override
  String get captureTagMeeting => 'Meeting';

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
  String get editTaskCourse => 'Course';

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
}
