import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/design_tokens.dart';

class CampusBrand extends StatelessWidget {
  final bool inverse;
  final bool compact;
  const CampusBrand({super.key, this.inverse = false, this.compact = false});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: compact ? 32 : 44,
        height: compact ? 32 : 44,
        padding: EdgeInsets.all(inverse ? 5 : 0),
        decoration: BoxDecoration(
          color: inverse ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Image.asset(
          'assets/images/campus_guide_logo.png',
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          'CampusGuide',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: inverse ? Colors.white : AppColors.primaryDark),
        ),
      ),
    ],
  );
}

class CampusPage extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const CampusPage({
    super.key,
    required this.child,
    this.maxWidth = DesignTokens.contentWidth,
  });
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: DesignTokens.pagePadding(context),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    ),
  );
}

class PageIntro extends StatelessWidget {
  final String title, description;
  final String? eyebrow;
  final Widget? action;
  const PageIntro({
    super.key,
    required this.title,
    required this.description,
    this.eyebrow,
    this.action,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (eyebrow != null) ...[
        Text(
          eyebrow!.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.primary, letterSpacing: 1.4),
        ),
        const SizedBox(height: 10),
      ],
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 20,
        runSpacing: 12,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineLarge),
          ?action,
        ],
      ),
      if (description.isNotEmpty) ...[
        const SizedBox(height: 10),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textMuted),
        ),
      ],
    ],
  );
}

class SectionHeading extends StatelessWidget {
  final String title;
  final Widget? action;
  const SectionHeading(this.title, {super.key, this.action});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 14),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        ?action,
      ],
    ),
  );
}

class CampusSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  const CampusSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? Colors.white,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

class CampusSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String label, hint;
  final ValueChanged<String>? onChanged, onSubmitted;
  final VoidCallback? onTap, onClear;
  final bool autofocus;
  const CampusSearchField({
    super.key,
    this.controller,
    required this.label,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onClear,
    this.autofocus = false,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    label: onTap != null ? label : null,
    button: onTap != null,
    child: TextField(
      controller: controller,
      readOnly: onTap != null,
      onTap: onTap,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: onTap == null ? label : null,
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: onClear == null
            ? (onTap != null ? const Icon(Icons.arrow_forward_rounded) : null)
            : IconButton(
                tooltip: 'Clear search',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    ),
  );
}

class ResourceTile extends StatelessWidget {
  final String title, subtitle;
  final String? category;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;
  const ResourceTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.trailing,
    this.category,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3, right: 14),
              child: Icon(icon, size: 23, color: AppColors.primary),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category != null) ...[
                    Text(
                      category!,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            trailing ??
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
          ],
        ),
      ),
    ),
  );
}

class ResourceList extends StatelessWidget {
  final List<Widget> children;
  const ResourceList({super.key, required this.children});
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            children[i],
          ],
        ],
      ),
    ),
  );
}

class CampusStateView extends StatelessWidget {
  final IconData icon;
  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool error;
  const CampusStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.error = false,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 32,
          color: error ? AppColors.error : AppColors.primary,
        ),
        const SizedBox(height: 16),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textMuted),
        ),
        if (onAction != null) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onAction,
            child: Text(actionLabel ?? 'Retry'),
          ),
        ],
      ],
    ),
  );
}

class CampusLoading extends StatelessWidget {
  final String label;
  const CampusLoading({
    super.key,
    this.label = 'Loading your campus information...',
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Row(
      children: [
        const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(label)),
      ],
    ),
  );
}

class DetailSection extends StatelessWidget {
  final String title;
  final Widget child;
  const DetailSection(this.title, {super.key, required this.child});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [SectionHeading(title), child],
  );
}

class FavoriteButton extends StatelessWidget {
  final bool selected, busy;
  final VoidCallback onPressed;
  const FavoriteButton({
    super.key,
    required this.selected,
    required this.busy,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: selected ? 'Remove from favorites' : 'Add to favorites',
    onPressed: busy ? null : onPressed,
    icon: busy
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(selected ? Icons.star_rounded : Icons.star_outline_rounded),
  );
}

class FactRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const FactRow(this.label, this.value, {super.key, required this.icon});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 4),
              Text(
                value.trim().isEmpty
                    ? 'Not verified in the supplied source'
                    : value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class CampusNotice extends StatelessWidget {
  final String message;
  final bool error;
  const CampusNotice(this.message, {super.key, this.error = false});
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: error ? const Color(0xFFFFF0EE) : AppColors.mint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: error ? AppColors.error : AppColors.primaryDark),
      ),
    ),
  );
}
