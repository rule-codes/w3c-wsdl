# w3c-wsdl

An independent implementation of W3C WSDL. Not affiliated with, endorsed by or certified by the W3C.

Use this package when you need to read a WSDL 1.1 description of a web service into Swift values: its types, messages, port types, bindings and services.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/w3c-wsdl", branch: "main")`
- `.product(name: "W3C WSDL", package: "w3c-wsdl")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `W3C WSDL` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### W3C_WSDL

- `W3C.WSDL` (enum)
- `W3C.WSDL.Binding` (struct)
- `W3C.WSDL.Binding.Direction` (struct)
- `W3C.WSDL.Binding.Header` (struct)
- `W3C.WSDL.Binding.Operation` (struct)
- `W3C.WSDL.Binding.SOAP` (struct)
- `W3C.WSDL.Binding.SOAP.Style` (enum)
- `W3C.WSDL.Binding.SOAP.Version` (enum)
- `W3C.WSDL.Binding.Use` (enum)
- `W3C.WSDL.Document` (struct)
- `W3C.WSDL.Error` (enum)
- `W3C.WSDL.Import` (struct)
- `W3C.WSDL.Message` (struct)
- `W3C.WSDL.Message.Part` (struct)
- `W3C.WSDL.Message.Part.Content` (enum)
- `W3C.WSDL.PortType` (struct)
- `W3C.WSDL.PortType.Direction` (struct)
- `W3C.WSDL.PortType.Operation` (struct)
- `W3C.WSDL.Service` (struct)
- `W3C.WSDL.Service.Port` (struct)

## Left out

The edition: Web Services Description Language (WSDL) 1.1, W3C Note of 15 March 2001. WSDL 2.0 is not read.

- Documentation is not kept.
- Of the bindings, SOAP 1.1 and SOAP 1.2 are read; those of HTTP GET and POST and of MIME are named without their contents, but for the SOAP body within a MIME multipart.
- What a description imports is named, not fetched. A schema document by itself is read as a description that holds only types.
