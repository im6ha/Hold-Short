import 'package:hold_short/features/incidents/data/models/decision.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_debrief.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';

// ---------------------------------------------------------------------------
// Dummy content. Library order matters: it is the "Recommended" sort order.
// All incidents are short, simplified educational reconstructions.
// ---------------------------------------------------------------------------

/// Replays the learner has already completed when the app starts.
const Set<String> dummyCompletedIncidentIds = {'ac143', 'qf32'};

/// Debriefs already viewed when the app starts.
const Set<String> dummyViewedDebriefIds = {'ac143', 'qf32'};

/// An unfinished replay: US Airways 1549, 2 of 5 decisions made.
const Map<String, List<String>> dummyReplayProgress = {
  'us1549': ['us1549-1a', 'us1549-2a'],
};

DecisionOption _opt(String id, String text, String consequence, String why) {
  return DecisionOption(id: id, text: text, consequence: consequence, whyItMatters: why);
}

ContributingFactor _factor(String title, String description) {
  return ContributingFactor(title: title, description: description);
}

final List<Incident> dummyIncidents = [
  // -------------------------------------------------------------- Qantas 32
  Incident(
    id: 'qf32',
    name: 'Qantas 32',
    year: 2010,
    location: 'Singapore',
    category: IncidentCategory.mechanical,
    eventCategory: 'Engine failure',
    aircraft: 'Airbus A380',
    region: 'Near Batam, Indonesia',
    weather: 'Not specified',
    durationMinutes: 15,
    difficulty: IncidentDifficulty.advanced,
    isFree: true,
    teaser: 'An engine fails shortly after takeoff.\nThe damage is far from simple.',
    role: 'Captain',
    roleTask: 'Fly the aircraft first, then assess the damage.',
    momentTitle: 'Engine failure',
    momentSummary: 'Climb · 7,000 ft',
    situation:
        'Climbing out of Singapore, a loud bang is heard and the Airbus A380 shows multiple system messages.',
    briefingNote:
        'Your crew must stabilize the aircraft and work out what has been damaged. Your first decision starts here.',
    decisions: [
      Decision(
        id: 'qf32-1',
        timeLabel: 'T+00 minutes',
        situation: 'A loud bang is heard during the climb. Warning messages begin to fill the displays.',
        question: 'What would you do\nfirst?',
        options: [
          _opt(
            'qf32-1a',
            'Stabilize the flight path before working through the messages.',
            'In this reconstruction, the crew levels off and keeps the aircraft stable while the messages are sorted into a manageable list.',
            'Flying the aircraft comes first. Stabilizing buys time to understand what the systems are telling you.',
          ),
          _opt(
            'qf32-1b',
            'Start working through every message immediately.',
            'In this reconstruction, the messages arrive faster than they can be read, and attention is pulled away from flying the aircraft.',
            'Long lists of messages can overload a crew. Without a stable flight path, every other task becomes harder.',
          ),
          _opt(
            'qf32-1c',
            'Return directly to the runway without assessing the damage.',
            'In this reconstruction, the crew turns back quickly, but the aircraft is heavy and its condition is unknown, leaving little margin for a landing.',
            'Speed is not always safety. An unassessed, heavy aircraft may need time before it is ready to land.',
          ),
        ],
      ),
      Decision(
        id: 'qf32-2',
        timeLabel: 'T+10 minutes',
        situation: 'The aircraft is stable and holding near Singapore. Several systems are damaged and fuel is leaking.',
        question: 'What would you do\nnext?',
        options: [
          _opt(
            'qf32-2a',
            'Use the time to assess the damage and plan the landing together.',
            'In this reconstruction, the crew uses the holding time to review what still works and calculate how the aircraft will behave on landing.',
            'Time in a stable hold is a resource. Assessing damage calmly helps a crew plan a landing instead of reacting to it.',
          ),
          _opt(
            'qf32-2b',
            'Land as soon as possible without further checks.',
            'In this reconstruction, the crew heads for the runway quickly, but landing speed and stopping distance are still unknown.',
            'Missing information about speeds and braking can turn a routine landing into a risky one.',
          ),
          _opt(
            'qf32-2c',
            'Request a diversion to a different airport right away.',
            'In this reconstruction, the diversion adds unfamiliar surroundings and extra time, while the damage is still not fully assessed.',
            'A change of plan only helps if it lowers risk. Without knowing the damage, a new airport may not be safer.',
          ),
        ],
      ),
      Decision(
        id: 'qf32-3',
        timeLabel: 'T+90 minutes',
        situation: 'On final approach, braking and steering are degraded, and one engine cannot be shut down.',
        question: 'What would you do\non final approach?',
        options: [
          _opt(
            'qf32-3a',
            'Fly a careful approach at the planned speed and prepare for a long landing run.',
            'In this reconstruction, the aircraft touches down and stops near the end of the runway with emergency vehicles standing by.',
            'Planning for the worst case, such as a longer stopping distance, widens the margin when systems are degraded.',
          ),
          _opt(
            'qf32-3b',
            'Fly the approach faster to keep a larger safety buffer.',
            'In this reconstruction, the extra speed leaves less runway to stop, and the landing run becomes longer than it needs to be.',
            'More speed is not automatically safer. It can eat into the runway margin the crew is trying to protect.',
          ),
          _opt(
            'qf32-3c',
            'Go around and try another approach.',
            'In this reconstruction, the crew considers a second approach, but with damaged systems each extra attempt adds risk.',
            'A go-around is a valid option, but with degraded systems it is wiser to commit to a well-planned first approach.',
          ),
        ],
      ),
    ],
    debrief: IncidentDebrief(
      outcomeTitle: 'A safe landing in Singapore.',
      outcomeSummary:
          'After an engine failure damaged several systems, the crew returned to Changi and landed. All 469 people aboard survived.',
      source: 'Documented · Australian Transport Safety Bureau, 2013',
      factors: [
        _factor('Engine failure', 'An oil leak led to a fire inside one engine, which broke apart.'),
        _factor('Widespread damage', 'Debris cut wiring and hydraulic lines and caused a fuel leak.'),
        _factor('Crew workload', 'Five pilots shared tasks and used the holding time to assess damage.'),
        _factor('Degraded landing', 'Braking, flaps and one engine were affected, so the crew planned a longer landing run.'),
      ],
      lessons: [
        'Fly the aircraft first; sort the messages afterwards.',
        'Use stable time to build a shared picture of the situation.',
        'Plan for the worst case when systems are degraded.',
      ],
    ),
  ),

  // ------------------------------------------------------ US Airways 1549
  Incident(
    id: 'us1549',
    name: 'US Airways 1549',
    year: 2009,
    location: 'New York, USA',
    category: IncidentCategory.mechanical,
    eventCategory: 'Engine failure',
    aircraft: 'Airbus A320',
    region: 'Hudson River, USA',
    weather: 'Clear, cold',
    durationMinutes: 10,
    difficulty: IncidentDifficulty.intermediate,
    isFree: true,
    teaser: 'Both engines fail after takeoff.\nThe nearest runway may be out of reach.',
    role: 'Captain',
    roleTask: 'Make rapid decisions with little time and altitude.',
    momentTitle: 'Bird strike',
    momentSummary: 'Climb · 2,800 ft',
    situation:
        'Shortly after takeoff from New York, the Airbus A320 strikes a flock of birds and both engines lose thrust.',
    briefingNote: 'Your crew has very little altitude and very little time. Your first decision starts here.',
    decisions: [
      Decision(
        id: 'us1549-1',
        timeLabel: 'T+00 minutes',
        situation: 'Birds strike the aircraft at about 2,800 feet. Both engines lose thrust.',
        question: 'What would you do\nfirst?',
        options: [
          _opt(
            'us1549-1a',
            'Take control and start the engine-failure procedures.',
            'In this reconstruction, one pilot takes the controls and the other begins the checklist, so the aircraft keeps flying while options are explored.',
            'Clear roles in the first seconds prevent confusion. One pilot flies while the other works the procedures.',
          ),
          _opt(
            'us1549-1b',
            'Wait a moment to see whether thrust returns.',
            'In this reconstruction, precious seconds pass with no change, and the aircraft continues to lose altitude.',
            'At low altitude every second matters. Waiting is only reasonable when the aircraft still has room to spare.',
          ),
          _opt(
            'us1549-1c',
            'Turn back immediately without any further checks.',
            'In this reconstruction, the turn begins at once, but the aircraft is already losing altitude and the options have not been compared.',
            'An early decision helps only if it fits the aircraft’s real performance. Comparing options first guards against committing too soon.',
          ),
        ],
      ),
      Decision(
        id: 'us1549-2',
        timeLabel: 'T+01 minutes',
        situation: 'The engines do not recover. LaGuardia is behind you, and Teterboro lies to the west.',
        question: 'What would you do\nnext?',
        options: [
          _opt(
            'us1549-2a',
            'Ask ATC for the nearest runway and check it against your glide range.',
            'In this reconstruction, controllers offer runways and you compare each one with how far the aircraft can still glide.',
            'Asking for information helps, but only your own performance figures can confirm what is actually reachable.',
          ),
          _opt(
            'us1549-2b',
            'Head for the Hudson River as the only option.',
            'In this reconstruction, the crew turns toward the river early, before checking whether any runway might still be reachable.',
            'Committing early can save time, but it also closes off alternatives that may still be feasible.',
          ),
          _opt(
            'us1549-2c',
            'Commit to returning to LaGuardia regardless of altitude.',
            'In this reconstruction, the turn back begins, but the glide falls short of the runway with little altitude left to change plans.',
            'A runway that cannot be reached is not an option. Altitude and distance set the limit, not preference.',
          ),
        ],
      ),
      Decision(
        id: 'us1549-3',
        timeLabel: 'T+02 minutes',
        situation: 'Controllers offer a runway at Teterboro, but altitude is falling quickly. The Hudson River lies directly below.',
        question: 'What would you do\nnow?',
        options: [
          _opt(
            'us1549-3a',
            'Decline the runway and commit to a controlled landing on the Hudson.',
            'In this reconstruction, the crew decides the runway is out of reach and lines the aircraft up with the river.',
            'When no runway is reachable, a prepared landing on water gives the best chance of a controlled arrival.',
          ),
          _opt(
            'us1549-3b',
            'Accept the runway and try to stretch the glide.',
            'In this reconstruction, the crew tries to stretch the glide, but the aircraft cannot reach the runway and little altitude is left.',
            'Stretching a glide does not add range. Waiting to abandon a plan can leave no options at all.',
          ),
          _opt(
            'us1549-3c',
            'Keep your options open until you are lower.',
            'In this reconstruction, both choices stay open, but the point where either would work passes quickly.',
            'Flexibility helps early in an emergency, but there comes a point when choosing matters more than keeping options open.',
          ),
        ],
      ),
      Decision(
        id: 'us1549-4',
        timeLabel: 'T+03 minutes',
        situation: 'You are committed to the river. The cabin crew needs to prepare the passengers.',
        question: 'What would you do\nnext?',
        options: [
          _opt(
            'us1549-4a',
            'Tell the cabin to brace for impact.',
            'In this reconstruction, a short, clear announcement gives the cabin crew and passengers time to prepare for the landing.',
            'Clear communication lets the cabin crew prepare passengers in the few seconds available.',
          ),
          _opt(
            'us1549-4b',
            'Say nothing so you can focus entirely on flying.',
            'In this reconstruction, the crew stays focused on flying, but the cabin has no warning about what is coming.',
            'Even a very short warning prepares a cabin. Staying silent leaves passengers and cabin crew unready.',
          ),
          _opt(
            'us1549-4c',
            'Keep trying to restart the engines.',
            'In this reconstruction, restart attempts continue, but the engines do not recover and the cabin is not warned.',
            'Restart attempts are worth continuing alongside the landing plan, but they should not replace preparing everyone for the landing.',
          ),
        ],
      ),
      Decision(
        id: 'us1549-5',
        timeLabel: 'T+04 minutes',
        situation: 'The aircraft is on the water. Passengers must evacuate quickly.',
        question: 'What would you do\nnow?',
        options: [
          _opt(
            'us1549-5a',
            'Order an evacuation and check the cabin before leaving.',
            'In this reconstruction, the evacuation begins at once and the captain walks the cabin to make sure everyone has left.',
            'Speed and thoroughness both matter. A final check helps make sure no one is left behind.',
          ),
          _opt(
            'us1549-5b',
            'Wait for rescue boats before opening the exits.',
            'In this reconstruction, waiting delays the evacuation while cold water begins to enter the cabin.',
            'Water landings leave little time. Waiting can make an already urgent situation worse.',
          ),
          _opt(
            'us1549-5c',
            'Ask passengers to stay seated until you hear from ATC.',
            'In this reconstruction, passengers wait while the aircraft slowly takes on water.',
            'An aircraft on water needs to be evacuated quickly; the decision should not depend on outside instruction.',
          ),
        ],
      ),
    ],
    debrief: IncidentDebrief(
      outcomeTitle: 'A landing on the Hudson.',
      outcomeSummary:
          'After a bird strike disabled both engines, the crew glided to a controlled water landing on the Hudson River. All 155 people aboard survived.',
      source: 'Documented · NTSB report, 2010',
      factors: [
        _factor('Bird strike', 'A flock of Canada geese struck both engines shortly after takeoff.'),
        _factor('Very low altitude', 'Little altitude left almost no time to compare options.'),
        _factor('Crew coordination', 'The pilots shared tasks and communicated clearly under pressure.'),
        _factor('Preparation for landing', 'The cabin crew prepared passengers and led a quick evacuation.'),
      ],
      lessons: [
        'Clear roles in the first seconds prevent confusion.',
        'When altitude is limited, only reachable options count.',
        'Good teamwork and preparation extend what a crew can do.',
      ],
    ),
  ),

  // ------------------------------------------------------- Air Canada 143
  Incident(
    id: 'ac143',
    name: 'Air Canada 143',
    year: 1983,
    location: 'Gimli, Canada',
    category: IncidentCategory.fuel,
    eventCategory: 'Fuel emergency',
    aircraft: 'Boeing 767',
    region: 'Manitoba, Canada',
    weather: 'Not specified',
    durationMinutes: 12,
    difficulty: IncidentDifficulty.intermediate,
    isFree: true,
    teaser: 'A fuel emergency at 41,000 feet.\nEvery decision counts.',
    role: 'First Officer',
    roleTask: 'Assess warnings and support the captain.',
    momentTitle: 'First warning',
    momentSummary: 'Cruise · 41,000 ft',
    situation:
        'At 41,000 feet over Manitoba, a low fuel-pressure warning appears on the Boeing 767’s flight deck.',
    briefingNote:
        'Your crew must assess the warning and consider a diversion. Your first decision starts here.',
    decisions: [
      Decision(
        id: 'ac143-1',
        timeLabel: 'T+00 minutes',
        situation: 'A low fuel-pressure warning appears at 41,000 feet. The cause is not yet clear.',
        options: [
          _opt(
            'ac143-1a',
            'Cross-check the indications with the captain before choosing the next action.',
            'In this reconstruction, you and the captain compare the fuel indications with the warning. The readings do not agree, so the crew agrees to treat the warning seriously while the cause is unclear.',
            'Cross-checking turns one observation into shared understanding. It buys clarity, but the warning still needs a plan.',
          ),
          _opt(
            'ac143-1b',
            'Recommend a precautionary diversion while assessing the warning.',
            'In this reconstruction, the crew begins planning a diversion to Winnipeg. You coordinate with the captain and ATC while the warning is assessed.',
            'A precautionary diversion preserves options as uncertainty grows. Crew coordination shares the workload; the warning still needs assessment.',
          ),
          _opt(
            'ac143-1c',
            'Continue the planned route and monitor for changes.',
            'In this reconstruction, the flight stays on its planned route while the crew watches the indications. A second warning follows, and the nearest suitable airport is now farther away.',
            'Monitoring can feel safe when the cause is unclear, but time spent waiting is time not spent preparing alternatives.',
          ),
        ],
      ),
      Decision(
        id: 'ac143-2',
        timeLabel: 'T+05 minutes',
        situation: 'A second warning appears and the left engine loses power. The crew is now diverting toward Winnipeg.',
        question: 'What would you do\nnext?',
        options: [
          _opt(
            'ac143-2a',
            'Coordinate with ATC as the crew prepares to divert.',
            'In this reconstruction, you update air traffic control and request a direct routing while the captain concentrates on flying the aircraft.',
            'Splitting the tasks keeps the captain focused on flying, and clear communication lets controllers clear the way for an emergency arrival.',
          ),
          _opt(
            'ac143-2b',
            'Finish the checklist first and update ATC afterward.',
            'In this reconstruction, the checklist is completed carefully, but air traffic control learns about the aircraft’s situation later than it could have.',
            'Checklists matter, but waiting to communicate can delay help that takes time to arrange.',
          ),
          _opt(
            'ac143-2c',
            'Suggest restarting the engine before changing course.',
            'In this reconstruction, the restart attempt takes time and attention, and the aircraft is still not heading to an airport.',
            'Troubleshooting is tempting, but a safe place to land comes first. A restart is never guaranteed; reaching a runway is the priority.',
          ),
        ],
      ),
      Decision(
        id: 'ac143-3',
        timeLabel: 'T+11 minutes',
        situation: 'Both engines have stopped. Winnipeg is out of reach, and a former airfield near Gimli lies ahead.',
        question: 'What would you do\nnow?',
        options: [
          _opt(
            'ac143-3a',
            'Support the captain’s assessment of landing options.',
            'In this reconstruction, you share what you know about the airfield while the captain weighs distance, altitude and the landing site, then commits to the approach.',
            'With no thrust, altitude and distance decide what is reachable. Pooling knowledge helps the crew pick a site they can actually reach.',
          ),
          _opt(
            'ac143-3b',
            'Insist on continuing toward Winnipeg.',
            'In this reconstruction, the glide falls short of the city. Without engine power, the aircraft cannot hold altitude to stretch the distance.',
            'The preferred destination is not always the reachable one. Choosing early, from what is within range, keeps options open.',
          ),
          _opt(
            'ac143-3c',
            'Prepare to ditch in Lake Winnipeg.',
            'In this reconstruction, the crew weighs a water landing, but a runway within glide range offers better control and a safer place to stop.',
            'Comparing options matters more than picking the first one that comes to mind. A reachable runway is usually preferred when it can be flown.',
          ),
        ],
      ),
    ],
    debrief: IncidentDebrief(
      outcomeTitle: 'A glide to Gimli.',
      outcomeSummary:
          'After fuel exhaustion, both engines lost power. The crew glided to Gimli and made an emergency landing. All 69 people aboard survived.',
      source: 'Documented · Board of Inquiry, 1985',
      factors: [
        _factor('Fuel quantity indication', 'The aircraft departed with fuel gauges inoperative.'),
        _factor('Unit conversion error', 'Fuel was calculated in pounds instead of kilograms, so far less fuel was loaded than required.'),
        _factor('Manual fuel check', 'With the gauges out, the fuel load relied on a manual measurement and calculation.'),
        _factor('Crew resource management', 'The pilots shared tasks and information, and used glider experience to manage the descent.'),
      ],
      lessons: [
        'Independent cross-checks catch errors that one person can miss.',
        'Units and calculations deserve a second look, especially when systems are degraded.',
        'When options shrink, calm teamwork and clear communication widen them.',
      ],
    ),
  ),

  // ------------------------------------------------------ Air Canada 759
  Incident(
    id: 'ac759',
    name: 'Air Canada 759',
    year: 2017,
    location: 'San Francisco, USA',
    category: IncidentCategory.runwaySafety,
    eventCategory: 'Runway confusion',
    aircraft: 'Airbus A320',
    region: 'California, USA',
    weather: 'Clear, night',
    durationMinutes: 10,
    difficulty: IncidentDifficulty.intermediate,
    isFree: false,
    teaser: 'A night approach.\nThe runway ahead may not be a runway.',
    role: 'First Officer',
    roleTask: 'Cross-check the approach and speak up about concerns.',
    momentTitle: 'Final approach',
    momentSummary: 'Approach · 1,000 ft',
    situation:
        'On a night approach into San Francisco, the lights ahead do not look quite the way you expect.',
    briefingNote:
        'Your crew must decide whether the picture ahead matches the clearance. Your first decision starts here.',
    decisions: [
      Decision(
        id: 'ac759-1',
        timeLabel: 'T+00 minutes',
        situation: 'You are cleared to land on runway 28R. The lights ahead look unusual and the picture does not match what you expect.',
        question: 'What would you do\nfirst?',
        options: [
          _opt(
            'ac759-1a',
            'Raise the concern with the captain and verify the runway with ATC.',
            'In this reconstruction, you voice the concern and ask ATC to confirm the runway, which prompts everyone to look again at what is ahead.',
            'Speaking up early turns a private doubt into a shared check while there is still time to act.',
          ),
          _opt(
            'ac759-1b',
            'Assume the approach is correct and continue.',
            'In this reconstruction, the approach continues as planned while the doubt goes unspoken.',
            'Expecting to see a runway can make other surfaces look like one. Doubt is worth checking.',
          ),
          _opt(
            'ac759-1c',
            'Wait until you are closer to the ground to decide.',
            'In this reconstruction, the aircraft descends further before the concern is raised, leaving less time to respond.',
            'The lower the aircraft, the fewer the options. Early checks leave more room to act.',
          ),
        ],
      ),
      Decision(
        id: 'ac759-2',
        timeLabel: 'T+01 minutes',
        situation: 'Aircraft are visible on the surface ahead as the altitude drops through 200 feet.',
        question: 'What would you do\nnow?',
        options: [
          _opt(
            'ac759-2a',
            'Call for a go-around right away.',
            'In this reconstruction, the go-around is called at once and the aircraft begins to climb away from the surface.',
            'A go-around is a safe, standard response when the picture does not look right. It can always be flown.',
          ),
          _opt(
            'ac759-2b',
            'Ask ATC to confirm the runway is clear.',
            'In this reconstruction, the question takes seconds the aircraft does not have, and the surface ahead is getting closer.',
            'Asking is useful early. At low altitude, acting comes before asking.',
          ),
          _opt(
            'ac759-2c',
            'Continue and expect the traffic to clear.',
            'In this reconstruction, the aircraft continues descending toward the traffic ahead.',
            'Hoping a situation resolves itself is not a plan when aircraft are in the way.',
          ),
        ],
      ),
      Decision(
        id: 'ac759-3',
        timeLabel: 'T+02 minutes',
        situation: 'The go-around is underway and ATC is giving climb instructions.',
        question: 'What would you do\nnext?',
        options: [
          _opt(
            'ac759-3a',
            'Fly the go-around procedure and report what happened to ATC.',
            'In this reconstruction, the crew flies the procedure, then tells ATC what was seen so the situation can be understood.',
            'Reporting what happened helps controllers and other crews avoid a repeat.',
          ),
          _opt(
            'ac759-3b',
            'Immediately re-attempt the same approach.',
            'In this reconstruction, a second approach is flown before the cause of the confusion is understood.',
            'Repeating an approach without understanding what went wrong can repeat the problem.',
          ),
          _opt(
            'ac759-3c',
            'Stay quiet until safely on the ground.',
            'In this reconstruction, ATC is left to guess what happened while other aircraft are still nearby.',
            'Telling ATC promptly helps keep everyone safe, even when the crew is busy.',
          ),
        ],
      ),
    ],
    debrief: IncidentDebrief(
      outcomeTitle: 'A go-around over the taxiway.',
      outcomeSummary:
          'After passing low over the aircraft waiting on a taxiway, the crew flew a go-around. No one was injured.',
      source: 'Documented · NTSB report, 2018',
      factors: [
        _factor('Runway and taxiway confusion', 'A night approach lined up with a parallel taxiway instead of the runway.'),
        _factor('Airport conditions', 'A neighboring runway was closed, which made the surfaces harder to tell apart.'),
        _factor('Information review', 'Notices about the closed runway were not fully reviewed before the approach.'),
        _factor('Expectation bias', 'Expecting to see a runway can make a taxiway look like one.'),
      ],
      lessons: [
        'Speak up early when the picture does not match the clearance.',
        'Review notices carefully before an approach.',
        'A go-around is always a safe way to buy time.',
      ],
    ),
  ),

  // ------------------------------------------------- British Airways 9
  Incident(
    id: 'ba9',
    name: 'British Airways 9',
    year: 1982,
    location: 'Jakarta, Indonesia',
    category: IncidentCategory.weather,
    eventCategory: 'Volcanic ash encounter',
    aircraft: 'Boeing 747',
    region: 'Near Java, Indonesia',
    weather: 'Night, volcanic ash cloud',
    durationMinutes: 14,
    difficulty: IncidentDifficulty.advanced,
    isFree: false,
    teaser: 'Four engines, one unseen cloud.\nWhat do you do when they all stop?',
    role: 'First Officer',
    roleTask: 'Support the captain and manage the checklists.',
    momentTitle: 'First sign',
    momentSummary: 'Cruise · 37,000 ft',
    situation:
        'At night over Indonesia, the Boeing 747 flies into an unusual haze and sparks of light dance across the windshield.',
    briefingNote:
        'Your crew must work out what is happening. Your first decision starts here.',
    decisions: [
      Decision(
        id: 'ba9-1',
        timeLabel: 'T+00 minutes',
        situation: 'Smoke fills the cabin and the first engine fails. The instruments show nothing unusual outside.',
        question: 'What would you do\nfirst?',
        options: [
          _opt(
            'ba9-1a',
            'Treat it as an emergency and run the engine-failure checklist.',
            'In this reconstruction, the crew begins the checklist and prepares for further trouble as more engines follow.',
            'A serious but unexplained problem deserves a serious response, even before the cause is known.',
          ),
          _opt(
            'ba9-1b',
            'Assume a single engine fault and continue.',
            'In this reconstruction, the flight continues until more engines fail in quick succession.',
            'Assuming the smallest explanation can delay the response that is actually needed.',
          ),
          _opt(
            'ba9-1c',
            'Climb to get above the haze.',
            'In this reconstruction, the aircraft climbs, but the cloud is not something the crew can simply fly over.',
            'Acting on a guess about the cause can make the situation worse.',
          ),
        ],
      ),
      Decision(
        id: 'ba9-2',
        timeLabel: 'T+05 minutes',
        situation: 'All four engines have stopped. The aircraft is gliding.',
        question: 'What would you do\nnext?',
        options: [
          _opt(
            'ba9-2a',
            'Declare the emergency and attempt engine restarts while descending.',
            'In this reconstruction, the crew declares an emergency and keeps trying restarts as the aircraft descends out of the cloud.',
            'Descending away from the hazard gives restarts a chance. Telling ATC early brings help.',
          ),
          _opt(
            'ba9-2b',
            'Raise the nose to stretch the glide.',
            'In this reconstruction, the aircraft slows and loses lift, shortening the glide instead of extending it.',
            'Gliding efficiently means holding the right speed, not simply trading speed for height.',
          ),
          _opt(
            'ba9-2c',
            'Stop restart attempts to avoid damaging the engines.',
            'In this reconstruction, the crew stops trying and the aircraft keeps descending without power.',
            'When all engines are out, trying to restart is the best option, even if it carries risk.',
          ),
        ],
      ),
      Decision(
        id: 'ba9-3',
        timeLabel: 'T+14 minutes',
        situation: 'Three engines restart, but visibility through the windshield is poor and one engine fails again.',
        question: 'What would you do\nnow?',
        options: [
          _opt(
            'ba9-3a',
            'Continue to Jakarta and fly the approach using the instruments available.',
            'In this reconstruction, the crew flies the approach using instruments and the small area of the windshield that is still clear.',
            'Using every available source of information helps when one of them, such as the windshield, is degraded.',
          ),
          _opt(
            'ba9-3b',
            'Climb back toward the haze to get clear of it.',
            'In this reconstruction, the climb risks flying back into the same hazard.',
            'Moving away from a hazard is only useful if it does not lead back into it.',
          ),
          _opt(
            'ba9-3c',
            'Hold overhead until visibility improves.',
            'In this reconstruction, holding burns fuel and time while one engine is still giving trouble.',
            'Waiting is not always safe when systems are already degraded.',
          ),
        ],
      ),
    ],
    debrief: IncidentDebrief(
      outcomeTitle: 'A landing in Jakarta.',
      outcomeSummary:
          'After all four engines stopped, the crew restarted three of them and landed in Jakarta. All 263 people aboard survived.',
      source: 'Documented · Official investigation',
      factors: [
        _factor('Volcanic ash', 'The aircraft flew through ash from a volcanic eruption, which stopped the engines.'),
        _factor('Hard to detect', 'The ash cloud was difficult to see at night and did not show on weather radar.'),
        _factor('Restart procedure', 'Descending out of the cloud allowed engines to restart.'),
        _factor('Windshield damage', 'Ash scratched the windshield, leaving very little forward visibility.'),
      ],
      lessons: [
        'A strange sign deserves attention even when the cause is unknown.',
        'Stay calm and keep working the procedure.',
        'Use every source of information when one is degraded.',
      ],
    ),
  ),

  // ------------------------------------------------- Air Transat 236
  Incident(
    id: 'at236',
    name: 'Air Transat 236',
    year: 2001,
    location: 'Azores, Portugal',
    category: IncidentCategory.fuel,
    eventCategory: 'Fuel leak',
    aircraft: 'Airbus A330',
    region: 'Atlantic Ocean',
    weather: 'Not specified',
    durationMinutes: 13,
    difficulty: IncidentDifficulty.advanced,
    isFree: false,
    teaser: 'A fuel leak over the Atlantic.\nThe nearest runway is far away.',
    role: 'First Officer',
    roleTask: 'Monitor the fuel and support the captain.',
    momentTitle: 'Fuel imbalance',
    momentSummary: 'Cruise · 39,000 ft',
    situation:
        'Over the Atlantic, a fuel imbalance message appears on the Airbus A330’s flight deck.',
    briefingNote:
        'Your crew must work out what the fuel readings mean. Your first decision starts here.',
    decisions: [
      Decision(
        id: 'at236-1',
        timeLabel: 'T+00 minutes',
        situation: 'A fuel imbalance message appears, and the fuel readings look different from the flight plan.',
        question: 'What would you do\nfirst?',
        options: [
          _opt(
            'at236-1a',
            'Check the fuel readings against the flight plan before moving any fuel.',
            'In this reconstruction, the crew compares the readings with the plan and notices that fuel is being lost faster than expected.',
            'Cross-checking against a known baseline can reveal a leak before it becomes critical.',
          ),
          _opt(
            'at236-1b',
            'Transfer fuel between tanks to fix the imbalance right away.',
            'In this reconstruction, fuel is moved across tanks, but some of it is sent toward the side that is leaking.',
            'Fixing the symptom without understanding the cause can make the real problem worse.',
          ),
          _opt(
            'at236-1c',
            'Ignore the message until the next routine check.',
            'In this reconstruction, the message is left unresolved while the fuel level continues to fall.',
            'Messages that do not make sense deserve attention, not delay.',
          ),
        ],
      ),
      Decision(
        id: 'at236-2',
        timeLabel: 'T+10 minutes',
        situation: 'Fuel is far lower than planned. The Azores are the nearest airfields, roughly 200 kilometers away.',
        question: 'What would you do\nnext?',
        options: [
          _opt(
            'at236-2a',
            'Recommend an immediate diversion to the Azores.',
            'In this reconstruction, the crew turns toward the Azores and begins preparing for an emergency arrival.',
            'When the fuel picture is uncertain, heading to the nearest suitable airport protects the most options.',
          ),
          _opt(
            'at236-2b',
            'Continue toward Lisbon and recheck the fuel in half an hour.',
            'In this reconstruction, the aircraft stays on course while fuel keeps falling and the diversion options narrow.',
            'Waiting can cost the very options that make a diversion possible.',
          ),
          _opt(
            'at236-2c',
            'Descend to a lower altitude to save fuel.',
            'In this reconstruction, the descent burns more fuel at lower altitude and does not bring the Azores closer.',
            'Lower altitude generally means higher fuel use. Distance, not altitude, is the issue here.',
          ),
        ],
      ),
      Decision(
        id: 'at236-3',
        timeLabel: 'T+20 minutes',
        situation: 'Both engines have stopped. The Azores are within gliding range, but the glide must be flown without thrust.',
        question: 'What would you do\nnow?',
        options: [
          _opt(
            'at236-3a',
            'Support the captain in flying the glide and planning the approach.',
            'In this reconstruction, the crew shares tasks, flies an efficient glide and plans the approach to the runway.',
            'With no thrust, the plan must be right the first time. Sharing tasks keeps the crew ahead of the aircraft.',
          ),
          _opt(
            'at236-3b',
            'Keep trying engine restarts until touchdown.',
            'In this reconstruction, the restart attempts do not succeed and attention is split from planning the approach.',
            'Restarts without fuel cannot work. Focus belongs on a plan that does not depend on the engines.',
          ),
          _opt(
            'at236-3c',
            'Prepare to ditch near a shipping lane.',
            'In this reconstruction, the crew considers ditching, but a runway within glide range offers more control.',
            'A reachable runway usually offers more control than a water landing.',
          ),
        ],
      ),
    ],
    debrief: IncidentDebrief(
      outcomeTitle: 'A glide to the Azores.',
      outcomeSummary:
          'After running out of fuel, the Airbus glided roughly 120 kilometers and landed in the Azores. All 306 people aboard survived.',
      source: 'Documented · Portuguese investigation report, 2004',
      factors: [
        _factor('Fuel leak', 'A fuel line in one engine failed after a maintenance issue.'),
        _factor('Fuel imbalance response', 'Moving fuel toward the leaking side drained the supply faster.'),
        _factor('Late recognition', 'The leak was recognized later than it could have been.'),
        _factor('Glide skills', 'The crew flew an efficient glide to a runway.'),
      ],
      lessons: [
        'Understand the cause before acting on a symptom.',
        'Check readings against the plan.',
        'When thrust is gone, a shared plan matters most.',
      ],
    ),
  ),
];
