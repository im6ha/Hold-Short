import 'package:hold_short/features/academy/data/models/lesson.dart';

/// Number of answered exercises per lesson when the app starts:
/// two lessons complete, "Holding Patterns" half way (50%).
const Map<String, int> dummyLessonProgress = {
  'traffic-sequencing': 2,
  'basic-separation': 2,
  'holding-patterns': 1,
};

const List<Lesson> dummyLessons = [
  Lesson(
    id: 'traffic-sequencing',
    number: 1,
    title: 'Traffic Sequencing',
    summary: 'Build an orderly arrival sequence.',
    level: 'Beginner',
    durationMinutes: 4,
    topic: LessonTopic.sequencing,
    questions: [
      LessonQuestion(
        id: 'ts-1',
        prompt: 'Two aircraft are inbound to the same runway. What does a controller do first?',
        options: [
          'Establish an arrival order',
          'Let both aircraft land whenever they are ready',
          'Send both aircraft to the same altitude',
        ],
        correctIndex: 0,
        explanation: 'Sequencing gives each aircraft a place in line so they can arrive one after another.',
      ),
      LessonQuestion(
        id: 'ts-2',
        prompt: 'A slower aircraft is ahead of a faster one. What may a controller do?',
        options: [
          'Ignore it until the faster one catches up',
          'Slow the faster aircraft or give it a longer path',
          'Ask the slower aircraft to exceed its limits',
        ],
        correctIndex: 1,
        explanation: 'Speed control and routing help keep a safe gap between the two aircraft.',
      ),
    ],
  ),
  Lesson(
    id: 'basic-separation',
    number: 2,
    title: 'Basic Separation',
    summary: 'Recognize why spacing matters.',
    level: 'Beginner',
    durationMinutes: 5,
    topic: LessonTopic.separation,
    questions: [
      LessonQuestion(
        id: 'bs-1',
        prompt: 'Why is separation kept between aircraft?',
        options: [
          'To make flights arrive later',
          'To keep a safe buffer if something unexpected happens',
          'To reduce radio traffic',
        ],
        correctIndex: 1,
        explanation: 'Spacing gives pilots and controllers time and room to react.',
      ),
      LessonQuestion(
        id: 'bs-2',
        prompt: 'Which of these can provide separation?',
        options: [
          'Only vertical spacing',
          'Vertical, lateral or longitudinal spacing',
          'Only visual contact',
        ],
        correctIndex: 1,
        explanation: 'Aircraft can be separated by height, by side-to-side distance, or by distance along the route.',
      ),
    ],
  ),
  Lesson(
    id: 'holding-patterns',
    number: 3,
    title: 'Holding Patterns',
    summary: 'Read a simple hold and its purpose.',
    level: 'Beginner',
    durationMinutes: 4,
    topic: LessonTopic.holding,
    questions: [
      LessonQuestion(
        id: 'hp-1',
        prompt: 'What is the main purpose of a holding pattern?',
        options: [
          'To keep an aircraft in a defined area while it waits',
          'To increase the aircraft’s speed',
          'To burn extra fuel',
        ],
        correctIndex: 0,
        explanation: 'A hold keeps an aircraft in a known, protected area until it is cleared to continue.',
      ),
      LessonQuestion(
        id: 'hp-2',
        prompt: 'What shape does a standard hold have on a chart?',
        options: ['A racetrack', 'A straight line', 'A figure eight'],
        correctIndex: 0,
        explanation: 'A standard hold is a racetrack: two straight legs joined by two turns.',
      ),
    ],
  ),
  Lesson(
    id: 'taxi-runway-awareness',
    number: 4,
    title: 'Taxi & Runway Awareness',
    summary: 'Spot runway boundaries and crossing risks.',
    level: 'Beginner',
    durationMinutes: 5,
    topic: LessonTopic.taxi,
    questions: [
      LessonQuestion(
        id: 'tr-1',
        prompt: 'What does “hold short” of a runway mean?',
        options: [
          'Cross the runway quickly',
          'Stop before the runway holding position and wait',
          'Line up and wait on the runway',
        ],
        correctIndex: 1,
        explanation: 'Hold short means stopping before the runway edge until you are cleared to cross or enter.',
      ),
      LessonQuestion(
        id: 'tr-2',
        prompt: 'You are unsure which runway you are about to cross. What should you do?',
        options: [
          'Cross now and ask later',
          'Follow the aircraft ahead',
          'Stop and ask for clarification',
        ],
        correctIndex: 2,
        explanation: 'When in doubt, stop and ask. A short pause is safer than guessing.',
      ),
    ],
  ),
  Lesson(
    id: 'readbacks-clearances',
    number: 5,
    title: 'Readbacks & Clearances',
    summary: 'Confirm instructions the right way.',
    level: 'Beginner',
    durationMinutes: 5,
    topic: LessonTopic.readback,
    questions: [
      LessonQuestion(
        id: 'rc-1',
        prompt: 'Why do pilots read back key instructions?',
        options: [
          'So the controller can confirm they were understood',
          'To make radio calls longer',
          'Because it is only a courtesy',
        ],
        correctIndex: 0,
        explanation: 'A readback lets the controller catch misunderstandings straight away.',
      ),
      LessonQuestion(
        id: 'rc-2',
        prompt: 'A controller hears an incorrect readback. What happens next?',
        options: [
          'The controller corrects it',
          'Nothing, it will probably be fine',
          'The pilot is cleared anyway',
        ],
        correctIndex: 0,
        explanation: 'Correcting a wrong readback is exactly why readbacks exist.',
      ),
    ],
  ),
];
