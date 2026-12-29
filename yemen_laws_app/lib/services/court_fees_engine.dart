/// Court-fee rules under Yemeni Law No. (26) of 2013 as amended by
/// Law No. (3) of 2022. Amounts are in Yemeni rials (YER).
enum ClaimDomain { civil, commercial, administrative }

enum CourtFeeKind {
  nonValuableClaim,
  personalStatusGeneral,
  alimonyExempt,
  maritalRightsExempt,
  marriageDissolutionExempt,
  lineageExempt,
  guardianshipExempt,
  appeal,
  reconsideration,
  cassationStay,
  constitutionalChallenge,
  correctionOrInterpretation,
  remandWithoutNewFee,
  executionRequest,
  executionObjection,
  auction,
  certifiedCopy,
  dateCertification,
  merchantBookCertification,
  fileInspection,
  publication,
  partyNotice,
  courtInspectionOrWitnessOrOathOrExpert,
  restoreRemovedCase,
  expediteAfterStay,
  specialAnnouncement,
  guarantorJoinder,
  provisionalOrPrecautionaryMeasure,
  orderForPayment,
  stopExecutionPendingReconsideration,
  minorTradePermission,
  withdrawMinorRepresentativeAuthorization,
  releaseGoodsMortgageDeed,
  protesto,
  expertInspectionOfSale,
  bankruptcyCreditorJoinder,
  bankruptcyDebtorPetition,
  bankruptcyCreditorPetition,
  bankruptcySettlementOrCancellation,
  bankruptcyReplaceTemporaryTrustee,
  bankruptcyExtension,
  bankruptcyPublication,
  bankruptcyCreditorClaim,
  bankruptcyExecutionOrInspectionOrDetention,
  bankruptcyMeetingNotice,
}

class CourtFeeRule {
  final CourtFeeKind kind;
  final String label;
  final int amountYER;
  final int article;
  final String? note;
  final bool exempt;

  const CourtFeeRule(
    this.kind,
    this.label,
    this.amountYER,
    this.article, {
    this.note,
    this.exempt = false,
  });
}

const courtFeeRules = <CourtFeeRule>[
  CourtFeeRule(CourtFeeKind.nonValuableClaim, 'دعوى مدنية أو تجارية أو إدارية غير قابلة للتقدير القيمي', 5000, 10,
      note: 'تشمل: صحة التوقيع، التسليم، حقوق الامتياز، التزوير الأصلية، الأوامر على العرائض، حقوق الارتفاق، وقف قرار الفصل أو الإعادة للعمل، الإخلاء دون فسخ العقد، إثبات الوقائع القانونية، الطعن في القرارات الإدارية، والحسابات غير المحدودة.'),
  CourtFeeRule(CourtFeeKind.personalStatusGeneral, 'دعوى أو طلب أحوال شخصية خاضع للرسم', 1000, 13),
  CourtFeeRule(CourtFeeKind.alimonyExempt, 'دعوى نفقة', 0, 14, exempt: true),
  CourtFeeRule(CourtFeeKind.maritalRightsExempt, 'دعوى حقوق زوجية', 0, 14, exempt: true),
  CourtFeeRule(CourtFeeKind.marriageDissolutionExempt, 'دعوى تطليق أو فسخ زواج أو خلع أو رجعة أو تفريق', 0, 14, exempt: true),
  CourtFeeRule(CourtFeeKind.lineageExempt, 'دعوى إثبات النسب أو إنكاره أو المنازعة في الإقرار به', 0, 14, exempt: true),
  CourtFeeRule(CourtFeeKind.guardianshipExempt, 'طلب متعلق بالوصاية أو الولاية على الصغير', 0, 14, exempt: true),
  CourtFeeRule(CourtFeeKind.restoreRemovedCase, 'طلب إعادة الدعوى المستبعدة من جدول المحكمة', 3000, 15),
  CourtFeeRule(CourtFeeKind.expediteAfterStay, 'طلب تعجيل الدعوى بعد انقطاع سير الخصومة أو وقفها', 3000, 15),
  CourtFeeRule(CourtFeeKind.specialAnnouncement, 'طلب إعلان أشخاص غير المعلن إليهم عند رفع الدعوى', 3000, 15),
  CourtFeeRule(CourtFeeKind.guarantorJoinder, 'طلب إدخال ضامن للخصم في الدعوى', 3000, 15),
  CourtFeeRule(CourtFeeKind.provisionalOrPrecautionaryMeasure, 'طلب اتخاذ إجراء وقتي أو تحفظي', 3000, 15),
  CourtFeeRule(CourtFeeKind.orderForPayment, 'طلب أمر أداء الحقوق', 3000, 15),
  CourtFeeRule(CourtFeeKind.stopExecutionPendingReconsideration, 'طلب إيقاف التنفيذ لحين البت في إعادة النظر', 3000, 15),
  CourtFeeRule(CourtFeeKind.minorTradePermission, 'طلب منع القاصر من التجارة أو الإذن له بمزاولتها', 3000, 15),
  CourtFeeRule(CourtFeeKind.withdrawMinorRepresentativeAuthorization, 'طلب سحب التفويض من النائب عن القاصر', 3000, 15),
  CourtFeeRule(CourtFeeKind.releaseGoodsMortgageDeed, 'طلب استلام صك رهن البضائع', 3000, 15),
  CourtFeeRule(CourtFeeKind.protesto, 'طلب اعتراض عدم الدفع أو القبول (بروتستو)', 3000, 15,
      note: 'يتعدد الرسم بتعدد الأشخاص المقدم بشأنهم صك الدين.'),
  CourtFeeRule(CourtFeeKind.expertInspectionOfSale, 'طلب تعيين خبير للكشف على المبيع وتقدير القيمة', 3000, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyCreditorJoinder, 'طلب الدائن إدخاله في تفليسة المدين', 300, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyDebtorPetition, 'طلب الإفلاس المقدم من المدين', 300, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyCreditorPetition, 'طلب الإفلاس المقدم من الدائن', 1000, 15),
  CourtFeeRule(CourtFeeKind.bankruptcySettlementOrCancellation, 'طلب التخالص أو إلغاء حكم الإفلاس', 300, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyReplaceTemporaryTrustee, 'طلب عزل المدير المؤقت للتفليسة أو تعيين بديل أو ضم آخر', 300, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyExtension, 'طلب مهلة لسحب طلب الإفلاس', 300, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyPublication, 'نشر إعلان أو تنبيه في الصحف الرسمية بأمر المحكمة', 300, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyCreditorClaim, 'طلب الدائن إثبات طلبه في التفليسة', 200, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyExecutionOrInspectionOrDetention, 'طلب تنفيذ أمر أو تفتيش أو حبس في إجراءات الإفلاس', 200, 15),
  CourtFeeRule(CourtFeeKind.bankruptcyMeetingNotice, 'إعلان الدائن المدين باجتماع أو جلسة', 200, 15),
  CourtFeeRule(CourtFeeKind.certifiedCopy, 'استخراج صورة رسمية أو شهادة أو صورة محضر جلسة', 50, 16,
      note: 'الرسم عن كل صورة.'),
  CourtFeeRule(CourtFeeKind.dateCertification, 'التأشير لإثبات التاريخ', 100, 17),
  CourtFeeRule(CourtFeeKind.merchantBookCertification, 'التأشير على دفتر من دفاتر التجار', 200, 17),
  CourtFeeRule(CourtFeeKind.fileInspection, 'الاطلاع على الأوراق والسجلات لغير الخصوم ووكلائهم', 100, 18,
      note: 'لا يستحق هذا الرسم على اطلاع الخصوم أو وكلائهم على أوراق دعوى منظورة.'),
  CourtFeeRule(CourtFeeKind.executionRequest, 'طلب تنفيذ حكم أو أمر قابل للتنفيذ', 1000, 19),
  CourtFeeRule(CourtFeeKind.executionObjection, 'إشكال في التنفيذ', 5000, 19),
  CourtFeeRule(CourtFeeKind.auction, 'طلب البيع بالمزاد العلني', 1000, 20),
  CourtFeeRule(CourtFeeKind.publication, 'طلب النشر أو اللصق', 100, 21),
  CourtFeeRule(CourtFeeKind.partyNotice, 'إعلان يطلبه الخصم أثناء سير الدعوى', 100, 22,
      note: 'لا رسم على إعلانات رفع الدعوى أو الإعلانات اللازمة لتنفيذ الحكم القابل له.'),
  CourtFeeRule(CourtFeeKind.courtInspectionOrWitnessOrOathOrExpert, 'طلب انتقال أو معاينة أو سماع شهادة أو تحليف يمين أو تعيين خبير', 500, 23),
  CourtFeeRule(CourtFeeKind.appeal, 'طعن في حكم (استئناف أو نقض)', 1000, 24),
  CourtFeeRule(CourtFeeKind.reconsideration, 'طلب إعادة النظر', 2000, 24),
  CourtFeeRule(CourtFeeKind.cassationStay, 'طلب وقف تنفيذ الحكم مع الطعن بالنقض', 500, 25),
  CourtFeeRule(CourtFeeKind.remandWithoutNewFee, 'إرجاع القضية إلى المحكمة التي أصدرت الحكم', 0, 26, exempt: true,
      note: 'لا تفرض رسوم جديدة على الإرجاع.'),
  CourtFeeRule(CourtFeeKind.correctionOrInterpretation, 'طلب تصحيح الحكم أو تفسيره', 100, 27),
  CourtFeeRule(CourtFeeKind.constitutionalChallenge, 'طعن دستوري', 3000, 28),
];

CourtFeeRule ruleFor(CourtFeeKind kind) =>
    courtFeeRules.firstWhere((rule) => rule.kind == kind);

const valueBasedFeeStatus =
    'يُحسب الرسم وفق شرائح المادة (5) المعدلة بالقانون رقم (3) لسنة 2022م.';

class ValueBasedFeeResult {
  final double claimValueYER;
  final double feeYER;
  final ClaimDomain domain;

  const ValueBasedFeeResult({
    required this.claimValueYER,
    required this.feeYER,
    required this.domain,
  });
}

/// Progressive application of the four statutory bands in amended Article 5.
/// The 200,000 YER ceiling applies to civil claims only, as stated in Article 5(2).
ValueBasedFeeResult calculateValueBasedFee({
  required double claimAmount,
  required ClaimDomain domain,
  double exchangeRateToYER = 1,
}) {
  if (!claimAmount.isFinite || claimAmount <= 0) {
    throw ArgumentError.value(claimAmount, 'claimAmount', 'يجب إدخال قيمة موجبة.');
  }
  if (!exchangeRateToYER.isFinite || exchangeRateToYER <= 0) {
    throw ArgumentError.value(
      exchangeRateToYER,
      'exchangeRateToYER',
      'يجب إدخال سعر صرف موجب ومعتمد.',
    );
  }

  final valueYER = claimAmount * exchangeRateToYER;
  if (!valueYER.isFinite || valueYER <= 0) {
    throw ArgumentError('قيمة الدعوى بعد التحويل غير صالحة.');
  }

  double fee;
  if (domain == ClaimDomain.commercial) {
    // Article 5(2) expressly applies cumulative slabs to civil and
    // administrative disputes. Commercial disputes use the applicable
    // percentage band against the full claim value under Article 5(1).
    final rate = valueYER <= 10000000
        ? 0.01
        : valueYER <= 100000000
            ? 0.005
            : valueYER <= 200000000
                ? 0.0025
                : 0.001;
    fee = valueYER * rate;
  } else {
    var remaining = valueYER;
    fee = 0.0;

    final firstBand = remaining.clamp(0.0, 10000000.0).toDouble();
    fee += firstBand * 0.01;
    remaining -= firstBand;

    final secondBand = remaining.clamp(0.0, 90000000.0).toDouble();
    fee += secondBand * 0.005;
    remaining -= secondBand;

    final thirdBand = remaining.clamp(0.0, 100000000.0).toDouble();
    fee += thirdBand * 0.0025;
    remaining -= thirdBand;

    if (remaining > 0) {
      fee += remaining * 0.001;
    }
  }

  if (fee < 5000) fee = 5000;
  if (domain == ClaimDomain.civil && fee > 200000) {
    fee = 200000;
  }

  return ValueBasedFeeResult(
    claimValueYER: valueYER,
    feeYER: fee,
    domain: domain,
  );
}


/// Article 15(2)(k): one percent of assets estimated as distributable
/// to unsecured creditors when a settlement is approved outside court.
double calculateBankruptcySettlementDistributionFee({
  required double distributableAssetsYER,
}) {
  if (!distributableAssetsYER.isFinite || distributableAssetsYER < 0) {
    throw ArgumentError.value(
      distributableAssetsYER,
      'distributableAssetsYER',
      'يجب إدخال قيمة أصول صحيحة غير سالبة.',
    );
  }
  return distributableAssetsYER * 0.01;
}

/// Article 15(2)(l): the relative fee is calculated on net assets converted
/// to cash by applying the Article 5 bands (Article 6 calculation basis).
double calculateBankruptcyOfficialTrusteeFee({
  required double netAssetsYER,
}) {
  if (!netAssetsYER.isFinite || netAssetsYER < 0) {
    throw ArgumentError.value(
      netAssetsYER,
      'netAssetsYER',
      'يجب إدخال صافي أصول صحيح غير سالب.',
    );
  }
  if (netAssetsYER == 0) return 0;
  return calculateValueBasedFee(
    claimAmount: netAssetsYER,
    domain: ClaimDomain.commercial,
  ).feeYER;
}
