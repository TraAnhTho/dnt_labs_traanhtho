enum Scene { station, desk, platform, keptAtDesk, reunited, lostAndFound }

class StoryChoice {
  const StoryChoice(this.label, this.destination);

  final String label;
  final Scene destination;
}

class Story {
  const Story({
    required this.title,
    required this.text,
    this.choices = const [],
  });

  final String title;
  final String text;
  final List<StoryChoice> choices;

  bool get isEnding => choices.isEmpty;
}
