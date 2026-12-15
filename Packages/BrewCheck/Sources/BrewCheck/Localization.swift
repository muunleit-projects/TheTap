import Foundation

/// Looks up the texts of this package in `Resources/Localizable.xcstrings`.
/// The key is the German text. Without `language` the language of the app
/// is used; with it (e.g. "de" or "en") that language, so tests and the CLI do
/// not depend on the language of the Mac.
enum Localization {
    /// The `.lproj` bundle of `language`, or the package bundle itself if there is none.
    static func bundle(for language: String?) -> Bundle {
        guard let language,
            let url = Bundle.module.url(forResource: language, withExtension: "lproj"),
            let bundle = Bundle(url: url)
        else { return Bundle.module }
        return bundle
    }

    /// The text for `key`. With `arguments` the text is a format string
    /// (`%@` for strings, `%lld` for integers). A missing entry gives the key itself.
    static func text(
        _ key: String, _ arguments: CVarArg..., language: String? = nil
    ) -> String {
        let format = bundle(for: language).localizedString(forKey: key, value: key, table: nil)
        return arguments.isEmpty ? format : String(format: format, arguments: arguments)
    }
}
