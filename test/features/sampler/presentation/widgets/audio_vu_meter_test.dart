import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/audio_vu_meter.dart';

void main() {
  Float32List wave(List<double> samples) => Float32List.fromList(samples);

  group('outputPeak', () {
    test('canaux sommés, pas moyennés : même échelle qu\'en SoLoud 4', () {
      final channel = wave([0, 0.25, -0.375, 0.125]);
      expect(outputPeak([channel]), 0.375);
      expect(outputPeak([channel, channel]), 0.75);
    });

    test('borné à 1', () {
      final channel = wave([0.9, -0.9]);
      expect(outputPeak([channel, channel]), 1);
    });

    test('paquet vide ou non fini : niveau nul', () {
      expect(outputPeak([]), 0);
      expect(outputPeak([wave([])]), 0);
      expect(
        outputPeak([
          wave([double.infinity]),
        ]),
        0,
      );
    });
  });
}
