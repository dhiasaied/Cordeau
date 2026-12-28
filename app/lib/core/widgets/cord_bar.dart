import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/theme.dart';
import 'cord.dart';

class BarItem {
  const BarItem(this.label, this.icon, this.activeIcon, {this.badge = 0});
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badge;
}

/// The navigation bar. The current tab is marked by a short cord that slides
/// along the top edge.
class CordBar extends StatelessWidget {
  const CordBar(
      {super.key,
      required this.items,
      required this.index,
      required this.onSelected});
  final List<BarItem> items;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Material(
      color: palette.surface,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: readingWidthBar),
            child: LayoutBuilder(builder: (context, box) {
              final cell = box.maxWidth / items.length;
              return Stack(clipBehavior: Clip.none, children: [
                Row(children: [
                  for (final (i, item) in items.indexed)
                    Expanded(child: _button(context, palette, i, item)),
                ]),
                AnimatedPositioned(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  top: -9,
                  left: cell * index + (cell - 46) / 2,
                  width: 46,
                  child: ExcludeSemantics(
                    child: Cord(
                        key: ValueKey(index),
                        progress: 1,
                        height: 18,
                        thickness: 4),
                  ),
                ),
              ]);
            }),
          ),
        ),
      ),
    );
  }

  Widget _button(BuildContext context, Palette palette, int i, BarItem item) {
    final active = i == index;
    final color = active ? palette.accentInk : palette.inkSoft;
    return Semantics(
      selected: active,
      button: true,
      label: item.badge > 0 ? '${item.label}, ${item.badge}' : item.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onSelected(i),
        child: Padding(
          padding: const EdgeInsets.only(top: 13, bottom: 9),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Badge(
              isLabelVisible: item.badge > 0,
              label: Text('${item.badge}'),
              backgroundColor: palette.red.ink,
              textColor: palette.surface,
              child: Icon(active ? item.activeIcon : item.icon,
                  color: color, size: 26),
            ),
            const SizedBox(height: 4),
            Text(item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler:
                    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
                style: Type.label.copyWith(
                    color: color,
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

const readingWidthBar = 620.0;
