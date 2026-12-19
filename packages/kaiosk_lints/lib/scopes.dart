import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:path/path.dart' as p;

typedef Scope = bool Function(String path);

String packagePath(RuleContext context) {
  final file = (context.currentUnit ?? context.definingUnit).file.path;
  final root = context.package?.root;
  final relative = root == null ? file : p.relative(file, from: root.path);
  return relative.replaceAll(r'\', '/');
}

bool inLib(String path) => path.startsWith('lib/') && !path.contains('/generated/') && !path.endsWith('.g.dart');

bool inFeatures(String path) => path.startsWith('lib/features/');

bool inScreens(String path) => RegExp(r'^lib/features/[^/]+/view/(pages|widgets)/').hasMatch(path);

bool inDomainOrView(String path) => RegExp(r'^lib/features/[^/]+/(domain|view)/').hasMatch(path);

bool inTest(String path) => path.startsWith('test/');

bool inLibOrTest(String path) => inLib(path) || inTest(path);

bool isMisplacedTestHelper(String path) =>
    inTest(path) &&
    !path.endsWith('_test.dart') &&
    !path.startsWith('test/architecture/') &&
    !path.contains('/utils/');
