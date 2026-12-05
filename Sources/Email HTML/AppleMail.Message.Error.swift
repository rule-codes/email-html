public import Email
public import Kernel_UUID

extension AppleMail.Message {

    public enum Error: Swift.Error {

        case conversion(Email.Conversion.Error)

        case identifier(Random.Error)
    }
}
