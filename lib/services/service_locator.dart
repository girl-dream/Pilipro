import 'package:PiliPro/services/audio_handler.dart';
import 'package:PiliPro/services/audio_session.dart';
import 'package:PiliPro/services/playback_focus.dart';

VideoPlayerServiceHandler? videoPlayerServiceHandler;
AudioSessionHandler? audioSessionHandler;

Future<void> setupServiceLocator() async {
  final audio = await initAudioService();
  videoPlayerServiceHandler = audio;
  audioSessionHandler = AudioSessionHandler();
  PlaybackFocus.init();
}
