import 'package:nexo/features/loans/domain/entities/loan.dart';

const int loanBorrowerMaxLength = 60;
const int loanDescriptionMaxLength = 200;
const int loanNotesMaxLength = 500;

bool isValidBorrower(String name) {
  final String trimmed = name.trim();
  return trimmed.isNotEmpty && trimmed.length <= loanBorrowerMaxLength;
}

/// Los préstamos repartidos como se muestran: vencidos, activos (con o sin
/// abonos) y finalizados (recuperados o cancelados), en el orden en que
/// llegan.
typedef LoanSections = ({
  List<Loan> overdue,
  List<Loan> active,
  List<Loan> finished,
});

LoanSections loanSections(List<Loan> loans) => (
  overdue: <Loan>[
    for (final Loan l in loans)
      if (l.status == LoanStatus.overdue) l,
  ],
  active: <Loan>[
    for (final Loan l in loans)
      if (l.status == LoanStatus.active || l.status == LoanStatus.partial) l,
  ],
  finished: <Loan>[
    for (final Loan l in loans)
      if (!l.status.isOpen) l,
  ],
);
