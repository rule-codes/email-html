#if EmailHTMLRendering
    public import CSS_Theming
    public import Email
    public import Email_HTML
    import HTML
    import HTML_CSS

    extension Email.HTML.Paragraph {
        public enum Size: Sendable, Hashable, CaseIterable {
            case regular

            case small
        }
    }

    extension Email.HTML.Paragraph.Size {
        public var font: CSS_Theming::Font {
            switch self {
            case .regular: .body
            case .small: .footnote
            }
        }
    }
#endif
