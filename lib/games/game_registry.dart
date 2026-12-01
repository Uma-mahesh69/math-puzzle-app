import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

class GameSpec {
  const GameSpec({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationLabel,
    required this.icon,
    required this.hintLabel,
    required this.rules,
  });

  final GameId id;
  final String title;
  final String subtitle;
  final String durationLabel;
  final IconData icon;
  final String hintLabel;
  final List<String> rules;
}

class GameRegistry {
  const GameRegistry._();

  static const List<GameSpec> all = [
    GameSpec(
      id: GameId.mathGrid,
      title: 'MathGrid',
      subtitle: 'Intersecting arithmetic equations with verified unique answers.',
      durationLabel: '2–4 min',
      icon: Icons.grid_4x4_rounded,
      hintLabel: 'Reveal Cell',
      rules: [
        'Fill every blank cell with a digit (0–9) so every row and column matches its target.',
        'Standard order of operations applies: × and ÷ before + and −.',
        'Tap Check whenever you are ready—errors are never spoiled mid-entry.',
      ],
    ),
    GameSpec(
      id: GameId.opsSprint,
      title: 'Ops Sprint',
      subtitle: '60s rapid mental math across calculations, missing ops & comparisons.',
      durationLabel: '60 sec',
      icon: Icons.bolt_rounded,
      hintLabel: '+10s Boost',
      rules: [
        'Answer as many rapid mental-math prompts as you can before the clock hits zero.',
        'Build consecutive correct streaks to climb your score multiplier (up to 4×).',
        'Includes quick evaluate, missing operand, missing operator, and comparison cards.',
      ],
    ),
    GameSpec(
      id: GameId.sequenceLab,
      title: 'Sequence Lab',
      subtitle: 'Crack 5 number-pattern rules and see the exact mathematical insight.',
      durationLabel: '60–90 sec',
      icon: Icons.auto_graph_rounded,
      hintLabel: 'Rule Clue',
      rules: [
        'Inspect each sequence and deduce the underlying mathematical rule.',
        'Tap the missing number from 4 carefully chosen options.',
        'After every answer, MindForge reveals the exact rule so you learn the pattern.',
      ],
    ),
    GameSpec(
      id: GameId.echoGrid,
      title: 'Echo Grid',
      subtitle: 'Memorize patterns and ascending number nodes across 5 escalating rounds.',
      durationLabel: '45–90 sec',
      icon: Icons.memory_rounded,
      hintLabel: 'Quick Peek',
      rules: [
        'Study the lit tiles or numbered nodes (1 → N) before the study bar runs out.',
        'In Order Recall rounds, tap nodes back in exact ascending order (1, 2, 3...).',
        'You start each 5-round run with 3 shields—lose a shield only if you miss a tile.',
      ],
    ),
  ];

  static GameSpec byId(GameId id) =>
      all.firstWhere((element) => element.id == id);
}
