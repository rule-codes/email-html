import Email
import IETF_RFC_1123
import IETF_RFC_6531

/// Why a test address could not be made from its parts.
enum Fixture: Swift.Error {
    case localPart(IETF.RFC.`6531`.Mailbox.LocalPart.Error)
    case domain(IETF.RFC.`1123`.Domain.Error)
}

func emailAddress(displayName: String? = nil, localPart: String, domain: String) throws(Fixture) -> Email.Address {
    let local: IETF.RFC.`6531`.Mailbox.LocalPart
    do throws(IETF.RFC.`6531`.Mailbox.LocalPart.Error) {
        local = try IETF.RFC.`6531`.Mailbox.LocalPart(localPart)
    } catch {
        throw .localPart(error)
    }
    let host: IETF.RFC.`1123`.Domain
    do throws(IETF.RFC.`1123`.Domain.Error) {
        host = try IETF.RFC.`1123`.Domain(domain)
    } catch {
        throw .domain(error)
    }
    return Email.Address(displayName: displayName, localPart: local, domain: host)
}
