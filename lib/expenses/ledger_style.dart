import 'package:flutter/material.dart';

const _forest = Color(0xFF183B2D);
const _lime = Color(0xFFD9EF9A);
const _paper = Color(0xFFFAF8F0);

ThemeData ledgerTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xFF497747),
    brightness: brightness,
    surface: dark ? const Color(0xFF202722) : _paper,
  );
  final theme = ThemeData(colorScheme: colors);
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: colors.outline),
  );
  return theme.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      titleTextStyle: theme.textTheme.titleLarge?.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _lime,
        foregroundColor: _forest,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? colors.surfaceContainer : const Color(0xFFFFFDF7),
      border: fieldBorder,
    ),
  );
}

const ledgerNumberStyle = TextStyle(
  fontWeight: FontWeight.w700,
  fontFeatures: [FontFeature.tabularFigures()],
);

class LedgerRowTitle extends StatelessWidget {
  const LedgerRowTitle({super.key, required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        Text(label),
        Text(amount, style: ledgerNumberStyle),
      ],
    );
  }
}

class LedgerPanel extends StatelessWidget {
  const LedgerPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme.copyWith(
      primary: _lime,
      onSurface: _paper,
      onSurfaceVariant: _lime,
      outline: const Color(0xFFBDD2BD),
      error: const Color(0xFFFFB4AB),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF38614A), _forest],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Theme(
          data: theme.copyWith(
            colorScheme: colors,
            textTheme: theme.textTheme.apply(
              bodyColor: _paper,
              displayColor: _paper,
            ),
            inputDecorationTheme: const InputDecorationTheme(),
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: _paper),
            child: child,
          ),
        ),
      ),
    );
  }
}

class LedgerTotal extends StatelessWidget {
  const LedgerTotal({
    super.key,
    required this.label,
    required this.amount,
    this.caption,
  });

  final String label;
  final String amount;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return LedgerPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _lime,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              amount,
              style: ledgerNumberStyle.copyWith(
                fontFamily: 'serif',
                fontSize: 44,
                height: 1.1,
              ),
            ),
          ),
          if (caption != null) ...[const SizedBox(height: 6), Text(caption!)],
        ],
      ),
    );
  }
}

class LedgerBadge extends StatelessWidget {
  const LedgerBadge.brand({super.key}) : category = null;
  const LedgerBadge.category(this.category, {super.key});

  final String? category;

  @override
  Widget build(BuildContext context) {
    final (icon, background, foreground) = switch (category) {
      null => (Icons.all_inclusive, _lime, _forest),
      'Food & drink' => (
        Icons.coffee_outlined,
        const Color(0xFFF7E2CD),
        const Color(0xFF664125),
      ),
      'Transport' => (
        Icons.train_outlined,
        const Color(0xFFDCE8F3),
        const Color(0xFF27476B),
      ),
      'Shopping' => (
        Icons.shopping_bag_outlined,
        const Color(0xFFE8E0F4),
        const Color(0xFF523E72),
      ),
      'Bills' => (
        Icons.receipt_long_outlined,
        const Color(0xFFE3EAD4),
        const Color(0xFF394D2F),
      ),
      'Entertainment' => (
        Icons.movie_outlined,
        const Color(0xFFF5DEE5),
        const Color(0xFF6B3547),
      ),
      _ => (
        Icons.category_outlined,
        const Color(0xFFECE7DA),
        const Color(0xFF524B3C),
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SizedBox.square(
        dimension: 36,
        child: Icon(icon, size: 20, color: foreground),
      ),
    );
  }
}
