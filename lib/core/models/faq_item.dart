class FaqItem {
  const FaqItem({required this.question, required this.answer});

  factory FaqItem.fromJson(Map<String, dynamic> json) => FaqItem(
    question: '${json['question'] ?? ''}',
    answer: '${json['answer'] ?? ''}',
  );

  final String question, answer;
}
