#if EmailHTMLRendering
    public import Email
    public import Email_HTML
    public import HTML
    import HTML_CSS

    extension Email.HTML {
        public struct Link<Label: HTML::HTML.View>: HTML::HTML.View {
            public let href: HTML::HTML.Href.Attribute?
            public let label: Label

            var _color: DarkModeColor?
            var _background: DarkModeColor?
            var _paddingBottom: Email.HTML.Spacing?

            public init(
                href: HTML::HTML.Href.Attribute?,
                @HTML::HTML.Builder label: () -> Label
            ) {
                self.href = href
                self.label = label()
            }
        }
    }

    extension Email.HTML.Link {
        public func color(_ color: DarkModeColor) -> Self {
            var copy = self
            copy._color = color
            return copy
        }

        public func background(_ color: DarkModeColor) -> Self {
            var copy = self
            copy._background = color
            return copy
        }

        public func padding(bottom: Email.HTML.Spacing) -> Self {
            var copy = self
            copy._paddingBottom = bottom
            return copy
        }

        public var body: some HTML::HTML.View {

            HTML.div {
                HTML.a(href: href) { label }
                    .css
                    .color(_color ?? .text.primary.reverse())
                    .backgroundColor(_background ?? .background.primary.reverse())
                    .font(.body)
                    .inlineStyle("display", "inline-block")
                    .inlineStyle("padding", "0.75rem 1.5rem")
                    .inlineStyle("border-radius", "0.375rem")
                    .inlineStyle("font-weight", "600")
                    .inlineStyle("text-decoration", "none")
            }
            .css
            .padding(bottom: _paddingBottom?.length)
            .inlineStyle("display", "block")
        }
    }

    extension Email.HTML.Link {
        @available(*, deprecated, renamed: "background(_:)")
        public func backgroundColor(_ color: DarkModeColor) -> Self {
            background(color)
        }
    }
#endif
