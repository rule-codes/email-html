#if EmailHTMLRendering
    public import Email
    public import Email_HTML
    public import HTML
    import HTML_CSS

    extension Email.HTML {
        /// Blocks one above the other: a block, not a flex container, whose alignment sets the text alignment of
        /// its content.
        public struct Stack<Content: HTML::HTML.View>: HTML::HTML.View {
            public let alignment: Alignment
            public let content: Content

            var _paddingVertical: Email.HTML.Spacing?
            var _paddingHorizontal: Email.HTML.Spacing?

            public init(
                alignment: Alignment = .start,
                @HTML::HTML.Builder content: () -> Content
            ) {
                self.alignment = alignment
                self.content = content()
            }
        }
    }

    extension Email.HTML.Stack {
        public func padding(
            vertical: Email.HTML.Spacing? = nil,
            horizontal: Email.HTML.Spacing? = nil
        ) -> Self {
            var copy = self
            if let vertical { copy._paddingVertical = vertical }
            if let horizontal { copy._paddingHorizontal = horizontal }
            return copy
        }

        public var body: some HTML::HTML.View {
            HTML.div { content }
                .css
                .padding(
                    vertical: _paddingVertical?.length,
                    horizontal: _paddingHorizontal?.length
                )
                .inlineStyle("display", "block")
                .inlineStyle("text-align", alignment.textAlign)
        }
    }
#endif
