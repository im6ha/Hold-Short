import 'package:flutter/material.dart';

/// App-wide English/French copy. The selected locale is updated by SettingsCubit.
/// UI routes listen to locale changes so these getters are evaluated again
/// whenever the language changes.
class AppStrings {
  AppStrings._();

  static Locale _locale = const Locale('en');

  static Locale get locale => _locale;

  static bool get _isFrench => _locale.languageCode == 'fr';

  static void setLocale(Locale locale) {
    _locale = locale.languageCode == 'fr' ? const Locale('fr') : const Locale('en');
  }

  static String _t(String key, String english) =>
      _isFrench ? (_french[key] ?? english) : english;

  static List<String> _list(String key, List<String> english) =>
      _isFrench ? (_frenchLists[key] ?? english) : english;

  static String get appNameUpper => _t("appNameUpper", "HOLD SHORT");
  static String get appName => _t("appName", "Hold Short");
  static String get tagline => _t("tagline", "Make the call.");
  static String get educationalNote => _t("educationalNote", "Educational reconstruction, not a perfect simulation of real-world operations. Actions and outcomes are simplified for learning.");
  static String get navHome => _t("navHome", "Home");
  static String get navIncidents => _t("navIncidents", "Incidents");
  static String get navAcademy => _t("navAcademy", "Academy");
  static String get navLogbook => _t("navLogbook", "Logbook");
  static String get free => _t("free", "FREE");
  static String get pro => _t("pro", "PRO");
  static String get close => _t("close", "Close");
  static String get cancelAction => _t("cancelAction", "Cancel");
  static String get done => _t("done", "Done");
  static String get retry => _t("retry", "Try again");
  static String get errorGeneric => _t("errorGeneric", "Something went wrong. Please try again.");
  static String get back => _t("back", "Back");
  static String get settingsTooltip => _t("settingsTooltip", "Settings");
  static String get minutesShort => _t("minutesShort", "min");
  static String get ageBadge => _t("ageBadge", "13+");
  static String get onboardingHeadline => _t("onboardingHeadline", "Experience the decisions behind aviation.");
  static String get onboardingSubtitle => _t("onboardingSubtitle", "Explore real incidents. Make the call.\nDiscover what happened.");
  static String get learnThroughExploration => _t("learnThroughExploration", "Learn through exploration");
  static String get onboardingDisclaimer => _t("onboardingDisclaimer", "Hold Short is an educational and entertainment application, not a flight or ATC training tool.");
  static String get acknowledgeDisclaimer => _t("acknowledgeDisclaimer", "I understand and acknowledge this educational disclaimer.");
  static String get getStarted => _t("getStarted", "Get Started");
  static String get authWelcomeBack => _t("authWelcomeBack", "Welcome back.");
  static String get loginSubtitle => _t("loginSubtitle", "Sign in to continue your learning.");
  static String get signIn => _t("signIn", "Sign In");
  static String get newToHoldShort => _t("newToHoldShort", "New to Hold Short?");
  static String get createAccountLink => _t("createAccountLink", "Create account");
  static String get registerTitle => _t("registerTitle", "Create your account.");
  static String get registerSubtitle => _t("registerSubtitle", "Save your progress and make the call.");
  static String get createAccount => _t("createAccount", "Create Account");
  static String get alreadyHaveAccount => _t("alreadyHaveAccount", "Already have an account?");
  static String get signInLink => _t("signInLink", "Sign in");
  static String get nicknameLabel => _t("nicknameLabel", "Nickname");
  static String get nicknameHint => _t("nicknameHint", "How should we call you?");
  static String get nicknameHelper => _t("nicknameHelper", "Shown in the app. It does not have to be unique.");
  static String get emailFieldLabel => _t("emailFieldLabel", "Email");
  static String get passwordLabel => _t("passwordLabel", "Password");
  static String get confirmPasswordLabel => _t("confirmPasswordLabel", "Confirm password");
  static String get emailRequired => _t("emailRequired", "Email is required.");
  static String get passwordRequired => _t("passwordRequired", "Password is required.");
  static String get nicknameRequired => _t("nicknameRequired", "Nickname is required.");
  static String get confirmPasswordRequired => _t("confirmPasswordRequired", "Please confirm your password.");
  static String get passwordsDoNotMatch => _t("passwordsDoNotMatch", "Passwords do not match.");
  static String get continueWithGoogle => _t("continueWithGoogle", "Continue with Google");
  static String get orSeparator => _t("orSeparator", "or");
  static String get googleFailed => _t("googleFailed", "Google sign-in failed. Please try again.");
  static String get signedInWithGoogle => _t("signedInWithGoogle", "Google");
  static String get account => _t("account", "Account");
  static String get signOut => _t("signOut", "Sign out");
  static String get signOutTitle => _t("signOutTitle", "Sign out?");
  static String get signOutBody => _t("signOutBody", "You will need to sign in again to continue.");
  static String get checkingSession => _t("checkingSession", "Checking your session...");
  static String get welcomeBack => _t("welcomeBack", "Welcome back, Captain.");
  static String get continueLearning => _t("continueLearning", "Continue learning");
  static String get continueReplay => _t("continueReplay", "Continue Replay");
  static String get nextDecisionAwaits => _t("nextDecisionAwaits", "Your next decision awaits");
  static String get featuredIncident => _t("featuredIncident", "Featured incident");
  static String get exploreIncident => _t("exploreIncident", "Explore Incident");
  static String get explore => _t("explore", "Explore");
  static String get incidentReplays => _t("incidentReplays", "Incident Replays");
  static String get atcAcademy => _t("atcAcademy", "ATC Academy");
  static String get exploreProRow => _t("exploreProRow", "Explore Hold Short Pro");
  static String get proActiveRow => _t("proActiveRow", "Hold Short Pro is active");
  static String get libraryTitle => _t("libraryTitle", "Incident Replays");
  static String get librarySubtitle => _t("librarySubtitle", "Explore. Decide. Learn.");
  static String get searchHint => _t("searchHint", "Search incidents or aircraft...");
  static String get allCategories => _t("allCategories", "All");
  static String get allIncidents => _t("allIncidents", "All incidents");
  static String get replaysCount => _t("replaysCount", "REPLAYS");
  static String get replaySingular => _t("replaySingular", "REPLAY");
  static String get completed => _t("completed", "Completed");
  static String get notStarted => _t("notStarted", "Not started");
  static String get proRequired => _t("proRequired", "Unlock with Pro");
  static String get noResultsTitle => _t("noResultsTitle", "No incidents found");
  static String get noResultsBody => _t("noResultsBody", "Try a different search or clear your filters.");
  static String get clearFilters => _t("clearFilters", "Clear filters");
  static String get filterTitle => _t("filterTitle", "Filter & sort");
  static String get sortBy => _t("sortBy", "Sort by");
  static String get showStatus => _t("showStatus", "Show");
  static String get filterTooltip => _t("filterTooltip", "Filter and sort");
  static String get resetFilters => _t("resetFilters", "Reset");
  static String get incidentBriefing => _t("incidentBriefing", "Incident briefing");
  static String get aircraft => _t("aircraft", "Aircraft");
  static String get eventCategory => _t("eventCategory", "Event category");
  static String get location => _t("location", "Location");
  static String get weatherConditions => _t("weatherConditions", "Weather conditions");
  static String get estimatedDuration => _t("estimatedDuration", "Estimated duration");
  static String get difficulty => _t("difficulty", "Difficulty");
  static String get yourRole => _t("yourRole", "Your role");
  static String get situation => _t("situation", "Situation");
  static String get startReplay => _t("startReplay", "Start Replay");
  static String get incidentNotFound => _t("incidentNotFound", "This incident could not be found.");
  static String get incidentReplayLabel => _t("incidentReplayLabel", "Incident replay");
  static String get theSituation => _t("theSituation", "The situation");
  static String get decisionHint => _t("decisionHint", "Consider the information available at this moment.");
  static String get confirmDecision => _t("confirmDecision", "Confirm Decision");
  static String get yourDecision => _t("yourDecision", "Your decision");
  static String get immediateConsequence => _t("immediateConsequence", "Immediate consequence");
  static String get whatHappensNext => _t("whatHappensNext", "What happens next?");
  static String get whyThisMatters => _t("whyThisMatters", "Why this matters");
  static String get continueToNext => _t("continueToNext", "Continue to Next Decision");
  static String get leaveReplayTitle => _t("leaveReplayTitle", "Leave this replay?");
  static String get leaveReplayBody => _t("leaveReplayBody", "Your progress is saved. You can continue from Home or the incident briefing.");
  static String get stay => _t("stay", "Stay");
  static String get leave => _t("leave", "Leave");
  static String get closeReplayTooltip => _t("closeReplayTooltip", "Close replay");
  static String get incidentDebrief => _t("incidentDebrief", "Incident Debrief");
  static String get replayComplete => _t("replayComplete", "Replay complete");
  static String get historicalOutcome => _t("historicalOutcome", "Historical outcome");
  static String get yourDecisions => _t("yourDecisions", "Your decisions");
  static String get simulatedPath => _t("simulatedPath", "Simulated path · Example summary");
  static String get notHistoricalSequence => _t("notHistoricalSequence", "Not the historical sequence of events.");
  static String get contributingFactors => _t("contributingFactors", "Contributing factors");
  static String get lessonsLearned => _t("lessonsLearned", "Lessons learned");
  static String get completeReplay => _t("completeReplay", "Complete Replay");
  static String get academyTitle => _t("academyTitle", "ATC Academy");
  static String get academySubtitle => _t("academySubtitle", "Learn the language of the skies.");
  static String get academyProgress => _t("academyProgress", "Your academy progress");
  static String get yourLessons => _t("yourLessons", "Your lessons");
  static String get shortExercises => _t("shortExercises", "short exercises");
  static String get available => _t("available", "Available");
  static String get inProgress => _t("inProgress", "In progress");
  static String get lessonLabel => _t("lessonLabel", "Lesson");
  static String get checkAnswer => _t("checkAnswer", "Check Answer");
  static String get nextQuestion => _t("nextQuestion", "Next Question");
  static String get finishLesson => _t("finishLesson", "Finish Lesson");
  static String get lessonCompleteTitle => _t("lessonCompleteTitle", "Lesson complete");
  static String get lessonCompleteBody => _t("lessonCompleteBody", "Nice work. Your progress has been added to your Pilot Logbook.");
  static String get correct => _t("correct", "Correct");
  static String get notQuite => _t("notQuite", "Not quite");
  static String get logbookTitle => _t("logbookTitle", "Pilot Logbook");
  static String get logbookSubtitle => _t("logbookSubtitle", "Your journey, one decision at a time.");
  static String get incidentRepliesComplete => _t("incidentRepliesComplete", "Incident replays complete");
  static String get atcLessonsComplete => _t("atcLessonsComplete", "ATC lessons complete");
  static String get learningProgress => _t("learningProgress", "Learning progress");
  static String get learningAchievements => _t("learningAchievements", "Learning achievements");
  static String get achievementsSubtitle => _t("achievementsSubtitle", "Milestones, not aviation qualifications.");
  static String get earned => _t("earned", "Earned");
  static String get locked => _t("locked", "Locked");
  static String get myHangar => _t("myHangar", "My Hangar");
  static String get hangarSubtitle => _t("hangarSubtitle", "Discover aircraft through incident replays.");
  static String get collected => _t("collected", "COLLECTED");
  static String get unlocked => _t("unlocked", "Unlocked");
  static String get settingsTitle => _t("settingsTitle", "Settings");
  static String get categoryRunwaySafety => _t("categoryRunwaySafety", "Runway Safety");
  static String get categoryWeather => _t("categoryWeather", "Weather");
  static String get categoryMechanical => _t("categoryMechanical", "Mechanical");
  static String get categoryFuel => _t("categoryFuel", "Fuel");
  static String get difficultyBeginner => _t("difficultyBeginner", "Beginner");
  static String get difficultyIntermediate => _t("difficultyIntermediate", "Intermediate");
  static String get difficultyAdvanced => _t("difficultyAdvanced", "Advanced");
  static String get sortRecommended => _t("sortRecommended", "Recommended");
  static String get sortNewest => _t("sortNewest", "Newest first");
  static String get sortShortest => _t("sortShortest", "Shortest first");
  static String get sortEasiest => _t("sortEasiest", "Easiest first");

  static String incidentCategoryLabel(String category) => switch (category) {
        'runwaySafety' => categoryRunwaySafety,
        'weather' => categoryWeather,
        'mechanical' => categoryMechanical,
        'fuel' => categoryFuel,
        _ => category,
      };

  static String incidentDifficultyLabel(String difficulty) => switch (difficulty) {
        'beginner' => difficultyBeginner,
        'intermediate' => difficultyIntermediate,
        'advanced' => difficultyAdvanced,
        _ => difficulty,
      };
  static String get language => _t("language", "Language");
  static String get languageSubtitle => _t("languageSubtitle", "Choose the app language.");
  static String get english => _t("english", "English");
  static String get french => _t("french", "Français");
  static String get appearance => _t("appearance", "Appearance");
  static String get systemDefault => _t("systemDefault", "System Default");
  static String get lightMode => _t("lightMode", "Light Mode");
  static String get darkMode => _t("darkMode", "Dark Mode");
  static String get preferences => _t("preferences", "Preferences");
  static String get soundEffects => _t("soundEffects", "Sound Effects");
  static String get hapticFeedback => _t("hapticFeedback", "Haptic Feedback");
  static String get aboutTheApplication => _t("aboutTheApplication", "About the application");
  static String get aboutHoldShort => _t("aboutHoldShort", "About Hold Short");
  static String get educationalDisclaimer => _t("educationalDisclaimer", "Educational Disclaimer");
  static String get privacyPolicy => _t("privacyPolicy", "Privacy Policy");
  static String get contactFeedback => _t("contactFeedback", "Contact & Feedback");
  static String get applicationInformation => _t("applicationInformation", "Application information");
  static String get version => _t("version", "Version");
  static String get feedbackIntro => _t("feedbackIntro", "Found a problem or have an idea? Tell us - we read every message.");
  static String get emailLabel => _t("emailLabel", "Email (optional)");
  static String get emailHint => _t("emailHint", "you@example.com");
  static String get messageLabel => _t("messageLabel", "Your message");
  static String get messageHint => _t("messageHint", "What would you like to tell us?");
  static String get sendFeedback => _t("sendFeedback", "Send Feedback");
  static String get emailInvalid => _t("emailInvalid", "Please enter a valid email address.");
  static String get messageTooShort => _t("messageTooShort", "Please write at least 10 characters.");
  static String get feedbackSent => _t("feedbackSent", "Thanks - your feedback was sent.");
  static String get proBadge => _t("proBadge", "PRO");
  static String get proHeadline => _t("proHeadline", "Go beyond\nthe basics.");
  static String get proSubtitle => _t("proSubtitle", "Unlock more aviation incidents and learning experiences.");
  static String get oneTimeUnlock => _t("oneTimeUnlock", "One-time Pro unlock");
  static String get oneTimePayment => _t("oneTimePayment", "One-time payment. No recurring subscription.");
  static String get unlockPro => _t("unlockPro", "Unlock Hold Short Pro");
  static String get restorePurchase => _t("restorePurchase", "Restore Purchase");
  static String get continueFree => _t("continueFree", "Continue with Free Version");
  static String get priceLoading => _t("priceLoading", "Loading price...");
  static String get priceUnavailable => _t("priceUnavailable", "Price unavailable");
  static String get proUnlockedTitle => _t("proUnlockedTitle", "Hold Short Pro unlocked");
  static String get proUnlockedBody => _t("proUnlockedBody", "Thank you for supporting Hold Short. All incidents are now available.");
  static String get backToLearning => _t("backToLearning", "Back to learning");
  static String get purchaseFailed => _t("purchaseFailed", "The purchase could not be completed. Please try again.");
  static String get restoreNothing => _t("restoreNothing", "No previous purchase was found for this account.");
  static String get restoreDone => _t("restoreDone", "Your purchase has been restored.");

  static String nicknameTooShort(int min) => _isFrench
      ? 'Le pseudonyme doit contenir au moins $min caractères.'
      : 'Nickname must be at least $min characters.';
  static String nicknameTooLong(int max) => _isFrench
      ? 'Le pseudonyme doit contenir au maximum $max caractères.'
      : 'Nickname must be at most $max characters.';
  static String passwordTooShort(int min) => _isFrench
      ? 'Le mot de passe doit contenir au moins $min caractères.'
      : 'Password must be at least $min characters.';
  static String passwordTooLong(int max) => _isFrench
      ? 'Le mot de passe doit contenir au maximum $max caractères.'
      : 'Password must be at most $max characters.';
  static String welcomeBackTo(String name) => _isFrench
      ? 'Ravi de vous revoir, $name.'
      : 'Welcome back, $name.';

  static List<String> get aboutBody => _list("aboutBody", <String>["Hold Short lets you step into real aviation incidents, make the decisions that mattered, and discover what actually happened.", "It was built as a Year 3 Mobile Development project at ENSIA by Rayan Ouali and Mohamed Boukhames."]);
  static List<String> get disclaimerBody => _list("disclaimerBody", <String>["Hold Short is an educational and entertainment application. It is not a flight training tool and not an air traffic control training tool.", "Incident replays are simplified reconstructions. Your choices are not scored against what real crews should have done, and outcomes shown in a replay may differ from real-world operations.", "Historical outcomes are summarised from public investigation reports. Learning achievements are milestones inside the app, not aviation qualifications."]);
  static List<String> get privacyBody => _list("privacyBody", <String>["Hold Short does not require an account and does not collect personal information in this version.", "Your settings and learning progress stay on your device.", "If you choose to send feedback, only the message and the optional email address you type are used to answer you.", "This is a prototype summary and will be replaced by the full policy before release."]);
  static List<String> get proBenefits => _list("proBenefits", <String>["Access to additional incident replays.", "Unlock additional ATC learning content.", "Expand your aviation knowledge.", "Continue learning with offline content."]);


  // Admin and remaining dynamic interface copy.
  static String get adminDashboard => _t("adminDashboard", "Admin dashboard");
  static String get adminSignOut => _t("adminSignOut", "Sign out");
  static String get adminAdministrator => _t("adminAdministrator", "Administrator");
  static String adminWelcome(String name) => _isFrench ? 'Bienvenue, $name' : 'Welcome, $name';
  static String get adminCouldNotLoadStats => _t("adminCouldNotLoadStats", "Could not load dashboard statistics.");
  static String get adminRetry => _t("adminRetry", "Retry");
  static String get adminTotalUsers => _t("adminTotalUsers", "Total users");
  static String get adminRegularUsers => _t("adminRegularUsers", "Regular users");
  static String get adminProUsers => _t("adminProUsers", "Pro users");
  static String get adminAdmins => _t("adminAdmins", "Admins");
  static String get adminManagedIncidents => _t("adminManagedIncidents", "Managed incidents");
  static String get adminManageIncidents => _t("adminManageIncidents", "Manage incidents");
  static String get adminManageIncidentsSubtitle => _t("adminManageIncidentsSubtitle", "Create, edit, and remove learning scenarios.");
  static String get adminRefresh => _t("adminRefresh", "Refresh");
  static String get adminAddIncident => _t("adminAddIncident", "Add incident");
  static String get adminCouldNotLoadManagedIncidents => _t("adminCouldNotLoadManagedIncidents", "Could not load managed incidents.");
  static String get adminTryAgain => _t("adminTryAgain", "Try again");
  static String get adminNoManagedIncidents => _t("adminNoManagedIncidents", "No managed incidents yet");
  static String get adminCreateFirstIncident => _t("adminCreateFirstIncident", "Create the first incident to publish it to the learner catalogue.");
  static String get adminRemoveIncidentTitle => _t("adminRemoveIncidentTitle", "Remove incident?");
  static String adminRemoveIncidentBody(String name) => _isFrench
      ? '« $name » sera retiré du catalogue administré.'
      : '“$name” will be removed from the managed catalogue.';
  static String get adminRemove => _t("adminRemove", "Remove");
  static String get adminEdit => _t("adminEdit", "Edit");
  static String get adminEditIncident => _t("adminEditIncident", "Edit incident");
  static String get adminLocation => _t("adminLocation", "Location");
  static String get adminAircraft => _t("adminAircraft", "Aircraft");
  static String get adminDifficulty => _t("adminDifficulty", "Difficulty");
  static String get adminIncidentCreated => _t("adminIncidentCreated", "Incident created.");
  static String get adminIncidentUpdated => _t("adminIncidentUpdated", "Incident updated.");
  static String get adminIncidentRemoved => _t("adminIncidentRemoved", "Incident removed.");
  static String adminCouldNotSaveIncident(String error) => _isFrench
      ? 'Impossible d’enregistrer l’incident : $error'
      : 'Could not save incident: $error';
  static String adminCouldNotRemoveIncident(String error) => _isFrench
      ? 'Impossible de supprimer l’incident : $error'
      : 'Could not remove incident: $error';
  static String adminInvalidIncidentData(Object message) => _isFrench
      ? 'Données de l’incident invalides : $message'
      : 'Invalid incident data: $message';
  static String get adminJsonStructureError => _t("adminJsonStructureError", "Check the structure of the decision and debrief JSON.");
  static String get adminIncidentDetails => _t("adminIncidentDetails", "Incident details");
  static String get adminUniqueId => _t("adminUniqueId", "Unique ID (lowercase, e.g. runway-event-01)");
  static String get adminIncidentName => _t("adminIncidentName", "Incident name");
  static String get adminYear => _t("adminYear", "Year");
  static String get adminDurationMin => _t("adminDurationMin", "Duration (min)");
  static String get adminRegion => _t("adminRegion", "Region");
  static String get adminEventCategory => _t("adminEventCategory", "Event category");
  static String get adminWeather => _t("adminWeather", "Weather");
  static String get adminCategory => _t("adminCategory", "Category");
  static String get adminFreeIncident => _t("adminFreeIncident", "Free incident");
  static String get adminTeaser => _t("adminTeaser", "Teaser");
  static String get adminLearnerRole => _t("adminLearnerRole", "Learner role");
  static String get adminLearnerTask => _t("adminLearnerTask", "Learner task");
  static String get adminReplayMomentTitle => _t("adminReplayMomentTitle", "Replay moment title");
  static String get adminReplayMomentSummary => _t("adminReplayMomentSummary", "Replay moment summary");
  static String get adminBriefingSituation => _t("adminBriefingSituation", "Briefing situation");
  static String get adminBriefingNote => _t("adminBriefingNote", "Briefing note");
  static String get adminDecisionSequenceJson => _t("adminDecisionSequenceJson", "Decision sequence (JSON)");
  static String get adminDecisionSequenceHelp => _t("adminDecisionSequenceHelp", "Add one or more decision objects. Each decision must contain at least two options with id, text, consequence, and why_it_matters.");
  static String get adminValidJsonArray => _t("adminValidJsonArray", "Enter a valid JSON array.");
  static String get adminDebriefJson => _t("adminDebriefJson", "Debrief (JSON)");
  static String get adminDebriefHelp => _t("adminDebriefHelp", "Required keys: outcome_title, outcome_summary, source, factors, lessons.");
  static String get adminValidJsonObject => _t("adminValidJsonObject", "Enter a valid JSON object.");
  static String get adminSaveIncident => _t("adminSaveIncident", "Save incident");
  static String get adminRequired => _t("adminRequired", "Required");
  static String get proAssignedByAdmin => _t("proAssignedByAdmin", "Pro access is assigned to accounts by an administrator.");
  static String get proContactToRequest => _t("proContactToRequest", "Contact the Hold Short team to request a Pro account. This screen cannot change your account role.");
  static String actingAs(String role) => _isFrench ? 'Vous jouez le rôle de $role.' : 'You are acting as the $role.';
  static String questionProgress(int current, int total) => _isFrench
      ? 'Question $current sur $total'
      : 'Question $current of $total';
  static String get onboardingBrief => _t("onboardingBrief", "Brief");
  static String get onboardingDecide => _t("onboardingDecide", "Decide");
  static String get onboardingDebrief => _t("onboardingDebrief", "Debrief");
  static String get onboardingBriefDescription => _t("onboardingBriefDescription", "Understand the situation, aircraft and your assigned role.");
  static String get onboardingDecideDescription => _t("onboardingDecideDescription", "Make decisions at important moments during an incident.");
  static String get onboardingDebriefDescription => _t("onboardingDebriefDescription", "Discover the historical outcome and lessons learned.");
  static String get achievementFirstReplay => _t("achievementFirstReplay", "First Replay");
  static String get achievementFirstDebrief => _t("achievementFirstDebrief", "First Debrief");
  static String get achievementAtcBeginner => _t("achievementAtcBeginner", "ATC Beginner");
  static String achievementTitle(String kind) => switch (kind) {
    'firstReplay' => achievementFirstReplay,
    'firstDebrief' => achievementFirstDebrief,
    'atcBeginner' => achievementAtcBeginner,
    _ => kind,
  };
  static String incidentDecisionCount(int count) => _isFrench
      ? '$count ${count == 1 ? 'décision' : 'décisions'}'
      : '$count ${count == 1 ? 'decision' : 'decisions'}';
  static String get adminFree => _t("adminFree", "Free");
  static String get adminPro => _t("adminPro", "Pro");


  static String lessonTitle(String id, String english) => _lessonText('$id.title', english);
  static String lessonSummary(String id, String english) => _lessonText('$id.summary', english);
  static String lessonPrompt(String id, String english) => _lessonText('question.$id.prompt', english);
  static String lessonOption(String id, int index, String english) =>
      _lessonText('question.$id.option.$index', english);
  static String lessonExplanation(String id, String english) =>
      _lessonText('question.$id.explanation', english);
  static String _lessonText(String key, String english) =>
      _isFrench ? (_frenchLessonCopy[key] ?? english) : english;
  static String lessonLevelDuration(String level, int minutes) {
    final translatedLevel = switch (level.toLowerCase()) {
      'beginner' => _isFrench ? 'Débutant' : 'Beginner',
      'intermediate' => _isFrench ? 'Intermédiaire' : 'Intermediate',
      'advanced' => _isFrench ? 'Avancé' : 'Advanced',
      _ => level,
    };
    return '$translatedLevel · $minutes ${minutesShort}';
  }
  static String academyLessonsProgress(int completed, int total) => _isFrench
      ? '$completed leçons sur $total terminées'
      : '$completed of $total lessons complete';
  static String learningActivitiesProgress(int completed, int total) => _isFrench
      ? '$completed activités d’apprentissage sur $total terminées'
      : '$completed of $total learning activities completed';
  static String collectedAircraftProgress(int collected, int total) => _isFrench
      ? '$collected SUR $total ${collected == 1 ? 'AÉRONEF COLLECTÉ' : 'AÉRONEFS COLLECTÉS'}'
      : '$collected OF $total $collectedLabelUpper';
  static String get collectedLabelUpper => _isFrench ? 'COLLECTÉS' : 'COLLECTED';
  static String aircraftDescription(String id, String english) => _isFrench
      ? (_frenchAircraftDescriptions[id] ?? english)
      : english;
  static String aircraftUnlockHint(String english) {
    if (!_isFrench) return english;
    if (english == 'Complete a replay') return 'Terminer une reconstitution';
    if (english.startsWith('Complete ')) return 'Terminer ${english.substring(9)}';
    return english;
  }
  static String passwordLengthHint(int min) => _isFrench
      ? 'Au moins $min caractères.'
      : 'At least $min characters.';
  static String momentLabel(String title) => _isFrench ? 'Moment 01 / $title' : 'Moment 01 / $title';

  static const Map<String, String> _french = <String, String>{
    "appNameUpper": "HOLD SHORT",
    "appName": "Hold Short",
    "tagline": "Prenez la bonne décision.",
    "educationalNote": "Reconstitution pédagogique, et non simulation parfaite des opérations réelles. Les actions et leurs conséquences sont simplifiées à des fins d’apprentissage.",
    "navHome": "Accueil",
    "navIncidents": "Incidents",
    "navAcademy": "Académie",
    "navLogbook": "Carnet de vol",
    "free": "GRATUIT",
    "pro": "PRO",
    "close": "Fermer",
    "cancelAction": "Annuler",
    "done": "Terminé",
    "retry": "Réessayer",
    "errorGeneric": "Une erreur est survenue. Veuillez réessayer.",
    "back": "Retour",
    "settingsTooltip": "Paramètres",
    "minutesShort": "min",
    "ageBadge": "13+",
    "onboardingHeadline": "Découvrez les décisions qui façonnent l’aviation.",
    "onboardingSubtitle": "Explorez des incidents réels. Prenez la décision.\nDécouvrez ce qui s’est passé.",
    "learnThroughExploration": "Apprendre en explorant",
    "onboardingDisclaimer": "Hold Short est une application éducative et de divertissement. Elle ne constitue pas un outil de formation au pilotage ni au contrôle aérien.",
    "acknowledgeDisclaimer": "Je comprends et reconnais cet avertissement pédagogique.",
    "getStarted": "Commencer",
    "authWelcomeBack": "Ravi de vous revoir.",
    "loginSubtitle": "Connectez-vous pour poursuivre votre apprentissage.",
    "signIn": "Se connecter",
    "newToHoldShort": "Vous découvrez Hold Short ?",
    "createAccountLink": "Créer un compte",
    "registerTitle": "Créez votre compte.",
    "registerSubtitle": "Enregistrez votre progression et prenez les décisions.",
    "createAccount": "Créer un compte",
    "alreadyHaveAccount": "Vous avez déjà un compte ?",
    "signInLink": "Se connecter",
    "nicknameLabel": "Pseudonyme",
    "nicknameHint": "Comment souhaitez-vous être appelé ?",
    "nicknameHelper": "Ce nom apparaît dans l’application. Il n’a pas besoin d’être unique.",
    "emailFieldLabel": "Adresse e-mail",
    "passwordLabel": "Mot de passe",
    "confirmPasswordLabel": "Confirmer le mot de passe",
    "emailRequired": "L’adresse e-mail est obligatoire.",
    "passwordRequired": "Le mot de passe est obligatoire.",
    "nicknameRequired": "Le pseudonyme est obligatoire.",
    "confirmPasswordRequired": "Veuillez confirmer votre mot de passe.",
    "passwordsDoNotMatch": "Les mots de passe ne correspondent pas.",
    "continueWithGoogle": "Continuer avec Google",
    "orSeparator": "ou",
    "googleFailed": "La connexion avec Google a échoué. Veuillez réessayer.",
    "signedInWithGoogle": "Google",
    "account": "Compte",
    "signOut": "Se déconnecter",
    "signOutTitle": "Se déconnecter ?",
    "signOutBody": "Vous devrez vous reconnecter pour continuer.",
    "checkingSession": "Vérification de votre session…",
    "welcomeBack": "Ravi de vous revoir, commandant.",
    "continueLearning": "Reprendre l’apprentissage",
    "continueReplay": "Reprendre la reconstitution",
    "nextDecisionAwaits": "Votre prochaine décision vous attend",
    "featuredIncident": "Incident à la une",
    "exploreIncident": "Explorer l’incident",
    "explore": "Explorer",
    "incidentReplays": "Reconstitutions d’incidents",
    "atcAcademy": "Académie ATC",
    "exploreProRow": "Découvrir Hold Short Pro",
    "proActiveRow": "Hold Short Pro est activé",
    "libraryTitle": "Reconstitutions d’incidents",
    "librarySubtitle": "Explorez. Décidez. Apprenez.",
    "searchHint": "Rechercher des incidents ou des aéronefs…",
    "allCategories": "Tous",
    "allIncidents": "Tous les incidents",
    "replaysCount": "RECONSTITUTIONS",
    "replaySingular": "RECONSTITUTION",
    "completed": "Terminé",
    "notStarted": "Non commencé",
    "proRequired": "Débloquer avec Pro",
    "noResultsTitle": "Aucun incident trouvé",
    "noResultsBody": "Essayez une autre recherche ou effacez les filtres.",
    "clearFilters": "Effacer les filtres",
    "filterTitle": "Filtrer et trier",
    "sortBy": "Trier par",
    "showStatus": "Afficher",
    "filterTooltip": "Filtrer et trier",
    "resetFilters": "Réinitialiser",
    "incidentBriefing": "Présentation de l’incident",
    "aircraft": "Aéronef",
    "eventCategory": "Catégorie d’événement",
    "location": "Lieu",
    "weatherConditions": "Conditions météorologiques",
    "estimatedDuration": "Durée estimée",
    "difficulty": "Difficulté",
    "yourRole": "Votre rôle",
    "situation": "Situation",
    "startReplay": "Commencer la reconstitution",
    "incidentNotFound": "Cet incident est introuvable.",
    "incidentReplayLabel": "Reconstitution de l’incident",
    "theSituation": "La situation",
    "decisionHint": "Tenez compte des informations disponibles à cet instant.",
    "confirmDecision": "Confirmer la décision",
    "yourDecision": "Votre décision",
    "immediateConsequence": "Conséquence immédiate",
    "whatHappensNext": "Que se passe-t-il ensuite ?",
    "whyThisMatters": "Pourquoi est-ce important ?",
    "continueToNext": "Passer à la décision suivante",
    "leaveReplayTitle": "Quitter cette reconstitution ?",
    "leaveReplayBody": "Votre progression est enregistrée. Vous pourrez reprendre depuis l’accueil ou la présentation de l’incident.",
    "stay": "Rester",
    "leave": "Quitter",
    "closeReplayTooltip": "Fermer la reconstitution",
    "incidentDebrief": "Bilan de l’incident",
    "replayComplete": "Reconstitution terminée",
    "historicalOutcome": "Issue historique",
    "yourDecisions": "Vos décisions",
    "simulatedPath": "Parcours simulé · Exemple de synthèse",
    "notHistoricalSequence": "Il ne s’agit pas de la chronologie historique des événements.",
    "contributingFactors": "Facteurs contributifs",
    "lessonsLearned": "Enseignements tirés",
    "completeReplay": "Terminer la reconstitution",
    "academyTitle": "Académie ATC",
    "academySubtitle": "Apprenez le langage du ciel.",
    "academyProgress": "Votre progression dans l’académie",
    "yourLessons": "Vos leçons",
    "shortExercises": "exercices courts",
    "available": "Disponible",
    "inProgress": "En cours",
    "lessonLabel": "Leçon",
    "checkAnswer": "Vérifier la réponse",
    "nextQuestion": "Question suivante",
    "finishLesson": "Terminer la leçon",
    "lessonCompleteTitle": "Leçon terminée",
    "lessonCompleteBody": "Bravo ! Votre progression a été ajoutée à votre carnet de vol.",
    "correct": "Correct",
    "notQuite": "Pas tout à fait",
    "logbookTitle": "Carnet de vol du pilote",
    "logbookSubtitle": "Votre parcours, une décision à la fois.",
    "incidentRepliesComplete": "Reconstitutions d’incidents terminées",
    "atcLessonsComplete": "Leçons ATC terminées",
    "learningProgress": "Progression de l’apprentissage",
    "learningAchievements": "Accomplissements",
    "achievementsSubtitle": "Des étapes franchies, pas des qualifications aéronautiques.",
    "earned": "Obtenu",
    "locked": "Verrouillé",
    "myHangar": "Mon hangar",
    "hangarSubtitle": "Découvrez des aéronefs grâce aux reconstitutions d’incidents.",
    "collected": "COLLECTÉS",
    "unlocked": "Débloqué",
    "categoryRunwaySafety": "Sécurité des pistes",
    "categoryWeather": "Météo",
    "categoryMechanical": "Technique",
    "categoryFuel": "Carburant",
    "difficultyBeginner": "Débutant",
    "difficultyIntermediate": "Intermédiaire",
    "difficultyAdvanced": "Avancé",
    "sortRecommended": "Recommandé",
    "sortNewest": "Plus récents d’abord",
    "sortShortest": "Plus courts d’abord",
    "sortEasiest": "Plus faciles d’abord",
    "settingsTitle": "Paramètres",
    "appearance": "Apparence",
    "systemDefault": "Paramètres du système",
    "lightMode": "Mode clair",
    "darkMode": "Mode sombre",
    "language": "Langue",
    "languageSubtitle": "Choisissez la langue de l’application.",
    "english": "English",
    "french": "Français",
    "preferences": "Préférences",
    "soundEffects": "Effets sonores",
    "hapticFeedback": "Retour haptique",
    "aboutTheApplication": "À propos de l’application",
    "aboutHoldShort": "À propos de Hold Short",
    "educationalDisclaimer": "Avertissement pédagogique",
    "privacyPolicy": "Politique de confidentialité",
    "contactFeedback": "Contact et commentaires",
    "applicationInformation": "Informations sur l’application",
    "version": "Version",
    "feedbackIntro": "Vous avez repéré un problème ou une idée à partager ? Dites-le-nous : nous lisons tous vos messages.",
    "emailLabel": "Adresse e-mail (facultatif)",
    "emailHint": "vous@exemple.com",
    "messageLabel": "Votre message",
    "messageHint": "Que souhaitez-vous nous dire ?",
    "sendFeedback": "Envoyer le message",
    "emailInvalid": "Veuillez saisir une adresse e-mail valide.",
    "messageTooShort": "Veuillez écrire au moins 10 caractères.",
    "feedbackSent": "Merci, votre message a bien été envoyé.",
    "proBadge": "PRO",
    "proHeadline": "Allez plus loin\nque les bases.",
    "proSubtitle": "Débloquez davantage d’incidents aéronautiques et d’expériences d’apprentissage.",
    "oneTimeUnlock": "Déblocage Pro en un paiement",
    "oneTimePayment": "Paiement unique. Aucun abonnement récurrent.",
    "unlockPro": "Débloquer Hold Short Pro",
    "restorePurchase": "Restaurer les achats",
    "continueFree": "Continuer avec la version gratuite",
    "priceLoading": "Chargement du prix…",
    "priceUnavailable": "Prix indisponible",
    "proUnlockedTitle": "Hold Short Pro est débloqué",
    "proUnlockedBody": "Merci de soutenir Hold Short. Tous les incidents sont maintenant accessibles.",
    "backToLearning": "Retour à l’apprentissage",
    "purchaseFailed": "L’achat n’a pas pu être effectué. Veuillez réessayer.",
    "restoreNothing": "Aucun achat précédent n’a été trouvé pour ce compte.",
    "restoreDone": "Votre achat a été restauré.",
    "adminDashboard": "Tableau de bord administrateur",
    "adminSignOut": "Déconnexion",
    "adminAdministrator": "Administrateur",
    "adminCouldNotLoadStats": "Impossible de charger les statistiques du tableau de bord.",
    "adminRetry": "Réessayer",
    "adminTotalUsers": "Nombre total d’utilisateurs",
    "adminRegularUsers": "Utilisateurs standard",
    "adminProUsers": "Utilisateurs Pro",
    "adminAdmins": "Administrateurs",
    "adminManagedIncidents": "Incidents gérés",
    "adminManageIncidents": "Gérer les incidents",
    "adminManageIncidentsSubtitle": "Créer, modifier et supprimer des scénarios pédagogiques.",
    "adminRefresh": "Actualiser",
    "adminAddIncident": "Ajouter un incident",
    "adminCouldNotLoadManagedIncidents": "Impossible de charger les incidents gérés.",
    "adminTryAgain": "Réessayer",
    "adminNoManagedIncidents": "Aucun incident géré pour le moment",
    "adminCreateFirstIncident": "Créez le premier incident pour le publier dans le catalogue des apprenants.",
    "adminRemoveIncidentTitle": "Supprimer cet incident ?",
    "adminRemove": "Supprimer",
    "adminEdit": "Modifier",
    "adminEditIncident": "Modifier l’incident",
    "adminLocation": "Lieu",
    "adminAircraft": "Aéronef",
    "adminDifficulty": "Difficulté",
    "adminIncidentCreated": "Incident créé.",
    "adminIncidentUpdated": "Incident mis à jour.",
    "adminIncidentRemoved": "Incident supprimé.",
    "adminJsonStructureError": "Vérifiez la structure JSON des décisions et du débriefing.",
    "adminIncidentDetails": "Détails de l’incident",
    "adminUniqueId": "Identifiant unique (minuscules, ex. runway-event-01)",
    "adminIncidentName": "Nom de l’incident",
    "adminYear": "Année",
    "adminDurationMin": "Durée (min)",
    "adminRegion": "Région",
    "adminEventCategory": "Catégorie de l’événement",
    "adminWeather": "Météo",
    "adminCategory": "Catégorie",
    "adminFreeIncident": "Incident gratuit",
    "adminTeaser": "Accroche",
    "adminLearnerRole": "Rôle de l’apprenant",
    "adminLearnerTask": "Tâche de l’apprenant",
    "adminReplayMomentTitle": "Titre du moment de décision",
    "adminReplayMomentSummary": "Résumé du moment de décision",
    "adminBriefingSituation": "Situation du briefing",
    "adminBriefingNote": "Note de briefing",
    "adminDecisionSequenceJson": "Séquence de décisions (JSON)",
    "adminDecisionSequenceHelp": "Ajoutez un ou plusieurs objets de décision. Chaque décision doit contenir au moins deux options avec id, text, consequence et why_it_matters.",
    "adminValidJsonArray": "Saisissez un tableau JSON valide.",
    "adminDebriefJson": "Débriefing (JSON)",
    "adminDebriefHelp": "Clés requises : outcome_title, outcome_summary, source, factors, lessons.",
    "adminValidJsonObject": "Saisissez un objet JSON valide.",
    "adminSaveIncident": "Enregistrer l’incident",
    "adminRequired": "Obligatoire",
    "proAssignedByAdmin": "L’accès Pro est attribué aux comptes par un administrateur.",
    "proContactToRequest": "Contactez l’équipe Hold Short pour demander un compte Pro. Cet écran ne permet pas de modifier le rôle de votre compte.",
    "onboardingBrief": "Briefing",
    "onboardingDecide": "Décision",
    "onboardingDebrief": "Débriefing",
    "onboardingBriefDescription": "Comprenez la situation, l’aéronef et le rôle qui vous est attribué.",
    "onboardingDecideDescription": "Prenez des décisions aux moments importants d’un incident.",
    "onboardingDebriefDescription": "Découvrez l’issue historique et les enseignements à retenir.",
    "achievementFirstReplay": "Première reconstitution",
    "achievementFirstDebrief": "Premier débriefing",
    "achievementAtcBeginner": "Débutant ATC",
    "adminFree": "Gratuit",
    "adminPro": "Pro",
  };

  static const Map<String, List<String>> _frenchLists = <String, List<String>>{
    "aboutBody": <String>["Hold Short vous permet de vous plonger dans des incidents aéronautiques réels, de prendre les décisions qui ont compté et de découvrir ce qui s’est réellement passé.", "Cette application a été réalisée dans le cadre d’un projet de développement mobile de 3e année à l’ENSIA par Rayan Ouali et Mohamed Boukhames."],
    "disclaimerBody": <String>["Hold Short est une application éducative et de divertissement. Ce n’est ni un outil de formation au pilotage ni un outil de formation au contrôle de la circulation aérienne.", "Les reconstitutions d’incidents sont simplifiées. Vos choix ne sont pas évalués par rapport à ce que les équipages réels auraient dû faire, et les résultats présentés peuvent différer des opérations réelles.", "Les issues historiques sont résumées à partir de rapports d’enquête publics. Les accomplissements de l’application sont des étapes d’apprentissage et non des qualifications aéronautiques."],
    "privacyBody": <String>["Dans cette version, Hold Short ne nécessite pas de compte et ne collecte aucune information personnelle.", "Vos paramètres et votre progression d’apprentissage restent sur votre appareil.", "Si vous choisissez de nous envoyer un commentaire, seul le message et l’adresse e-mail facultative que vous fournissez sont utilisés pour vous répondre.", "Ce résumé provisoire sera remplacé par la politique complète avant la publication."],
    "proBenefits": <String>["Accédez à des reconstitutions d’incidents supplémentaires.", "Débloquez du contenu d’apprentissage ATC supplémentaire.", "Approfondissez vos connaissances aéronautiques.", "Continuez à apprendre grâce au contenu hors ligne."],
  };

  static const Map<String, String> _frenchLessonCopy = <String, String>{
    "traffic-sequencing.title": "Séquençage du trafic à l’arrivée",
    "traffic-sequencing.summary": "Organiser une séquence d’arrivée ordonnée.",
    "question.ts-1.prompt": "Deux aéronefs se dirigent vers la même piste. Que doit faire le contrôleur en premier ?",
    "question.ts-1.option.0": "Établir un ordre d’arrivée",
    "question.ts-1.option.1": "Laisser les deux aéronefs atterrir dès qu’ils sont prêts",
    "question.ts-1.option.2": "Attribuer la même altitude aux deux aéronefs",
    "question.ts-1.explanation": "Le séquençage attribue une place à chaque aéronef afin qu’ils puissent arriver l’un après l’autre.",
    "question.ts-2.prompt": "Un aéronef plus lent précède un aéronef plus rapide. Que peut faire le contrôleur ?",
    "question.ts-2.option.0": "Ne rien faire jusqu’à ce que le plus rapide le rattrape",
    "question.ts-2.option.1": "Ralentir l’aéronef le plus rapide ou lui attribuer une trajectoire plus longue",
    "question.ts-2.option.2": "Demander à l’aéronef le plus lent de dépasser ses limites",
    "question.ts-2.explanation": "Le contrôle de la vitesse et le guidage permettent de maintenir une séparation sûre entre les deux aéronefs.",
    "basic-separation.title": "Séparation de base",
    "basic-separation.summary": "Comprendre l’importance de l’espacement.",
    "question.bs-1.prompt": "Pourquoi maintient-on une séparation entre les aéronefs ?",
    "question.bs-1.option.0": "Pour retarder l’arrivée des vols",
    "question.bs-1.option.1": "Pour conserver une marge de sécurité en cas d’imprévu",
    "question.bs-1.option.2": "Pour réduire les communications radio",
    "question.bs-1.explanation": "L’espacement donne aux pilotes et aux contrôleurs le temps et la marge nécessaires pour réagir.",
    "question.bs-2.prompt": "Laquelle de ces méthodes peut assurer une séparation ?",
    "question.bs-2.option.0": "Uniquement l’espacement vertical",
    "question.bs-2.option.1": "Un espacement vertical, latéral ou longitudinal",
    "question.bs-2.option.2": "Uniquement le contact visuel",
    "question.bs-2.explanation": "Les aéronefs peuvent être séparés en hauteur, latéralement ou selon la distance parcourue sur leur route.",
    "holding-patterns.title": "Circuits d’attente",
    "holding-patterns.summary": "Comprendre un circuit d’attente simple et son utilité.",
    "question.hp-1.prompt": "Quel est l’objectif principal d’un circuit d’attente ?",
    "question.hp-1.option.0": "Maintenir un aéronef dans une zone définie pendant son attente",
    "question.hp-1.option.1": "Augmenter la vitesse de l’aéronef",
    "question.hp-1.option.2": "Consommer davantage de carburant",
    "question.hp-1.explanation": "Un circuit d’attente maintient l’aéronef dans une zone connue et protégée jusqu’à l’autorisation de poursuivre.",
    "question.hp-2.prompt": "Quelle forme un circuit d’attente standard présente-t-il sur une carte ?",
    "question.hp-2.option.0": "Un hippodrome",
    "question.hp-2.option.1": "Une ligne droite",
    "question.hp-2.option.2": "Un huit",
    "question.hp-2.explanation": "Un circuit d’attente standard ressemble à un hippodrome : deux branches rectilignes reliées par deux virages.",
    "taxi-runway-awareness.title": "Roulage et vigilance sur les pistes",
    "taxi-runway-awareness.summary": "Repérer les limites des pistes et les risques de traversée.",
    "question.tr-1.prompt": "Que signifie « hold short » devant une piste ?",
    "question.tr-1.option.0": "Traverser rapidement la piste",
    "question.tr-1.option.1": "S’arrêter avant le point d’attente de la piste et patienter",
    "question.tr-1.option.2": "S’aligner et attendre sur la piste",
    "question.tr-1.explanation": "« Hold short » signifie s’arrêter avant le seuil de piste et attendre l’autorisation de traverser ou de s’engager.",
    "question.tr-2.prompt": "Vous ne savez pas avec certitude quelle piste vous allez traverser. Que devez-vous faire ?",
    "question.tr-2.option.0": "Traverser maintenant et demander ensuite",
    "question.tr-2.option.1": "Suivre l’aéronef qui vous précède",
    "question.tr-2.option.2": "Vous arrêter et demander une clarification",
    "question.tr-2.explanation": "En cas de doute, arrêtez-vous et demandez une clarification. Une courte pause est plus sûre qu’une supposition.",
    "readbacks-clearances.title": "Répétition des clairances",
    "readbacks-clearances.summary": "Confirmer correctement les instructions.",
    "question.rc-1.prompt": "Pourquoi les pilotes répètent-ils les instructions essentielles ?",
    "question.rc-1.option.0": "Pour permettre au contrôleur de vérifier qu’elles ont été comprises",
    "question.rc-1.option.1": "Pour prolonger les communications radio",
    "question.rc-1.option.2": "Parce qu’il s’agit simplement d’une formule de politesse",
    "question.rc-1.explanation": "La répétition permet au contrôleur de détecter immédiatement tout malentendu.",
    "question.rc-2.prompt": "Un contrôleur entend une répétition incorrecte. Que se passe-t-il ensuite ?",
    "question.rc-2.option.0": "Le contrôleur la corrige",
    "question.rc-2.option.1": "Rien, tout devrait bien se passer",
    "question.rc-2.option.2": "Le pilote reçoit quand même l’autorisation",
    "question.rc-2.explanation": "Corriger une répétition erronée est précisément l’une des raisons pour lesquelles les pilotes répètent les clairances.",
  };

  static const Map<String, String> _frenchAircraftDescriptions = <String, String>{
    'b767': 'Avion gros-porteur bimoteur.',
    'a380': 'Avion gros-porteur quadrimoteur.',
    'a320': 'Avion monocouloir bimoteur.',
    'b747': 'Avion gros-porteur quadrimoteur.',
  };
}
