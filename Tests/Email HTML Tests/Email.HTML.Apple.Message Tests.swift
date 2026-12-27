import Email
import IETF_RFC_6531
import Kernel_UUID
import Testing

@testable import Email_HTML

extension IETF.RFC.`5322`.DateTime {

    static let test = Self(secondsSinceEpoch: 1_234_567_890)
}

enum `Email.HTML.Apple.Message Tests` {}

extension `Email.HTML.Apple.Message Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Email.HTML.Apple.Message Tests`.Test.Unit {
    @Test
    func `message from a simple email carries RFC 5322 and Apple headers`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "recipient", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            subject: "Test Email",
            text: "Hello, World!",
            date: .test
        )

        let message = try Email.HTML.Apple.Message(from: email)
        let emlContent = message.description

        #expect(emlContent.contains("From: sender@example.com"))
        #expect(emlContent.contains("To: recipient@example.com"))
        #expect(emlContent.contains("Subject: Test Email"))
        #expect(emlContent.contains("Date: "))
        #expect(emlContent.contains("Message-ID: "))

        #expect(emlContent.contains("MIME-Version: 1.0 (Mac OS X Mail 16.0 \\(3826.700.71\\))"))
        #expect(emlContent.ranges(of: "MIME-Version:").count == 1)
        #expect(emlContent.contains("X-Apple-Base-Url: x-msg://1/"))
        #expect(emlContent.contains("X-Universally-Unique-Identifier: "))
        #expect(emlContent.contains("X-Apple-Mail-Remote-Attachments: YES"))
        #expect(emlContent.contains("X-Apple-Windows-Friendly: 1"))
        #expect(emlContent.contains("X-Uniform-Type-Identifier: com.apple.mail-draft"))

        #expect(emlContent.contains("Hello, World!"))
    }

    @Test
    func `custom universal identifier lands in the Apple header`() throws {
        let customUUID = try IETF.RFC.`9562`.UUID("12345678-1234-1234-1234-123456789ABC")
        let email = try Email(
            to: [try emailAddress(localPart: "recipient", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            subject: "Test",
            text: "Test content",
            date: .test
        )

        let message = try Email.HTML.Apple.Message(from: email, universalUUID: customUUID)

        #expect(
            message.description.contains(
                "X-Universally-Unique-Identifier: \(Swift.String(customUUID))"
            )
        )
    }
}

extension `Email.HTML.Apple.Message Tests`.Test.`Edge Case` {
    @Test
    func `a message states one MIME version, that of Apple Mail, also when the email states its own`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "to", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            subject: "Version",
            text: "Body",
            date: .test,
            additionalHeaders: [
                try IETF.RFC.`5322`.Header("X-Custom-Header: custom-value"),
                try IETF.RFC.`5322`.Header("MIME-Version: 1.0 (Other)"),
            ]
        )

        let text = try Email.HTML.Apple.Message(from: email).description
        #expect(text.ranges(of: "MIME-Version: ").count == 1)
        #expect(text.contains("MIME-Version: 1.0 (Mac OS X Mail 16.0 \\(3826.700.71\\))\r\n"))
        #expect(text.contains("X-Custom-Header: custom-value\r\n"))
    }

    @Test
    func `an address that RFC 5322 cannot write refuses the message`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "to", domain: "example.com")],
            from: try emailAddress(localPart: "jos\u{E9}", domain: "example.com"),
            subject: "Address",
            text: "Body",
            date: .test
        )
        #expect(throws: Email.HTML.Apple.Message.Error.conversion(.address(.nonASCIICharacters))) {
            try Email.HTML.Apple.Message(from: email)
        }
    }

    @Test
    func `a message without random bytes for its identifier is refused with their error`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "to", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            subject: "Identifier",
            text: "Body",
            date: .test
        )
        #expect(throws: Email.HTML.Apple.Message.Error.identifier(.entropyNotReady)) {
            try Email.HTML.Apple.Message(from: email) { () throws(Random.Error) in throw .entropyNotReady }
        }
    }

    @Test
    func `blind-carbon-copy recipients never render into the message`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "to", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            bcc: [try emailAddress(localPart: "bcc", domain: "example.com")],
            date: .test,
            subject: "Privacy",
            body: .text("Body")
        )

        let message = try Email.HTML.Apple.Message(from: email)
        #expect(!message.description.contains("Bcc:"))
    }
}

extension `Email.HTML.Apple.Message Tests`.Test.Integration {
    @Test
    func `a message is written as one exact text`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "recipient", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            subject: "Test",
            text: "Hello",
            date: .test,
            additionalHeaders: [try IETF.RFC.`5322`.Header("Message-ID: <1@example.com>")]
        )
        let message = try Email.HTML.Apple.Message(
            from: email,
            universalUUID: try IETF.RFC.`9562`.UUID("12345678-1234-1234-1234-123456789abc")
        )

        let lines = [
            "From: sender@example.com",
            "To: recipient@example.com",
            "Subject: Test",
            "Date: Fri, 13 Feb 2009 23:31:30 +0000",
            "Message-ID: <1@example.com>",
            #"MIME-Version: 1.0 (Mac OS X Mail 16.0 \(3826.700.71\))"#,
            "Content-Type: text/plain; charset=UTF-8",
            "Content-Transfer-Encoding: 7bit",
            "X-Apple-Base-Url: x-msg://1/",
            "X-Universally-Unique-Identifier: 12345678-1234-1234-1234-123456789abc",
            "X-Apple-Mail-Remote-Attachments: YES",
            "X-Apple-Windows-Friendly: 1",
            "X-Apple-Mail-Signature: ",
            "X-Uniform-Type-Identifier: com.apple.mail-draft",
            "",
            "Hello",
        ]
        #expect(message.description == lines.joined(separator: "\r\n"))
    }

    @Test
    func `HTML content renders with the text-html content type`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "recipient", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            subject: "HTML Email",
            html: "<h1>Hello, World!</h1><p>This is a test.</p>",
            date: .test
        )

        let message = try Email.HTML.Apple.Message(from: email)
        let emlContent = message.description

        #expect(emlContent.contains("Content-Type: text/html"))
        #expect(emlContent.contains("charset=UTF-8"))
        #expect(emlContent.contains("<h1>Hello, World!</h1>"))
        #expect(emlContent.contains("<p>This is a test.</p>"))
    }

    @Test
    func `text and HTML parts render as multipart alternative`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "recipient", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            subject: "Multipart Email",
            text: "Plain text version",
            html: "<h1>HTML version</h1>",
            date: .test
        )

        let message = try Email.HTML.Apple.Message(from: email)
        let emlContent = message.description

        #expect(emlContent.contains("Content-Type: multipart/alternative"))
        #expect(emlContent.contains("boundary="))
        #expect(emlContent.contains("Plain text version"))
        #expect(emlContent.contains("<h1>HTML version</h1>"))
    }

    @Test
    func `all email fields and custom headers survive the Apple wrapping`() throws {
        let email = try Email(
            to: [
                try emailAddress(localPart: "to1", domain: "example.com"),
                try emailAddress(localPart: "to2", domain: "example.com"),
            ],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            replyTo: try emailAddress(localPart: "reply", domain: "example.com"),
            cc: [try emailAddress(localPart: "cc", domain: "example.com")],
            bcc: [try emailAddress(localPart: "bcc", domain: "example.com")],
            date: .test,
            subject: "Complete Email",
            body: .text("Test body"),
            additionalHeaders: [
                try IETF.RFC.`5322`.Header("X-Custom-Header: custom-value"),
                try IETF.RFC.`5322`.Header("X-Priority: 1"),
            ]
        )

        let message = try Email.HTML.Apple.Message(from: email)
        let emlContent = message.description

        #expect(emlContent.contains("To: to1@example.com"))
        #expect(emlContent.contains("to2@example.com"))
        #expect(emlContent.contains("Cc: cc@example.com"))
        #expect(emlContent.contains("Reply-To: reply@example.com"))
        #expect(!emlContent.contains("Bcc:"))
        #expect(emlContent.contains("X-Custom-Header: custom-value"))
        #expect(emlContent.contains("X-Priority: 1"))
        #expect(emlContent.contains("X-Apple-Base-Url: x-msg://1/"))
    }

    @Test
    func `rendered output is a structurally valid eml message`() throws {
        let email = try Email(
            to: [try emailAddress(localPart: "recipient", domain: "example.com")],
            from: try emailAddress(localPart: "sender", domain: "example.com"),
            subject: "Test",
            text: "Test content",
            date: .test
        )

        let message = try Email.HTML.Apple.Message(from: email)
        let emlContent = message.description

        #expect(emlContent.contains("From: "))
        #expect(emlContent.contains("To: "))
        #expect(emlContent.contains("Subject: "))
        #expect(emlContent.contains("Date: "))
        #expect(emlContent.contains("Message-ID: "))
        #expect(emlContent.contains("Content-Type: "))

        #expect(emlContent.contains("\r\n\r\n"))
        #expect(emlContent.contains("\r\n"))
    }
}
