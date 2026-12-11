#if EmailHTMLRendering
    public import Email
    public import Email_HTML
    public import HTML
    import HTML_CSS

    extension Email.HTML {
        @frozen public enum Spacing: Sendable, Hashable, CaseIterable {
            case extraSmall
            case small
            case medium
            case large
            case extraLarge
        }
    }

    extension Email.HTML.Spacing {
        public var length: W3C.CSS.LengthPercentage {
            switch self {
            case .extraSmall: .rem(0.5)
            case .small: .rem(0.75)
            case .medium: .rem(1.5)
            case .large: .rem(3)
            case .extraLarge: .rem(6)
            }
        }
    }
#endif
