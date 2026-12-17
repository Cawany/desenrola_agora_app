import CoreText
import Foundation

/// Registra a Plus Jakarta Sans (arquivos .ttf em `Resources/Fonts`) ao abrir o app.
/// Registrar pelo código evita mexer no Info.plist (chave UIAppFonts).
enum Fontes {
    private static var jaRegistradas = false

    static func registrar() {
        guard !jaRegistradas else { return }
        jaRegistradas = true

        let urls = Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        for url in urls where url.lastPathComponent.hasPrefix("PlusJakartaSans") {
            var erro: Unmanaged<CFError>?
            if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &erro) {
                print("Fontes: não foi possível registrar \(url.lastPathComponent)")
            }
        }
    }
}
