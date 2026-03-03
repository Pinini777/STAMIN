import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

/// Servicio ultraligero de sonido retro (Sintetizador PCM 8-bit).
/// Genera formas de onda al vuelo simulando el chip de audio de una NES/GameBoy.
class RetroSoundService {
  static final RetroSoundService _instance = RetroSoundService._internal();
  factory RetroSoundService() => _instance;
  RetroSoundService._internal() {
    _player.setReleaseMode(ReleaseMode.stop);
  }

  final AudioPlayer _player = AudioPlayer();

  bool isSoundEnabled = true;

  /// 🔊 Cambio de selección (Menú / Tabs) - Estilo "COIN"
  /// Dos tonos rápidos ascendentes (B5 -> E6)
  Future<void> playMenuSelect() async {
    if (!isSoundEnabled) return;
    try {
      final wav = _synthesizeRetro(
        durationSeconds: 0.12,
        frequencyFunc: (t) => t < 0.5 ? 987.77 : 1318.51,
        waveType: 0, // Cuadrada (Pulse)
        volDecay: 1.0,
        volumeOpt: 0.15,
      );
      await _player.play(BytesSource(wav));
    } catch (e) {
      // Ignorar errores de audio
    }
  }

  /// 🔊 Botón regular - Estilo "CURSOR BLIP"
  /// Tono muy corto, seco, bajando levemente el pitch
  Future<void> playButtonPress() async {
    if (!isSoundEnabled) return;
    try {
      final wav = _synthesizeRetro(
        durationSeconds: 0.06,
        frequencyFunc: (t) => 600.0 - (200.0 * t),
        waveType: 0, // Cuadrada
        volDecay: 1.5, // Decae muy rápido
        volumeOpt: 0.12,
      );
      await _player.play(BytesSource(wav));
    } catch (e) {}
  }

  /// 🔊 Acción positiva (Iniciar / Reanudar) - Estilo "1-UP / JUMP"
  /// Pitido que sube rápidamente de tono (Slide up)
  Future<void> playActionStart() async {
    if (!isSoundEnabled) return;
    try {
      final wav = _synthesizeRetro(
        durationSeconds: 0.28,
        frequencyFunc:
            (t) => 400.0 + (600.0 * t * t), // Curva exponencial hacia arriba
        waveType: 0,
        volDecay: 0.8,
        volumeOpt: 0.15,
      );
      await _player.play(BytesSource(wav));
    } catch (e) {}
  }

  /// 🔊 Acción negativa (Pausar) - Estilo "BUMP / CANCEL"
  /// Pitido rasposo descendente
  Future<void> playActionStop() async {
    if (!isSoundEnabled) return;
    try {
      final wav = _synthesizeRetro(
        durationSeconds: 0.25,
        frequencyFunc: (t) => 800.0 - (500.0 * t),
        waveType: 3, // Sawtooth (diente de sierra, más rasposo)
        volDecay: 1.0,
        volumeOpt: 0.12,
      );
      await _player.play(BytesSource(wav));
    } catch (e) {}
  }

  /// 🔊 Finalizar (Completado) - Estilo "LEVEL CLEAR"
  /// Tres notas rápidas ascendentes (Arpegio C5 -> E5 -> G5)
  Future<void> playSuccess() async {
    if (!isSoundEnabled) return;
    try {
      final wav = _synthesizeRetro(
        durationSeconds: 0.35,
        frequencyFunc: (t) {
          if (t < 0.33) return 523.25; // C5
          if (t < 0.66) return 659.25; // E5
          return 783.99; // G5
        },
        waveType: 0,
        volDecay: 0.1, // Mantiene el volumen alto casi hasta el final
        volumeOpt: 0.15,
      );
      await _player.play(BytesSource(wav));
    } catch (e) {}
  }

  /// Motor generador de sonido chiptune (8-bit)
  Uint8List _synthesizeRetro({
    required double durationSeconds,
    required double Function(double t) frequencyFunc,
    required int waveType, // 0: Square, 1: Noise, 2: Triangle, 3: Sawtooth
    required double volDecay,
    required double volumeOpt,
  }) {
    const int sampleRate = 22050; // Calidad retro intencional
    final int numSamples = (sampleRate * durationSeconds).toInt();
    final int dataSize = numSamples * 1; // 8-bit = 1 byte per sample
    final int fileSize = 36 + dataSize;

    final Uint8List wav = Uint8List(fileSize + 8);
    final ByteData data = ByteData.view(wav.buffer);

    // --- Cabeceras archivo WAV (RIFF chunk) ---
    wav.setAll(0, [82, 73, 70, 70]); // 'RIFF'
    data.setUint32(4, fileSize, Endian.little);
    wav.setAll(8, [87, 65, 86, 69]); // 'WAVE'

    // 'fmt ' sub-chunk
    wav.setAll(12, [102, 109, 116, 32]);
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little); // Format: 1 (PCM)
    data.setUint16(22, 1, Endian.little); // Channels: 1 (Mono)
    data.setUint32(24, sampleRate, Endian.little); // SampleRate
    data.setUint32(28, sampleRate, Endian.little); // ByteRate
    data.setUint16(32, 1, Endian.little); // BlockAlign
    data.setUint16(34, 8, Endian.little); // BitsPerSample: 8

    // 'data' sub-chunk
    wav.setAll(36, [100, 97, 116, 97]);
    data.setUint32(40, dataSize, Endian.little);

    // --- Sintetizador ---
    double phase = 0.0;
    final rand = math.Random();

    for (int i = 0; i < numSamples; i++) {
      final double t = i / numSamples;
      final double currentFreq = frequencyFunc(t);

      phase += currentFreq / sampleRate;
      phase -= phase.floorToDouble();

      double waveVal = 0.0;
      switch (waveType) {
        case 0: // Square Wave (Pulso 50%)
          waveVal = phase < 0.5 ? 1.0 : -1.0;
          break;
        case 1: // White Noise (Explosiones/Percusión)
          waveVal = rand.nextDouble() * 2.0 - 1.0;
          break;
        case 2: // Triangle Wave (Bajos)
          waveVal = 4.0 * (phase < 0.5 ? phase : 1.0 - phase) - 1.0;
          break;
        case 3: // Sawtooth Wave (Sintetizadores ásperos)
          waveVal = 2.0 * phase - 1.0;
          break;
      }

      // Envolvente de amplitud (Fade Out)
      double envelope = 1.0 - (volDecay * t);
      if (envelope < 0.0) envelope = 0.0;

      // Ajuste de volumen maestro (127 es el max rango para PCM 8-bit)
      final int amplitude = (127 * envelope * volumeOpt).round();
      final int val = 128 + (waveVal * amplitude).round();

      wav[44 + i] = val.clamp(0, 255);
    }

    return wav;
  }
}
