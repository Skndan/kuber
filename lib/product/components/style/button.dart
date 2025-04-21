import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Created by Balaji Malathi on 4/18/2025 at 21:40.

class ShadcnStyle {
  static button(BuildContext context) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return Theme.of(context).colorScheme.primaryFixedDim.withOpacity(0.5); // default disabled text
        }
        return Theme.of(context).colorScheme.onPrimaryContainer;
      }),

      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5); // default disabled bg
        }
        return Theme.of(context).colorScheme.primaryContainer;
      }),

      shape: WidgetStateProperty.all(
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
      ),
      padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
      minimumSize: WidgetStateProperty.all(
          Size(context.width, 40), // full width, custom height
      ),
    );
  }

  static pillButton(BuildContext context) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return Theme.of(context).colorScheme.primaryFixedDim.withOpacity(0.5); // default disabled text
        }
        return Theme.of(context).colorScheme.onPrimaryContainer;
      }),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5); // default disabled bg
        }
        return Theme.of(context).colorScheme.primaryContainer;
      }),
      padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
    );
  }

  static secondary(BuildContext context) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.all(
        Theme.of(context).colorScheme.onSecondary,
      ),
      backgroundColor: WidgetStateProperty.all(
        Theme.of(context).colorScheme.secondary,
      ),
      shape: WidgetStateProperty.all(
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
      ),
      padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
      minimumSize: WidgetStateProperty.all(
        const Size(double.infinity, 40), // full width, custom height
      ),
    );
  }

  static ButtonStyle outline(BuildContext context) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5);
        }
        return Theme.of(context).colorScheme.primaryContainer;
      }),

      backgroundColor: WidgetStateProperty.all(Theme.of(context).colorScheme.surface),

      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(
            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
            width: 1.5,
          );
        }
        return BorderSide(
          color: Theme.of(context).colorScheme.primaryContainer,
          width: 1.5,
        );
      }),

      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),

      padding: WidgetStateProperty.all(const EdgeInsets.all(12)),

      minimumSize: WidgetStateProperty.all(
        const Size(double.infinity, 40),
      ),
    );
  }

}
