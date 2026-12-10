import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';

import '../../common.dart';
import '../algebra_helpers.dart';

class NumericNegation extends ClassicOperator {
  const NumericNegation();
  @override
  String get id => 'NUMERIC_NEGATION';
  @override
  ClassicalCategory get category => ClassicalCategory.arithmetic;
  @override
  OperatorScan discover(ResolvedUnitResult result, String source) =>
      scanAlgebra(this, result, source, (node, out) {
        if (!isSdkNumeric(node.staticType) ||
            !isValueExpression(node) ||
            !isNegatable(node) ||
            isOperandOfPrefix(node, '-'))
          return;
        if (!out.acceptsContext(node)) return;
        if (node is PrefixExpression && node.operator.lexeme == '-') {
          if (!sdkOperator(node.element, '-', const {'num', 'int', 'double'}) ||
              _isIntZero(node.operand) ||
              _onlyNegatedFits(node.operand))
            return;
          out.emit(node, '(${out.text(node.operand)})');
        } else if (_isIntZero(node)) {
          return;
        } else if (node is IntegerLiteral &&
            isSdkInterface(node.staticType, const {'double'})) {
          // `(-(1))` is an int expression, which a double context rejects;
          // `(-1)` stays a literal that the context converts to a double.
          out.emit(node, '(-${out.text(node)})');
        } else {
          out.emit(node, '(-(${out.text(node)}))');
        }
      });
}

/// The minimum int literal `-9223372036854775808` has no positive int form.
bool _onlyNegatedFits(Expression operand) =>
    operand is IntegerLiteral &&
    isSdkInterface(operand.staticType, const {'int'}) &&
    operand.parseIntValue(negated: false) == null;

/// An int zero equals its negation on the VM, so adding or removing a minus
/// is always equivalent. Double zeros are kept: 1 / -0.0 is -Infinity.
bool _isIntZero(Expression node) =>
    node is IntegerLiteral &&
    isSdkInterface(node.staticType, const {'int'}) &&
    node.parseIntValue(negated: false) == 0;
