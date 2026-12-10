import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

class SoundService {
  bool soundEnabled;
  bool musicEnabled;
  bool vibrationEnabled;

  AudioPlayer? _player;
  AudioPlayer? _musicPlayer;

  Uint8List? _tapWav;
  Uint8List? _moveWav;
  Uint8List? _victoryWav;
  Uint8List? _lossWav;
  Uint8List? _drawWav;
  Uint8List? _gameMusicWav;
  bool _isGameMusicPlaying = false;

  SoundService({
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.vibrationEnabled = true,
  }) {
    _initAudio();
  }

  void _initAudio() {
    try {
      _player = AudioPlayer();
      _tapWav = _generateTapWav();
      _moveWav = _generateMoveWav();
      _victoryWav = _generateVictoryWav();
      _lossWav = _generateLossWav();
      _drawWav = _generateDrawWav();
    } catch (_) {
      // Gracefully handles environment without audio engine
    }
  }

  Future<void> _playSound(Uint8List? wavBytes) async {
    if (!soundEnabled || wavBytes == null) return;
    try {
      _player ??= AudioPlayer();
      await _player?.stop();
      await _player?.play(BytesSource(wavBytes));
    } catch (_) {
      // Audio playback fails gracefully if device audio is disabled or unavailable
    }
  }

  Future<void> playTapSound() async {
    await _playSound(_tapWav);
  }

  Future<void> playMoveSound() async {
    await _playSound(_moveWav);
  }

  Future<void> playVictorySound() async {
    await _playSound(_victoryWav);
  }

  Future<void> playLossSound() async {
    await _playSound(_lossWav);
  }

  Future<void> playDrawSound() async {
    await _playSound(_drawWav);
  }

  Future<void> startGameMusic() async {
    if (!musicEnabled || _isGameMusicPlaying) return;
    try {
      _gameMusicWav ??= _generateGameMusicWav();
      _musicPlayer ??= AudioPlayer();
      await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer!.setVolume(0.12);
      await _musicPlayer!.play(BytesSource(_gameMusicWav!));
      _isGameMusicPlaying = true;
    } catch (_) {
      _isGameMusicPlaying = false;
    }
  }

  Future<void> stopGameMusic() async {
    _isGameMusicPlaying = false;
    try {
      await _musicPlayer?.stop();
    } catch (_) {
      // Audio playback may be unavailable on some devices.
    }
  }

  Future<void> vibrateMove() async {
    if (!vibrationEnabled) return;
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: 30);
      } else {
        await HapticFeedback.lightImpact();
      }
    } catch (_) {
      try {
        await HapticFeedback.lightImpact();
      } catch (_) {}
    }
  }

  Future<void> vibrateWin() async {
    if (!vibrationEnabled) return;
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(pattern: [0, 100, 50, 150]);
      } else {
        await HapticFeedback.heavyImpact();
      }
    } catch (_) {
      try {
        await HapticFeedback.heavyImpact();
      } catch (_) {}
    }
  }

  void dispose() {
    stopGameMusic();
    _player?.dispose();
    _musicPlayer?.dispose();
  }

  // --- Synthetic Wave Generators ---

  static Uint8List _generateWav(
    List<double> samples, {
    int sampleRate = 22050,
  }) {
    final numSamples = samples.length;
    final dataSize = numSamples * 2;
    final fileSize = 36 + dataSize;
    final buffer = ByteData(44 + dataSize);

    // RIFF header
    buffer.setUint8(0, 0x52); // R
    buffer.setUint8(1, 0x49); // I
    buffer.setUint8(2, 0x46); // F
    buffer.setUint8(3, 0x46); // F
    buffer.setUint32(4, fileSize, Endian.little);
    buffer.setUint8(8, 0x57); // W
    buffer.setUint8(9, 0x41); // A
    buffer.setUint8(10, 0x56); // V
    buffer.setUint8(11, 0x45); // E

    // fmt subchunk
    buffer.setUint8(12, 0x66); // f
    buffer.setUint8(13, 0x6D); // m
    buffer.setUint8(14, 0x74); // t
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little); // PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little); // ByteRate
    buffer.setUint16(32, 2, Endian.little); // BlockAlign
    buffer.setUint16(34, 16, Endian.little); // BitsPerSample

    // data subchunk
    buffer.setUint8(36, 0x64); // d
    buffer.setUint8(37, 0x61); // a
    buffer.setUint8(38, 0x74); // t
    buffer.setUint8(39, 0x61); // a
    buffer.setUint8(40, dataSize & 0xFF);
    buffer.setUint8(41, (dataSize >> 8) & 0xFF);
    buffer.setUint8(42, (dataSize >> 16) & 0xFF);
    buffer.setUint8(43, (dataSize >> 24) & 0xFF);

    for (int i = 0; i < numSamples; i++) {
      final s = (samples[i].clamp(-1.0, 1.0) * 32767).toInt();
      buffer.setInt16(44 + i * 2, s, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  static Uint8List _generateTapWav() {
    const sampleRate = 22050;
    const duration = 0.05;
    final totalSamples = (sampleRate * duration).toInt();
    final samples = List<double>.filled(totalSamples, 0.0);
    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      final envelope = exp(-t * 50);
      samples[i] = sin(2 * pi * 800 * t) * envelope * 0.5;
    }
    return _generateWav(samples, sampleRate: sampleRate);
  }

  static Uint8List _generateMoveWav() {
    const sampleRate = 22050;
    const duration = 0.08;
    final totalSamples = (sampleRate * duration).toInt();
    final samples = List<double>.filled(totalSamples, 0.0);
    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      final freq = 523.25 - (t / duration) * (523.25 - 392.0);
      final envelope = exp(-t * 30);
      samples[i] = sin(2 * pi * freq * t) * envelope * 0.6;
    }
    return _generateWav(samples, sampleRate: sampleRate);
  }

  static Uint8List _generateVictoryWav() {
    const sampleRate = 22050;
    const duration = 0.45;
    final totalSamples = (sampleRate * duration).toInt();
    final samples = List<double>.filled(totalSamples, 0.0);
    final notes = [
      (freq: 523.25, start: 0.00, dur: 0.10),
      (freq: 659.25, start: 0.10, dur: 0.10),
      (freq: 783.99, start: 0.20, dur: 0.10),
      (freq: 1046.50, start: 0.30, dur: 0.15),
    ];

    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      double sampleVal = 0.0;
      for (final note in notes) {
        if (t >= note.start && t < note.start + note.dur) {
          final noteT = t - note.start;
          final env = exp(-noteT * 10);
          sampleVal += sin(2 * pi * note.freq * noteT) * env * 0.5;
        }
      }
      samples[i] = sampleVal;
    }
    return _generateWav(samples, sampleRate: sampleRate);
  }

  static Uint8List _generateLossWav() {
    const sampleRate = 22050;
    const duration = 0.55;
    final totalSamples = (sampleRate * duration).toInt();
    final samples = List<double>.filled(totalSamples, 0.0);
    final notes = [
      (freq: 392.00, start: 0.00, dur: 0.20),
      (freq: 311.13, start: 0.18, dur: 0.20),
      (freq: 233.08, start: 0.36, dur: 0.19),
    ];

    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      double sampleVal = 0.0;
      for (final note in notes) {
        if (t >= note.start && t < note.start + note.dur) {
          final noteT = t - note.start;
          final envelope = exp(-noteT * 8);
          sampleVal += sin(2 * pi * note.freq * noteT) * envelope * 0.45;
        }
      }
      samples[i] = sampleVal;
    }
    return _generateWav(samples, sampleRate: sampleRate);
  }

  static Uint8List _generateGameMusicWav() {
    const sampleRate = 22050;
    const duration = 8.0;
    const beatDuration = 0.5;
    const notes = [
      523.25,
      659.25,
      783.99,
      659.25,
      587.33,
      698.46,
      880.0,
      698.46,
    ];
    final totalSamples = (sampleRate * duration).toInt();
    final samples = List<double>.filled(totalSamples, 0.0);

    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      final beat = (t / beatDuration).floor();
      final noteT = t - beat * beatDuration;
      final note = notes[beat % notes.length];
      final melodyEnvelope = exp(-noteT * 5);
      final melody = sin(2 * pi * note * noteT) * melodyEnvelope * 0.2;
      final pad =
          sin(2 * pi * 261.63 * t) * 0.035 +
          sin(2 * pi * 329.63 * t) * 0.025 +
          sin(2 * pi * 392.0 * t) * 0.02;
      samples[i] = melody + pad;
    }
    return _generateWav(samples, sampleRate: sampleRate);
  }

  static Uint8List _generateDrawWav() {
    const sampleRate = 22050;
    const duration = 0.30;
    final totalSamples = (sampleRate * duration).toInt();
    final samples = List<double>.filled(totalSamples, 0.0);
    final notes = [
      (freq: 329.63, start: 0.00, dur: 0.15),
      (freq: 261.63, start: 0.15, dur: 0.15),
    ];

    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      double sampleVal = 0.0;
      for (final note in notes) {
        if (t >= note.start && t < note.start + note.dur) {
          final noteT = t - note.start;
          final env = exp(-noteT * 12);
          sampleVal += sin(2 * pi * note.freq * noteT) * env * 0.5;
        }
      }
      samples[i] = sampleVal;
    }
    return _generateWav(samples, sampleRate: sampleRate);
  }
}
