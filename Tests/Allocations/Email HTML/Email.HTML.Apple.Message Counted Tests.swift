#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Email
    import Email_HTML
    import IETF_RFC_1123
    import IETF_RFC_6531
    import Testing

    extension Allocations {

        @Test
        func `Email HTML Apple Message from an email`() throws {
            let local = try IETF.RFC.`6531`.Mailbox.LocalPart("sender")
            let domain = try IETF.RFC.`1123`.Domain("example.com")
            let address = Email.Address(displayName: nil, localPart: local, domain: domain)
            let email = try Email(
                to: [address],
                from: address,
                subject: "Test",
                text: "Hello",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_234_567_890)
            )
            Self.record("Email.HTML.Apple.Message.init(from:)", expected: 815) {
                do { Benchmark.consume(try Email.HTML.Apple.Message(from: email)) } catch {}
            }
        }

        @Test
        func `Email HTML Apple Message from an email and an identifier`() throws {
            let local = try IETF.RFC.`6531`.Mailbox.LocalPart("sender")
            let domain = try IETF.RFC.`1123`.Domain("example.com")
            let address = Email.Address(displayName: nil, localPart: local, domain: domain)
            let email = try Email(
                to: [address],
                from: address,
                subject: "Test",
                text: "Hello",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_234_567_890)
            )
            let identifier = try IETF.RFC.`9562`.UUID("12345678-1234-1234-1234-123456789ABC")
            Self.record("Email.HTML.Apple.Message.init(from:universalUUID:)", expected: 815) {
                do { Benchmark.consume(try Email.HTML.Apple.Message(from: email, universalUUID: identifier)) } catch {}
            }
        }

        @Test
        func `Email HTML Apple Message description`() throws {
            let local = try IETF.RFC.`6531`.Mailbox.LocalPart("sender")
            let domain = try IETF.RFC.`1123`.Domain("example.com")
            let address = Email.Address(displayName: nil, localPart: local, domain: domain)
            let email = try Email(
                to: [address],
                from: address,
                subject: "Test",
                text: "Hello",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_234_567_890)
            )
            let message = try Email.HTML.Apple.Message(from: email)
            Self.record("Email.HTML.Apple.Message.description", expected: 381) {
                Benchmark.consume(message.description)
            }
        }
    }
#endif
