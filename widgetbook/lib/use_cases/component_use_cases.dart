import 'package:design_system/design_system.dart';
import 'package:widgetbook/widgetbook.dart';

import 'atom_use_cases.dart';
import 'molecule_use_cases.dart';
import 'template_use_cases.dart';

/// Registry of every component's use cases, keyed by the component's
/// catalog entry, so a missing or misspelled component is a compile error.
abstract final class ComponentUseCases {
  /// Fresh use cases of every component. Widgetbook nodes remember their
  /// parent, so each directory build gets its own.
  static Map<DsComponentInfo, List<WidgetbookUseCase>> get all => {
    DsButton.info: AtomUseCases.button,
    DsTextField.info: AtomUseCases.textField,
    DsLoadingIndicator.info: AtomUseCases.loadingIndicator,
    DsCard.info: MoleculeUseCases.card,
    DsListTile.info: MoleculeUseCases.listTile,
    DsInlineMessage.info: MoleculeUseCases.inlineMessage,
    DsEmptyState.info: MoleculeUseCases.emptyState,
    DsPageScaffold.info: TemplateUseCases.pageScaffold,
  };
}
