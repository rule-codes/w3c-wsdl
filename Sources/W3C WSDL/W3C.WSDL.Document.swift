public import Byte
public import IETF_RFC_3987
import W3C_XML
public import W3C_XML_Schema_1
import W3C_XML_Schema_2

extension W3C.WSDL {

    public struct Document: Sendable, Hashable {

        public var name: String?

        public var target: IETF.RFC.`3987`.IRI.Reference?

        public var imports: [Import] = []

        public var schemas: [W3C.XML.Schema.`1`.Schema] = []

        public var messages: [Message] = []

        public var portTypes: [PortType] = []

        public var bindings: [Binding] = []

        public var services: [Service] = []

        public init(name: String? = nil, target: IETF.RFC.`3987`.IRI.Reference? = nil) {
            self.name = name
            self.target = target
        }
    }
}

extension W3C.WSDL.Document {

    public init(_ bytes: some Swift::Collection<Byte>) throws(W3C.WSDL.Error) {
        self.init()
        var reader = W3C.XML.Reader()
        reader.append(bytes)
        reader.finish()
        guard let root = try Self.start(&reader) else { throw .root("") }
        guard root.name.local != "schema" else {
            schemas = [try Self.schema(root, &reader, in: W3C.XML.Namespace.Scope())]
            target = schemas.first?.target
            return
        }
        guard root.name.local == "definitions" else { throw .root(root.name.qualified) }
        let scope = W3C.XML.Namespace.Scope(root.namespaces)
        name = root.attribute("name")
        target = try W3C.WSDL.namespace(root.attribute("targetNamespace"), of: "definitions")
        while let start = try Self.start(&reader) {
            if start.name.local == "types", W3C.WSDL.isOwn(start, in: scope) {
                try add(schemasIn: &reader, in: scope.entering(start))
            } else {
                try add(try Self.whole(start, &reader), in: scope)
            }
        }
    }

    private static func start(_ reader: inout W3C.XML.Reader) throws(W3C.WSDL.Error) -> W3C.XML.Element? {
        do throws(W3C.XML.Parse.Error) {
            while let event = try reader.next() {
                switch event {
                case .start(let name, let attributes, let namespaces):
                    return W3C.XML.Element(name: name, attributes: attributes, namespaces: namespaces)

                case .end: return nil
                case .declaration, .doctype, .text, .cdata, .comment, .instruction: continue
                }
            }
            return nil
        } catch {
            throw .syntax(error)
        }
    }

    private static func whole(_ start: W3C.XML.Element, _ reader: inout W3C.XML.Reader) throws(W3C.WSDL.Error) -> W3C.XML.Element {
        do throws(W3C.XML.Parse.Error) {
            return try reader.element(start.name, attributes: start.attributes, namespaces: start.namespaces)
        } catch {
            throw .syntax(error)
        }
    }

    private mutating func add(schemasIn reader: inout W3C.XML.Reader, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        while let start = try Self.start(&reader) {
            guard start.name.local == "schema" else {
                _ = try Self.whole(start, &reader)
                continue
            }
            schemas.append(try Self.schema(start, &reader, in: scope))
        }
    }

    private static func schema(
        _ start: W3C.XML.Element,
        _ reader: inout W3C.XML.Reader,
        in scope: W3C.XML.Namespace.Scope
    ) throws(W3C.WSDL.Error) -> W3C.XML.Schema.`1`.Schema {
        let inner = scope.entering(start)
        var schema: W3C.XML.Schema.`1`.Schema
        do throws(W3C.XML.Schema.`2`.Error) {
            schema = try W3C.XML.Schema.`1`.Schema(empty: start)
        } catch {
            throw .schema(error)
        }
        while let component = try Self.start(&reader) {
            let whole = try whole(component, &reader)
            do throws(W3C.XML.Schema.`2`.Error) {
                try schema.add(whole, in: inner)
            } catch {
                throw .schema(error)
            }
        }
        return schema
    }

    private mutating func add(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) throws(W3C.WSDL.Error) {
        guard W3C.WSDL.isOwn(element, in: scope) else { return }
        switch element.name.local {
        case "import": imports.append(try W3C.WSDL.Import(element))
        case "message": messages.append(try W3C.WSDL.Message(element, in: scope))
        case "portType": portTypes.append(try W3C.WSDL.PortType(element, in: scope))
        case "binding": bindings.append(try W3C.WSDL.Binding(element, in: scope))
        case "service": services.append(try W3C.WSDL.Service(element, in: scope))
        default: return
        }
    }
}
