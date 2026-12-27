public import Email
public import Kernel_UUID

extension Email.HTML.Apple.Message {

    @frozen public enum Error: Swift.Error {

        case conversion(Email.Conversion.Error)

        case identifier(Random.Error)
    }
}

extension Email.HTML.Apple.Message.Error: Swift.Equatable {}

extension Email.HTML.Apple.Message.Error: Swift.Hashable {}
