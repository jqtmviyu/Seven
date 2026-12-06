import AppKit
import SwiftUI

/// Seven's design tokens: single source of truth for typography, spacing, corner radii, motion, and icon sizes.
/// Both the panel (AppKit) and Settings/History (SwiftUI) read from here; avoid hardcoding font sizes or durations elsewhere.
/// Principles:
/// 1. Content first, chrome recedes: source text and results use content typography; controls and timings use secondary color.
/// 2. Accent color signals interactive state (pinned, success, selected, focused); errors and warnings use semantic colors. Brand and feature icons may use distinct identity colors.
/// 3. Motion only answers "did it register?" and "did the state change?".
enum Design {
    enum Onboarding {
        static let contentSize = NSSize(width: 480, height: 440)
        static let welcomeFont = Font.system(size: 22, weight: .semibold)
        static let appIconSize: CGFloat = 120
        static let eyeResponse: TimeInterval = 0.10
        static let headResponse: TimeInterval = 0.24
        static let rowIconWidth: CGFloat = 22
        static let primaryLabelWidth: CGFloat = 84
    }

    /// Metrics for the permission guide popover, anchored to the authorization pane's content column.
    enum PermissionGuide {
        static let width: CGFloat = 420
        static let sidebarWidth: CGFloat = 230
        static let minimumWidth: CGFloat = 240
        static let radius: CGFloat = 18
        static let cardRadius: CGFloat = 16
        static let cardInset: CGFloat = 6
        static let headerSpacing: CGFloat = 3
        static let contentSpacing: CGFloat = 6
        static let cardHeight: CGFloat = 48
        static let iconSize: CGFloat = 32
        static let headingFont = Font.system(size: 14)
        static let actionFont = Font.system(size: 15, weight: .semibold)
        static let closeFont = Font.system(size: 15, weight: .semibold)
        static let dragLabelFont = Font.system(size: 8, weight: .light)
        static let launchDuration: TimeInterval = 0.72
        static let wiggleAngle: Double = 12
        static let wiggleStep: TimeInterval = 0.22
    }

    // MARK: Typography

    enum Text {
        /// Extra line spacing within history body paragraphs, independent of inter-view layout spacing.
        static let bodyLineSpacing: CGFloat = 4

        /// Source text, card results, and history body.
        case content
        /// Card titles and language names: same size as label with one step lighter weight so source text and results stand out.
        case title
        /// Labels requiring tactile weight, such as keycaps.
        case label
        /// Standard settings row titles and values: 13pt regular, without inheriting label's semibold weight.
        case settingsRow
        /// Dictionary section headers, errors, and action hints.
        case body
        /// Dictionary auxiliary metadata: 12pt medium.
        case dictionaryAuxiliary
        /// Bilingual example sentence body: 14pt regular.
        case dictionaryExample
        /// Metadata captions such as latency, character count, examples, and tags.
        case note
        /// Tabular-aligned numbers: latency and character count.
        case noteDigits
        case bodyDigits
        /// Monospaced text such as diagnostic logs.
        case code
        /// Dictionary headword.
        case headword
        case sectionTitle
        case settingsPageTitle

        var size: CGFloat {
            switch self {
            case .content: return 16
            case .dictionaryExample: return 14
            case .settingsPageTitle: return 15
            case .title, .label, .settingsRow: return 13
            case .body, .bodyDigits, .dictionaryAuxiliary: return 12
            case .note, .noteDigits, .code: return 11
            case .headword: return 20
            case .sectionTitle: return 17
            }
        }

        var weight: NSFont.Weight {
            switch self {
            case .title, .dictionaryAuxiliary: return .medium
            case .label, .headword, .sectionTitle: return .semibold
            case .settingsPageTitle: return .bold
            case .bodyDigits: return .medium
            default: return .regular
            }
        }

        var nsFont: NSFont {
            switch self {
            case .noteDigits, .bodyDigits: return .monospacedDigitSystemFont(ofSize: size, weight: weight)
            case .code: return .monospacedSystemFont(ofSize: size, weight: weight)
            default: return .systemFont(ofSize: size, weight: weight)
            }
        }

        var font: Font {
            switch self {
            case .noteDigits, .bodyDigits: return .system(size: size, weight: swiftUIWeight).monospacedDigit()
            case .code: return .system(size: size, weight: swiftUIWeight, design: .monospaced)
            default: return .system(size: size, weight: swiftUIWeight)
            }
        }

        private var swiftUIWeight: Font.Weight {
            switch weight {
            case .medium: return .medium
            case .semibold: return .semibold
            case .bold: return .bold
            default: return .regular
            }
        }
    }

    // MARK: Layout: Rhythm Scale & Native Alignment

    enum Space {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
        /// Horizontal inset inside containers: text in input fields, cards, and banners starts here along a shared leading edge.
        static let blockInset: CGFloat = m
        /// Trailing margin for icon buttons inside containers; buttons include ~5 pt internal padding, matching blockInset visually.
        static let iconButtonEdge: CGFloat = s
    }

    /// Alignment metrics matching native macOS forms (not snapped to the rhythm scale); shared by Settings and History.
    enum Layout {
        static let dividerWidth: CGFloat = 1
        static let pageInset: CGFloat = 20
        static let cardInset: CGFloat = 10
    }

    enum History {
        static let windowSize = NSSize(width: 860, height: 600)
        static let minimumSize = NSSize(width: 720, height: 500)
        static let sidebarMinimum: CGFloat = 220
        static let sidebarIdeal: CGFloat = 250
        static let sidebarMaximum: CGFloat = 320
    }

    /// Dictionary phonetic row: reserves clickable area for the native audio button and keeps alignment after wrapping.
    enum Dictionary {
        static let pronunciationButtonSize: CGFloat = 26
        static let pronunciationIndent = Space.xl
    }

    /// Settings layout; service pane outer margins align with the actual card edges of a native grouped Form.
    enum ShortcutRecorder {
        static let width:CGFloat=280
        static let keycapsHeight:CGFloat=34
        static let shakeDistance:CGFloat=6
    }

    enum Settings {
        static let toolbarKeyWidth: CGFloat = 100
        static let toolbarVisibilityWidth: CGFloat = 48

        /// Swatch icon size in the native theme menu.
        static let themeSwatchWidth: CGFloat = 24
        static let themeSwatchHeight: CGFloat = 16
        static let themeSwatchButtonGap: CGFloat = 4
        /// Translation panel thumbnail in each color mode tile, and the ring marking the selected tile.
        static let appearanceTileSize = CGSize(width: 80, height: 50)
        static let appearanceTileRing: CGFloat = 3

        /// Compact native list row height matching macOS Preferred Languages.
        static let commonLanguageRowHeight: CGFloat = 24
        static let commonLanguageDescriptionHeight: CGFloat = 36
        static let commonLanguageActionsHeight: CGFloat = 28
        static let languageAdditionWidth: CGFloat = 516
        static let languageAdditionHeight: CGFloat = 400
        /// Matches margins, section spacing, and plain list text indentation of the system Add Preferred Language sheet.
        static let languageAdditionInset: CGFloat = 20
        static let languageAdditionHeaderSpacing: CGFloat = 8
        /// Symmetric vertical padding around action buttons.
        static let languageAdditionActionsSpacing: CGFloat = 14
        static let languageAdditionRowInset: CGFloat = 14
        static let languageAdditionButtonLabelWidth: CGFloat = 46
        static let languageSearchWidth: CGFloat = 160
        /// Localized language name column starts at 40% of list width.
        static let commonLanguageNativeColumnRatio: CGFloat = 0.4
        /// Horizontal row inset inside native grouped Form cards.
        static let commonLanguageCardInset = Layout.cardInset
        static let pageHorizontalInset = Layout.pageInset
        /// Unified toolbar already adds 8pt padding outside navigation items.
        static let toolbarTitleLeadingPadding = pageHorizontalInset - Space.s
        /// Preserves the 4pt top inset of grouped Form.
        static let formTopMarginAdjustment = -Space.l
        static let providerGridWidth: CGFloat = 320
        static let secondaryListWidth: CGFloat = 220
        static let secondaryRowHeight: CGFloat = 32
        static let listActionSize: CGFloat = 48
        static let controlHeight: CGFloat = 24
        /// Prompt editor has a fixed height equal to twice the original three-line default, scrolling internally.
        static let promptEditorHeight: CGFloat = 112
        static let segmentedThumbInset: CGFloat = 1
        static let actionRowHeight: CGFloat = 28
        static var rowFont: Font { Design.Text.settingsRow.font }
        static var groupFont: Font { Design.Text.label.font }
        static var groupNSFont: NSFont { Design.Text.label.nsFont }
        static var controlFont: NSFont { NSFont.systemFont(ofSize: NSFont.systemFontSize(for: .regular)) }
        static var controlTextFont: Font { Font(controlFont) }
        static let logMinimumHeight: CGFloat = 240
        /// Continuous rounded-square badge and inner glyph for sidebar feature icons.
        static let sidebarIconSize: CGFloat = 20
        static let sidebarIconRadius: CGFloat = 5.5
        static let sidebarIconBorderWidth: CGFloat = 0.5
        static let sidebarSymbolSize: CGFloat = 12
        /// Scale up narrower book and pin glyphs to match the visual weight of sibling symbols.
        static let sidebarLargeSymbolSize: CGFloat = 13
        static let sidebarIconShadowRadius: CGFloat = 1.2
        static let sidebarIconShadowOffset: CGFloat = 1
        static let navigationWidth: CGFloat = 180
        static let windowWidth: CGFloat = 820
        static let minimumHeight: CGFloat = 560
        static let maximumHeight: CGFloat = 900
        static let sliderWidth: CGFloat = 168
    }








    /// Reusable sliding segmented control: content stays fixed while only the selection capsule moves.
    enum Segmented {
        /// Two explicit size tiers: 24pt to align with native controls in Settings rows, and 28pt for roomier toolbars.
        enum Size {
            case compact, regular
            var height: CGFloat { self == .compact ? Settings.controlHeight : Segmented.height }
            var horizontalInset: CGFloat { self == .compact ? compactHorizontalInset : Segmented.horizontalInset }
            var radius: CGFloat { self == .compact ? compactRadius : Segmented.radius }
        }
        static let compactHorizontalInset: CGFloat = 8
        static let compactRadius: CGFloat = 7
        static let height: CGFloat = 28
        static let horizontalInset: CGFloat = 10
        static let thumbInset: CGFloat = 2
        static let radius: CGFloat = 9
        static let contentGap: CGFloat = 5
        static let iconSize: CGFloat = 17
        /// Background/border styling for the Aa text-style preview; glyph always uses the standard SF textformat symbol.
        static let textStyleIconSize: CGFloat = 14
        /// Each text-style segment is 38pt wide, adding 2pt of extra padding on each side over default content width.
        static let textStyleSegmentWidth: CGFloat = 38
        static let symbolBadgeInset: CGFloat = 3
        static let symbolBadgeHeight: CGFloat = 17
        static let symbolBadgeRadius: CGFloat = 4
        static let symbolBadgeLineWidth: CGFloat = 1.5
        static let font = Text.settingsRow.nsFont
    }

    // MARK: Corner Radius

    enum Radius {
        /// Input fields, language bar, and cards.
        static let block: CGFloat = 8
        /// Small controls and keycaps.
        static let control: CGFloat = 5
        /// Corner radius ratio for service brand icons relative to side length, matching macOS app icons.
        static let brandTileRatio: CGFloat = 0.225
    }

    /// In-place status capsule; fixed height, width adapts to the status text.
    enum ReplacementHUD {
        static let height: CGFloat = 30
        static let resultHold: TimeInterval = 1.5
        static let maximumWidth: CGFloat = 360
        static let orbSize: CGFloat = 20
        static let frameInterval: TimeInterval = 1.0 / 30
        static let shimmerDuration: TimeInterval = 1
        static let shimmerSpread: CGFloat = 0.24
        static let shimmerConcentration: CGFloat = 1.5
        static let cornerRadius: CGFloat = height / 2
        static let borderWidth: CGFloat = 0.5
    }

    // MARK: Motion

    enum Motion {
        /// Icon swaps, crossfades, and press feedback.
        static let fast: TimeInterval = 0.15
        /// Expand/collapse, height changes, and rotation.
        static let standard: TimeInterval = 0.24
        /// Hold duration for success feedback.
        static let hold: TimeInterval = 1.2
        /// Delay before auto-closing the popover after recording a shortcut.
        static let settle: TimeInterval = 0.6
        /// Duration for tracking height as streamed text grows (frame-by-frame tracking, not a transition; higher values lag).
        static let follow: TimeInterval = 0.10
        /// Frame interval for speaker wave animation (playback cadence, not a transition).
        static let speakerFrame: TimeInterval = 0.35

        static var reduced: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
    }

    // MARK: Icons

    enum Icon {
        /// Tool and card action buttons.
        static let action: CGFloat = 16
        /// Fixed hit target for card actions to preserve layout during icon or feedback changes.
        static let cardActionSize: CGFloat = 26
        /// Small icons such as disclosure chevrons.
        static let small: CGFloat = 11
        /// Up/down chevrons for pop-up menus.
        static let tiny: CGFloat = 9
        /// Empty-state illustration.
        static let hero: CGFloat = 30
        /// Service brand icon (rounded square).
        static let brand: CGFloat = 20

        /// Custom symbols bundled with Seven (`Resources/Symbols.xcassets`, compiled into the app by actool during packaging).
        /// Swap languages: right-over-left harpoons (⇌).
        static let swapLanguages = "seven.swap"

        /// Fallback system symbol used when the custom symbol is unavailable (e.g. running tests without packaging).
        /// `translate` first ships in macOS 14.4; earlier macOS 14 releases show the closest older symbol.
        private static let customFallbacks = [
            swapLanguages: "arrow.left.arrow.right", "translate": "character.bubble"
        ]

        /// Resolves a symbol by name: checks system SF Symbols first, then Seven's bundled custom symbols, and finally falls back to a system symbol.
        static func symbol(_ name: String, description: String? = nil, tint: NSColor? = nil) -> NSImage? {
            let image = NSImage(systemSymbolName: name, accessibilityDescription: description)
                ?? NSImage(symbolName: name, bundle: .main, variableValue: 0)
                ?? customFallbacks[name].flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: description) }
            guard let tint, let colored = image?.withSymbolConfiguration(.init(paletteColors: [tint])) else { return image }
            // Native segmented controls re-tint template images with the system color; preserve the configured symbol palette.
            colored.isTemplate = false
            return colored
        }
    }

    enum Palette {
        /// Third-party service brand colors (hex RGB) for service icons only; do not use for Seven's own UI.
        static func brand(_ rgb: UInt32) -> NSColor { ThemePalette.rgb(rgb) }
    }

    // MARK: Opacity

    enum Opacity {
        /// Disabled controls, inactive states, and placeholder content.
        static let disabled: CGFloat = 0.4
    }

    // MARK: Keycaps

    enum Keycap {
        static let radius = Radius.control
        static let spacing = Space.xs
        static let strokeWidth: CGFloat = 1
    }
}
