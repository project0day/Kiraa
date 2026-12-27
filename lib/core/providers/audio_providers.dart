import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/audio_service.dart';

export '../services/audio_service.dart' show Reciter, AudioState, AudioStatus, AudioErrorKind;

/// The single app-wide audio controller (owns one just_audio player).
final audioProvider = NotifierProvider<AudioController, AudioState>(AudioController.new);
