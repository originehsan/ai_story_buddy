/// Data model for a quiz question.
/// Designed to be data-driven — rendered directly from JSON
/// without any hardcoded question, options or answer in the UI layer.
class QuizQuestion {
  final String question;
  final List<String> options;
  final String answer;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
  });

  /// Parses quiz question from JSON served by the backend.
  /// Handles any number of options (3, 4, or 5) without code changes.
  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      answer: json['answer'] as String,
    );
  }

  /// The quiz JSON as specified in the assignment.
  /// In production this would be fetched from the Peblo backend.
  static Map<String, dynamic> get mockJson => {
        'question': "What colour was Pip the Robot's lost gear?",
        'options': ['Red', 'Green', 'Blue', 'Yellow'],
        'answer': 'Blue',
      };
}