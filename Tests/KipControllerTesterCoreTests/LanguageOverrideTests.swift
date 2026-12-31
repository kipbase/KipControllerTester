import Testing
@testable import KipControllerTesterCore

@MainActor
struct LanguageOverrideTests {
    @Test func hostOverrideTakesPrecedenceAndBumpsRevision() {
        let original = LanguageRevision.shared.override
        defer { AppLanguage.setOverride(original) }

        AppLanguage.setOverride(.english)
        #expect(AppLanguage.selected == .english)
        #expect(CoreL10n.t("中文", "English") == "English")

        let before = LanguageRevision.shared.revision
        AppLanguage.setOverride(.simplifiedChinese)
        #expect(LanguageRevision.shared.revision == before + 1)
        #expect(CoreL10n.t("中文", "English") == "中文")

        AppLanguage.setOverride(nil)
        #expect(LanguageRevision.shared.override == nil)
    }
}
