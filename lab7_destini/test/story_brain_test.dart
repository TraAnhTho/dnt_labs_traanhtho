import 'package:flutter_test/flutter_test.dart';
import 'package:lab7_destini/story_brain.dart';

void main() {
  test('All routes reach an ending and restart returns to the station', () {
    final routes = {
      [0, 1]: 'Lời nhắn ở quầy trực',
      [0, 0, 0]: 'Chiếc hộp về đúng người',
      [0, 0, 1]: 'Chìa khóa tủ đồ thất lạc',
      [1, 0]: 'Chiếc hộp về đúng người',
      [1, 1]: 'Chìa khóa tủ đồ thất lạc',
    };
    final story = StoryBrain();

    for (final route in routes.entries) {
      expect(story.current.title, 'Chiếc hộp trên ghế gỗ');
      for (final choice in route.key) {
        story.choose(story.current.choices[choice]);
      }
      expect(story.current.title, route.value);
      expect(story.current.isEnding, isTrue);
      story.restart();
    }

    expect(story.current.choices, hasLength(2));
  });
}
