import W3C_XML

extension W3C.WSDL.PortType {

    public struct Operation: Sendable, Hashable {

        public var name: String

        public var input: Direction?

        public var output: Direction?

        public var faults: [Direction]

        public var isNotification: Bool

        public init(
            name: String,
            input: Direction? = nil,
            output: Direction? = nil,
            faults: [Direction] = [],
            isNotification: Bool = false
        ) {
            self.name = name
            self.input = input
            self.output = output
            self.faults = faults
            self.isNotification = isNotification
        }
    }
}

extension W3C.WSDL.PortType.Operation {

    init(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        self.init(name: try W3C.WSDL.name(of: element))
        for child in element.children {
            let inner = scope.entering(child)
            switch child.name.local {
            case "input": input = try W3C.WSDL.PortType.Direction(child, in: inner)

            case "output":
                isNotification = input == nil
                output = try W3C.WSDL.PortType.Direction(child, in: inner)

            case "fault": faults.append(try W3C.WSDL.PortType.Direction(child, in: inner))
            default: continue
            }
        }
    }
}
