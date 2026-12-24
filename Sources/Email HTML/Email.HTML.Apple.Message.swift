import Binary
public import Email
import IETF_RFC_2045
public import IETF_RFC_5322
public import IETF_RFC_9562
import Kernel_UUID

extension Email.HTML.Apple {

    @frozen public struct Message {

        public let message: IETF.RFC.`5322`.Message

        let universalUUID: IETF.RFC.`9562`.UUID

        public init(
            from email: Email,
            universalUUID: IETF.RFC.`9562`.UUID
        ) throws(Email.HTML.Apple.Message.Error) {
            let base: IETF.RFC.`5322`.Message
            do {
                base = try IETF.RFC.`5322`.Message(from: email)
            } catch {
                throw .conversion(error)
            }

            var headers = base.additionalHeaders
            let version: IETF.RFC.`5322`.Header
            do throws(IETF.RFC.`5322`.Header.Value.Error) {
                version = try IETF.RFC.`5322`.Header(Self.mimeVersion)
            } catch {
                throw .conversion(.header(error))
            }
            if let index = headers.firstIndex(where: { $0.name == .mimeVersion }) {
                headers[index] = version
            } else {
                headers.insert(version, at: 0)
            }
            for header in Self.headers(universalUUID: universalUUID) {
                headers.append(header)
            }

            let composed: IETF.RFC.`5322`.Message
            do throws(IETF.RFC.`5322`.Message.Error) {
                composed = try IETF.RFC.`5322`.Message(
                    originator: base.originator,
                    replyTo: base.replyTo,
                    destination: base.destination,
                    date: base.date,
                    subject: base.subject,
                    messageId: base.messageId,
                    inReplyTo: base.inReplyTo,
                    references: base.references,
                    comments: base.comments,
                    keywords: base.keywords,
                    additionalHeaders: headers,
                    blocks: base.blocks,
                    bccCopy: base.bccCopy,
                    body: base.body
                )
            } catch {
                throw .conversion(.message(error))
            }

            self.message = composed
            self.universalUUID = universalUUID
        }

        public init(from email: Email) throws(Email.HTML.Apple.Message.Error) {

            let generate: () throws(Random.Error) -> IETF.RFC.`9562`.UUID = IETF.RFC.`9562`.UUID.v4
            let universalUUID: IETF.RFC.`9562`.UUID
            do {
                universalUUID = try generate()
            } catch {
                throw .identifier(error)
            }
            try self.init(from: email, universalUUID: universalUUID)
        }
    }
}

extension Email.HTML.Apple.Message {

    static let mimeVersion: IETF.RFC.`2045`.MIMEVersion = {
        do throws(IETF.RFC.`2045`.MIMEVersion.Error) {
            return try IETF.RFC.`2045`.MIMEVersion(major: 1, minor: 0, comment: #"Mac OS X Mail 16.0 \(3826.700.71\)"#)
        } catch {
            preconditionFailure("AppleMail: invalid constant MIME-Version comment: \(error)")
        }
    }()

    static func headers(universalUUID: IETF.RFC.`9562`.UUID) -> [IETF.RFC.`5322`.Header] {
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

extension Email.HTML.Apple.Message: CustomStringConvertible {

    public var description: Swift.String {
        Swift.String(message)
    }
}

extension Email.HTML.Apple.Message: Swift.Equatable {}
extension Email.HTML.Apple.Message: Swift.Hashable {}
