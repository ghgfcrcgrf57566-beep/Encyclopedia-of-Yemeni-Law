enum CourtFeeKind { appeal, cassation, reconsideration, constitutionalChallenge, correctionOrInterpretation, stayExecutionWithCassation, estateDivision, executionRequest, executionObjection, auction, certifiedCopy, inspectionOrExpertOrOath }
class CourtFeeRule {
  final CourtFeeKind kind; final String label; final int amountYER; final int article;
  const CourtFeeRule(this.kind, this.label, this.amountYER, this.article);
}
const courtFeeRules = <CourtFeeRule>[
  CourtFeeRule(CourtFeeKind.appeal, 'استئناف', 1000, 24),
  CourtFeeRule(CourtFeeKind.cassation, 'طعن بالنقض', 1000, 25),
  CourtFeeRule(CourtFeeKind.reconsideration, 'التماس إعادة النظر', 2000, 26),
  CourtFeeRule(CourtFeeKind.constitutionalChallenge, 'طعن دستوري', 3000, 28),
  CourtFeeRule(CourtFeeKind.correctionOrInterpretation, 'تصحيح أو تفسير حكم', 100, 27),
  CourtFeeRule(CourtFeeKind.stayExecutionWithCassation, 'طلب وقف التنفيذ مع الطعن بالنقض', 500, 25),
  CourtFeeRule(CourtFeeKind.estateDivision, 'طلب متعلق بقسمة تركة محددة', 1000, 13),
  CourtFeeRule(CourtFeeKind.executionRequest, 'طلب تنفيذ', 200, 20),
  CourtFeeRule(CourtFeeKind.executionObjection, 'إشكال في التنفيذ', 200, 20),
  CourtFeeRule(CourtFeeKind.auction, 'إجراء بيع بالمزاد', 1000, 21),
  CourtFeeRule(CourtFeeKind.certifiedCopy, 'صورة رسمية', 50, 22),
  CourtFeeRule(CourtFeeKind.inspectionOrExpertOrOath, 'انتقال أو معاينة أو خبير أو يمين', 500, 23),
];
CourtFeeRule ruleFor(CourtFeeKind kind) => courtFeeRules.firstWhere((r) => r.kind == kind);
const valueBasedFeeStatus = 'يلزم اعتماد التفسير القانوني لطريقة تطبيق شرائح المادة (5) قبل إصدار مبلغ نهائي.';
