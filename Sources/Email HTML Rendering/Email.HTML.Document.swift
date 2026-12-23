#if EmailHTMLRendering
    public import Email
    public import Email_HTML
    public import HTML
    import HTML_CSS

    extension Email.HTML {
        @frozen public struct Document<Content: HTML::HTML.View>: HTML::HTML.Document.`Protocol` {
            public let preheader: String

            public let content: Content

            var _background: CSS.Color?

            public init(
                preheader: String = "",
                @HTML::HTML.Builder content: () -> Content
            ) {
                self.preheader = preheader
                self.content = content()
            }
        }
    }

    extension Email.HTML.Document {
        public func background(_ color: CSS.Color) -> Self {
            var copy = self
            copy._background = color
            return copy
        }

        var fill: CSS.Color {
            _background ?? .background.primary
        }

        public var head: some HTML::HTML.View {
            HTML::HTML.Group {
                HTML.meta(charset: .utf8)
                HTML.meta(
                    name: .viewport,
                    content: "width=device-width, initial-scale=1.0, viewport-fit=cover"
                )
                HTML.meta(name: "color-scheme", content: .init(value: scheme))
                HTML.meta(name: "supported-color-schemes", content: .init(value: scheme))
                WHATWG.HTML.Style.Element { stylesheet }
            }
        }

        public var body: some HTML::HTML.View {
            HTML::HTML.Group {

                HTML.span { HTML::HTML.Text(preheader) }
                    .css
                    .inlineStyle("display", "none")
                    .inlineStyle("opacity", "0")
                    .inlineStyle("visibility", "hidden")
                    .inlineStyle("width", "0")
                    .inlineStyle("height", "0")
                    .inlineStyle("max-width", "0")
                    .inlineStyle("max-height", "0")
                    .inlineStyle("overflow", "hidden")
                    .inlineStyle("mso-hide", "all")

                HTML.table { content }
                    .attribute("role", "presentation")
                    .attribute("width", "100%")
                    .attribute("align", "center")
                    .attribute("cellpadding", "0")
                    .attribute("cellspacing", "0")
                    .attribute("border", "0")
                    .css
                    .backgroundColor(fill)
                    .inlineStyle("width", "100%")
                    .inlineStyle("max-width", "100%")
                    .inlineStyle("margin", "0 auto")
                    .inlineStyle("border-collapse", "collapse")
            }
        }

        var scheme: String {
            fill.light == fill.dark ? "light" : "light dark"
        }

        var stylesheet: String {
            """
            body, table, td, div, p, a {
                -webkit-text-size-adjust: 100%;
                -ms-text-size-adjust: 100%;
                margin: 0;
                padding: 0;
            }

            body {
                width: 100% !important;
                background-color: \(fill.light.description);
            }

            table {
                border-collapse: collapse;
            }

            @media (prefers-color-scheme: dark) {
                body, table, td, div {
                    background-color: \(fill.dark.description) !important;
                }
            }
            """
        }
    }
#endif
