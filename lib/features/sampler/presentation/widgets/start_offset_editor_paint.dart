part of 'start_offset_editor.dart';

/// Ce que le repère de temps montre : où (0→1), quand, et de quelle couleur.
class _TimeTagData {
  final double fraction;
  final Duration time;
  final Color color;

  const _TimeTagData(this.fraction, this.time, this.color);
}

/// Pastille de temps au-dessus de la waveform (même pattern que les pastilles
/// bordées du thème : fond `surfaceContainer`, hairline, `AppRadius.sm`).
class _TimeTag extends StatelessWidget {
  final String text;
  final Color color;

  const _TimeTag({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadius.radiusSm,
        border: Border.fromBorderSide(AppElevation.border(scheme)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          text,
          style: AppFonts.monoStyle(
            Theme.of(context).textTheme.labelSmall!.copyWith(color: color),
          ),
        ),
      ),
    );
  }
}

class _NudgeButton extends StatelessWidget {
  final TransportGlyph glyph;
  final VoidCallback? onPressed;
  final String tooltip;

  const _NudgeButton({
    required this.glyph,
    required this.onPressed,
    required this.tooltip,
  });

  /// Même glyphe de transport plein que ▶/⏸, mais sans fond : ▶/⏸ reste le
  /// bouton principal de la barre, les ±0,1 s sont des réglages secondaires.
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: TransportIcon(glyph),
      tooltip: tooltip,
    );
  }
}

/// Waveform de l'éditeur : enveloppe continue remplie (miroir autour de l'axe),
/// grisée avant le point d'entrée, colorée après ; trait vertical de poignée au
/// point d'entrée ; tête de lecture toujours affichée. Rendu par
/// enveloppe (plus précis que l'ancien « bâton »), rééchantillonné par pic pour
/// préserver les crêtes.
class _OffsetWaveformPainter extends CustomPainter {
  final List<double> bars;

  /// Échelle de l'enveloppe (gain montré, en dB), écoutée comme `reveal` et
  /// `pulse`.
  final ValueListenable<double> gainDb;
  final double offsetFraction;
  final double playheadFraction;
  final Color skippedColor;
  final Color keptColor;
  final Color handleColor;
  final Color playheadColor;
  final bool handleHovered;
  final double handleHitHalfWidth;

  /// Trait fantôme sous le pointeur (là où un clic poserait la tête ou le point
  /// d'entrée), ou `null`.
  final double? ghostFraction;
  final Color ghostColor;

  /// Enveloppe d'où part la transformation (vide = depuis l'axe médian), et
  /// apparition des repères / de la couleur (0 = son en chargement → 1).
  final List<double> fromBars;
  final double settled;

  /// Transformation `fromBars` → `bars` (0 → 1) et pulsation de la ligne
  /// médiane tant que l'enveloppe est attendue. Écoutées directement :
  /// l'animation ne reconstruit pas le widget.
  final Animation<double> reveal;
  final Animation<double> pulse;

  _OffsetWaveformPainter({
    required this.bars,
    required this.fromBars,
    required this.settled,
    required this.gainDb,
    required this.offsetFraction,
    required this.playheadFraction,
    required this.skippedColor,
    required this.keptColor,
    required this.handleColor,
    required this.playheadColor,
    this.handleHovered = false,
    this.handleHitHalfWidth = _kHandleHitHalfWidthDesktop,
    this.ghostFraction,
    required this.ghostColor,
    required this.reveal,
    required this.pulse,
  }) : super(repaint: Listenable.merge([reveal, pulse, gainDb]));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final track = size.width - 2 * _kTrackInset;
    if (track <= 0) return;
    // `CustomPaint` ne rogne pas : seul le halo de survol (fond, large) peut
    // approcher le bord, on le coupe plutôt que de le laisser déborder.
    canvas.clipRect(Offset.zero & size);
    final centerY = size.height / 2;
    // Piste (waveform) en coordonnées locales, décalée de la marge.
    final trackOffsetX = track * offsetFraction;
    final offsetX = _kTrackInset + trackOffsetX;
    final trackSize = Size(track, size.height);
    canvas.save();
    canvas.translate(_kTrackInset, 0);

    // Avant que le son soit chargé, la partie « gardée » est grise ; elle
    // prend sa couleur en même temps que la poignée apparaît.
    final kept = Color.lerp(skippedColor, keptColor, settled) ?? keptColor;
    final progress = reveal.value;
    // Une enveloppe qui se résorbe vers rien (son sans waveform) reste dessinée
    // le temps de la transformation, puis laisse place à la ligne médiane.
    final fading = fromBars.isNotEmpty && progress < 1;
    if (bars.isNotEmpty || fading) {
      final count = WaveformEnvelope.pointCountFor(track);
      if (count > 0) {
        // L'enveloppe stockée est normalisée au pic : on la met à l'échelle du
        // gain pour montrer le niveau restitué. Un relèvement ne dépasse pas la
        // pleine hauteur de la piste : au-delà de 0 dB la waveform reste pleine.
        final scale = dbToGain(gainDb.value).clamp(0.0, 1.0).toDouble();
        final to = bars.isEmpty ? null : WaveformEnvelope.resample(bars, count);
        final from = fromBars.isEmpty
            ? null
            : WaveformEnvelope.resample(fromBars, count);
        // Transformation en balayage gauche → droite : chaque point démarre un
        // peu après son voisin de gauche (à 1, tout est à son niveau final ; à
        // 0, c'est l'enveloppe précédente, ou le plancher d'une fine bande
        // médiane s'il n'y en a pas).
        final amps = [
          for (var i = 0; i < count; i++)
            (from?[i] ?? 0.0) +
                ((to?[i] ?? 0.0) - (from?[i] ?? 0.0)) *
                    Curves.easeOutCubic.transform(
                      (progress * _kRevealSweep -
                              i / count * (_kRevealSweep - 1))
                          .clamp(0.0, 1.0),
                    ),
        ].map((amp) => amp * scale).toList();
        final path = WaveformEnvelope.buildPath(amps, trackSize);
        // Même enveloppe remplie deux fois, découpée au point d'entrée : grisée
        // avant (sautée à la lecture), colorée après.
        canvas.save();
        canvas.clipRect(Rect.fromLTRB(0, 0, trackOffsetX, size.height));
        canvas.drawPath(path, Paint()..color = skippedColor);
        canvas.restore();

        canvas.save();
        canvas.clipRect(Rect.fromLTRB(trackOffsetX, 0, track, size.height));
        canvas.drawPath(path, Paint()..color = kept);
        canvas.restore();
      }
    } else {
      // Pas de waveform : ligne médiane, grisée avant le point d'entrée.
      // `pulse` vaut 0 hors attente : la ligne garde alors son opacité pleine.
      final dim = 1 - 0.5 * pulse.value;
      final baseline = Paint()..strokeWidth = 2;
      baseline.color = skippedColor.withValues(alpha: skippedColor.a * dim);
      canvas.drawLine(
        Offset(0, centerY),
        Offset(trackOffsetX, centerY),
        baseline,
      );
      baseline.color = kept.withValues(alpha: kept.a * dim);
      canvas.drawLine(
        Offset(trackOffsetX, centerY),
        Offset(track, centerY),
        baseline,
      );
    }
    canvas.restore();

    // Repères (fantôme, poignée, tête) : absents tant que le son charge, puis
    // fondus avec `settled`.
    if (settled <= 0) return;
    if (settled < 1) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..color = Color.fromRGBO(0, 0, 0, settled),
      );
    }

    // Trait fantôme sous le pointeur, sous la poignée et la tête.
    final ghost = ghostFraction;
    if (ghost != null) {
      final ghostX = _kTrackInset + track * ghost;
      canvas.drawLine(
        Offset(ghostX, 0),
        Offset(ghostX, size.height),
        Paint()
          ..color = ghostColor.withValues(alpha: 0.55)
          ..strokeWidth = 1,
      );
    }

    // Poignée du point d'entrée : trait vertical + pastille en tête.
    final handlePaint = Paint()
      ..color = handleColor
      ..strokeWidth = handleHovered ? 2.5 : 2;
    canvas.drawLine(
      Offset(offsetX, 0),
      Offset(offsetX, size.height),
      handlePaint,
    );
    final knobRadius = handleHovered ? 5.5 : 4.0;
    canvas.drawCircle(Offset(offsetX, 6), knobRadius, handlePaint);
    if (handleHovered) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(offsetX, size.height / 2),
            width: handleHitHalfWidth * 2,
            height: size.height,
          ),
          const Radius.circular(4),
        ),
        Paint()..color = handleColor.withValues(alpha: 0.12),
      );
    }

    // Tête de lecture, par-dessus la poignée : toujours visible, même
    // superposée au point d'entrée grâce à son repère triangulaire en bas
    // (la pastille de la poignée est en haut).
    final phX = _kTrackInset + track * playheadFraction;
    final playheadPaint = Paint()..color = playheadColor;
    canvas.drawLine(
      Offset(phX, 0),
      Offset(phX, size.height),
      playheadPaint..strokeWidth = 1.5,
    );
    canvas.drawPath(
      Path()
        ..moveTo(phX - 5, size.height)
        ..lineTo(phX + 5, size.height)
        ..lineTo(phX, size.height - 8)
        ..close(),
      playheadPaint,
    );
    if (settled < 1) canvas.restore();
  }

  @override
  bool shouldRepaint(_OffsetWaveformPainter old) =>
      old.offsetFraction != offsetFraction ||
      old.playheadFraction != playheadFraction ||
      old.bars != bars ||
      old.fromBars != fromBars ||
      old.settled != settled ||
      old.gainDb != gainDb ||
      old.keptColor != keptColor ||
      old.handleHovered != handleHovered ||
      old.ghostFraction != ghostFraction ||
      old.ghostColor != ghostColor ||
      old.reveal != reveal ||
      old.pulse != pulse;
}
