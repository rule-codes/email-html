#if EmailHTMLRendering
    public import CSS_Theming
    public import Email
    public import Email_HTML
    public import HTML
    import HTML_CSS

    extension Email.HTML {
        public struct Paragraph<Content: HTML::HTML.View>: HTML::HTML.View {
            public let size: Size
            public let content: Content

            var _font: CSS_Theming::Font?
            var _color: DarkModeColor?
            var _paddingBottom: Email.HTML.Spacing?

            public init(
                _ size: Size = .regular,
                @HTML::HTML.Builder content: () -> Content
            ) {
                self.size = size
                self.content = content()
            }
        }
    }

    extension Email.HTML.Paragraph {
        public func font(_ font: CSS_Theming::Font) -> Self {
            var copy = self
            copy._font = font
            return copy
        }

        public func color(_ color: DarkModeColor) -> Self {
            var copy = self
            copy._color = color
            return copy
        }

        public func padding(bottom: Email.HTML.Spacing) -> Self {
            var copy = self
            copy._paddingBottom = bottom
            return copy
        }

        public var body: some HTML::HTML.View {
            HTML.p { content }
                .css
                .font(_font ?? size.font)
                .color(_color ?? .text.primary)
                .padding(bottom: _paddingBottom?.length)
                .inlineStyle("margin", "0")
        }
    }
#endif
