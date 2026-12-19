import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:kaiosk_lints/scopes.dart';

typedef Registration = void Function(RuleVisitorRegistry registry, AnalysisRule rule, SimpleAstVisitor<void> visitor);

final class KaioskRule extends AnalysisRule {
  KaioskRule(String name, String message, this.scope, this.registration, this.visitor)
      : diagnosticCode = LintCode(name, message, severity: DiagnosticSeverity.WARNING),
        super(name: name, description: message);

  @override
  final LintCode diagnosticCode;
  final Scope scope;
  final Registration registration;
  final SimpleAstVisitor<void> Function(void Function(AstNode node) report) visitor;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    void report(AstNode node) {
      if (scope(packagePath(context))) reportAtNode(node);
    }

    registration(registry, this, visitor(report));
  }
}

List<KaioskRule> kaioskRules() => [
      KaioskRule(
        'no_null_assertion',
        'Do not use `!`; handle null with a pattern, `??` or a non-nullable type.',
        inLib,
        (registry, rule, visitor) => registry
          ..addPostfixExpression(rule, visitor)
          ..addNullAssertPattern(rule, visitor),
        _NullAssertion.new,
      ),
      KaioskRule(
        'no_throwing_parse',
        'Use tryParse and handle null; parse throws on bad input.',
        inLib,
        (registry, rule, visitor) => registry.addMethodInvocation(rule, visitor),
        _ThrowingParse.new,
      ),
      KaioskRule(
        'no_hand_written_equality',
        'Extend Equatable instead of writing operator == and hashCode.',
        inFeatures,
        (registry, rule, visitor) => registry.addMethodDeclaration(rule, visitor),
        _HandWrittenEquality.new,
      ),
      KaioskRule(
        'copies_are_named_copy_with',
        'Name a copy method copyWith, not _copy.',
        inLib,
        (registry, rule, visitor) => registry
          ..addMethodDeclaration(rule, visitor)
          ..addFunctionDeclaration(rule, visitor),
        _PrivateCopy.new,
      ),
      KaioskRule(
        'no_collection_for',
        'Build lists with .map(...).toList() instead of a collection for.',
        inLibOrTest,
        (registry, rule, visitor) => registry.addForElement(rule, visitor),
        _CollectionFor.new,
      ),
      KaioskRule(
        'no_rates_outside_data',
        'Rates and limits come from a repository in data/, not from literals in domain or view.',
        inDomainOrView,
        (registry, rule, visitor) => registry.addInstanceCreationExpression(rule, visitor),
        _RateLiteral.new,
      ),
      KaioskRule(
        'no_text_style_tweaks_in_screens',
        'Take text styles from the theme or a ThemeExtension in lib/core/theme/, not copyWith or TextStyle in a widget.',
        inScreens,
        (registry, rule, visitor) => registry
          ..addMethodInvocation(rule, visitor)
          ..addInstanceCreationExpression(rule, visitor)
          ..addNamedArgument(rule, visitor),
        _TextStyleTweak.new,
      ),
      KaioskRule(
        'no_spacing_literals_in_screens',
        'Take spacing from context.spacing (the Spacing ThemeExtension), not a number.',
        inScreens,
        (registry, rule, visitor) => registry
          ..addInstanceCreationExpression(rule, visitor)
          ..addNamedArgument(rule, visitor),
        _SpacingLiteral.new,
      ),
      KaioskRule(
        'no_user_facing_literals_in_screens',
        'Put user-facing text in the .arb files in lib/core/l10n/ and read it through context.wording.',
        inScreens,
        (registry, rule, visitor) => registry
          ..addInstanceCreationExpression(rule, visitor)
          ..addNamedArgument(rule, visitor),
        _UserFacingLiteral.new,
      ),
      KaioskRule(
        'expect_has_reason',
        'Every expect needs a reason: so a failure says what was expected.',
        inTest,
        (registry, rule, visitor) => registry.addMethodInvocation(rule, visitor),
        _ExpectWithoutReason.new,
      ),
      KaioskRule(
        'test_helpers_live_in_utils',
        'Test helpers live in a utils/ folder so that several tests share them.',
        isMisplacedTestHelper,
        (registry, rule, visitor) => registry.addCompilationUnit(rule, visitor),
        _MisplacedHelper.new,
      ),
    ];

typedef _Report = void Function(AstNode node);

String _typeName(InstanceCreationExpression node) => node.constructorName.type.name.lexeme;

bool _isNumber(Expression expression) => expression is IntegerLiteral || expression is DoubleLiteral;

Expression _valueOf(Argument argument) => argument.argumentExpression;

final class _NullAssertion extends SimpleAstVisitor<void> {
  _NullAssertion(this.report);

  final _Report report;

  @override
  void visitPostfixExpression(PostfixExpression node) {
    if (node.operator.type == TokenType.BANG) report(node);
  }

  @override
  void visitNullAssertPattern(NullAssertPattern node) => report(node);
}

final class _ThrowingParse extends SimpleAstVisitor<void> {
  _ThrowingParse(this.report);

  final _Report report;

  static const _parsers = {'int', 'double', 'num', 'BigInt', 'DateTime', 'Uri'};

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (node.methodName.name == 'parse' && target is SimpleIdentifier && _parsers.contains(target.name)) {
      report(node);
    }
  }
}

final class _HandWrittenEquality extends SimpleAstVisitor<void> {
  _HandWrittenEquality(this.report);

  final _Report report;

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.isOperator && node.name.lexeme == '==') report(node);
  }
}

final class _PrivateCopy extends SimpleAstVisitor<void> {
  _PrivateCopy(this.report);

  final _Report report;

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.name.lexeme.startsWith('_copy')) report(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.name.lexeme.startsWith('_copy')) report(node);
  }
}

final class _CollectionFor extends SimpleAstVisitor<void> {
  _CollectionFor(this.report);

  final _Report report;

  @override
  void visitForElement(ForElement node) => report(node);
}

final class _RateLiteral extends SimpleAstVisitor<void> {
  _RateLiteral(this.report);

  final _Report report;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final arguments = node.argumentList.arguments;
    if (_typeName(node) != 'Money' || node.constructorName.name?.name != 'cents' || arguments.isEmpty) return;
    final cents = arguments.first.argumentExpression;
    if (cents is IntegerLiteral && cents.value != 0) report(node);
  }
}

final class _TextStyleTweak extends SimpleAstVisitor<void> {
  _TextStyleTweak(this.report);

  final _Report report;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'copyWith') report(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (_typeName(node) == 'TextStyle') report(node);
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    if (const {'fontSize', 'fontWeight'}.contains(node.name.lexeme)) report(node);
  }
}

final class _SpacingLiteral extends SimpleAstVisitor<void> {
  _SpacingLiteral(this.report);

  final _Report report;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final values = node.argumentList.arguments.map(_valueOf);
    if (_typeName(node) == 'EdgeInsets' && values.any(_isNumber)) report(node);
    if (_typeName(node) == 'SizedBox' && node.argumentList.arguments.any(_isSizeLiteral)) report(node);
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    if (const {'spacing', 'runSpacing'}.contains(node.name.lexeme) && _isNumber(node.argumentExpression)) report(node);
  }

  static bool _isSizeLiteral(Argument argument) =>
      argument is NamedArgument &&
      const {'width', 'height'}.contains(argument.name.lexeme) &&
      _isNumber(argument.argumentExpression);
}

final class _UserFacingLiteral extends SimpleAstVisitor<void> {
  _UserFacingLiteral(this.report);

  final _Report report;

  static const _textFields = {'labelText', 'hintText', 'helperText', 'errorText', 'suffixText', 'prefixText', 'tooltip'};

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final arguments = node.argumentList.arguments;
    if (_typeName(node) == 'Text' && arguments.isNotEmpty && _hasWords(arguments.first.argumentExpression)) {
      report(arguments.first);
    }
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    if (_textFields.contains(node.name.lexeme) && _hasWords(node.argumentExpression)) report(node);
  }

  static bool _hasWords(Expression expression) => switch (expression) {
        SimpleStringLiteral(:final value) => _letter.hasMatch(value),
        StringInterpolation(:final elements) =>
          elements.whereType<InterpolationString>().any((part) => _letter.hasMatch(part.value)),
        AdjacentStrings(:final strings) => strings.any(_hasWords),
        _ => false,
      };

  static final _letter = RegExp('[A-Za-z]');
}

final class _ExpectWithoutReason extends SimpleAstVisitor<void> {
  _ExpectWithoutReason(this.report);

  final _Report report;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target != null || !const {'expect', 'expectLater'}.contains(node.methodName.name)) return;
    final hasReason = node.argumentList.arguments.any(
      (argument) => argument is NamedArgument && argument.name.lexeme == 'reason',
    );
    if (!hasReason) report(node);
  }
}

final class _MisplacedHelper extends SimpleAstVisitor<void> {
  _MisplacedHelper(this.report);

  final _Report report;

  @override
  void visitCompilationUnit(CompilationUnit node) => report(node);
}
