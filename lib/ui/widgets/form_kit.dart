import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// 編輯頁共用的表單元件：手動模式和精靈模式用同一套，外觀才會一致。
///
/// 規則：標籤在欄位上方、說明在下方；單位和 % 之類放在欄位裡當後綴；
/// 3 個以內的選項用分段按鈕，選項多或需要說明用 [OptionTile]。

const double kFieldRadius = 12;

OutlineInputBorder _border(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(kFieldRadius),
      borderSide: BorderSide(color: color, width: width),
    );

/// 所有輸入欄位共用的外框；標籤由 [FieldBlock] 放在欄位上方，這裡不用 labelText。
InputDecoration fieldDecoration(
  BuildContext context, {
  String? hint,
  String? suffix,
  Widget? suffixIcon,
}) {
  final scheme = Theme.of(context).colorScheme;
  return InputDecoration(
    hintText: hint,
    suffixText: suffix,
    suffixIcon: suffixIcon,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: _border(scheme.outline),
    enabledBorder: _border(scheme.outline),
    focusedBorder: _border(scheme.primary, 2),
    errorBorder: _border(scheme.error),
    focusedErrorBorder: _border(scheme.error, 2),
  );
}

/// 一張白底圓角卡片，可選的標題與一行說明，內容之間固定間距。
class FormCard extends StatelessWidget {
  const FormCard({
    super.key,
    this.title,
    this.subtitle,
    required this.children,
  });

  final String? title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 用 Material 而不是 DecoratedBox：裡面的 ListTile／開關要畫在它上面才看得到點擊效果。
    return Material(
      color: LowbeamColors.of(context).card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            if (title != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title!,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// 標籤 + 欄位 + 說明。
class FieldBlock extends StatelessWidget {
  const FieldBlock({super.key, this.label, required this.child, this.help});

  final String? label;
  final Widget child;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        if (label != null)
          Text(
            label!,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        child,
        if (help != null)
          Text(
            help!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// 點了才選的欄位（日期、時間），外觀和輸入欄位相同。
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(kFieldRadius),
    onTap: onTap,
    child: InputDecorator(
      decoration: fieldDecoration(
        context,
        suffixIcon: Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    ),
  );
}

/// 單選卡片：用在選項很多、或每項需要說明的地方。
/// 要放在 [RadioGroup] 裡；[selected] 由呼叫端依 groupValue 傳入，用來畫選取框。
class OptionTile<T> extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.value,
    required this.selected,
    required this.title,
    this.subtitle,
    this.secondary,
    this.enabled = true,
  });

  final T value;
  final bool selected;
  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RadioListTile<T>(
      value: value,
      enabled: enabled,
      selected: selected,
      title: title,
      subtitle: subtitle,
      secondary: secondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      tileColor: LowbeamColors.of(context).card,
      selectedTileColor: scheme.primaryContainer.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kFieldRadius),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
    );
  }
}

/// 一組 [OptionTile] 之間的固定間距。
class OptionColumn extends StatelessWidget {
  const OptionColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(spacing: 8, children: children);
}

/// 藍底提示框（查詢範圍之類的預覽）。
class InfoBox extends StatelessWidget {
  const InfoBox({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(kFieldRadius),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: scheme.onPrimaryContainer),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: children,
        ),
      ),
    );
  }
}

/// 提醒門檻：每個門檻一顆可移除的晶片，加上「新增」。至少留一個，所以只剩一個時不能移除。
class ThresholdChips extends StatelessWidget {
  const ThresholdChips({
    super.key,
    required this.values,
    required this.canAdd,
    required this.onRemove,
    required this.onAdd,
    required this.addLabel,
    required this.removeLabel,
  });

  final List<int> values;
  final bool canAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onAdd;
  final String addLabel;
  final String Function(int percent) removeLabel;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in values)
        // 用 Chip 而不是 InputChip：只剩一個、不能移除時，也不要變成停用的灰色。
        Chip(
          key: ValueKey('threshold-$v'),
          label: Text('$v%'),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          labelStyle: TextStyle(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
          ),
          side: BorderSide.none,
          onDeleted: values.length > 1 ? () => onRemove(v) : null,
          deleteButtonTooltipMessage: removeLabel(v),
        ),
      if (canAdd)
        ActionChip(
          key: const ValueKey('alertAdd'),
          avatar: const Icon(Icons.add_rounded, size: 18),
          label: Text(addLabel),
          onPressed: onAdd,
        ),
    ],
  );
}
