import Binary
public import Email
public import IETF_RFC_4122
public import IETF_RFC_5322
import Kernel_UUID

extension AppleMail {

    public struct Message {

        /// The message as RFC 5322 writes it, with the Apple Mail headers.
        public let message: IETF.RFC.`5322`.Message

        let universalUUID: IETF.RFC.`4122`.UUID

        public init(
            from email: Email,
            universalUUID: IETF.RFC.`4122`.UUID
        ) throws(AppleMail.Message.Error) {
            let base: IETF.RFC.`5322`.Message
            do {
                base = try IETF.RFC.`5322`.Message(from: email)
            } catch {
                throw .conversion(error)
            }

            var headers = base.additionalHeaders
            for header in Self.headers(universalUUID: universalUUID) {
                headers.append(header)
            }

            let composed: IETF.RFC.`5322`.Message
            do throws(IETF.RFC.`5322`.Message.Error) {
                composed = try IETF.RFC.`5322`.Message(
                    from: base.from,
                    to: base.to,
                    cc: base.cc,
                    bcc: base.bcc,
                    replyTo: base.replyTo,
                    date: base.date,
                    subject: base.subject,
                    messageId: base.messageId,
                    body: base.body,
                    additionalHeaders: headers,
                    mimeVersion: Self.mimeVersion
                )
            } catch {
                throw .conversion(.message(error))
            }

            self.message = composed
            self.universalUUID = universalUUID
        }

        public init(from email: Email) throws(AppleMail.Message.Error) {

            let generate: () throws(Random.Error) -> IETF.RFC.`4122`.UUID = IETF.RFC.`4122`.UUID.v4
            let universalUUID: IETF.RFC.`4122`.UUID
            do {
                universalUUID = try generate()
            } catch {
                throw .identifier(error)
            }
            try self.init(from: email, universalUUID: universalUUID)
        }
    }
}

extension AppleMail.Message {

    static let mimeVersion: Swift.String = "1.0 (Mac OS X Mail 16.0 \\(3826.700.71\\))"

    static func headers(universalUUID: IETF.RFC.`4122`.UUID) -> [IETF.RFC.`5322`.Header] {
        [
            Self.header("X-Apple-Base-Url", "x-msg://1/"),
            Self.header("X-Universally-Unique-Identifier", Swift.String(universalUUID)),
            Self.header("X-Apple-Mail-Remote-Attachments", "YES"),
            Self.header("X-Apple-Windows-Friendly", "1"),
            Self.header("X-Apple-Mail-Signature", ""),
            Self.header("X-Uniform-Type-Identifier", "com.apple.mail-draft"),
        ]
    }

    private static func header(_ name: Swift.String, _ value: Swift.String) -> IETF.RFC.`5322`.Header {
        let field: IETF.RFC.`5322`.Header.Name
        do throws(IETF.RFC.`5322`.Header.Name.Error) {
            field = try IETF.RFC.`5322`.Header.Name(name)
        } catch {
            preconditionFailure("AppleMail: invalid constant header '\(name)': \(error)")
        }
        do throws(IETF.RFC.`5322`.Header.Value.Error) {
            return IETF.RFC.`5322`.Header(name: field, value: try IETF.RFC.`5322`.Header.Value(value))
        } catch {
            preconditionFailure("AppleMail: invalid constant header '\(name)': \(error)")
        }
    }
}

extension AppleMail.Message: CustomStringConvertible {

    public var description: Swift.String {
        Swift.String(message)
    }
}

extension AppleMail.Message {
    @available(*, deprecated, renamed: "message")
    public var rfc5322Message: IETF.RFC.`5322`.Message {
        message
    }
}
