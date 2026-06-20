# AI Story Buddy — Peblo Flutter Internship Challenge

**Candidate:** Ehsan Ali
**Role:** Mobile App Developer (Flutter)
**College:** Ajay Kumar Garg Engineering College, Ghaziabad
**Email:** originehsan@gmail.com
**GitHub:** https://github.com/originehsan

---

## What Is This App

AI Story Buddy is a single-screen Flutter app built for Peblo's Mobile App Developer Internship Challenge. The app is designed for children aged 6-10. It reads a short story aloud using text-to-speech, then presents a comprehension quiz. The goal is to make story time interactive and educational — the child listens, then proves they understood.

This is not a demo with placeholder UI. It is a fully working app tested on a real mid-range Android device (Redmi Note 8 Pro, Android 11, MIUI, 3GB RAM).

---

## Watch the App in Action

[Watch Full Demo on YouTube](https://youtube.com/shorts/mFdHYtvtM2o?feature=share)

[![Demo Video](screenshots/success.png)](https://youtube.com/shorts/mFdHYtvtM2o?feature=share)

---

## Screenshots

| Home Screen | Audio Playing | Quiz Screen | Success State |
|-------------|--------------|-------------|---------------|
| ![Home](screenshots/home.png) | ![Playing](screenshots/playing.png) | ![Quiz](screenshots/quiz.png) | ![Success](screenshots/success.png) |

---

## Complete App Flow

```
1. App opens
   - Buddy character appears with speech bubble: "Ready for an adventure?"
   - Animated stars pulse in the night sky background
   - Status pill shows "Story Time"
   - Story text is visible on the parchment card
   - "Read Me a Story" button is enabled

2. Child taps "Read Me a Story"
   - Button immediately shows loading spinner
   - Buddy speech bubble changes to "Getting the story ready..."
   - App attempts ElevenLabs API for warm storyteller voice
   - On failure (free tier), silently falls back to device TTS
   - Sound wave rings begin pulsing around buddy

3. Audio plays
   - Buddy enters talking animation
   - Speech bubble shows "Listen carefully!"
   - Status pill shows "Story Time"
   - Button is disabled — child cannot retap
   - Sound wave rings pulse continuously

4. Audio completes
   - Quiz slides up with easeOutBack curve
   - Status pill transitions to "Quiz Time"
   - Buddy speech bubble changes to "Can you answer this?"
   - 4 colored option tiles appear with staggered fade-in
   - Question rendered from JSON — not hardcoded

5a. Child taps wrong answer
    - Only that tile shakes (sin wave, no package)
    - Phone vibrates (HapticFeedback.mediumImpact)
    - Tile border turns red
    - Buddy speech bubble: "Almost there, try again!"
    - Other tiles remain tappable

5b. Child taps correct answer
    - Only correct tile turns green
    - Other tiles stay their original colors
    - Confetti bursts from center (80 particles, 5 shapes, 4 seconds)
    - Buddy enters celebration animation
    - Status pill transitions to "You Did It"
    - Speech bubble: "You are amazing!"
    - Gold success card appears with star icon
    - Button changes to "Read Again!"

6. Child taps "Read Again!"
    - Quiz resets to hidden
    - Audio provider resets to idle
    - Full flow repeats from step 2
```

---

## Question 1 — Framework and Why Flutter

**Framework chosen: Flutter**

**Why Flutter specifically for Peblo:**

Flutter was chosen because Peblo builds for children across both Android and iOS. A single Flutter codebase eliminates the need to maintain two separate native codebases, which is critical for a startup team moving fast.

More specifically for this challenge:

Flutter's `CustomPainter` gives direct access to the canvas API. Every animation in this app — confetti particle system, pulsing sound wave rings, animated stars, shake effect — is built from scratch without any animation package. This means zero additional APK weight and full control over every frame. On a 3GB RAM mid-range Android device, this matters.

Riverpod's sealed state classes make state transitions explicit. There is no conditional logic scattered across widgets. Every possible state of the app (loading, playing, quiz visible, correct, wrong) is a distinct Dart type that the compiler enforces.

**Why not React Native:** React Native would require native modules to access Android's canvas API for custom animations. Flutter's CustomPainter handles this natively.

**Why not native Android/Kotlin:** The challenge asked for Flutter specifically. But even without that constraint, Flutter would be the right choice for a cross-platform children's app where visual polish matters.

---

## Question 2 — Audio to Quiz Transition State Management

**The problem:** After audio finishes, the quiz must appear. This sounds simple but has many edge cases — what if the user taps replay while audio is playing? What if the API fails halfway? What if the quiz is already visible when audio completes again?

**The solution: Two sealed state machines connected by a single listener.**

```dart
// AudioState — every possible audio state
sealed class AudioState {
  const AudioState();
}
class AudioIdle    extends AudioState { const AudioIdle(); }
class AudioLoading extends AudioState { const AudioLoading(); }
class AudioPlaying extends AudioState {
  final String currentWord;
  const AudioPlaying({this.currentWord = ''});
}
class AudioDone  extends AudioState { const AudioDone(); }
class AudioError extends AudioState {
  final String message;
  const AudioError(this.message);
}

// QuizState — every possible quiz state
sealed class QuizState {
  const QuizState();
}
class QuizHidden  extends QuizState { const QuizHidden(); }
class QuizVisible extends QuizState { const QuizVisible(); }
class QuizWrong   extends QuizState {
  final String selectedOption;
  const QuizWrong(this.selectedOption);
}
class QuizCorrect extends QuizState { const QuizCorrect(); }
```

The transition between audio done and quiz visible is a single listener in HomeScreen:

```dart
ref.listen(audioProvider, (previous, next) {
  if (next is AudioDone && previous is! AudioDone) {
    ref.read(quizProvider.notifier).showQuiz();
  }
});
```

The guard `previous is! AudioDone` is critical. Without it, any rebuild of HomeScreen while audio is done would trigger `showQuiz()` again, causing the quiz to reset itself. The guard ensures the transition fires exactly once — on the moment audio transitions to done.

When the child taps "Read Again!", both providers reset:

```dart
ref.read(quizProvider.notifier).reset(); // QuizHidden
ref.read(audioProvider.notifier).play(text); // AudioLoading -> AudioPlaying -> AudioDone
```

The quiz re-hides, audio replays, and the listener fires again when audio completes.

---

## Question 3 — Data-Driven Quiz That Handles 3 to 5 Options

**The requirement:** The quiz must handle 3, 4, or 5 options without code changes.

**The model:**

```dart
class QuizQuestion {
  final String question;
  final List<String> options; // any length — 3, 4, or 5
  final String answer;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      answer: json['answer'] as String,
    );
  }

  static const Map<String, dynamic> mockJson = {
    'question': 'What colour was Pip\'s lost gear?',
    'options': ['Red', 'Green', 'Blue', 'Yellow'],
    'answer': 'Blue',
  };
}
```

**The layout — Wrap widget:**

Instead of a fixed grid or ListView, a `Wrap` widget renders options. Each option gets half the screen width. For 4 options this creates a 2x2 grid. For 3 options it creates 2 on top, 1 on bottom. For 5 options it creates 2+2+1. No code changes needed.

```dart
Wrap(
  spacing: AppDimensions.paddingS,
  runSpacing: AppDimensions.paddingS,
  children: question.options.asMap().entries.map((entry) {
    final index = entry.key;
    final option = entry.value;
    return SizedBox(
      width: tileWidth, // (screenWidth - padding - gap) / 2
      child: OptionTile(
        option: option,
        correctAnswer: question.answer,
        quizState: quizState,
        index: index,
        total: question.options.length,
        onTap: () => ref.read(quizProvider.notifier).selectOption(option),
      ),
    );
  }).toList(),
)
```

**To add a new story and quiz:** Change only the JSON. No Flutter code changes. The entire quiz section renders from whatever the JSON contains.

---

## Question 4 — Caching Approach

**What is cached:** ElevenLabs audio file (MP3) to device local storage.

**Why:** ElevenLabs API has rate limits and latency. A child replaying the same story should not wait for a network call every time.

**How it works:**

```dart
class AudioCacheUtils {
  // Cache key derived from story text
  // If story changes, key changes, cache invalidates automatically
  static String _cacheKey(String text) =>
      'story_audio_${text.hashCode}.mp3';

  static Future<bool> cacheExists(String text) async {
    final path = await _cachePath(text);
    return File(path).exists();
  }

  static Future<String> getCachedFilePath(String text) async {
    return _cachePath(text);
  }

  static Future<void> saveToCache(String text, Uint8List bytes) async {
    final path = await _cachePath(text);
    await File(path).writeAsBytes(bytes);
  }

  static Future<String> _cachePath(String text) async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/${_cacheKey(text)}';
  }
}
```

First play: API call → save to cache → play from cache
Subsequent plays: check cache exists → play from cache directly

Cache is stored in app's private documents directory — no storage permission required on Android.

---

## Question 5 — Audio Loading and Failure States

Every possible audio state has a distinct UI response. No state is unhandled.

**AudioIdle:**
- Button label: "Read Me a Story", purple background, enabled
- Buddy: idle floating animation
- Speech bubble: "Ready for an adventure?"
- Story card: shows full story text

**AudioLoading:**
- Button: shows CircularProgressIndicator, disabled
- Buddy: talking/excited animation (buddy gets excited before story starts)
- Speech bubble: "Getting the story ready..."
- Sound wave rings: begin pulsing

**AudioPlaying:**
- Button: disabled, cannot be tapped
- Buddy: talking animation
- Speech bubble: "Listen carefully!"
- Sound wave rings: continuously pulsing
- Status pill: "Story Time"

**AudioDone:**
- Button re-enables as "Read Again!"
- Quiz slides up with animation
- Status pill transitions to "Quiz Time"

**AudioError:**
- Button label: "Tap to Try Again", red background
- Story card: shows wifi-off icon with error message
- Buddy: returns to idle
- Tapping retry clears ElevenLabs cache and reattempts full flow

**ElevenLabs failure handling:**

```dart
try {
  // Attempt ElevenLabs — warm human storyteller voice
  final filePath = await _elevenLabs.fetchAudio(text);
  await _player.setFilePath(filePath);
  await _player.play();
} catch (_) {
  // Silent fallback — child never sees this transition
  // App continues as if nothing went wrong
  await _tts.speak(text);
}
```

The child never sees an error unless both ElevenLabs AND device TTS fail simultaneously — which is extremely unlikely.

---

## Question 6 — Performance on Mid-Range Android

**Test device:** Redmi Note 8 Pro, Android 11 (API 30), MIUI 12, 3GB RAM

This is an actual mid-range Indian Android device — not an emulator or a flagship phone.

**Optimization 1 — RepaintBoundary isolation**

The screen has three independently repainting layers:

```
Layer 1: Star background  — repaints every 3 seconds (sine wave pulse)
Layer 2: Buddy + UI       — repaints on state changes
Layer 3: Confetti overlay — repaints every frame during celebration only
```

Without RepaintBoundary, a confetti frame update would trigger a full screen repaint including the Lottie animation — dropping frames significantly on 3GB RAM. With RepaintBoundary each layer repaints independently.

**Optimization 2 — Fixed star positions**

Star positions are compile-time constants:

```dart
static const List<List<double>> _stars = [
  [0.08, 0.15], [0.22, 0.08], [0.45, 0.20],
  [0.60, 0.05], [0.75, 0.18], [0.88, 0.10],
  // ...15 total
];
```

Using `Random()` inside `paint()` would generate new positions every frame — 60 times per second. Compile-time constants mean zero allocation in the hot path.

**Optimization 3 — Single Lottie file with frame ranges**

The buddy character has three states (idle, talking, celebrating) but loads only one JSON file:

```dart
// Idle: frames 0-94
_controller.repeat(min: 0 / 148, max: 94 / 148);

// Talking: frames 0-61
_controller.repeat(min: 0 / 148, max: 61 / 148);

// Celebrating: frames 31-59
_controller.repeat(min: 31 / 148, max: 59 / 148);
```

Loading three separate Lottie files would triple the memory and startup cost.

**Optimization 4 — Implicit animations preferred**

`AnimatedContainer`, `AnimatedSwitcher`, `AnimatedScale` are used wherever the animation is simple. `AnimationController` is only used for confetti (particle physics), shake (sin wave), and sound wave rings (expanding circles) — cases where frame-level control is genuinely needed.

---

## Question 7 — Word-by-Word Highlight

Word highlight was implemented via `flutter_tts` `setProgressHandler` callback. The Android native `UtteranceProgressListener.onRangeStart()` fires correctly on this device (visible in logcat: `D/TTS: Utterance ID has completed`) but the Flutter platform channel dispatch never reaches Dart.

**Root cause identified:** MIUI's process scheduler deprioritizes the binder thread that carries flutter_tts's MethodChannel callbacks when the UI thread is idle (audio is playing, nothing to render). The native callback fires but the Dart handler never receives it.

**Everything attempted:**

| Attempt | Result |
|---------|--------|
| Handlers registered before config calls | No change |
| setEngine() explicit binding | "not bound to TTS engine" race condition |
| awaitSpeakCompletion(true) | speak() blocks — completion works, word callback still silent |
| awaitSpeakCompletion(false) | Completion unreliable |
| focus: true on speak() | No change to callbacks |
| Disable Impeller renderer | No change |
| TTS_SERVICE manifest query | No change |
| Timer-based simulation | Timing drift — rejected as it looked wrong on screen recording |

**Correct production fix:** A custom `MethodChannel` and `EventChannel` pair with explicit `mainLooper.post()` in the native `UtteranceProgressListener`. This bypasses flutter_tts's broken callback path entirely and posts events directly to Flutter's UI thread. Documented in code comments at `lib/services/tts_service.dart`.

**Current solution:** `awaitSpeakCompletion(true)` makes `speak()` block until TTS finishes. `onComplete` is called manually after `speak()` returns. Quiz appears reliably on all tested devices.

---

## Question 8 — AI Usage, Rejected Suggestions, What Didn't Work

**AI tools used and how:**

Claude (Anthropic) was used for architecture review, Riverpod sealed state design, bug diagnosis, and UI psychology research for children aged 6-10.

ChatGPT was used specifically for the flutter_tts MIUI callback issue — it correctly identified the binder thread deprioritization root cause and suggested the MethodChannel/EventChannel native fix.

Gemini was used for UI design research — specifically how children respond to color, shape, animation speed, and tap target size.

**One suggestion rejected:**

Claude suggested `ClipPath` with custom `CustomClipper` to give quiz option tiles a slightly wobbly, handcrafted edge — making each tile feel like a physical card rather than a digital rectangle. This was rejected because `ClipPath` on `AnimatedContainer` forces a saveLayer call on every frame, which is expensive on mid-range Android. The visual improvement was not worth the frame budget cost. Standard `BorderRadius.circular()` achieves a similar warm, rounded feel at zero extra rendering cost.

**What didn't work:**

ElevenLabs free tier does not support voice library API access. Charlotte (XB0fDUnXU5powFXDhCwa) and Rachel (21m00Tcm4TlvDq8ikWAM) both return 402. The implementation is complete — ElevenLabsService, audio caching, just_audio playback — but requires a paid ElevenLabs account to activate. The app falls back to device TTS gracefully.

flutter_tts word-by-word callbacks do not fire on MIUI Android 11 — documented in detail in Question 7 above.

---

## Project Architecture

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart       # Brand colors from Peblo style guide
│   │   ├── app_dimensions.dart   # Spacing, sizes, animation durations
│   │   ├── app_strings.dart      # All user-facing text — localisation ready
│   │   ├── app_text_styles.dart  # Typography system (Poppins)
│   │   ├── app_constants.dart    # Confetti count, animation constants
│   │   └── api_config.dart       # ElevenLabs key (gitignored)
│   ├── theme/
│   │   └── app_theme.dart        # MaterialTheme + orientation lock
│   └── utils/
│       ├── animation_utils.dart  # Stagger intervals, shake math
│       └── audio_cache_utils.dart # Cache path helpers
│
├── models/
│   ├── audio_state.dart    # Sealed AudioState (Idle/Loading/Playing/Done/Error)
│   ├── quiz_state.dart     # Sealed QuizState (Hidden/Visible/Wrong/Correct)
│   └── quiz_model.dart     # QuizQuestion with fromJson factory
│
├── services/
│   ├── tts_service.dart          # flutter_tts wrapper with init guard
│   └── elevenlabs_service.dart   # API client + path_provider cache
│
├── providers/
│   ├── audio_provider.dart  # AudioNotifier — ElevenLabs + TTS fallback
│   └── quiz_provider.dart   # QuizNotifier — answer checking, state transitions
│
├── widgets/
│   ├── common/
│   │   ├── peblo_button.dart    # Press animation, loading state, error state
│   │   ├── peblo_card.dart      # Reusable card with configurable border/shadow
│   │   └── peblo_app_bar.dart   # Transparent AppBar, two-tone title
│   ├── story/
│   │   ├── buddy_widget.dart    # Lottie + portal glow + speech bubble + sound waves
│   │   └── story_card.dart      # Parchment card + word highlight + error state
│   └── quiz/
│       ├── quiz_section.dart    # Wrap grid + confetti overlay + success card
│       ├── option_tile.dart     # Colored tile + shake + haptic + correct/wrong state
│       └── confetti_painter.dart # 80 particles, 5 shapes, 4 second duration
│
└── screens/
    └── home_screen.dart  # Assembly only — zero business logic
                          # Stack: gradient + stars + scrollable content
```

**Pattern: MVVM**
- Model: QuizQuestion, AudioState, QuizState
- ViewModel: AudioNotifier, QuizNotifier (Riverpod)
- View: All widgets — observe providers, emit events, render state

HomeScreen contains zero business logic. It assembles widgets and passes state down. All decisions happen in providers.

---

## Tech Stack

| Package | Version | Purpose |
|---------|---------|---------|
| flutter_riverpod | 3.x | State management |
| flutter_tts | 4.2.5 | Device TTS narration |
| just_audio | latest | ElevenLabs MP3 playback |
| lottie | latest | Buddy character animation |
| path_provider | latest | Audio file caching |
| http | latest | ElevenLabs API calls |
| google_fonts | latest | Poppins typography |

**Zero UI packages.** All animations — confetti, shake, stars, sound waves — are built with Flutter's CustomPainter and AnimationController.

---

## Quiz Design Philosophy

Option tile colors are intentionally decorative and do not correspond to answer content.

For example: the option "Blue" does not get a blue tile. It gets whichever color its index position assigns (lavender, orange, mint, or pink).

This is deliberate. If colors matched answer content, a child could guess the correct answer by color association without reading or comprehending the story. Making colors decorative forces the child to read each option and think about what they heard.

This reflects Peblo's core educational philosophy: comprehension first, not guessing.

---

## Running the App

```bash
# 1. Clone the repository
git clone https://github.com/originehsan/ai_story_buddy
cd ai_story_buddy

# 2. Install Flutter dependencies
flutter pub get

# 3. ElevenLabs setup (optional — app works without it)
# Copy the template file:
cp lib/core/constants/api_config_template.dart \
   lib/core/constants/api_config.dart
# Open api_config.dart and add your ElevenLabs API key
# Without a key, the app uses device TTS automatically

# 4. Run on connected Android device
flutter run

# 5. Run in release mode for accurate performance testing
flutter run --release
```

**Minimum requirements:**
- Flutter 3.x
- Android SDK 21+ (Android 5.0)
- Android 11 tested specifically on Redmi Note 8 Pro (3GB RAM)

---

## Contact

**Ehsan Ali**
Final Year B.Tech CSE — Ajay Kumar Garg Engineering College, Ghaziabad
GitHub: https://github.com/originehsan
Email: originehsan@gmail.com