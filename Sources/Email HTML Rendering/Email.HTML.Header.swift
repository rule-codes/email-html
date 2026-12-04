#if EmailHTMLRendering
    public import Email
    public import Email_HTML
    public import HTML
    public import HTML_CSS
    @_spi(DynamicHTML) import HTML_Rendering_Core

    extension Email.HTML {
        public struct Header<Content: HTML::HTML.View>: HTML::HTML.View {
            public let level: Int
            public let content: Content

            var _color: DarkModeColor?
            var _paddingBottom: Email.HTML.Spacing?

            public init(
                _ level: some BinaryInteger,
                @HTML::HTML.Builder content: () -> Content
            ) {
                self.level = Swift.min(Swift.max(Int(clamping: level), 1), 6)
                self.content = content()
            }
        }
    }

    extension Email.HTML.Header {
        public init(@HTML::HTML.Builder content: () -> Content) {
            self.init(3, content: content)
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
            tag("h\(level)") { content }
                .css
                .color(_color ?? .text.primary)
                .padding(bottom: _paddingBottom?.length)
                .inlineStyle("margin", "0")
                .inlineStyle(
                    "font-family",
                    "ui-sans-serif, -apple-system, Helvetica, Arial, sans-serif"
                )
                .inlineStyle("font-size", size)
                .inlineStyle("font-weight", "700")
                .inlineStyle("line-height", "1.2")
        }

        var size: String {
            switch level {
            case 1: "2em"
            case 2: "1.5em"
            case 3: "1.17em"
            case 4: "1em"
            case 5: "0.83em"
            default: "0.67em"
            }
        }
    }
#endif
