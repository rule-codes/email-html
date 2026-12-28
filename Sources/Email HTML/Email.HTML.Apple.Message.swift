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

            var headers: IETF.RFC.`5322`.Headers
            do throws(IETF.RFC.`5322`.Header.Value.Error) {
                headers = [try Self.version()]
                headers.append(contentsOf: base.additionalHeaders.lazy.filter { $0.name != .mimeVersion })
                try Self.append(universalUUID, to: &headers)
            } catch {
                throw .conversion(.header(error))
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
            try self.init(from: email, identifier: IETF.RFC.`9562`.UUID.v4)
        }

        init(
            from email: Email,
            identifier: () throws(Random.Error) -> IETF.RFC.`9562`.UUID
        ) throws(Email.HTML.Apple.Message.Error) {
            let universalUUID: IETF.RFC.`9562`.UUID
            do {
                universalUUID = try identifier()
            } catch {
                throw .identifier(error)
            }
            try self.init(from: email, universalUUID: universalUUID)
        }
    }
}

extension Email.HTML.Apple.Message {

    static func version() throws(IETF.RFC.`5322`.Header.Value.Error) -> IETF.RFC.`5322`.Header {
        .init(name: .mimeVersion, value: try .init(#"1.0 (Mac OS X Mail 16.0 \(3826.700.71\))"#))
    }

    static func append(
        _ universalUUID: IETF.RFC.`9562`.UUID,
        to headers: inout IETF.RFC.`5322`.Headers
    ) throws(IETF.RFC.`5322`.Header.Value.Error) {
        headers.append(.init(name: .xAppleBaseUrl, value: try .init("x-msg://1/")))
        headers.append(.init(name: .xUniversallyUniqueIdentifier, value: try .init(Swift.String(universalUUID))))
        headers.append(.init(name: .xAppleMailRemoteAttachments, value: try .init("YES")))
        headers.append(.init(name: .xAppleWindowsFriendly, value: 1))
        headers.append(.init(name: .xAppleMailSignature, value: try .init("")))
        headers.append(.init(name: .xUniformTypeIdentifier, value: try .init("com.apple.mail-draft")))
    }
}

extension Email.HTML.Apple.Message: CustomStringConvertible {

    public var description: Swift.String {
        Swift.String(message)
    }
}

extension Email.HTML.Apple.Message: Swift.Equatable {}
extension Email.HTML.Apple.Message: Swift.Hashable {}
