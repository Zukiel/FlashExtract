class QuestionAnswer {
  final String id;
  final String question;
  final String answer;
  final String? sourceFileName;

  QuestionAnswer({
    required this.id,
    required this.question,
    required this.answer,
    this.sourceFileName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      if (sourceFileName != null) 'sourceFileName': sourceFileName,
    };
  }

  factory QuestionAnswer.fromMap(Map<String, dynamic> map) {
    return QuestionAnswer(
      id: map['id'] ?? '',
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
      sourceFileName: map['sourceFileName'],
    );
  }
}
