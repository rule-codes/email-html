#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Email_HTML_Rendering
    import Testing

    extension Allocations {

        @Test
        func `Email HTML Document`() {
            Self.record("Email.HTML.Document.init(preheader:content:)", expected: 0) {
                Benchmark.consume(Email.HTML.Document(preheader: "Verify") { "Hello" })
            }
            let document = Email.HTML.Document(preheader: "Verify") { "Hello" }
            Self.record("Email.HTML.Document.background(_:)", expected: 0) {
                Benchmark.consume(document.background(.background.primary))
            }
            Self.record("Email.HTML.Document.head", expected: 6) {
                Benchmark.consume(document.head)
            }
            Self.record("Email.HTML.Document.body", expected: 33) {
                Benchmark.consume(document.body)
            }
        }

        @Test
        func `Email HTML Header`() {
            Self.record("Email.HTML.Header.init(content:)", expected: 0) {
                Benchmark.consume(Email.HTML.Header { "Title" })
            }
            Self.record("Email.HTML.Header.init(_:content:)", expected: 0) {
                Benchmark.consume(Email.HTML.Header(2) { "Title" })
            }
            let header = Email.HTML.Header { "Title" }
            Self.record("Email.HTML.Header.color(_:)", expected: 0) {
                Benchmark.consume(header.color(.text.secondary))
            }
            Self.record("Email.HTML.Header.padding(bottom:)", expected: 0) {
                Benchmark.consume(header.padding(bottom: .small))
            }
            Self.record("Email.HTML.Header.body", expected: 19) {
                Benchmark.consume(header.body)
            }
        }

        @Test
        func `Email HTML Link`() {
            Self.record("Email.HTML.Link.init(href:label:)", expected: 0) {
                Benchmark.consume(Email.HTML.Link(href: nil) { "Verify" })
            }
            let link = Email.HTML.Link(href: nil) { "Verify" }
            Self.record("Email.HTML.Link.background(_:)", expected: 0) {
                Benchmark.consume(link.background(.background.primary))
            }
            Self.record("Email.HTML.Link.color(_:)", expected: 0) {
                Benchmark.consume(link.color(.text.secondary))
            }
            Self.record("Email.HTML.Link.padding(bottom:)", expected: 0) {
                Benchmark.consume(link.padding(bottom: .small))
            }
            Self.record("Email.HTML.Link.body", expected: 59) {
                Benchmark.consume(link.body)
            }
        }

        @Test
        func `Email HTML Paragraph`() {
            Self.record("Email.HTML.Paragraph.init(_:content:)", expected: 0) {
                Benchmark.consume(Email.HTML.Paragraph(.small) { "Text" })
            }
            let paragraph = Email.HTML.Paragraph { "Text" }
            Self.record("Email.HTML.Paragraph.color(_:)", expected: 0) {
                Benchmark.consume(paragraph.color(.text.secondary))
            }
            Self.record("Email.HTML.Paragraph.font(_:)", expected: 0) {
                Benchmark.consume(paragraph.font(.footnote))
            }
            Self.record("Email.HTML.Paragraph.padding(bottom:)", expected: 0) {
                Benchmark.consume(paragraph.padding(bottom: .small))
            }
            Self.record("Email.HTML.Paragraph.body", expected: 30) {
                Benchmark.consume(paragraph.body)
            }
            let size = Email.HTML.Paragraph<String>.Size.small
            Self.record("Email.HTML.Paragraph.Size.font", expected: 0) {
                Benchmark.consume(size.font)
            }
        }

        @Test
        func `Email HTML Stack`() {
            Self.record("Email.HTML.Stack.init(alignment:content:)", expected: 0) {
                Benchmark.consume(Email.HTML.Stack(alignment: .center) { "Text" })
            }
            let stack = Email.HTML.Stack { "Text" }
            Self.record("Email.HTML.Stack.padding(vertical:horizontal:)", expected: 0) {
                Benchmark.consume(stack.padding(vertical: .small, horizontal: .medium))
            }
            Self.record("Email.HTML.Stack.body", expected: 4) {
                Benchmark.consume(stack.body)
            }
            let alignment = Email.HTML.Stack<String>.Alignment.center
            Self.record("Email.HTML.Stack.Alignment.textAlign", expected: 0) {
                Benchmark.consume(alignment.textAlign)
            }
        }

        @Test
        func `Email HTML Spacing length`() {
            let spacing = Email.HTML.Spacing.medium
            Self.record("Email.HTML.Spacing.length", expected: 0) {
                Benchmark.consume(spacing.length)
            }
        }
    }
#endif
