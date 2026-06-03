import 'package:flutter/widgets.dart';
import 'package:todo_app/l10n/app_localizations.dart';

import '../../domain/enums/task_category.dart';

extension TaskCategoryLabel on TaskCategory {
  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      TaskCategory.todo => l10n.todo,
      TaskCategory.work => l10n.work,
      TaskCategory.study => l10n.study,
      TaskCategory.personal => l10n.personal,
      TaskCategory.health => l10n.health,
    };
  }
}
