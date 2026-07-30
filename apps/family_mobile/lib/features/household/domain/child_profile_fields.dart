enum ChildAgeBand {
  zeroToFiveMonths('0_5_MONTHS'),
  sixToElevenMonths('6_11_MONTHS'),
  twelveToSeventeenMonths('12_17_MONTHS'),
  eighteenToTwentyThreeMonths('18_23_MONTHS'),
  twentyFourToThirtyFiveMonths('24_35_MONTHS'),
  thirtySixToFortySevenMonths('36_47_MONTHS'),
  fortyEightToFiftyNineMonths('48_59_MONTHS');

  const ChildAgeBand(this.contractValue);

  final String contractValue;

  static ChildAgeBand? fromContractValue(Object? value) {
    for (final ChildAgeBand candidate in values) {
      if (candidate.contractValue == value) {
        return candidate;
      }
    }
    return null;
  }
}

enum ChildLanguageMode {
  vietnamese('VI'),
  bridgeVietnameseEnglish('BRIDGE_VI_EN'),
  english('EN');

  const ChildLanguageMode(this.contractValue);

  final String contractValue;

  static ChildLanguageMode? fromContractValue(Object? value) {
    for (final ChildLanguageMode candidate in values) {
      if (candidate.contractValue == value) {
        return candidate;
      }
    }
    return null;
  }
}

enum ChildProfileFieldIssue { nicknameTooLong, ageRequired, languageRequired }

final class ChildProfileDraft {
  const ChildProfileDraft({
    this.nickname = '',
    this.ageBand,
    this.languageMode,
  });

  final String nickname;
  final ChildAgeBand? ageBand;
  final ChildLanguageMode? languageMode;

  bool get hasRequiredValues => ageBand != null && languageMode != null;

  ChildProfileDraft copyWith({
    String? nickname,
    ChildAgeBand? ageBand,
    bool clearAgeBand = false,
    ChildLanguageMode? languageMode,
    bool clearLanguageMode = false,
  }) => ChildProfileDraft(
    nickname: nickname ?? this.nickname,
    ageBand: clearAgeBand ? null : ageBand ?? this.ageBand,
    languageMode: clearLanguageMode ? null : languageMode ?? this.languageMode,
  );
}
