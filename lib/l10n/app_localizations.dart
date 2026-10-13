import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'allflow'**
  String get appTitle;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get commonHide;

  /// No description provided for @commonShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get commonShow;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get navCapture;

  /// No description provided for @navSpaces.
  ///
  /// In en, this message translates to:
  /// **'Spaces'**
  String get navSpaces;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @commonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get commonTomorrow;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @authUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again later.'**
  String get authUnknownError;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your email is not confirmed yet. Please check your inbox.'**
  String get authEmailNotConfirmed;

  /// No description provided for @authUserAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please sign in instead.'**
  String get authUserAlreadyRegistered;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please use at least 6 characters.'**
  String get authWeakPassword;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authInvalidEmail;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection and try again.'**
  String get authNetworkError;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Use AI to stay on top of every deadline'**
  String get loginTagline;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get loginEmailHint;

  /// No description provided for @loginEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get loginEmailRequired;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get loginEmailInvalid;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordHint;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get loginPasswordRequired;

  /// No description provided for @loginPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get loginPasswordTooShort;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get loginForgotPassword;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginSubmit;

  /// No description provided for @loginDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get loginDivider;

  /// No description provided for @loginJoinClass.
  ///
  /// In en, this message translates to:
  /// **'Join Space'**
  String get loginJoinClass;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get loginNoAccount;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get loginCreateAccount;

  /// No description provided for @loginPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our AI Privacy Policy'**
  String get loginPrivacyNotice;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your allflow profile'**
  String get registerSubtitle;

  /// No description provided for @registerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get registerNameLabel;

  /// No description provided for @registerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your display name'**
  String get registerNameHint;

  /// No description provided for @registerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get registerNameRequired;

  /// No description provided for @registerEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get registerEmailLabel;

  /// No description provided for @registerEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get registerEmailHint;

  /// No description provided for @registerEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get registerEmailRequired;

  /// No description provided for @registerEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get registerEmailInvalid;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get registerPasswordLabel;

  /// No description provided for @registerPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get registerPasswordHint;

  /// No description provided for @registerPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get registerPasswordRequired;

  /// No description provided for @registerPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get registerPasswordTooShort;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerSubmit;

  /// No description provided for @registerHasAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign In'**
  String get registerHasAccount;

  /// No description provided for @registerSuccessPendingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Registration succeeded. Please confirm your email before signing in.'**
  String get registerSuccessPendingConfirmation;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Master Your Work and Life Flow'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The smarter way to capture, organize, and sync every task.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get onboardingSignIn;

  /// No description provided for @onboardingTermsNotice.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our Terms of Service'**
  String get onboardingTermsNotice;

  /// No description provided for @onboardingFeatureCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Task Capture'**
  String get onboardingFeatureCaptureTitle;

  /// No description provided for @onboardingFeatureCaptureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn messages, screenshots, and notices into todo items instantly.'**
  String get onboardingFeatureCaptureSubtitle;

  /// No description provided for @onboardingFeatureSpacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared Spaces'**
  String get onboardingFeatureSpacesTitle;

  /// No description provided for @onboardingFeatureSpacesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join teams or groups to sync deadlines with members.'**
  String get onboardingFeatureSpacesSubtitle;

  /// No description provided for @onboardingFeatureReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Never Miss a Deadline'**
  String get onboardingFeatureReminderTitle;

  /// No description provided for @onboardingFeatureReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Smart reminders and overdue alerts keep every key moment on track.'**
  String get onboardingFeatureReminderSubtitle;

  /// No description provided for @todayOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get todayOverdue;

  /// No description provided for @todayUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get todayUpcoming;

  /// No description provided for @todayNoOverdueTasks.
  ///
  /// In en, this message translates to:
  /// **'No overdue tasks'**
  String get todayNoOverdueTasks;

  /// No description provided for @todayAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get todayAddTask;

  /// No description provided for @todayNoTasksToday.
  ///
  /// In en, this message translates to:
  /// **'No tasks today'**
  String get todayNoTasksToday;

  /// No description provided for @todayCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get todayCapture;

  /// No description provided for @todayNoCompletedTasks.
  ///
  /// In en, this message translates to:
  /// **'No completed tasks yet'**
  String get todayNoCompletedTasks;

  /// No description provided for @todayCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Completed ({count})'**
  String todayCompletedCount(Object count);

  /// No description provided for @todaySharedPending.
  ///
  /// In en, this message translates to:
  /// **'{count} shared tasks pending'**
  String todaySharedPending(Object count);

  /// No description provided for @todaySharedPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New items from teams and groups'**
  String get todaySharedPendingSubtitle;

  /// No description provided for @todayPending.
  ///
  /// In en, this message translates to:
  /// **'pending'**
  String get todayPending;

  /// No description provided for @todayPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String todayPendingCount(Object count);

  /// No description provided for @captureTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture Task'**
  String get captureTitle;

  /// No description provided for @captureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How would you like to add it?'**
  String get captureSubtitle;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get capturePhoto;

  /// No description provided for @captureGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get captureGallery;

  /// No description provided for @capturePasteText.
  ///
  /// In en, this message translates to:
  /// **'Paste Text'**
  String get capturePasteText;

  /// No description provided for @capturePasteTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Extract tasks from QQ, WeChat, or web content'**
  String get capturePasteTextSubtitle;

  /// No description provided for @captureVoiceInput.
  ///
  /// In en, this message translates to:
  /// **'Voice Input'**
  String get captureVoiceInput;

  /// No description provided for @captureVoiceInputSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quickly dictate a task'**
  String get captureVoiceInputSubtitle;

  /// No description provided for @captureManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Manual Entry'**
  String get captureManualEntry;

  /// No description provided for @captureManualEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details yourself'**
  String get captureManualEntrySubtitle;

  /// No description provided for @capturePrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Your input is processed by AI to identify titles and deadlines. Nothing is stored without your confirmation.'**
  String get capturePrivacyNotice;

  /// No description provided for @captureQuickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Quick add a task…'**
  String get captureQuickAddHint;

  /// No description provided for @captureEmptyQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Please enter a task first.'**
  String get captureEmptyQuickAdd;

  /// No description provided for @captureInputTooLong.
  ///
  /// In en, this message translates to:
  /// **'Content is too long, kept the first {maxLength} characters.'**
  String captureInputTooLong(Object maxLength);

  /// No description provided for @captureMockOcrStarted.
  ///
  /// In en, this message translates to:
  /// **'Mock OCR started'**
  String get captureMockOcrStarted;

  /// No description provided for @captureMockVoiceStarted.
  ///
  /// In en, this message translates to:
  /// **'Mock voice input started'**
  String get captureMockVoiceStarted;

  /// No description provided for @captureTagExam.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get captureTagExam;

  /// No description provided for @captureTagAssignment.
  ///
  /// In en, this message translates to:
  /// **'Deliverable'**
  String get captureTagAssignment;

  /// No description provided for @captureTagMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get captureTagMeeting;

  /// No description provided for @captureSourceTextDisabled.
  ///
  /// In en, this message translates to:
  /// **'Raw source text saving is off. Only structured results will be kept.'**
  String get captureSourceTextDisabled;

  /// No description provided for @captureQuickAddSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get captureQuickAddSubmit;

  /// No description provided for @calendarTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks'**
  String calendarTaskCount(Object count);

  /// No description provided for @calendarNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks for this day'**
  String get calendarNoTasks;

  /// No description provided for @calendarPickAnotherDay.
  ///
  /// In en, this message translates to:
  /// **'Pick another day'**
  String get calendarPickAnotherDay;

  /// No description provided for @calendarRescheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Long press a task to move it to another date'**
  String get calendarRescheduleHint;

  /// No description provided for @calendarMonthView.
  ///
  /// In en, this message translates to:
  /// **'Month View'**
  String get calendarMonthView;

  /// No description provided for @calendarSwitchMonth.
  ///
  /// In en, this message translates to:
  /// **'Switch month'**
  String get calendarSwitchMonth;

  /// No description provided for @draftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Drafts'**
  String get draftsTitle;

  /// No description provided for @draftsDetectedCount.
  ///
  /// In en, this message translates to:
  /// **'AI identified {count} tasks from your text'**
  String draftsDetectedCount(Object count);

  /// No description provided for @draftsNeedsConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Needs Confirmation'**
  String get draftsNeedsConfirmation;

  /// No description provided for @draftsHighConfidence.
  ///
  /// In en, this message translates to:
  /// **'High Confidence'**
  String get draftsHighConfidence;

  /// No description provided for @draftsSourceSummary.
  ///
  /// In en, this message translates to:
  /// **'Original Source Summary'**
  String get draftsSourceSummary;

  /// No description provided for @draftsAddToMyTodo.
  ///
  /// In en, this message translates to:
  /// **'Add to My Todo'**
  String get draftsAddToMyTodo;

  /// No description provided for @draftsPostToSpace.
  ///
  /// In en, this message translates to:
  /// **'Post to Space'**
  String get draftsPostToSpace;

  /// No description provided for @draftsPostToTargetSpace.
  ///
  /// In en, this message translates to:
  /// **'Post to {spaceName}'**
  String draftsPostToTargetSpace(String spaceName);

  /// No description provided for @draftsConfirmAll.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Save All'**
  String get draftsConfirmAll;

  /// No description provided for @draftsTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Title'**
  String get draftsTaskTitle;

  /// No description provided for @draftsDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get draftsDueDate;

  /// No description provided for @draftsTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get draftsTime;

  /// No description provided for @draftsImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get draftsImportant;

  /// No description provided for @draftsNoSourceText.
  ///
  /// In en, this message translates to:
  /// **'No source text available.'**
  String get draftsNoSourceText;

  /// No description provided for @editTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTaskTitle;

  /// No description provided for @editTaskCourse.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get editTaskCourse;

  /// No description provided for @editTaskImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get editTaskImportant;

  /// No description provided for @editTaskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get editTaskCompleted;

  /// No description provided for @editTaskPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get editTaskPending;

  /// No description provided for @editTaskDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get editTaskDeadline;

  /// No description provided for @editTaskReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get editTaskReminders;

  /// No description provided for @editTaskReminderValue.
  ///
  /// In en, this message translates to:
  /// **'1 day before, 2 hours before'**
  String get editTaskReminderValue;

  /// No description provided for @editTaskNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get editTaskNotes;

  /// No description provided for @editTaskNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get editTaskNoNotes;

  /// No description provided for @editTaskSourceContext.
  ///
  /// In en, this message translates to:
  /// **'Source Context'**
  String get editTaskSourceContext;

  /// No description provided for @editTaskSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Extracted from QQ group notification'**
  String get editTaskSourceLabel;

  /// No description provided for @editTaskNoSourceText.
  ///
  /// In en, this message translates to:
  /// **'No source text available.'**
  String get editTaskNoSourceText;

  /// No description provided for @coursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get coursesTitle;

  /// No description provided for @coursesAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add New Category'**
  String get coursesAddNew;

  /// No description provided for @coursesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get coursesEdit;

  /// No description provided for @coursesNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get coursesNameLabel;

  /// No description provided for @coursesNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter category name'**
  String get coursesNameHint;

  /// No description provided for @coursesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Category'**
  String get coursesCreate;

  /// No description provided for @coursesSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get coursesSaveChanges;

  /// No description provided for @coursesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get coursesDeleteTitle;

  /// No description provided for @coursesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {courseName}?'**
  String coursesDeleteConfirm(Object courseName);

  /// No description provided for @coursesIntro.
  ///
  /// In en, this message translates to:
  /// **'Categories help organize tasks, and AI can suggest them from your input.'**
  String get coursesIntro;

  /// No description provided for @coursesYourCourses.
  ///
  /// In en, this message translates to:
  /// **'Your Categories'**
  String get coursesYourCourses;

  /// No description provided for @coursesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get coursesEmpty;

  /// No description provided for @coursesCreateCategory.
  ///
  /// In en, this message translates to:
  /// **'Create New Category'**
  String get coursesCreateCategory;

  /// No description provided for @coursesActiveTasks.
  ///
  /// In en, this message translates to:
  /// **'{count} active tasks'**
  String coursesActiveTasks(Object count);

  /// No description provided for @spacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Spaces'**
  String get spacesTitle;

  /// No description provided for @spacesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Collaborate with members to stay aligned on deadlines'**
  String get spacesSubtitle;

  /// No description provided for @spacesYourSpaces.
  ///
  /// In en, this message translates to:
  /// **'Your Spaces'**
  String get spacesYourSpaces;

  /// No description provided for @spacesJoinSpace.
  ///
  /// In en, this message translates to:
  /// **'Join Space'**
  String get spacesJoinSpace;

  /// No description provided for @spacesJoinCode.
  ///
  /// In en, this message translates to:
  /// **'Invite Code'**
  String get spacesJoinCode;

  /// No description provided for @spacesCreateSpace.
  ///
  /// In en, this message translates to:
  /// **'Create Space'**
  String get spacesCreateSpace;

  /// No description provided for @spacesSharedPool.
  ///
  /// In en, this message translates to:
  /// **'Shared Pool'**
  String get spacesSharedPool;

  /// No description provided for @spacesNewBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get spacesNewBadge;

  /// No description provided for @spacesViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get spacesViewAll;

  /// No description provided for @spacesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You have not joined any spaces yet'**
  String get spacesEmptyTitle;

  /// No description provided for @spacesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join a team or group to start receiving shared tasks'**
  String get spacesEmptySubtitle;

  /// No description provided for @spacesSharedPoolEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shared tasks right now'**
  String get spacesSharedPoolEmpty;

  /// No description provided for @spacesSummaryNoSharedTasks.
  ///
  /// In en, this message translates to:
  /// **'{spacesCount} spaces · No shared tasks right now'**
  String spacesSummaryNoSharedTasks(Object spacesCount);

  /// No description provided for @spacesSummaryWithSharedTasks.
  ///
  /// In en, this message translates to:
  /// **'{spacesCount} spaces · {sharedTaskCount} shared tasks'**
  String spacesSummaryWithSharedTasks(Object spacesCount, Object sharedTaskCount);

  /// No description provided for @spacesMembers.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String spacesMembers(Object count);

  /// No description provided for @spacesTypeClass.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get spacesTypeClass;

  /// No description provided for @spacesTypeGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get spacesTypeGroup;

  /// No description provided for @spacesPostedBy.
  ///
  /// In en, this message translates to:
  /// **'Posted by {name}'**
  String spacesPostedBy(Object name);

  /// No description provided for @spacesIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get spacesIgnore;

  /// No description provided for @spacesIgnoredTasks.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get spacesIgnoredTasks;

  /// No description provided for @spacesNoIgnoredTasks.
  ///
  /// In en, this message translates to:
  /// **'No ignored tasks'**
  String get spacesNoIgnoredTasks;

  /// No description provided for @spacesRestoreTask.
  ///
  /// In en, this message translates to:
  /// **'Restore Task'**
  String get spacesRestoreTask;

  /// No description provided for @spacesAddToMyTodo.
  ///
  /// In en, this message translates to:
  /// **'Add to My Todo'**
  String get spacesAddToMyTodo;

  /// No description provided for @spacesDetailSharedTasks.
  ///
  /// In en, this message translates to:
  /// **'Shared Tasks'**
  String get spacesDetailSharedTasks;

  /// No description provided for @spacesManage.
  ///
  /// In en, this message translates to:
  /// **'Manage Space'**
  String get spacesManage;

  /// No description provided for @spacesCopyInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Invite Code'**
  String get spacesCopyInviteCode;

  /// No description provided for @spacesInviteCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied'**
  String get spacesInviteCodeCopied;

  /// No description provided for @spacesJoinRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Waiting for owner or admin approval.'**
  String get spacesJoinRequestSubmitted;

  /// No description provided for @spacesInviteCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid invite code'**
  String get spacesInviteCodeInvalid;

  /// No description provided for @spacesJoinNeedLogin.
  ///
  /// In en, this message translates to:
  /// **'Please sign in first before joining a space'**
  String get spacesJoinNeedLogin;

  /// No description provided for @spacesManageMembers.
  ///
  /// In en, this message translates to:
  /// **'Manage Members'**
  String get spacesManageMembers;

  /// No description provided for @spacesJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'Join Requests'**
  String get spacesJoinRequests;

  /// No description provided for @spacesMembersList.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get spacesMembersList;

  /// No description provided for @spacesNoJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests'**
  String get spacesNoJoinRequests;

  /// No description provided for @spacesNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members'**
  String get spacesNoMembers;

  /// No description provided for @spacesRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get spacesRoleOwner;

  /// No description provided for @spacesRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get spacesRoleAdmin;

  /// No description provided for @spacesRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get spacesRoleMember;

  /// No description provided for @spacesStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get spacesStatusPending;

  /// No description provided for @spacesApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get spacesApprove;

  /// No description provided for @spacesReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get spacesReject;

  /// No description provided for @spacesMemberActions.
  ///
  /// In en, this message translates to:
  /// **'Manage Member'**
  String get spacesMemberActions;

  /// No description provided for @spacesMakeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make Admin'**
  String get spacesMakeAdmin;

  /// No description provided for @spacesRevokeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Revoke Admin'**
  String get spacesRevokeAdmin;

  /// No description provided for @spacesTransferOwner.
  ///
  /// In en, this message translates to:
  /// **'Transfer Owner'**
  String get spacesTransferOwner;

  /// No description provided for @spacesTransferOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Owner'**
  String get spacesTransferOwnerTitle;

  /// No description provided for @spacesTransferOwnerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership to {name}?'**
  String spacesTransferOwnerConfirm(Object name);

  /// No description provided for @spacesRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove Member'**
  String get spacesRemoveMember;

  /// No description provided for @spacesRemoveMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Member'**
  String get spacesRemoveMemberTitle;

  /// No description provided for @spacesRemoveMemberConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this space?'**
  String spacesRemoveMemberConfirm(Object name);

  /// No description provided for @spacesRename.
  ///
  /// In en, this message translates to:
  /// **'Edit Name'**
  String get spacesRename;

  /// No description provided for @spacesNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Space Name'**
  String get spacesNameLabel;

  /// No description provided for @spacesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Space'**
  String get spacesDeleteTitle;

  /// No description provided for @spacesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'After deletion, this space will be removed from this device and synced to other members.'**
  String get spacesDeleteConfirm;

  /// No description provided for @sharedTaskCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Shared Task'**
  String get sharedTaskCreateTitle;

  /// No description provided for @sharedTaskEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Shared Task'**
  String get sharedTaskEditTitle;

  /// No description provided for @sharedTaskDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Shared Task'**
  String get sharedTaskDeleteTitle;

  /// No description provided for @sharedTaskDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this shared task? This will sync to all members.'**
  String get sharedTaskDeleteConfirm;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsAppTheme.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get settingsAppTheme;

  /// No description provided for @settingsFollowSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get settingsFollowSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get settingsThemeDark;

  /// No description provided for @settingsChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get settingsChange;

  /// No description provided for @settingsDefaultReminders.
  ///
  /// In en, this message translates to:
  /// **'Default Reminders'**
  String get settingsDefaultReminders;

  /// No description provided for @settingsReminderCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reminders'**
  String settingsReminderCount(Object count);

  /// No description provided for @settingsDefaultReminderValue.
  ///
  /// In en, this message translates to:
  /// **'1 day before, 2 hours before'**
  String get settingsDefaultReminderValue;

  /// No description provided for @settingsReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce Motion'**
  String get settingsReduceMotion;

  /// No description provided for @settingsHighRefreshRate.
  ///
  /// In en, this message translates to:
  /// **'High refresh rate'**
  String get settingsHighRefreshRate;

  /// No description provided for @settingsDailySummary.
  ///
  /// In en, this message translates to:
  /// **'Daily Summary'**
  String get settingsDailySummary;

  /// No description provided for @settingsDailySummaryTime.
  ///
  /// In en, this message translates to:
  /// **'8:00 AM'**
  String get settingsDailySummaryTime;

  /// No description provided for @settingsAiPrivacy.
  ///
  /// In en, this message translates to:
  /// **'AI & Privacy'**
  String get settingsAiPrivacy;

  /// No description provided for @settingsSaveSourceText.
  ///
  /// In en, this message translates to:
  /// **'Save Source Text'**
  String get settingsSaveSourceText;

  /// No description provided for @settingsAiParsingPrivacy.
  ///
  /// In en, this message translates to:
  /// **'AI Parsing Privacy'**
  String get settingsAiParsingPrivacy;

  /// No description provided for @settingsPrivacyProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get settingsPrivacyProvider;

  /// No description provided for @settingsSpaces.
  ///
  /// In en, this message translates to:
  /// **'Spaces'**
  String get settingsSpaces;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get settingsAccountDetails;

  /// No description provided for @settingsProfileDetails.
  ///
  /// In en, this message translates to:
  /// **'Profile Details'**
  String get settingsProfileDetails;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsProfileName.
  ///
  /// In en, this message translates to:
  /// **'allflow User'**
  String get settingsProfileName;

  /// No description provided for @settingsProfileEmail.
  ///
  /// In en, this message translates to:
  /// **'hello@allflow.app'**
  String get settingsProfileEmail;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileMajor.
  ///
  /// In en, this message translates to:
  /// **'Focused task manager'**
  String get profileMajor;

  /// No description provided for @profileSectionSpaces.
  ///
  /// In en, this message translates to:
  /// **'Spaces & Collaboration'**
  String get profileSectionSpaces;

  /// No description provided for @profileSectionTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get profileSectionTools;

  /// No description provided for @profileSectionOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get profileSectionOther;

  /// No description provided for @profileMenuMySpaces.
  ///
  /// In en, this message translates to:
  /// **'My Spaces'**
  String get profileMenuMySpaces;

  /// No description provided for @profileMenuMySpacesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View joined collaboration spaces'**
  String get profileMenuMySpacesSubtitle;

  /// No description provided for @profileMenuJoinSpace.
  ///
  /// In en, this message translates to:
  /// **'Create or Join Space'**
  String get profileMenuJoinSpace;

  /// No description provided for @profileMenuJoinSpaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join a space with an invite code'**
  String get profileMenuJoinSpaceSubtitle;

  /// No description provided for @profileMenuCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar View'**
  String get profileMenuCalendar;

  /// No description provided for @profileMenuCalendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse tasks by week or month'**
  String get profileMenuCalendarSubtitle;

  /// No description provided for @profileMenuCourses.
  ///
  /// In en, this message translates to:
  /// **'Category Management'**
  String get profileMenuCourses;

  /// No description provided for @profileMenuCoursesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize your task categories'**
  String get profileMenuCoursesSubtitle;

  /// No description provided for @profileMenuHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & Feedback'**
  String get profileMenuHelp;

  /// No description provided for @profileMenuHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'FAQ and suggestions'**
  String get profileMenuHelpSubtitle;

  /// No description provided for @profileMenuAbout.
  ///
  /// In en, this message translates to:
  /// **'About allflow'**
  String get profileMenuAbout;

  /// No description provided for @profileMenuAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version v2.0'**
  String get profileMenuAboutSubtitle;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileLogout;

  /// No description provided for @profileLogoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo logout only. No real auth action is performed.'**
  String get profileLogoutMessage;

  /// No description provided for @profileHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Feedback'**
  String get profileHelpTitle;

  /// No description provided for @profileHelpMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo help center. FAQ and feedback entry can be connected later.'**
  String get profileHelpMessage;

  /// No description provided for @profileAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About allflow'**
  String get profileAboutTitle;

  /// No description provided for @profileAboutMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo about dialog. Version v2.0.'**
  String get profileAboutMessage;

  /// No description provided for @profileMockAction.
  ///
  /// In en, this message translates to:
  /// **'Demo action only.'**
  String get profileMockAction;

  /// No description provided for @permissionGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get permissionGuideTitle;

  /// No description provided for @permissionGuideDescription.
  ///
  /// In en, this message translates to:
  /// **'allflow needs notification permission to remind you of upcoming task deadlines. Once enabled, you will receive:'**
  String get permissionGuideDescription;

  /// No description provided for @permissionGuideFeature1.
  ///
  /// In en, this message translates to:
  /// **'1 day before deadline'**
  String get permissionGuideFeature1;

  /// No description provided for @permissionGuideFeature2.
  ///
  /// In en, this message translates to:
  /// **'2 hours before deadline'**
  String get permissionGuideFeature2;

  /// No description provided for @permissionGuideFeature3.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder after overdue'**
  String get permissionGuideFeature3;

  /// No description provided for @permissionGuideButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get permissionGuideButton;

  /// No description provided for @permissionGuideButtonDone.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get permissionGuideButtonDone;

  /// No description provided for @permissionGuideSkip.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get permissionGuideSkip;

  /// No description provided for @loginInviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite Code'**
  String get loginInviteCodeLabel;

  /// No description provided for @loginJoinSuccess.
  ///
  /// In en, this message translates to:
  /// **'Joined space. Check your Spaces tab.'**
  String get loginJoinSuccess;

  /// No description provided for @loginJoinNeedLogin.
  ///
  /// In en, this message translates to:
  /// **'Please sign in first before joining a space.'**
  String get loginJoinNeedLogin;

  /// No description provided for @loginInviteCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid invite code.'**
  String get loginInviteCodeInvalid;

  /// No description provided for @loginPasswordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent. Check your inbox.'**
  String get loginPasswordResetSent;

  /// No description provided for @captureSmartCreate.
  ///
  /// In en, this message translates to:
  /// **'Smart Create Task'**
  String get captureSmartCreate;

  /// No description provided for @captureVoiceTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'Voice task created. Opening details.'**
  String get captureVoiceTaskCreated;

  /// No description provided for @captureTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'Task created. Opening details.'**
  String get captureTaskCreated;

  /// No description provided for @captureRuleFallback.
  ///
  /// In en, this message translates to:
  /// **'Rule-based creation failed, switching to AI parsing.'**
  String get captureRuleFallback;

  /// No description provided for @captureAiNoTaskFallback.
  ///
  /// In en, this message translates to:
  /// **'AI detected no reliable tasks, converted to manual drafts.'**
  String get captureAiNoTaskFallback;

  /// No description provided for @captureAiParseFallback.
  ///
  /// In en, this message translates to:
  /// **'AI parsing failed, converted to manual drafts.'**
  String get captureAiParseFallback;

  /// No description provided for @captureVoiceInitFailed.
  ///
  /// In en, this message translates to:
  /// **'System voice recognition is not installed or enabled on this device'**
  String get captureVoiceInitFailed;

  /// No description provided for @captureVoiceStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting voice recognition...'**
  String get captureVoiceStarting;

  /// No description provided for @captureVoiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening, please speak...'**
  String get captureVoiceListening;

  /// No description provided for @captureVoiceStartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Start voice input'**
  String get captureVoiceStartTooltip;

  /// No description provided for @captureVoiceCancelTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel voice startup'**
  String get captureVoiceCancelTooltip;

  /// No description provided for @captureVoiceStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop voice input'**
  String get captureVoiceStopTooltip;

  /// No description provided for @captureVoiceNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'No speech detected. Try again.'**
  String get captureVoiceNoSpeech;

  /// No description provided for @captureVoiceRecognitionFailed.
  ///
  /// In en, this message translates to:
  /// **'Voice recognition could not start. Check Allflow and the system speech engine microphone permissions.'**
  String get captureVoiceRecognitionFailed;

  /// No description provided for @captureProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Parsing tasks'**
  String get captureProcessingTitle;

  /// No description provided for @captureProcessingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Usually takes just a few seconds'**
  String get captureProcessingSubtitle;

  /// No description provided for @captureTimeRecognized.
  ///
  /// In en, this message translates to:
  /// **'Time recognized: {time}'**
  String captureTimeRecognized(String time);

  /// No description provided for @captureNoTimeHint.
  ///
  /// In en, this message translates to:
  /// **'No clear time detected, will send to AI for parsing'**
  String get captureNoTimeHint;

  /// No description provided for @capturePhotoComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Photo capture coming soon'**
  String get capturePhotoComingSoon;

  /// No description provided for @captureGalleryComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Gallery feature coming soon'**
  String get captureGalleryComingSoon;

  /// No description provided for @captureImagePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the image. Try again.'**
  String get captureImagePickFailed;

  /// No description provided for @captureImagePluginMissing.
  ///
  /// In en, this message translates to:
  /// **'Image picker is not ready. Restart the app.'**
  String get captureImagePluginMissing;

  /// No description provided for @captureCameraUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device does not support camera capture. Use Gallery instead.'**
  String get captureCameraUnsupported;

  /// No description provided for @captureGalleryUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device does not support gallery selection.'**
  String get captureGalleryUnsupported;

  /// No description provided for @captureOcrEmpty.
  ///
  /// In en, this message translates to:
  /// **'No text recognized'**
  String get captureOcrEmpty;

  /// No description provided for @captureOcrFailed.
  ///
  /// In en, this message translates to:
  /// **'Image recognition failed. Try again.'**
  String get captureOcrFailed;

  /// No description provided for @taskCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" completed'**
  String taskCompletedMessage(String title);

  /// No description provided for @taskUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get taskUndo;

  /// No description provided for @editTaskDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get editTaskDeleteTitle;

  /// No description provided for @editTaskDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this task? This cannot be undone.'**
  String get editTaskDeleteConfirm;

  /// No description provided for @draftsViewAiResponse.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get draftsViewAiResponse;

  /// No description provided for @draftsViewSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get draftsViewSource;

  /// No description provided for @draftsDetectedPrefix.
  ///
  /// In en, this message translates to:
  /// **'AI identified'**
  String get draftsDetectedPrefix;

  /// No description provided for @draftsDetectedSuffix.
  ///
  /// In en, this message translates to:
  /// **'tasks from your text'**
  String get draftsDetectedSuffix;

  /// No description provided for @draftsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get draftsDeleteTitle;

  /// No description provided for @draftsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this task? This cannot be undone.'**
  String get draftsDeleteConfirm;

  /// No description provided for @draftsLocalFallbackHint.
  ///
  /// In en, this message translates to:
  /// **'Local fallback draft — no AI raw response recorded.'**
  String get draftsLocalFallbackHint;

  /// No description provided for @draftsJoinSpaceFirst.
  ///
  /// In en, this message translates to:
  /// **'Please create or join a space first'**
  String get draftsJoinSpaceFirst;

  /// No description provided for @draftsNoPublishPermission.
  ///
  /// In en, this message translates to:
  /// **'No space is available for publishing'**
  String get draftsNoPublishPermission;

  /// No description provided for @draftsPostedTo.
  ///
  /// In en, this message translates to:
  /// **'Posted to {spaceName}'**
  String draftsPostedTo(String spaceName);

  /// No description provided for @navBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get navBack;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
