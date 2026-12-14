import AppKit
import CoreText
import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable, Codable {
    case chinese = "zh"
    case english = "en"

    var folderName: String {
        switch self {
        case .chinese: return "Chinese"
        case .english: return "English"
        }
    }
}

final class ResourceLoader {
    static let shared = ResourceLoader()

    private let imageCache: NSCache<NSString, NSImage> = {
        let cache = NSCache<NSString, NSImage>()
        cache.countLimit = 24
        return cache
    }()
    private(set) var numberFontName: String = "HelveticaNeue-CondensedBold"
    private(set) var spacingFontName: String = "HelveticaNeue-Bold"
    private var fontsRegistered = false

    private lazy var resourcesBaseURL: URL? = {
        // 1. Standalone .app bundle (Contents/Resources/Resources)
        if let mainRes = Bundle.main.resourceURL {
            let nested = mainRes.appendingPathComponent("Resources")
            if FileManager.default.fileExists(atPath: nested.path) {
                return nested
            }
            if FileManager.default.fileExists(atPath: mainRes.appendingPathComponent("Image").path) {
                return mainRes
            }
        }
        // 2. SwiftPM Bundle.module
        if let modRes = Bundle.module.resourceURL {
            let nested = modRes.appendingPathComponent("Resources")
            if FileManager.default.fileExists(atPath: nested.path) {
                return nested
            }
            if FileManager.default.fileExists(atPath: modRes.appendingPathComponent("Image").path) {
                return modRes
            }
        }
        return nil
    }()

    private init() {
        registerFonts()
    }

    func url(for relativePath: String) -> URL? {
        guard let base = resourcesBaseURL else { return nil }
        let fileURL = base.appendingPathComponent(relativePath)
        return FileManager.default.fileExists(atPath: fileURL.path) ? fileURL : nil
    }

    func registerFonts() {
        guard !fontsRegistered else { return }
        fontsRegistered = true

        if let numURL = url(for: "Font/MaybeCuteFont-Number.otf") {
            CTFontManagerRegisterFontsForURL(numURL as CFURL, .process, nil)
            if let psName = extractPostScriptName(from: numURL) {
                numberFontName = psName
            }
        }

        if let spacingURL = url(for: "Font/MaybeCuteFont-IncreaseSpacing.otf") {
            CTFontManagerRegisterFontsForURL(spacingURL as CFURL, .process, nil)
            if let psName = extractPostScriptName(from: spacingURL) {
                spacingFontName = psName
            }
        }
    }

    private func extractPostScriptName(from url: URL) -> String? {
        guard let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
              let first = descriptors.first,
              let name = CTFontDescriptorCopyAttribute(first, kCTFontNameAttribute) as? String else {
            return nil
        }
        return name
    }

    func nsImage(_ relativePath: String) -> NSImage {
        let key = relativePath as NSString
        if let cached = imageCache.object(forKey: key) {
            return cached
        }
        if let fileURL = url(for: relativePath), let image = NSImage(contentsOf: fileURL) {
            imageCache.setObject(image, forKey: key)
            return image
        }
        return NSImage()
    }

    func clearImageCache() {
        imageCache.removeAllObjects()
    }

    func localizedTextImage(_ name: String, language: AppLanguage) -> NSImage {
        nsImage("Image/Text/\(language.folderName)/\(name).png")
    }

    func numberFont(size: CGFloat) -> Font {
        Font.custom(numberFontName, size: size)
    }

    func numberNSFont(size: CGFloat) -> NSFont {
        NSFont(name: numberFontName, size: size) ?? NSFont.monospacedDigitSystemFont(ofSize: size, weight: .bold)
    }

    func spacingFont(size: CGFloat) -> Font {
        Font.custom(spacingFontName, size: size)
    }
}
