import IETF_RFC_3987
import W3C_XML
import W3C_XML_Schema_2

extension W3C.WSDL {

    static func name(of element: W3C.XML.Element) throws(W3C.WSDL.Error) -> String { try text("name", of: element) }

    static func text(_ attribute: String, of element: W3C.XML.Element) throws(W3C.WSDL.Error) -> String {
        guard let text = element.attribute(attribute) else { throw .missing(attribute: attribute, of: element.name.local) }
        return text
    }

    static func reference(
        _ text: String,
        in scope: W3C.XML.Namespace.Scope
    ) throws(W3C.WSDL.Error) -> W3C.XML.Schema.`2`.QName {
        do throws(W3C.XML.Schema.`2`.Error) {
            return try W3C.XML.Schema.`2`.QName(text, in: scope)
        } catch {
            throw .schema(error)
        }
    }

    static func namespace(_ text: String?, of element: String) throws(W3C.WSDL.Error) -> IETF.RFC.`3987`.IRI.Reference? {
        guard let text else { return nil }
        do throws(IETF.RFC.`3987`.IRI.Error) {
            return try IETF.RFC.`3987`.IRI.Reference(text)
        } catch {
            throw .value(text, attribute: "namespace", of: element)
        }
    }

    static func isOwn(_ element: W3C.XML.Element, in scope: W3C.XML.Namespace.Scope) -> Bool {
        scope.entering(element).namespace(prefix: element.name.prefix)?.value == namespace.value
    }
}
