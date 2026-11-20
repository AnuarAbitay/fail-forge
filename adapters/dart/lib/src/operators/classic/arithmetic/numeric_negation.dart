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
            isOperandOfPrefix(node, '-'))
          return;
        if (!out.acceptsContext(node)) return;
        if (node is PrefixExpression && node.operator.lexeme == '-') {
          if (!sdkOperator(node.element, '-', const {'num', 'int', 'double'}))
            return;
          out.emit(node, '(${out.text(node.operand)})');
        } else {
          // An int zero equals its negation on the VM, so the mutant is always
          // equivalent. Double zeros are kept: 1 / -0.0 is -Infinity.
          if (node is IntegerLiteral &&
              isSdkInterface(node.staticType, const {'int'}) &&
              node.parseIntValue(negated: false) == 0)
            return;
          out.emit(node, '(-(${out.text(node)}))');
        }
      });
}
