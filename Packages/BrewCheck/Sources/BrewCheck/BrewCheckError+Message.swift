extension BrewCheckError {
    /// Short description for the user, shared by the CLI and the app, in the
    /// language of the app. Details (command, exit code, output) belong in the
    /// log, not here.
    public var userMessage: String { message(in: nil) }

    /// Like `userMessage`, but in a fixed language ("de" or "en"); `nil` means
    /// the language of the app.
    public func message(in language: String?) -> String {
        switch self {
        case .brewNotFound:
            return Localization.text(
                "Homebrew nicht gefunden. Erwartet unter /opt/homebrew oder /usr/local.",
                language: language)
        case .timedOut:
            return Localization.text(
                "brew hat nicht rechtzeitig geantwortet. Neuer Versuch folgt.", language: language)
        case .commandFailed:
            return Localization.text("brew meldet einen Fehler. Details im Log.", language: language)
        case .invalidJSON:
            return Localization.text(
                "Unerwartete Antwort von brew. Details im Log.", language: language)
        case .cancelled:
            return Localization.text("Die Prüfung wurde abgebrochen.", language: language)
        }
    }
}
