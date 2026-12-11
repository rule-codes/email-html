#if EmailHTMLRendering
    public import Email
    public import Email_HTML
    import HTML
    import HTML_CSS

    extension Email.HTML.Stack {
        @frozen public enum Alignment: Sendable, Hashable, CaseIterable {
            case start
            case center
            case end
        }
    }

    extension Email.HTML.Stack.Alignment {
        public var textAlign: String {
            switch self {
            case .start: "start"
            case .center: "center"
            case .end: "end"
            }
        }
    }
#endif
