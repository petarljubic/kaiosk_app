import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:kaiosk_lints/rules.dart';

final plugin = KaioskLintsPlugin();

final class KaioskLintsPlugin extends Plugin {
  @override
  String get name => 'kaiosk_lints';

  @override
  void register(PluginRegistry registry) {
    for (final rule in kaioskRules()) {
      registry.registerWarningRule(rule);
    }
  }
}
