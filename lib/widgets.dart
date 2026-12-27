import 'package:flutter/material.dart';

import 'app_colors.dart';

// Small helpers and widgets that many screens use.

/// Shows a short message at the bottom of the screen.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

/// Formats 14000 as "Rs 14,000".
String formatRent(int amount) {
  final withCommas = amount.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => ',',
      );
  return 'Rs $withCommas';
}

/// Adds the value to the set, or removes it if it is already there.
void toggleInSet(Set<String> set, String value) {
  if (!set.remove(value)) {
    set.add(value);
  }
}

/// Asks "are you sure?" and returns true if the user taps Delete.
Future<bool> confirmDelete(BuildContext context, String question) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// A white rounded box. Most list items are an AppCard.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: child,
    );
  }
}

/// A full-width button. Use outlined for less important actions,
/// and color for special ones (for example red for Delete).
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool outlined;
  final Color? color;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.outlined = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final customColor = color;
    final Widget button;

    if (outlined) {
      button = OutlinedButton(
        onPressed: onPressed,
        style: customColor == null
            ? null
            : OutlinedButton.styleFrom(
                foregroundColor: customColor,
                side: BorderSide(color: customColor),
              ),
        child: Text(text),
      );
    } else {
      button = ElevatedButton(
        onPressed: onPressed,
        style: customColor == null ? null : ElevatedButton.styleFrom(backgroundColor: customColor),
        child: Text(text),
      );
    }

    return SizedBox(width: double.infinity, height: 48, child: button);
  }
}

/// A text field with its label above it and automatic password visibility toggle.
class AppTextField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          obscureText: _obscureText,
          keyboardType: widget.keyboardType,
          maxLines: widget.maxLines,
          decoration: InputDecoration(
            hintText: widget.hint,
            suffixIcon: widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.mutedText,
                    ),
                    onPressed: () => setState(() => _obscureText = !_obscureText),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// A row of chips. The screen decides what happens when a chip is tapped,
/// so it works for single choice (tabs) and multiple choice (filters).
class LabelChips extends StatelessWidget {
  final List<String> labels;
  final Set<String> selected;
  final void Function(String label) onTap;

  const LabelChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onTap,
  });

  Widget _chip(String label) {
    final isSelected = selected.contains(label);
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.white,
      shape: const StadiumBorder(),
      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.white : AppColors.text,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
      ),
      onSelected: (_) => onTap(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final label in labels) _chip(label)],
    );
  }
}

/// A small colored label such as "Approved" or "Pending".
/// The color is chosen from the text.
class StatusChip extends StatelessWidget {
  final String text;

  const StatusChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    const green = [AppColors.greenBackground, AppColors.greenText];
    const red = [AppColors.redBackground, AppColors.red];
    const grey = [AppColors.greyBackground, AppColors.mutedText];
    const teal = [AppColors.lightTeal, AppColors.darkTeal];
    const amber = [AppColors.amberBackground, AppColors.amberText];

    const colorsByText = {
      'Approved': green,
      'Approved listing': green,
      'Accepted': green,
      'Active': green,
      'Resolved': green,
      'Rejected': red,
      'Blocked': red,
      'Removed': red,
      'Listing report': red,
      'Not available': grey,
      'Complaint': teal,
    };
    final colors = colorsByText[text] ?? amber; // Pending, "3 left" and the rest

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: colors[0], borderRadius: BorderRadius.circular(8)),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: colors[1]),
      ),
    );
  }
}

/// A small grey tag such as "Non-smoker".
class TagChip extends StatelessWidget {
  final String text;

  const TagChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.tagBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}

/// A colored square that stands in for a property photo.
/// Later: show the real photo with Image.network(...).
class PhotoBox extends StatelessWidget {
  final String type;
  final double size;

  const PhotoBox({super.key, required this.type, this.size = 80});

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      'Room' => AppColors.photoOrange,
      'Flat' || 'Apartment' || 'Shared' => AppColors.photoBlue,
      _ => AppColors.photoGreen,
    };

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: const Icon(Icons.image_outlined, color: AppColors.mutedText),
    );
  }
}

/// A circle with the initials of a person, for example "BA" for Bilal Ahmed.
class Avatar extends StatelessWidget {
  final String name;
  final double size;

  const Avatar({super.key, required this.name, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final initials = name.split(' ').map((word) => word[0]).take(2).join();

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.lightTeal,
      child: Text(
        initials,
        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkTeal),
      ),
    );
  }
}

/// The big title at the top of a screen. The trailing widget is optional.
class ScreenHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;

  const ScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 15, color: AppColors.mutedText)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A small heading above a group of content.
class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }
}

/// Goes back to the first login screen.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
      child: const Text('Log out'),
    );
  }
}
