/// Centralised English copy for the whole app. Keeping every user-facing
/// string here makes a later move to ARB / gen-l10n a mechanical change.
class AppStrings {
  AppStrings._();

  // ---- Brand ----
  static const String appNameUpper = 'HOLD SHORT';
  static const String appName = 'Hold Short';
  static const String tagline = 'Make the call.';
  static const String educationalNote =
      'Educational reconstruction, not a perfect simulation of real-world operations. '
      'Actions and outcomes are simplified for learning.';

  // ---- Navigation ----
  static const String navHome = 'Home';
  static const String navIncidents = 'Incidents';
  static const String navAcademy = 'Academy';
  static const String navLogbook = 'Logbook';

  // ---- Common ----
  static const String free = 'FREE';
  static const String pro = 'PRO';
  static const String close = 'Close';
  static const String done = 'Done';
  static const String retry = 'Try again';
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String back = 'Back';
  static const String settingsTooltip = 'Settings';
  static const String minutesShort = 'min';

  // ---- Onboarding ----
  static const String ageBadge = '13+';
  static const String onboardingHeadline = 'Experience the decisions behind aviation.';
  static const String onboardingSubtitle =
      'Explore real incidents. Make the call.\nDiscover what happened.';
  static const String learnThroughExploration = 'Learn through exploration';
  static const String onboardingDisclaimer =
      'Hold Short is an educational and entertainment application, not a flight or ATC training tool.';
  static const String acknowledgeDisclaimer =
      'I understand and acknowledge this educational disclaimer.';
  static const String getStarted = 'Get Started';

  // ---- Home ----
  static const String welcomeBack = 'Welcome back, Captain.';
  static const String continueLearning = 'Continue learning';
  static const String continueReplay = 'Continue Replay';
  static const String nextDecisionAwaits = 'Your next decision awaits';
  static const String featuredIncident = 'Featured incident';
  static const String exploreIncident = 'Explore Incident';
  static const String explore = 'Explore';
  static const String incidentReplays = 'Incident Replays';
  static const String atcAcademy = 'ATC Academy';
  static const String exploreProRow = 'Explore Hold Short Pro';
  static const String proActiveRow = 'Hold Short Pro is active';

  // ---- Incident library ----
  static const String libraryTitle = 'Incident Replays';
  static const String librarySubtitle = 'Explore. Decide. Learn.';
  static const String searchHint = 'Search incidents or aircraft...';
  static const String allCategories = 'All';
  static const String allIncidents = 'All incidents';
  static const String replaysCount = 'REPLAYS';
  static const String replaySingular = 'REPLAY';
  static const String completed = 'Completed';
  static const String notStarted = 'Not started';
  static const String proRequired = 'Unlock with Pro';
  static const String noResultsTitle = 'No incidents found';
  static const String noResultsBody = 'Try a different search or clear your filters.';
  static const String clearFilters = 'Clear filters';
  static const String filterTitle = 'Filter & sort';
  static const String sortBy = 'Sort by';
  static const String showStatus = 'Show';
  static const String filterTooltip = 'Filter and sort';
  static const String resetFilters = 'Reset';

  // ---- Briefing ----
  static const String incidentBriefing = 'Incident briefing';
  static const String aircraft = 'Aircraft';
  static const String eventCategory = 'Event category';
  static const String location = 'Location';
  static const String weatherConditions = 'Weather conditions';
  static const String estimatedDuration = 'Estimated duration';
  static const String difficulty = 'Difficulty';
  static const String yourRole = 'Your role';
  static const String situation = 'Situation';
  static const String startReplay = 'Start Replay';
  static const String incidentNotFound = 'This incident could not be found.';

  // ---- Replay ----
  static const String incidentReplayLabel = 'Incident replay';
  static const String theSituation = 'The situation';
  static const String decisionHint = 'Consider the information available at this moment.';
  static const String confirmDecision = 'Confirm Decision';
  static const String yourDecision = 'Your decision';
  static const String immediateConsequence = 'Immediate consequence';
  static const String whatHappensNext = 'What happens next?';
  static const String whyThisMatters = 'Why this matters';
  static const String continueToNext = 'Continue to Next Decision';
  static const String leaveReplayTitle = 'Leave this replay?';
  static const String leaveReplayBody =
      'Your progress is saved. You can continue from Home or the incident briefing.';
  static const String stay = 'Stay';
  static const String leave = 'Leave';
  static const String closeReplayTooltip = 'Close replay';

  // ---- Debrief ----
  static const String incidentDebrief = 'Incident Debrief';
  static const String replayComplete = 'Replay complete';
  static const String historicalOutcome = 'Historical outcome';
  static const String yourDecisions = 'Your decisions';
  static const String simulatedPath = 'Simulated path · Example summary';
  static const String notHistoricalSequence = 'Not the historical sequence of events.';
  static const String contributingFactors = 'Contributing factors';
  static const String lessonsLearned = 'Lessons learned';
  static const String completeReplay = 'Complete Replay';

  // ---- ATC Academy ----
  static const String academyTitle = 'ATC Academy';
  static const String academySubtitle = 'Learn the language of the skies.';
  static const String academyProgress = 'Your academy progress';
  static const String yourLessons = 'Your lessons';
  static const String shortExercises = 'short exercises';
  static const String available = 'Available';
  static const String inProgress = 'In progress';
  static const String lessonLabel = 'Lesson';
  static const String checkAnswer = 'Check Answer';
  static const String nextQuestion = 'Next Question';
  static const String finishLesson = 'Finish Lesson';
  static const String lessonCompleteTitle = 'Lesson complete';
  static const String lessonCompleteBody =
      'Nice work. Your progress has been added to your Pilot Logbook.';
  static const String correct = 'Correct';
  static const String notQuite = 'Not quite';

  // ---- Logbook ----
  static const String logbookTitle = 'Pilot Logbook';
  static const String logbookSubtitle = 'Your journey, one decision at a time.';
  static const String incidentRepliesComplete = 'Incident replays complete';
  static const String atcLessonsComplete = 'ATC lessons complete';
  static const String learningProgress = 'Learning progress';
  static const String learningAchievements = 'Learning achievements';
  static const String achievementsSubtitle = 'Milestones, not aviation qualifications.';
  static const String earned = 'Earned';
  static const String locked = 'Locked';
  static const String myHangar = 'My Hangar';
  static const String hangarSubtitle = 'Discover aircraft through incident replays.';
  static const String collected = 'COLLECTED';
  static const String unlocked = 'Unlocked';

  // ---- Settings ----
  static const String settingsTitle = 'Settings';
  static const String appearance = 'Appearance';
  static const String systemDefault = 'System Default';
  static const String lightMode = 'Light Mode';
  static const String darkMode = 'Dark Mode';
  static const String preferences = 'Preferences';
  static const String soundEffects = 'Sound Effects';
  static const String hapticFeedback = 'Haptic Feedback';
  static const String aboutTheApplication = 'About the application';
  static const String aboutHoldShort = 'About Hold Short';
  static const String educationalDisclaimer = 'Educational Disclaimer';
  static const String privacyPolicy = 'Privacy Policy';
  static const String contactFeedback = 'Contact & Feedback';
  static const String applicationInformation = 'Application information';
  static const String version = 'Version';

  static const List<String> aboutBody = [
    'Hold Short lets you step into real aviation incidents, make the decisions '
        'that mattered, and discover what actually happened.',
    'It was built as a Year 3 Mobile Development project at ENSIA by Rayan Ouali '
        'and Mohamed Boukhames.',
  ];

  static const List<String> disclaimerBody = [
    'Hold Short is an educational and entertainment application. It is not a '
        'flight training tool and not an air traffic control training tool.',
    'Incident replays are simplified reconstructions. Your choices are not '
        'scored against what real crews should have done, and outcomes shown '
        'in a replay may differ from real-world operations.',
    'Historical outcomes are summarised from public investigation reports. '
        'Learning achievements are milestones inside the app, not aviation qualifications.',
  ];

  static const List<String> privacyBody = [
    'Hold Short does not require an account and does not collect personal '
        'information in this version.',
    'Your settings and learning progress stay on your device.',
    'If you choose to send feedback, only the message and the optional email '
        'address you type are used to answer you.',
    'This is a prototype summary and will be replaced by the full policy before release.',
  ];

  // ---- Contact & feedback ----
  static const String feedbackIntro =
      'Found a problem or have an idea? Tell us - we read every message.';
  static const String emailLabel = 'Email (optional)';
  static const String emailHint = 'you@example.com';
  static const String messageLabel = 'Your message';
  static const String messageHint = 'What would you like to tell us?';
  static const String sendFeedback = 'Send Feedback';
  static const String emailInvalid = 'Please enter a valid email address.';
  static const String messageTooShort = 'Please write at least 10 characters.';
  static const String feedbackSent = 'Thanks - your feedback was sent.';

  // ---- Pro ----
  static const String proBadge = 'PRO';
  static const String proHeadline = 'Go beyond\nthe basics.';
  static const String proSubtitle = 'Unlock more aviation incidents and learning experiences.';
  static const List<String> proBenefits = [
    'Access to additional incident replays.',
    'Unlock additional ATC learning content.',
    'Expand your aviation knowledge.',
    'Continue learning with offline content.',
  ];
  static const String oneTimeUnlock = 'One-time Pro unlock';
  static const String oneTimePayment = 'One-time payment. No recurring subscription.';
  static const String unlockPro = 'Unlock Hold Short Pro';
  static const String restorePurchase = 'Restore Purchase';
  static const String continueFree = 'Continue with Free Version';
  static const String priceLoading = 'Loading price...';
  static const String priceUnavailable = 'Price unavailable';
  static const String proUnlockedTitle = 'Hold Short Pro unlocked';
  static const String proUnlockedBody = 'Thank you for supporting Hold Short. All incidents are now available.';
  static const String backToLearning = 'Back to learning';
  static const String purchaseFailed = 'The purchase could not be completed. Please try again.';
  static const String restoreNothing = 'No previous purchase was found for this account.';
  static const String restoreDone = 'Your purchase has been restored.';
}
