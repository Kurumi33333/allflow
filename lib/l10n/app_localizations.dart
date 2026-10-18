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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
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

  /// No description provided for @commonMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get commonMore;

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

  /// No description provided for @inboxWeekPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get inboxWeekPlanTitle;

  /// No description provided for @inboxWeekReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get inboxWeekReview;

  /// No description provided for @inboxOverdueReview.
  ///
  /// In en, this message translates to:
  /// **'Review overdue'**
  String get inboxOverdueReview;

  /// No description provided for @inboxOverdueReviewTooltip.
  ///
  /// In en, this message translates to:
  /// **'View and reschedule overdue tasks'**
  String get inboxOverdueReviewTooltip;

  /// No description provided for @inboxOverdueReviewFirstUseHint.
  ///
  /// In en, this message translates to:
  /// **'Move overdue tasks to a new date or push them to tomorrow.'**
  String get inboxOverdueReviewFirstUseHint;

  /// No description provided for @inboxQuickCaptureFirstUseHint.
  ///
  /// In en, this message translates to:
  /// **'Tap here to jot down a task'**
  String get inboxQuickCaptureFirstUseHint;

  /// No description provided for @inboxSelectTasks.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get inboxSelectTasks;

  /// No description provided for @inboxSelectTask.
  ///
  /// In en, this message translates to:
  /// **'Select task {title}'**
  String inboxSelectTask(String title);

  /// No description provided for @inboxDeselectTask.
  ///
  /// In en, this message translates to:
  /// **'Deselect task {title}'**
  String inboxDeselectTask(String title);

  /// No description provided for @inboxSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String inboxSelectedCount(int count);

  /// No description provided for @inboxSelectAllTasks.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get inboxSelectAllTasks;

  /// No description provided for @inboxClearTaskSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get inboxClearTaskSelection;

  /// No description provided for @inboxBatchComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get inboxBatchComplete;

  /// No description provided for @inboxBatchReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get inboxBatchReschedule;

  /// No description provided for @inboxBatchDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get inboxBatchDelete;

  /// No description provided for @inboxBatchCompleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Completed {count} tasks.'**
  String inboxBatchCompleteSuccess(int count);

  /// No description provided for @inboxBatchRescheduleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled {count} tasks.'**
  String inboxBatchRescheduleSuccess(int count);

  /// No description provided for @inboxBatchDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted {count} tasks.'**
  String inboxBatchDeleteSuccess(int count);

  /// No description provided for @inboxBatchPartial.
  ///
  /// In en, this message translates to:
  /// **'Processed {success}; {failed} failed. You can retry.'**
  String inboxBatchPartial(int success, int failed);

  /// No description provided for @inboxBatchUndoSuccess.
  ///
  /// In en, this message translates to:
  /// **'Undid completion for {count} tasks.'**
  String inboxBatchUndoSuccess(int count);

  /// No description provided for @inboxBatchUndoPartial.
  ///
  /// In en, this message translates to:
  /// **'Fully undid {restored}; {failed} could not be fully undone.'**
  String inboxBatchUndoPartial(int restored, int failed);

  /// No description provided for @inboxBatchDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete selected tasks?'**
  String get inboxBatchDeleteConfirmTitle;

  /// No description provided for @inboxBatchDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will delete {count} tasks and can\'t be undone.'**
  String inboxBatchDeleteConfirmMessage(int count);

  /// No description provided for @overdueReviewProcessing.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get overdueReviewProcessing;

  /// No description provided for @overdueReviewAllTomorrow.
  ///
  /// In en, this message translates to:
  /// **'All tomorrow'**
  String get overdueReviewAllTomorrow;

  /// No description provided for @overdueReviewTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Move to tomorrow'**
  String get overdueReviewTomorrow;

  /// No description provided for @overdueReviewNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No overdue tasks need review today.'**
  String get overdueReviewNoTasks;

  /// No description provided for @overdueReviewPendingHint.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue tasks. Reschedule individually or move all to tomorrow.'**
  String overdueReviewPendingHint(int count);

  /// No description provided for @overdueReviewReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Rescheduling keeps the original reminder times.'**
  String get overdueReviewReminderHint;

  /// No description provided for @overdueReviewSelectToReschedule.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get overdueReviewSelectToReschedule;

  /// No description provided for @overdueReviewSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Move selected tasks to one date while keeping each original time and reminder.'**
  String get overdueReviewSelectionHint;

  /// No description provided for @overdueReviewSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected {count}'**
  String overdueReviewSelectedCount(int count);

  /// No description provided for @overdueReviewSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get overdueReviewSelectAll;

  /// No description provided for @overdueReviewDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get overdueReviewDeselectAll;

  /// No description provided for @overdueReviewMoveSelected.
  ///
  /// In en, this message translates to:
  /// **'Choose date · {count}'**
  String overdueReviewMoveSelected(int count);

  /// No description provided for @overdueReviewSelectTask.
  ///
  /// In en, this message translates to:
  /// **'Select task {title}'**
  String overdueReviewSelectTask(String title);

  /// No description provided for @overdueReviewMoveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled {count} tasks.'**
  String overdueReviewMoveSuccess(int count);

  /// No description provided for @overdueReviewMovePartial.
  ///
  /// In en, this message translates to:
  /// **'Moved {success}; {failed} remain overdue. You can retry.'**
  String overdueReviewMovePartial(int success, int failed);

  /// No description provided for @overdueReviewMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reschedule tasks. Try again.'**
  String get overdueReviewMoveFailed;

  /// No description provided for @inboxTasksLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading tasks'**
  String get inboxTasksLoading;

  /// No description provided for @inboxTasksLoadError.
  ///
  /// In en, this message translates to:
  /// **'Tasks couldn\'t be loaded'**
  String get inboxTasksLoadError;

  /// No description provided for @inboxTasksRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get inboxTasksRetry;

  /// No description provided for @inboxTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get inboxTasksEmpty;

  /// No description provided for @inboxSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching tasks'**
  String get inboxSearchEmpty;

  /// No description provided for @inboxCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this category'**
  String get inboxCategoryEmpty;

  /// No description provided for @navCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get navCapture;

  /// No description provided for @captureQuickAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick add a task'**
  String get captureQuickAddTooltip;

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

  /// No description provided for @policyDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'Product information draft (2026-10-15). Prepared from the current code and service configuration; deployment details and legal wording still need review before publication.'**
  String get policyDraftNotice;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacyTitle;

  /// No description provided for @privacyIntroHeading.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get privacyIntroHeading;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'Allflow supports personal task management and group collaboration. When you sign in, your email, profile, tasks, courses, reminders, sources, and collaboration records sync through Supabase. Data is also stored in the local database on this device for offline use.'**
  String get privacyIntro;

  /// No description provided for @privacyAccountHeading.
  ///
  /// In en, this message translates to:
  /// **'Account and product data'**
  String get privacyAccountHeading;

  /// No description provided for @privacyAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks, courses, reminders, sources, space memberships, and shared tasks are stored as you use these features. Support feedback submits its category, message, app version, and platform. Local notifications are scheduled by the notification service on your device.'**
  String get privacyAccountBody;

  /// No description provided for @privacyProcessingHeading.
  ///
  /// In en, this message translates to:
  /// **'Text, images, voice, and AI'**
  String get privacyProcessingHeading;

  /// No description provided for @privacyProcessingBody.
  ///
  /// In en, this message translates to:
  /// **'Image capture first uses Google ML Kit on this device to recognize text. Voice input uses the on-device sherpa-onnx model. When you submit content for smart parsing, the parsing input is sent through Allflow\'s ai-parse service to the currently configured DeepSeek provider; parsing flows that accept images may also send the image. AI results are task suggestions for you to review. The source-text setting controls whether task records retain the original text; it does not change parsing requests or the local parse cache.'**
  String get privacyProcessingBody;

  /// No description provided for @privacyLocalHeading.
  ///
  /// In en, this message translates to:
  /// **'On-device caches'**
  String get privacyLocalHeading;

  /// No description provided for @privacyLocalBody.
  ///
  /// In en, this message translates to:
  /// **'The app caches OCR text and AI parsing input/results on this device to reduce repeated recognition and requests. You can clear the AI parse cache in Settings. Deleting your account also clears local tasks, space data, and recognition caches.'**
  String get privacyLocalBody;

  /// No description provided for @privacySharingHeading.
  ///
  /// In en, this message translates to:
  /// **'Space collaboration'**
  String get privacySharingHeading;

  /// No description provided for @privacySharingBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks and templates in a shared space are available to members with access to that space. Leaving or deleting an account does not revoke data access other members already have through the space.'**
  String get privacySharingBody;

  /// No description provided for @privacyControlsHeading.
  ///
  /// In en, this message translates to:
  /// **'Export and deletion'**
  String get privacyControlsHeading;

  /// No description provided for @privacyControlsBody.
  ///
  /// In en, this message translates to:
  /// **'The Account Data page in Settings can export JSON or request account deletion. Before exporting, the app tries to sync and stops if changes are still unsynced. Account deletion requests server-side deletion and clears this device; some shared tasks may remain for active space members and be attributed to a deleted account.'**
  String get privacyControlsBody;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get termsTitle;

  /// No description provided for @termsUseHeading.
  ///
  /// In en, this message translates to:
  /// **'What the service does'**
  String get termsUseHeading;

  /// No description provided for @termsUseBody.
  ///
  /// In en, this message translates to:
  /// **'Allflow provides task capture, organization, calendar, reminders, and space collaboration. You can share text, links, or images from other apps into capture and review the content before saving it.'**
  String get termsUseBody;

  /// No description provided for @termsContentHeading.
  ///
  /// In en, this message translates to:
  /// **'Accounts and shared content'**
  String get termsContentHeading;

  /// No description provided for @termsContentBody.
  ///
  /// In en, this message translates to:
  /// **'Review the task content you submit and publish shared content only in spaces where you are authorized to use it. Space members may view and work with shared tasks and templates in that space. Some shared tasks may remain for active members after account deletion and be attributed to a deleted account.'**
  String get termsContentBody;

  /// No description provided for @termsAiHeading.
  ///
  /// In en, this message translates to:
  /// **'Smart parsing'**
  String get termsAiHeading;

  /// No description provided for @termsAiBody.
  ///
  /// In en, this message translates to:
  /// **'AI parsing can miss or misread tasks, dates, and reminders. Review and correct suggestions before saving; AI results enter a confirmation flow and do not confirm task details for you.'**
  String get termsAiBody;

  /// No description provided for @termsOfflineHeading.
  ///
  /// In en, this message translates to:
  /// **'Sync and reminders'**
  String get termsOfflineHeading;

  /// No description provided for @termsOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Changes made offline are saved on this device first and sync when a network is available. Export stops while changes remain unsynced to avoid creating an incomplete file. System permissions and device settings can affect notification delivery.'**
  String get termsOfflineBody;

  /// No description provided for @termsAccountHeading.
  ///
  /// In en, this message translates to:
  /// **'Account controls'**
  String get termsAccountHeading;

  /// No description provided for @termsAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You can export account data or request account deletion in Settings. Deletion clears personal account data and local data; shared content still used by space members may remain as described in the privacy information.'**
  String get termsAccountBody;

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

  /// No description provided for @captureQuickAddExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand editor'**
  String get captureQuickAddExpand;

  /// No description provided for @captureQuickAddEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit captured text'**
  String get captureQuickAddEditorTitle;

  /// No description provided for @captureQuickAddEditorClose.
  ///
  /// In en, this message translates to:
  /// **'Done editing'**
  String get captureQuickAddEditorClose;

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

  /// No description provided for @calendarTimelineSemantics.
  ///
  /// In en, this message translates to:
  /// **'Timeline for the selected day, {count} tasks'**
  String calendarTimelineSemantics(Object count);

  /// No description provided for @calendarTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Day timeline'**
  String get calendarTimelineTitle;

  /// No description provided for @calendarAgendaOpen.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get calendarAgendaOpen;

  /// No description provided for @calendarAgendaTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule for {date}'**
  String calendarAgendaTitle(String date);

  /// No description provided for @calendarAgendaHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a task to edit or an open time to add one.'**
  String get calendarAgendaHint;

  /// No description provided for @calendarAgendaNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get calendarAgendaNow;

  /// No description provided for @calendarAgendaAddAt.
  ///
  /// In en, this message translates to:
  /// **'Add a task at {time}'**
  String calendarAgendaAddAt(String time);

  /// No description provided for @calendarAgendaTaskAt.
  ///
  /// In en, this message translates to:
  /// **'{title}, {time}'**
  String calendarAgendaTaskAt(String title, String time);

  /// No description provided for @calendarNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks for this day'**
  String get calendarNoTasks;

  /// No description provided for @calendarScheduleTask.
  ///
  /// In en, this message translates to:
  /// **'Plan this day'**
  String get calendarScheduleTask;

  /// No description provided for @calendarScheduleTaskHint.
  ///
  /// In en, this message translates to:
  /// **'New tasks will default to this date'**
  String get calendarScheduleTaskHint;

  /// No description provided for @calendarPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan for {date}'**
  String calendarPlanTitle(String date);

  /// No description provided for @calendarPlanHint.
  ///
  /// In en, this message translates to:
  /// **'Choose existing tasks to add to this day. Their times will be preserved.'**
  String get calendarPlanHint;

  /// No description provided for @calendarPlanEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Move existing tasks here, or create a new task.'**
  String get calendarPlanEmptyHint;

  /// No description provided for @calendarPlanNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'No other tasks to schedule'**
  String get calendarPlanNoCandidates;

  /// No description provided for @calendarPlanNewTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get calendarPlanNewTask;

  /// No description provided for @calendarPlanChooseTasks.
  ///
  /// In en, this message translates to:
  /// **'Choose tasks to schedule'**
  String get calendarPlanChooseTasks;

  /// No description provided for @calendarPlanSaveSelected.
  ///
  /// In en, this message translates to:
  /// **'Schedule {count}'**
  String calendarPlanSaveSelected(int count);

  /// No description provided for @calendarPlanOriginalDue.
  ///
  /// In en, this message translates to:
  /// **'Currently {date}'**
  String calendarPlanOriginalDue(String date);

  /// No description provided for @calendarPlanPartialFailure.
  ///
  /// In en, this message translates to:
  /// **'Scheduled {success}; {failed} failed. You can retry.'**
  String calendarPlanPartialFailure(int success, int failed);

  /// No description provided for @calendarPlanScheduleAction.
  ///
  /// In en, this message translates to:
  /// **'Schedule tasks for this day'**
  String get calendarPlanScheduleAction;

  /// No description provided for @calendarPlanSaved.
  ///
  /// In en, this message translates to:
  /// **'Scheduled {count} tasks'**
  String calendarPlanSaved(int count);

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

  /// No description provided for @taskRescheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Reschedule task'**
  String get taskRescheduleTitle;

  /// No description provided for @taskReschedulePreserveTime.
  ///
  /// In en, this message translates to:
  /// **'Keep the original due time · {time}'**
  String taskReschedulePreserveTime(String time);

  /// No description provided for @taskRescheduleChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get taskRescheduleChooseDate;

  /// No description provided for @taskRescheduleChooseDateHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a date from the calendar'**
  String get taskRescheduleChooseDateHint;

  /// No description provided for @taskRescheduleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Due date updated'**
  String get taskRescheduleSuccess;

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

  /// No description provided for @editTaskReminderPastDueHint.
  ///
  /// In en, this message translates to:
  /// **'The deadline has passed, so an advance reminder can\'t be set. Adjust the deadline to add one.'**
  String get editTaskReminderPastDueHint;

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

  /// No description provided for @editTaskUnsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get editTaskUnsavedChangesTitle;

  /// No description provided for @editTaskUnsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes will not be saved if you leave.'**
  String get editTaskUnsavedChangesMessage;

  /// No description provided for @editTaskContinueEditing.
  ///
  /// In en, this message translates to:
  /// **'Continue editing'**
  String get editTaskContinueEditing;

  /// No description provided for @editTaskDiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get editTaskDiscardChanges;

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

  /// No description provided for @spacesSharedTasksLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading shared tasks'**
  String get spacesSharedTasksLoading;

  /// No description provided for @spacesSharedTasksLoadFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load shared tasks. Tap to retry.'**
  String get spacesSharedTasksLoadFailedRetry;

  /// No description provided for @spacesPendingTasksAccessibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending shared tasks: {count}'**
  String spacesPendingTasksAccessibilityLabel(int count);

  /// No description provided for @sharedPoolFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sharedPoolFilterAll;

  /// No description provided for @sharedPoolFilterUnclaimed.
  ///
  /// In en, this message translates to:
  /// **'Unclaimed'**
  String get sharedPoolFilterUnclaimed;

  /// No description provided for @sharedPoolFilterMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get sharedPoolFilterMine;

  /// No description provided for @sharedPoolNoUnclaimedTasks.
  ///
  /// In en, this message translates to:
  /// **'No unclaimed tasks right now'**
  String get sharedPoolNoUnclaimedTasks;

  /// No description provided for @sharedPoolNoMineTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks assigned to you right now'**
  String get sharedPoolNoMineTasks;

  /// No description provided for @sharedPoolUnknownSpace.
  ///
  /// In en, this message translates to:
  /// **'Unnamed space'**
  String get sharedPoolUnknownSpace;

  /// No description provided for @sharedPoolSpaceTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks'**
  String sharedPoolSpaceTaskCount(int count);

  /// No description provided for @spacesSummaryNoSharedTasks.
  ///
  /// In en, this message translates to:
  /// **'{spacesCount} spaces · No shared tasks right now'**
  String spacesSummaryNoSharedTasks(Object spacesCount);

  /// No description provided for @spacesSummaryWithSharedTasks.
  ///
  /// In en, this message translates to:
  /// **'{spacesCount} spaces · {sharedTaskCount} shared tasks'**
  String spacesSummaryWithSharedTasks(
      Object spacesCount, Object sharedTaskCount);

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

  /// No description provided for @spacesActivityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite someone to collaborate'**
  String get spacesActivityEmptyTitle;

  /// No description provided for @spacesActivityEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Member updates appear here.'**
  String get spacesActivityEmptyHint;

  /// No description provided for @spacesInviteMember.
  ///
  /// In en, this message translates to:
  /// **'Invite a member'**
  String get spacesInviteMember;

  /// No description provided for @spacesInvitePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a space to invite to'**
  String get spacesInvitePickerTitle;

  /// No description provided for @spacesInvitePickerHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a space to open the system share sheet with its invite code.'**
  String get spacesInvitePickerHint;

  /// No description provided for @spacesShareInvite.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get spacesShareInvite;

  /// No description provided for @spacesInviteShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join my “{spaceName}” space on Allflow. Open Allflow, go to “Spaces → Join space,” and enter invite code: {inviteCode}.'**
  String spacesInviteShareMessage(String spaceName, String inviteCode);

  /// No description provided for @spacesInviteShareFallbackCopied.
  ///
  /// In en, this message translates to:
  /// **'The share sheet could not open, so the invite code was copied for you to send manually.'**
  String get spacesInviteShareFallbackCopied;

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

  /// No description provided for @sharedTaskViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View task details'**
  String get sharedTaskViewDetails;

  /// No description provided for @sharedTaskNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get sharedTaskNoteLabel;

  /// No description provided for @sharedTaskSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source text'**
  String get sharedTaskSourceLabel;

  /// No description provided for @sharedTaskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a task title.'**
  String get sharedTaskTitleRequired;

  /// No description provided for @sharedTaskSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the shared task. Please try again.'**
  String get sharedTaskSaveFailed;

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

  /// No description provided for @settingsDiagnosticsSupport.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & Support'**
  String get settingsDiagnosticsSupport;

  /// No description provided for @settingsDiagnosticsNotificationTest.
  ///
  /// In en, this message translates to:
  /// **'Notification test'**
  String get settingsDiagnosticsNotificationTest;

  /// No description provided for @settingsDiagnosticsTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get settingsDiagnosticsTest;

  /// No description provided for @settingsDiagnosticsSync.
  ///
  /// In en, this message translates to:
  /// **'Sync diagnostics'**
  String get settingsDiagnosticsSync;

  /// No description provided for @settingsDiagnosticsDiagnose.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get settingsDiagnosticsDiagnose;

  /// No description provided for @settingsDiagnosticsRunLog.
  ///
  /// In en, this message translates to:
  /// **'Runtime log'**
  String get settingsDiagnosticsRunLog;

  /// No description provided for @settingsDiagnosticsView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get settingsDiagnosticsView;

  /// No description provided for @settingsDiagnosticsSendTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Send test notification'**
  String get settingsDiagnosticsSendTestNotification;

  /// No description provided for @settingsDiagnosticsTestNotificationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Test notification requested. Check your notification shade.'**
  String get settingsDiagnosticsTestNotificationSubmitted;

  /// No description provided for @settingsDiagnosticsNotificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled. Allow Allflow to send notifications.'**
  String get settingsDiagnosticsNotificationPermissionDenied;

  /// No description provided for @settingsDiagnosticsNotificationServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notification service is unavailable. Check the runtime log.'**
  String get settingsDiagnosticsNotificationServiceUnavailable;

  /// No description provided for @settingsDiagnosticsNotificationReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load notification diagnostics'**
  String get settingsDiagnosticsNotificationReadFailed;

  /// No description provided for @settingsDiagnosticsSystemCapabilities.
  ///
  /// In en, this message translates to:
  /// **'System capabilities'**
  String get settingsDiagnosticsSystemCapabilities;

  /// No description provided for @settingsDiagnosticsReminderQueue.
  ///
  /// In en, this message translates to:
  /// **'Reminder queue'**
  String get settingsDiagnosticsReminderQueue;

  /// No description provided for @settingsDiagnosticsDeviceAndRecentActions.
  ///
  /// In en, this message translates to:
  /// **'Device & recent activity'**
  String get settingsDiagnosticsDeviceAndRecentActions;

  /// No description provided for @settingsDiagnosticsNotificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsDiagnosticsNotificationPermission;

  /// No description provided for @settingsDiagnosticsScheduleMode.
  ///
  /// In en, this message translates to:
  /// **'Scheduling mode'**
  String get settingsDiagnosticsScheduleMode;

  /// No description provided for @settingsDiagnosticsExactAlarmPermission.
  ///
  /// In en, this message translates to:
  /// **'Exact-alarm permission'**
  String get settingsDiagnosticsExactAlarmPermission;

  /// No description provided for @settingsDiagnosticsDeliveryTiming.
  ///
  /// In en, this message translates to:
  /// **'Delivery timing'**
  String get settingsDiagnosticsDeliveryTiming;

  /// No description provided for @settingsDiagnosticsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get settingsDiagnosticsEnabled;

  /// No description provided for @settingsDiagnosticsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get settingsDiagnosticsDisabled;

  /// No description provided for @settingsDiagnosticsGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get settingsDiagnosticsGranted;

  /// No description provided for @settingsDiagnosticsNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Not granted'**
  String get settingsDiagnosticsNotGranted;

  /// No description provided for @settingsDiagnosticsReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get settingsDiagnosticsReady;

  /// No description provided for @settingsDiagnosticsNotGuaranteedTimely.
  ///
  /// In en, this message translates to:
  /// **'Timing not guaranteed'**
  String get settingsDiagnosticsNotGuaranteedTimely;

  /// No description provided for @settingsDiagnosticsExactAlarmWhileIdle.
  ///
  /// In en, this message translates to:
  /// **'Exact alarm while idle'**
  String get settingsDiagnosticsExactAlarmWhileIdle;

  /// No description provided for @settingsDiagnosticsEnableExactAlarm.
  ///
  /// In en, this message translates to:
  /// **'Enable exact-alarm access'**
  String get settingsDiagnosticsEnableExactAlarm;

  /// No description provided for @settingsDiagnosticsSystemPending.
  ///
  /// In en, this message translates to:
  /// **'Pending in system'**
  String get settingsDiagnosticsSystemPending;

  /// No description provided for @settingsDiagnosticsItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} item} other{{count} items}}'**
  String settingsDiagnosticsItemCount(int count);

  /// No description provided for @settingsDiagnosticsFutureLocalReminders.
  ///
  /// In en, this message translates to:
  /// **'Future local reminders'**
  String get settingsDiagnosticsFutureLocalReminders;

  /// No description provided for @settingsDiagnosticsNextReminder.
  ///
  /// In en, this message translates to:
  /// **'Next reminder'**
  String get settingsDiagnosticsNextReminder;

  /// No description provided for @settingsDiagnosticsNextNotificationId.
  ///
  /// In en, this message translates to:
  /// **'Next notification ID'**
  String get settingsDiagnosticsNextNotificationId;

  /// No description provided for @settingsDiagnosticsBackgroundRestrictions.
  ///
  /// In en, this message translates to:
  /// **'Background restrictions'**
  String get settingsDiagnosticsBackgroundRestrictions;

  /// No description provided for @settingsDiagnosticsCheckManually.
  ///
  /// In en, this message translates to:
  /// **'Check manually'**
  String get settingsDiagnosticsCheckManually;

  /// No description provided for @settingsDiagnosticsMostRecentAction.
  ///
  /// In en, this message translates to:
  /// **'Most recent action'**
  String get settingsDiagnosticsMostRecentAction;

  /// No description provided for @settingsDiagnosticsActionResult.
  ///
  /// In en, this message translates to:
  /// **'Action result'**
  String get settingsDiagnosticsActionResult;

  /// No description provided for @settingsDiagnosticsActionTask.
  ///
  /// In en, this message translates to:
  /// **'Action task'**
  String get settingsDiagnosticsActionTask;

  /// No description provided for @settingsDiagnosticsActionTime.
  ///
  /// In en, this message translates to:
  /// **'Action time'**
  String get settingsDiagnosticsActionTime;

  /// No description provided for @settingsDiagnosticsActionError.
  ///
  /// In en, this message translates to:
  /// **'Action error'**
  String get settingsDiagnosticsActionError;

  /// No description provided for @settingsDiagnosticsNoValue.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsDiagnosticsNoValue;

  /// No description provided for @settingsDiagnosticsBackgroundGuidanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Background reminders'**
  String get settingsDiagnosticsBackgroundGuidanceTitle;

  /// No description provided for @settingsDiagnosticsBackgroundGuidanceMessage.
  ///
  /// In en, this message translates to:
  /// **'If reminders arrive only while Allflow is open, allow background activity, exclude Allflow from battery optimization, and enable auto-start in system settings.'**
  String get settingsDiagnosticsBackgroundGuidanceMessage;

  /// No description provided for @settingsDiagnosticsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh diagnostics'**
  String get settingsDiagnosticsRefresh;

  /// No description provided for @settingsDiagnosticsReadAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get settingsDiagnosticsReadAgain;

  /// No description provided for @settingsDiagnosticsExactAlarmEnabled.
  ///
  /// In en, this message translates to:
  /// **'Exact-alarm access is enabled'**
  String get settingsDiagnosticsExactAlarmEnabled;

  /// No description provided for @settingsDiagnosticsExactAlarmNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Exact-alarm access was not granted. Delivery may be late.'**
  String get settingsDiagnosticsExactAlarmNotGranted;

  /// No description provided for @settingsNotificationActionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed successfully'**
  String get settingsNotificationActionCompleted;

  /// No description provided for @settingsNotificationActionSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Snoozed successfully'**
  String get settingsNotificationActionSnoozed;

  /// No description provided for @settingsNotificationActionIgnored.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get settingsNotificationActionIgnored;

  /// No description provided for @settingsNotificationActionInvalidPayload.
  ///
  /// In en, this message translates to:
  /// **'Invalid payload'**
  String get settingsNotificationActionInvalidPayload;

  /// No description provided for @settingsNotificationActionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported action'**
  String get settingsNotificationActionUnsupported;

  /// No description provided for @settingsNotificationActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Action failed'**
  String get settingsNotificationActionFailed;

  /// No description provided for @settingsSyncRetryNow.
  ///
  /// In en, this message translates to:
  /// **'Retry sync now'**
  String get settingsSyncRetryNow;

  /// No description provided for @settingsSyncReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load sync diagnostics'**
  String get settingsSyncReadFailed;

  /// No description provided for @settingsSyncCurrentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get settingsSyncCurrentStatus;

  /// No description provided for @settingsSyncPendingUpload.
  ///
  /// In en, this message translates to:
  /// **'Pending upload'**
  String get settingsSyncPendingUpload;

  /// No description provided for @settingsSyncFailedQueue.
  ///
  /// In en, this message translates to:
  /// **'Failed queue'**
  String get settingsSyncFailedQueue;

  /// No description provided for @settingsSyncRecentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Most recent success'**
  String get settingsSyncRecentSuccess;

  /// No description provided for @settingsSyncRecentFailure.
  ///
  /// In en, this message translates to:
  /// **'Most recent failure'**
  String get settingsSyncRecentFailure;

  /// No description provided for @settingsSyncRecentError.
  ///
  /// In en, this message translates to:
  /// **'Most recent error'**
  String get settingsSyncRecentError;

  /// No description provided for @settingsSyncWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get settingsSyncWaiting;

  /// No description provided for @settingsSyncIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get settingsSyncIdle;

  /// No description provided for @settingsSyncUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get settingsSyncUploading;

  /// No description provided for @settingsSyncPulling.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get settingsSyncPulling;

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
  /// **'Save source text to tasks'**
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

  /// No description provided for @settingsAiPrivacyDataHeading.
  ///
  /// In en, this message translates to:
  /// **'Data used for parsing'**
  String get settingsAiPrivacyDataHeading;

  /// No description provided for @settingsAiPrivacyDataDescription.
  ///
  /// In en, this message translates to:
  /// **'When parsing a task, its text and images are sent to DeepSeek through Allflow\'s parsing service. The source-text setting only affects task records; it does not change parsing or the on-device cache.'**
  String get settingsAiPrivacyDataDescription;

  /// No description provided for @settingsAiParseCache.
  ///
  /// In en, this message translates to:
  /// **'On-device parse cache'**
  String get settingsAiParseCache;

  /// No description provided for @settingsAiParseCacheDescription.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} recent text inputs and results are cached on this device to avoid duplicate requests.'**
  String settingsAiParseCacheDescription(int count);

  /// No description provided for @settingsClearAiParseCache.
  ///
  /// In en, this message translates to:
  /// **'Clear on-device parse cache'**
  String get settingsClearAiParseCache;

  /// No description provided for @settingsClearAiParseCacheConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear parse cache?'**
  String get settingsClearAiParseCacheConfirmTitle;

  /// No description provided for @settingsClearAiParseCacheConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClearAiParseCacheConfirmButton;

  /// No description provided for @settingsClearAiParseCacheConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes only the parse cache on this device. Saved tasks are unaffected; the same input will be parsed again.'**
  String get settingsClearAiParseCacheConfirmMessage;

  /// No description provided for @settingsClearAiParseCacheDone.
  ///
  /// In en, this message translates to:
  /// **'On-device parse cache cleared'**
  String get settingsClearAiParseCacheDone;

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

  /// No description provided for @settingsAccountData.
  ///
  /// In en, this message translates to:
  /// **'Account data'**
  String get settingsAccountData;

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
  /// **'Version {version}'**
  String profileMenuAboutSubtitle(String version);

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

  /// No description provided for @helpFeedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Browse common questions or send us a problem or suggestion.'**
  String get helpFeedbackIntro;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get helpFaqTitle;

  /// No description provided for @helpFaqCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'How do I create a task quickly?'**
  String get helpFaqCaptureTitle;

  /// No description provided for @helpFaqCaptureBody.
  ///
  /// In en, this message translates to:
  /// **'Capture text, speech, or an image from Home. Recognized items go to drafts first and become tasks only after you confirm them.'**
  String get helpFaqCaptureBody;

  /// No description provided for @helpFaqReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Why didn\'t I receive a reminder?'**
  String get helpFaqReminderTitle;

  /// No description provided for @helpFaqReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Check that system notifications are enabled. On Android, open Settings to review notification diagnostics and exact-alarm access.'**
  String get helpFaqReminderBody;

  /// No description provided for @helpFaqSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'When do tasks sync?'**
  String get helpFaqSyncTitle;

  /// No description provided for @helpFaqSyncBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks are saved on this device first and sync when the network returns. You can also retry sync and view diagnostics in Settings.'**
  String get helpFaqSyncBody;

  /// No description provided for @helpFaqDataTitle.
  ///
  /// In en, this message translates to:
  /// **'How can I export or delete my account data?'**
  String get helpFaqDataTitle;

  /// No description provided for @helpFaqDataBody.
  ///
  /// In en, this message translates to:
  /// **'Open Account data in Settings to export a JSON file or permanently delete your account.'**
  String get helpFaqDataBody;

  /// No description provided for @helpFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get helpFeedbackTitle;

  /// No description provided for @helpFeedbackBug.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get helpFeedbackBug;

  /// No description provided for @helpFeedbackIdea.
  ///
  /// In en, this message translates to:
  /// **'Suggest a feature'**
  String get helpFeedbackIdea;

  /// No description provided for @helpFeedbackOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get helpFeedbackOther;

  /// No description provided for @helpFeedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem or idea (at least 5 characters)'**
  String get helpFeedbackHint;

  /// No description provided for @helpFeedbackSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get helpFeedbackSubmit;

  /// No description provided for @helpFeedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Feedback sent. Thank you.'**
  String get helpFeedbackSent;

  /// No description provided for @helpFeedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send feedback. Check your connection and try again.'**
  String get helpFeedbackFailed;

  /// No description provided for @helpFeedbackTooShort.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 5 characters.'**
  String get helpFeedbackTooShort;

  /// No description provided for @accountDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Account data'**
  String get accountDataTitle;

  /// No description provided for @accountDataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get accountDataExportTitle;

  /// No description provided for @accountDataExportBody.
  ///
  /// In en, this message translates to:
  /// **'When online, Allflow syncs first and creates a JSON file with your tasks, categories, reminders, spaces, and collaboration content visible to you.'**
  String get accountDataExportBody;

  /// No description provided for @accountDataExportButton.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get accountDataExportButton;

  /// No description provided for @accountDataExportShareText.
  ///
  /// In en, this message translates to:
  /// **'Allflow account data export'**
  String get accountDataExportShareText;

  /// No description provided for @accountDataExportSyncRequired.
  ///
  /// In en, this message translates to:
  /// **'Some changes are still waiting to sync. Connect to the internet and finish syncing before exporting.'**
  String get accountDataExportSyncRequired;

  /// No description provided for @accountDataExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed. Check your connection and sync status, then try again.'**
  String get accountDataExportFailed;

  /// No description provided for @accountDataDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDataDeleteTitle;

  /// No description provided for @accountDataDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and personal cloud data. Spaces with active members transfer to another member; spaces without active members and their shared tasks are deleted. This can\'t be undone.'**
  String get accountDataDeleteBody;

  /// No description provided for @accountDataDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDataDeleteButton;

  /// No description provided for @accountDataDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account?'**
  String get accountDataDeleteConfirmTitle;

  /// No description provided for @accountDataDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Type the text below to confirm deletion.'**
  String get accountDataDeleteConfirmBody;

  /// No description provided for @accountDataDeleteConfirmPhrase.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get accountDataDeleteConfirmPhrase;

  /// No description provided for @accountDataDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the account. Check your connection and try again.'**
  String get accountDataDeleteFailed;

  /// No description provided for @accountDataDeleteLocalCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'The cloud account was deleted, but some data could not be cleared from this device. Reopen the app to check.'**
  String get accountDataDeleteLocalCleanupFailed;

  /// No description provided for @profileAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About allflow'**
  String get profileAboutTitle;

  /// No description provided for @profileAboutMessage.
  ///
  /// In en, this message translates to:
  /// **'Version {version}\nBuild {buildNumber}'**
  String profileAboutMessage(String version, String buildNumber);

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

  /// No description provided for @captureQuickAddTasksCreated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Created # task.} other{Created # tasks.}}'**
  String captureQuickAddTasksCreated(int count);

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

  /// No description provided for @capturePendingDraftsReviewFirst.
  ///
  /// In en, this message translates to:
  /// **'Review or discard the existing drafts before parsing another capture.'**
  String get capturePendingDraftsReviewFirst;

  /// No description provided for @captureVoiceInitFailed.
  ///
  /// In en, this message translates to:
  /// **'Voice input couldn\'t start. Allow Allflow to use the microphone and try again.'**
  String get captureVoiceInitFailed;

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
  /// **'Local voice recognition stopped unexpectedly. Try again.'**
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

  /// No description provided for @captureCalendarDefaultDate.
  ///
  /// In en, this message translates to:
  /// **'Default date: {date}. Add a time in your description.'**
  String captureCalendarDefaultDate(Object date);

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

  /// No description provided for @taskRescheduleUndoSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored the original time for {count} tasks.'**
  String taskRescheduleUndoSuccess(int count);

  /// No description provided for @taskRescheduleUndoPartial.
  ///
  /// In en, this message translates to:
  /// **'Restored {restored}; couldn\'t restore {failed}.'**
  String taskRescheduleUndoPartial(int restored, int failed);

  /// No description provided for @taskRescheduleUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore the original task times.'**
  String get taskRescheduleUndoFailed;

  /// No description provided for @taskReminderSchedulingFailed.
  ///
  /// In en, this message translates to:
  /// **'Task saved, but the reminder could not be scheduled. Check notification and exact alarm permissions.'**
  String get taskReminderSchedulingFailed;

  /// No description provided for @notificationScheduleModeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get notificationScheduleModeUnavailable;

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

  /// No description provided for @spaceTaskTemplatesMenu.
  ///
  /// In en, this message translates to:
  /// **'Task templates'**
  String get spaceTaskTemplatesMenu;

  /// No description provided for @spaceTaskTemplatesApply.
  ///
  /// In en, this message translates to:
  /// **'Apply a template'**
  String get spaceTaskTemplatesApply;

  /// No description provided for @spaceTaskTemplatesSavePersonal.
  ///
  /// In en, this message translates to:
  /// **'Save as personal template'**
  String get spaceTaskTemplatesSavePersonal;

  /// No description provided for @spaceTaskTemplatesSaveToSpace.
  ///
  /// In en, this message translates to:
  /// **'Save to this space'**
  String get spaceTaskTemplatesSaveToSpace;

  /// No description provided for @spaceTaskTemplatesPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a task template'**
  String get spaceTaskTemplatesPickerTitle;

  /// No description provided for @spaceTaskTemplatesSpaceSection.
  ///
  /// In en, this message translates to:
  /// **'Shared in this space'**
  String get spaceTaskTemplatesSpaceSection;

  /// No description provided for @spaceTaskTemplatesPersonalSection.
  ///
  /// In en, this message translates to:
  /// **'My templates'**
  String get spaceTaskTemplatesPersonalSection;

  /// No description provided for @spaceTaskTemplatesBuiltInSection.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get spaceTaskTemplatesBuiltInSection;

  /// No description provided for @spaceTaskTemplatesNoShared.
  ///
  /// In en, this message translates to:
  /// **'No shared templates yet. Save this task to make it available to space members.'**
  String get spaceTaskTemplatesNoShared;

  /// No description provided for @spaceTaskTemplatesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete template'**
  String get spaceTaskTemplatesDelete;

  /// No description provided for @spaceTaskTemplatesSavePersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Save personal template'**
  String get spaceTaskTemplatesSavePersonalTitle;

  /// No description provided for @spaceTaskTemplatesSaveSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Save to space'**
  String get spaceTaskTemplatesSaveSpaceTitle;

  /// No description provided for @spaceTaskTemplatesNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get spaceTaskTemplatesNameLabel;

  /// No description provided for @spaceTaskTemplatesTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a task title before saving a template'**
  String get spaceTaskTemplatesTitleRequired;

  /// No description provided for @spaceTaskTemplatesSavedPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal template saved'**
  String get spaceTaskTemplatesSavedPersonal;

  /// No description provided for @spaceTaskTemplatesSavedSpace.
  ///
  /// In en, this message translates to:
  /// **'Saved to the space; members will see it when you\'re online'**
  String get spaceTaskTemplatesSavedSpace;

  /// No description provided for @spaceTaskTemplatesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the template'**
  String get spaceTaskTemplatesSaveFailed;

  /// No description provided for @taskChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get taskChecklistTitle;

  /// No description provided for @taskChecklistAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get taskChecklistAddHint;

  /// No description provided for @taskChecklistRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove step'**
  String get taskChecklistRemove;

  /// No description provided for @taskChecklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} steps complete'**
  String taskChecklistProgress(int completed, int total);

  /// No description provided for @captureClipboardDetected.
  ///
  /// In en, this message translates to:
  /// **'Copied text found'**
  String get captureClipboardDetected;

  /// No description provided for @captureClipboardAdd.
  ///
  /// In en, this message translates to:
  /// **'Add as task'**
  String get captureClipboardAdd;

  /// No description provided for @captureClipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No text on the clipboard'**
  String get captureClipboardEmpty;

  /// No description provided for @shortcutPasteTask.
  ///
  /// In en, this message translates to:
  /// **'Paste as task'**
  String get shortcutPasteTask;

  /// No description provided for @shortcutNewTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get shortcutNewTask;

  /// No description provided for @shortcutScanTask.
  ///
  /// In en, this message translates to:
  /// **'Scan to task'**
  String get shortcutScanTask;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
