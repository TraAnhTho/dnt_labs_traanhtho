import 'story.dart';

class StoryBrain {
  static const _stories = {
    Scene.station: Story(
      title: 'Chiếc hộp trên ghế gỗ',
      text:
          'Chuyến tàu cuối sắp rời ga. Trên ghế gỗ, bạn thấy một chiếc hộp có buộc thẻ tên. Bên kia sân ga, nhân viên đang dọn quầy trực.',
      choices: [
        StoryChoice('Mang hộp đến quầy trực', Scene.desk),
        StoryChoice('Xem kỹ tấm thẻ', Scene.platform),
      ],
    ),
    Scene.desk: Story(
      title: 'Quầy trực sắp đóng',
      text:
          'Nhân viên xem tấm thẻ và nhớ có người hỏi về chiếc hộp. Người đó có lẽ còn ở sân ga số 2. Bạn vẫn còn ít phút trước giờ tàu chạy.',
      choices: [
        StoryChoice('Mang hộp ra sân ga số 2', Scene.platform),
        StoryChoice('Nhờ nhân viên giữ hộp', Scene.keptAtDesk),
      ],
    ),
    Scene.platform: Story(
      title: 'Người chờ dưới đèn ga',
      text:
          'Mặt sau tấm thẻ ghi “Sân ga số 2”. Ở đó, một người đang tìm chiếc hộp có hình chim én khắc dưới nắp. Bạn nhìn xuống và thấy đúng dấu khắc ấy.',
      choices: [
        StoryChoice('Đối chiếu tên rồi trao hộp', Scene.reunited),
        StoryChoice('Gửi hộp vào tủ đồ thất lạc', Scene.lostAndFound),
      ],
    ),
    Scene.keptAtDesk: Story(
      title: 'Lời nhắn ở quầy trực',
      text:
          'Nhân viên cất hộp và gọi số điện thoại ghi trên thẻ. Khi tàu rời ga, bạn nhìn qua cửa sổ và thấy chủ nhân chiếc hộp vừa đến quầy.',
    ),
    Scene.reunited: Story(
      title: 'Chiếc hộp về đúng người',
      text:
          'Tên trên thẻ trùng khớp. Người ấy mở hộp, mỉm cười khi thấy chiếc đồng hồ của cha vẫn nằm bên trong. Bạn kịp lên tàu trước khi cửa đóng.',
    ),
    Scene.lostAndFound: Story(
      title: 'Chìa khóa tủ đồ thất lạc',
      text:
          'Bạn gửi hộp vào tủ đồ thất lạc và đưa người đang tìm hộp phiếu nhận. Họ có thể quay lại cùng giấy tờ vào sáng mai, còn bạn lên chuyến tàu cuối.',
    ),
  };

  Scene _scene = Scene.station;

  Story get current => _stories[_scene]!;

  void choose(StoryChoice choice) {
    if (current.choices.contains(choice)) {
      _scene = choice.destination;
    }
  }

  void restart() => _scene = Scene.station;
}
