import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../theme/app_theme.dart';

class PuzzleGrid extends StatelessWidget {
  const PuzzleGrid({
    super.key,
    required this.puzzle,
    required this.playerGrid,
    required this.selectedCell,
    required this.hintedCells,
    required this.errorCells,
    required this.readOnly,
    required this.onCellTap,
  });

  final MathGridPuzzle puzzle;
  final List<List<int?>> playerGrid;
  final (int, int)? selectedCell;
  final Set<(int, int)> hintedCells;
  final Set<(int, int)> errorCells;
  final bool readOnly;
  final void Function(int row, int col) onCellTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final n = puzzle.size;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 340.0;
        // Total columns: n number cells + 1 target box + n operators (n-1 ops + '=').
        // Give operators ~0.46x of a number cell width so number cells stay >= 38-56dp.
        final unitCount = (n + 1) + n * 0.46;
        final rawTile = ((maxWidth - 8) / unitCount).floorToDouble();
        final tileSize = rawTile.clamp(36.0, 58.0);
        final opSize = (tileSize * 0.44).clamp(16.0, 26.0);
        final gap = tileSize >= 46 ? 3.0 : 2.0;

        return Center(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var r = 0; r < n; r++) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var c = 0; c < n; c++) ...[
                        _buildNumberCell(context, colors, r, c, tileSize),
                        if (c < n - 1) ...[
                          SizedBox(width: gap),
                          _buildOperatorBadge(
                            colors,
                            puzzle.rowOps[r][c].symbol,
                            opSize,
                          ),
                          SizedBox(width: gap),
                        ],
                      ],
                      SizedBox(width: gap),
                      _buildOperatorBadge(colors, '=', opSize, isEquals: true),
                      SizedBox(width: gap),
                      _buildTargetCell(
                        colors,
                        puzzle.rowTargets[r],
                        tileSize,
                        highlighted: !readOnly && selectedCell?.$1 == r,
                      ),
                    ],
                  ),
                  if (r < n - 1) ...[
                    SizedBox(height: gap),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var c = 0; c < n; c++) ...[
                          SizedBox(
                            width: tileSize,
                            height: opSize,
                            child: Center(
                              child: _buildOperatorBadge(
                                colors,
                                puzzle.colOps[c][r].symbol,
                                opSize,
                              ),
                            ),
                          ),
                          if (c < n - 1) SizedBox(width: gap * 2 + opSize),
                        ],
                        SizedBox(width: gap * 2 + opSize + tileSize),
                      ],
                    ),
                    SizedBox(height: gap),
                  ],
                ],
                SizedBox(height: gap),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var c = 0; c < n; c++) ...[
                      SizedBox(
                        width: tileSize,
                        height: opSize,
                        child: Center(
                          child: _buildOperatorBadge(
                            colors,
                            '=',
                            opSize,
                            isEquals: true,
                          ),
                        ),
                      ),
                      if (c < n - 1) SizedBox(width: gap * 2 + opSize),
                    ],
                    SizedBox(width: gap * 2 + opSize + tileSize),
                  ],
                ),
                SizedBox(height: gap),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var c = 0; c < n; c++) ...[
                      _buildTargetCell(
                        colors,
                        puzzle.colTargets[c],
                        tileSize,
                        highlighted: !readOnly && selectedCell?.$2 == c,
                      ),
                      if (c < n - 1) SizedBox(width: gap * 2 + opSize),
                    ],
                    SizedBox(width: gap * 2 + opSize + tileSize),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNumberCell(
    BuildContext context,
    AppColors colors,
    int r,
    int c,
    double tileSize,
  ) {
    final isGiven = puzzle.isGiven(r, c);
    final isHinted = hintedCells.contains((r, c));
    final isError = errorCells.contains((r, c));
    final isSelected = selectedCell == (r, c);
    final isCrosshair = !readOnly &&
        !isSelected &&
        selectedCell != null &&
        (selectedCell!.$1 == r || selectedCell!.$2 == c);
    final value = playerGrid[r][c];
    final locked = isGiven || isHinted || readOnly;

    Color fill = colors.surface;
    Color borderColor = colors.border;
    Color textColor = colors.primaryInk;
    double borderWidth = 1.2;

    if (isGiven) {
      fill = isCrosshair
          ? (Color.lerp(colors.givenTile, colors.accentSoft, 0.35) ??
              colors.givenTile)
          : colors.givenTile;
      borderColor = isCrosshair
          ? colors.accent.withValues(alpha: 0.35)
          : colors.border.withValues(alpha: 0.5);
    } else if (isHinted) {
      fill = colors.hintFill;
      borderColor = colors.hintInk;
      textColor = colors.hintInk;
      borderWidth = 1.6;
    } else if (isError) {
      fill = colors.errorFill;
      borderColor = colors.errorInk;
      textColor = colors.errorInk;
      borderWidth = 2.0;
    } else if (isSelected) {
      fill = colors.accentSoft;
      borderColor = colors.accent;
      borderWidth = 2.4;
    } else if (isCrosshair) {
      fill =
          Color.lerp(colors.surface, colors.accentSoft, 0.45) ?? colors.surface;
      borderColor = colors.accent.withValues(alpha: 0.35);
    }

    final semanticLabel = isGiven
        ? 'Row ${r + 1} column ${c + 1}, clue $value'
        : isHinted
            ? 'Row ${r + 1} column ${c + 1}, hinted $value'
            : 'Row ${r + 1} column ${c + 1}, ${value ?? 'empty'}';

    return Semantics(
      button: !locked,
      label: semanticLabel,
      child: InkWell(
        onTap: locked ? null : () => onCellTap(r, c),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: tileSize,
          height: tileSize,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  value?.toString() ?? '',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: (tileSize * 0.46).clamp(16.0, 24.0),
                    fontWeight: isGiven ? FontWeight.w800 : FontWeight.w700,
                    color: textColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (isHinted)
                Positioned(
                  top: 2,
                  right: 3,
                  child: Icon(
                    Icons.lightbulb,
                    size: (tileSize * 0.24).clamp(9.0, 12.0),
                    color: colors.hintInk,
                  ),
                ),
              if (isError && !isHinted)
                Positioned(
                  top: 2,
                  right: 3,
                  child: Icon(
                    Icons.close,
                    size: (tileSize * 0.24).clamp(9.0, 12.0),
                    color: colors.errorInk,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOperatorBadge(
    AppColors colors,
    String symbol,
    double size, {
    bool isEquals = false,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Text(
          symbol,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: (size * 0.78).clamp(13.0, 20.0),
            fontWeight: isEquals ? FontWeight.w800 : FontWeight.w700,
            color: isEquals ? colors.secondaryInk : colors.primaryInk,
          ),
        ),
      ),
    );
  }

  Widget _buildTargetCell(
    AppColors colors,
    int target,
    double tileSize, {
    bool highlighted = false,
  }) {
    final fill = highlighted
        ? (Color.lerp(colors.operatorFill, colors.accentSoft, 0.45) ??
            colors.operatorFill)
        : colors.operatorFill;
    return Container(
      width: tileSize,
      height: tileSize,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        border: highlighted
            ? Border.all(
                color: colors.accent.withValues(alpha: 0.6),
                width: 1.5,
              )
            : null,
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Text(
              target.toString(),
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: (tileSize * 0.40).clamp(13.0, 20.0),
                fontWeight: FontWeight.w800,
                color: colors.operatorInk,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
