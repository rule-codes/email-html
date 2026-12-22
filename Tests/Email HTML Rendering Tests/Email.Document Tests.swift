#if EmailHTMLRendering
    import Testing

    @testable import Email_HTML_Rendering

    enum `Email Tests` {}

    extension `Email Tests` {
        @Suite
        struct `Document Test` {
            @Suite struct Unit {}
            @Suite struct Integration {}
        }
    }

    extension `Email Tests`.`Document Test` {

        static func render() throws(WHATWG.HTML.Render.Configuration.Error) -> String {
            let document = Email.HTML.Document(preheader: "Verify your email address") {
                HTML.tr {
                    HTML.td {
                        Email.HTML.Stack(alignment: .start) {
                            Email.HTML.Header(3) { "Verify your email address" }

                            Email.HTML.Paragraph { "Please confirm this is your email address." }
                                .padding(bottom: .extraSmall)
                                .font(.body)

                            Email.HTML.Link(href: .init(value: "https://example.com/verify")) {
                                "Verify email address"
                            }
                            .color(.text.primary.reverse())
                            .padding(bottom: .medium)

                            Email.HTML.Paragraph(.small) { "This link expires in 24 hours." }
                                .font(.footnote)
                                .color(.text.secondary)
                        }
                        .padding(vertical: .small, horizontal: .medium)
                    }
                }
            }
            .background(.background.primary.reverse())

            return try String(document, configuration: .email)
        }

        static func rendered(@HTML::HTML.Builder _ content: () -> some HTML::HTML.View) throws -> String {
            try String(Email.HTML.Document(content: content), configuration: .email)
        }
    }

    extension `Email Tests`.`Document Test`.Unit {
        @Test
        func `emits a full document shell`() throws {
            let html = try `Email Tests`.`Document Test`.render()

            #expect(html.contains("<!doctype html>"))
            #expect(html.contains("<html>"))
            #expect(html.contains("<head>"))
            #expect(html.contains("<body>"))
        }

        @Test
        func `hoists collected styles into a head style block`() throws {
            let html = try `Email Tests`.`Document Test`.render()

            let style = try #require(html.firstRange(of: "<style>"))
            let headClose = try #require(html.firstRange(of: "</head>"))
            let bodyOpen = try #require(html.firstRange(of: "<body>"))

            #expect(style.lowerBound < headClose.lowerBound, "style block must precede </head>")
            #expect(headClose.lowerBound < bodyOpen.lowerBound, "head must precede body")
        }

        @Test
        func `carries the preheader and the email reset`() throws {
            let html = try `Email Tests`.`Document Test`.render()

            #expect(html.contains("Verify your email address"))
            #expect(html.contains("-webkit-text-size-adjust"))
            #expect(html.contains("prefers-color-scheme: dark"))
        }

        @Test
        func `names its color schemes, only light when the background has one color`() throws {
            let both = try `Email Tests`.`Document Test`.render()
            let light = try String(
                Email.HTML.Document { HTML.tr { HTML.td { "a" } } }.background(CSS.Color(.hex("fbfbf8"))),
                configuration: .email
            )

            #expect(both.contains(#"name="color-scheme" content="light dark""#) || both.contains(#"content="light dark" name="color-scheme""#))
            #expect(light.contains(#"name="color-scheme" content="light""#) || light.contains(#"content="light" name="color-scheme""#))
        }

        @Test
        func `wraps content in a presentation-role table`() throws {
            let html = try `Email Tests`.`Document Test`.render()

            #expect(html.contains(#"role="presentation""#))
            #expect(html.contains("<table"))
            #expect(html.contains("<tr>"))
            #expect(html.contains("<td>"))
        }
    }

    extension `Email Tests`.`Document Test`.Integration {
        @Test
        func `renders the call to action as an anchor, not a button`() throws {
            let html = try `Email Tests`.`Document Test`.render()

            #expect(html.contains("https://example.com/verify"))
            #expect(!html.contains("<button"))
        }

        @Test
        func `email configuration forces important on hoisted declarations`() throws {
            let html = try `Email Tests`.`Document Test`.render()

            #expect(html.contains("!important"))
        }

        @Test
        func `a header takes its level as any integer, held to 1 through 6, and 3 when none is given`() {
            #expect(Email.HTML.Header { "a" }.level == 3)
            #expect(Email.HTML.Header(UInt8(9)) { "a" }.level == 6)
            #expect(Email.HTML.Header(-2) { "a" }.level == 1)
        }

        @Test
        func `a paragraph without a font takes the font of its size`() throws {
            let small = try `Email Tests`.`Document Test`.rendered { Email.HTML.Paragraph(.small) { "a" } }
            let footnote = try `Email Tests`.`Document Test`.rendered { Email.HTML.Paragraph(.small) { "a" }.font(.footnote) }
            let body = try `Email Tests`.`Document Test`.rendered { Email.HTML.Paragraph(.small) { "a" }.font(.body) }
            let regular = try `Email Tests`.`Document Test`.rendered { Email.HTML.Paragraph { "a" } }
            let regularBody = try `Email Tests`.`Document Test`.rendered { Email.HTML.Paragraph { "a" }.font(.body) }

            #expect(small == footnote)
            #expect(small != body)
            #expect(regular == regularBody)
        }

        @Test
        func `a header takes the color and the bottom padding it is given`() throws {
            let plain = try `Email Tests`.`Document Test`.rendered { Email.HTML.Header { "a" } }
            let changed = try `Email Tests`.`Document Test`.rendered {
                Email.HTML.Header { "a" }.color(CSS.Color(.hex("123456"))).padding(bottom: .medium)
            }

            #expect(!plain.contains("#123456") && !plain.contains("padding-bottom"))
            #expect(changed.contains("#123456") && changed.contains("padding-bottom"))
        }

        @Test
        func `a link takes the background it is given and else reverses the text and background colors`() throws {
            let href = HTML::HTML.Href.Attribute(value: "https://example.com")
            let plain = try `Email Tests`.`Document Test`.rendered { Email.HTML.Link(href: href) { "a" } }
            let reversed = try `Email Tests`.`Document Test`.rendered {
                Email.HTML.Link(href: href) { "a" }.color(.text.primary.reverse()).background(.background.primary.reverse())
            }
            let changed = try `Email Tests`.`Document Test`.rendered {
                Email.HTML.Link(href: href) { "a" }.background(CSS.Color(.hex("123456")))
            }

            #expect(plain == reversed)
            #expect(!plain.contains("#123456") && changed.contains("#123456"))
        }

        @Test
        func `a document without a background takes the primary background`() throws {
            let plain = try `Email Tests`.`Document Test`.rendered { HTML.tr { HTML.td { "a" } } }
            let primary = try String(
                Email.HTML.Document { HTML.tr { HTML.td { "a" } } }.background(.background.primary),
                configuration: .email
            )

            #expect(plain == primary)
        }
    }
#endif
