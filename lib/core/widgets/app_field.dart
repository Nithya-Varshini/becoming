import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

/// A line of text to fill in, with an edge around it.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.controller,
    required this.hint,
    required this.maxLength,
    this.label,
    this.optional = false,
    this.name,
    this.onChanged,
    this.action = TextInputAction.done,
    this.lines = 1,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLength;

  /// Above the field.
  final String? label;

  /// Says next to the label that it can stay empty.
  final bool optional;

  /// Read aloud when there is no [label].
  final String? name;
  final ValueChanged<String>? onChanged;
  final TextInputAction action;

  /// How many lines there is room for.
  final int lines;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    OutlineInputBorder edge(Color color) => OutlineInputBorder(
      borderRadius: Corners.inner,
      borderSide: BorderSide(color: color, width: 2),
    );
    final field = Semantics(
      label: name ?? label,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: lines > 1 ? TextInputAction.newline : action,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
        minLines: lines,
        maxLines: lines,
        cursorColor: c.text,
        style: AppText.body.copyWith(
          color: c.text,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: c.tile,
          hintText: hint,
          hintStyle: AppText.body.copyWith(color: c.ring),
          contentPadding: const EdgeInsets.all(Space.large),
          enabledBorder: edge(c.line),
          focusedBorder: edge(c.text),
        ),
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.small,
      children: [
        LabelAndOptional(
          label!,
          optional: optional,
          style: AppText.detail.copyWith(fontWeight: FontWeight.w600),
        ),
        field,
      ],
    );
  }
}

/// A label, and "Optional" on the other side.
class LabelAndOptional extends StatelessWidget {
  const LabelAndOptional(
    this.label, {
    super.key,
    required this.style,
    this.optional = true,
  });

  final String label;
  final TextStyle style;
  final bool optional;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    spacing: Space.small,
    children: [
      Expanded(child: Text(label, style: style)),
      if (optional)
        Text(
          'Optional',
          style: AppText.label.copyWith(color: context.colors.sub),
        ),
    ],
  );
}

/// The goals along the way, one row for each belt.
class GoalFields extends StatelessWidget {
  const GoalFields({super.key, required this.rows});

  /// The colour of the belt, "Day 7", the hint and what was typed.
  final List<(Color, String, String, TextEditingController)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.large),
      decoration: BoxDecoration(color: c.tile, borderRadius: Corners.card),
      child: Column(
        children: [
          for (final (color, day, hint, text) in rows)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Sizes.button),
              child: Row(
                spacing: Space.medium,
                children: [
                  Container(
                    width: Space.large,
                    height: Space.large,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color == Belt.black.color ? c.ring : color,
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 60),
                    child: Text(
                      day,
                      style: AppText.detail.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      label: 'Goal for $day',
                      child: TextField(
                        controller: text,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.sentences,
                        inputFormatters: [LengthLimitingTextInputFormatter(50)],
                        cursorColor: c.text,
                        style: AppText.body.copyWith(color: c.text),
                        decoration: InputDecoration(
                          hintText: hint,
                          hintStyle: AppText.body.copyWith(color: c.ring),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
