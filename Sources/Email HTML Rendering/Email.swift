#if EmailHTMLRendering
    public import Email
    public import Email_HTML
    public import HTML

    extension Email {
        @available(*, deprecated, renamed: "Email.HTML.Document")
        public typealias Document<Content: HTML::HTML.View> = Email.HTML.Document<Content>

        @available(*, deprecated, renamed: "Email.HTML.Header")
        public typealias Header<Content: HTML::HTML.View> = Email.HTML.Header<Content>

        @available(*, deprecated, renamed: "Email.HTML.Link")
        public typealias Link<Label: HTML::HTML.View> = Email.HTML.Link<Label>

        @available(*, deprecated, renamed: "Email.HTML.Paragraph")
        public typealias Paragraph<Content: HTML::HTML.View> = Email.HTML.Paragraph<Content>

        @available(*, deprecated, renamed: "Email.HTML.Spacing")
        public typealias Spacing = Email.HTML.Spacing

        @available(*, deprecated, renamed: "Email.HTML.Stack")
        public typealias VStack<Content: HTML::HTML.View> = Email.HTML.Stack<Content>
    }
#endif
