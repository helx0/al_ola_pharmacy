import 'package:flutter/material.dart';
import 'theme.dart';

class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 64});
  @override Widget build(BuildContext context) => Image.asset('assets/images/logo.png', width: size, height: size, fit: BoxFit.contain, semanticLabel: 'شعار صيدلية العلا');
}
class Brand extends StatelessWidget {
  final bool light;
  const Brand({super.key, this.light = false});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final labels = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('صيدلية العلا', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: light ? Colors.white : AppColors.ink)),
          Text('AL-OLA PHARMACY', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: light ? AppColors.ice : AppColors.secondaryText)),
        ],
      );
      return Row(mainAxisSize: MainAxisSize.min, children: [
        const Logo(size: 44),
        const SizedBox(width: 8),
        if (constraints.hasBoundedWidth) Flexible(child: labels) else labels,
      ]);
    });
  }
}
class ActionButton extends StatelessWidget {
  final String label; final VoidCallback? onPressed; final IconData icon;
  const ActionButton(this.label, {super.key, required this.onPressed, this.icon = Icons.arrow_back});
  @override Widget build(BuildContext context) => FilledButton(onPressed: onPressed, child: Row(children: [const SizedBox(width: 24), Expanded(child: Text(label, textAlign: TextAlign.center)), Icon(icon, size: 20)]));
}
class Pill extends StatelessWidget {
  final String text; final VoidCallback? onTap; final bool dark; final IconData? icon;
  const Pill(this.text, {super.key, this.onTap, this.dark = false, this.icon});
  @override
  Widget build(BuildContext context) => Material(
    color: dark ? AppColors.primary : AppColors.ice,
    borderRadius: BorderRadius.circular(999),
    child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: LayoutBuilder(builder: (context, constraints) {
          final label = Text(text, textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: dark ? Colors.white : AppColors.primary));
          return Row(mainAxisSize: MainAxisSize.min, children: [
            if (constraints.hasBoundedWidth) Flexible(child: label) else label,
            if(icon != null) ...[
              const SizedBox(width:4),
              Icon(icon, size: 16, color: dark ? Colors.white : AppColors.primary),
            ],
          ]);
        }),
      ),
    ),
  );
}
void notice(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
void openPage(BuildContext context, String route) => Navigator.of(context).pushNamed(route);
void replacePage(BuildContext context, String route) => Navigator.of(context).pushReplacementNamed(route);
