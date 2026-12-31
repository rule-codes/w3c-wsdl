import Byte
import Testing
import W3C_WSDL
import W3C_XML
import W3C_XML_Schema_1
import W3C_XML_Schema_2

@Suite
struct `W3C.WSDL.Document Tests` {

    typealias QName = W3C.XML.Schema.`2`.QName

    private static let shop = """
        <?xml version="1.0"?>
        <definitions name="Shop" targetNamespace="urn:shop" xmlns="http://schemas.xmlsoap.org/wsdl/" xmlns:t="urn:shop"
          xmlns:soap="http://schemas.xmlsoap.org/wsdl/soap/" xmlns:soap12="http://schemas.xmlsoap.org/wsdl/soap12/" xmlns:http="http://schemas.xmlsoap.org/wsdl/http/">
          <documentation>words</documentation>
          <import namespace="urn:other" location="other.wsdl"/>
          <types>
            <xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" targetNamespace="urn:shop" elementFormDefault="qualified">
              <xs:element name="GetOrder"><xs:complexType><xs:sequence><xs:element name="Id" type="xs:int"/></xs:sequence></xs:complexType></xs:element>
              <xs:element name="Order" type="t:Order"/>
              <xs:complexType name="Order"/>
            </xs:schema>
            <xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"/>
          </types>
          <message name="In"><part name="parameters" element="t:GetOrder"/><part name="key" type="t:Order"/></message>
          <message name="Out"><part name="parameters" element="t:Order"/></message>
          <portType name="Orders">
            <operation name="GetOrder"><documentation/><input message="t:In"/><output name="reply" message="t:Out"/><fault name="gone" message="t:Out"/></operation>
            <operation name="Tell"><output message="t:Out"/><input message="t:In"/></operation>
          </portType>
          <binding name="OrdersSoap" type="t:Orders">
            <soap:binding transport="http://schemas.xmlsoap.org/soap/http"/>
            <operation name="GetOrder">
              <soap:operation soapAction="urn:shop/GetOrder" style="rpc"/>
              <input><soap:header message="t:In" part="key" use="literal"/><soap:body use="literal" parts="parameters" namespace="urn:x"/></input>
              <output><soap:body use="encoded"/></output>
            </operation>
          </binding>
          <binding name="OrdersSoap12" type="t:Orders"><soap12:binding style="rpc" transport="urn:t"/></binding>
          <binding name="OrdersGet" type="t:Orders"><http:binding verb="GET"/></binding>
          <service name="ShopService"><port name="OrdersSoap" binding="t:OrdersSoap"><soap:address location="https://shop.example/orders"/></port></service>
        </definitions>
        """

    private static func read(_ text: String) throws -> W3C.WSDL.Document { try W3C.WSDL.Document([Byte](utf8: text)) }

    private static func name(_ local: String) throws -> QName { .init(namespace: try .init("urn:shop"), local: local) }

    @Test
    func `the types are the schemas as read alone`() throws {
        let document = try Self.read(Self.shop)
        #expect(document.name == "Shop")
        #expect(document.target?.value == "urn:shop")
        #expect(document.imports == [.init(namespace: try .init("urn:other"), location: "other.wsdl")])
        #expect(document.schemas.count == 2)
        let root = try W3C.XML.Document(Self.shop).root
        let types = try #require(root.child("types"))
        let scope = W3C.XML.Namespace.Scope(root.namespaces)
        #expect(document.schemas == (try types.children.map { try W3C.XML.Schema.`1`.Schema($0, in: scope) }))
    }

    @Test
    func `messages and port types name what they refer to`() throws {
        let document = try Self.read(Self.shop)
        #expect(
            document.messages == [
                .init(
                    name: "In",
                    parts: [
                        .init(name: "parameters", content: .element(try Self.name("GetOrder"))), .init(name: "key", content: .type(try Self.name("Order"))),
                    ]
                ), .init(name: "Out", parts: [.init(name: "parameters", content: .element(try Self.name("Order")))]),
            ]
        )
        let (input, output) = (try Self.name("In"), try Self.name("Out"))
        #expect(
            document.portTypes == [
                .init(
                    name: "Orders",
                    operations: [
                        .init(
                            name: "GetOrder",
                            input: .init(message: input),
                            output: .init(name: "reply", message: output),
                            faults: [.init(name: "gone", message: output)]
                        ), .init(name: "Tell", input: .init(message: input), output: .init(message: output), isNotification: true),
                    ]
                )
            ]
        )
    }

    @Test
    func `bindings hold what SOAP states and services their addresses`() throws {
        let document = try Self.read(Self.shop)
        #expect(document.bindings.map(\.soap?.version) == [.v1_1, .v1_2, nil])
        #expect(document.bindings.map(\.soap?.style) == [.document, .rpc, nil])
        #expect(
            document.bindings[0].operations == [
                .init(
                    name: "GetOrder",
                    action: "urn:shop/GetOrder",
                    style: .rpc,
                    input: .init(
                        namespace: try .init("urn:x"),
                        parts: ["parameters"],
                        headers: [.init(message: try Self.name("In"), part: "key")]
                    ),
                    output: .init(use: .encoded)
                )
            ]
        )
        #expect(
            document.services == [
                .init(name: "ShopService", ports: [.init(name: "OrdersSoap", binding: try Self.name("OrdersSoap"), address: "https://shop.example/orders")])
            ]
        )
    }

    @Test
    func `a SOAP body inside a multipart message is read`() throws {
        let document = try Self.read(
            """
            <definitions xmlns="http://schemas.xmlsoap.org/wsdl/" xmlns:soap="http://schemas.xmlsoap.org/wsdl/soap/"
              xmlns:mime="http://schemas.xmlsoap.org/wsdl/mime/" xmlns:t="urn:shop" targetNamespace="urn:shop">
              <binding name="OrdersSoap" type="t:Orders">
                <operation name="GetOrder">
                  <input><mime:multipartRelated><mime:part><soap:body use="encoded"/></mime:part></mime:multipartRelated></input>
                </operation>
              </binding>
            </definitions>
            """
        )
        #expect(document.bindings.first?.operations.first?.input == .init(use: .encoded))
    }

    @Test
    func `a schema document by itself is a description of its types alone`() throws {
        let document = try Self.read(#"<schema xmlns="http://www.w3.org/2001/XMLSchema" targetNamespace="urn:shop"><element name="Id" type="int"/></schema>"#)
        #expect(document.target?.value == "urn:shop")
        #expect(document.schemas.map(\.elements) == [[.init(name: "Id", type: .named(.init(.int)))]])
        #expect(document.messages.isEmpty)
    }

    @Test
    func `what is no description is refused`() {
        #expect(throws: W3C.WSDL.Error.root("a")) { try Self.read("<a/>") }
        #expect(throws: W3C.WSDL.Error.self) { try Self.read("<definitions>") }
        let wrong: [(String, W3C.WSDL.Error)] = [
            ("<message/>", .missing(attribute: "name", of: "message")),
            (#"<message name="a"><part name="b"/></message>"#, .missing(attribute: "type", of: "part")),
            (#"<binding name="a" type="q:b"/>"#, .schema(.prefix("q:b"))),
            (#"<binding name="a" type="b"><binding xmlns="http://schemas.xmlsoap.org/wsdl/soap/" style="x"/></binding>"#, .value("x", attribute: "style", of: "binding")),
            (#"<types><schema xmlns="http://www.w3.org/2001/XMLSchema"><element/></schema></types>"#, .schema(.missing(attribute: "name", of: "element"))),
        ]
        for (text, error) in wrong {
            #expect(throws: error) {
                try Self.read(#"<definitions xmlns="http://schemas.xmlsoap.org/wsdl/">\#(text)</definitions>"#)
            }
        }
    }
}
