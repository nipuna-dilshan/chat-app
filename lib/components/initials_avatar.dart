import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    required this.name,
    required this.uid,
    required this.size,
    super.key,
  });

  final String name;
  final String uid;
  final double size;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    final words = parts.toList(growable: false);
    if (words.isEmpty) {
      return '?';
    }
    if (words.length == 1) {
      return words.first.characters.take(2).toString().toUpperCase();
    }
    return '${words.first.characters.first}${words.last.characters.first}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final palette = [
      (AppColors.avatarSage, AppColors.onAvatarSage),
      (AppColors.avatarSand, AppColors.onAvatarSand),
      (AppColors.avatarClay, AppColors.onAvatarClay),
    ];
    final colorIndex =
        uid.codeUnits.fold<int>(0, (sum, unit) => sum + unit) % palette.length;
    final (backgroundColor, foregroundColor) = palette[colorIndex];
    final textTheme = Theme.of(context).textTheme;

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: backgroundColor,
      child: Text(
        _initials,
        style: (size >= 72 ? textTheme.headlineMedium : textTheme.titleMedium)
            ?.copyWith(color: foregroundColor),
      ),
    );
  }
}
