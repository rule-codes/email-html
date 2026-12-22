# email-html

Use this package when you write the HTML body of an email as Swift views, or want to save an Email as an .eml file that Apple Mail opens as a draft.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/email-html", branch: "main")`
- `.product(name: "Email HTML", package: "email-html")`
- `.product(name: "Email HTML Rendering", package: "email-html")`

## Products

- `Email HTML` (library)
- `Email HTML Rendering` (library)

## Traits

- `EmailHTMLRendering`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Email_HTML

- `Email.HTML` (enum)
- `Email.HTML.Apple` (enum)
- `Email.HTML.Apple.Message` (struct)
- `Email.HTML.Apple.Message.Error` (enum)

### Email_HTML_Rendering

- `Email.HTML.Document` (struct)
- `Email.HTML.Header` (struct)
- `Email.HTML.Link` (struct)
- `Email.HTML.Paragraph` (struct)
- `Email.HTML.Paragraph.Size` (enum)
- `Email.HTML.Spacing` (enum)
- `Email.HTML.Stack` (struct)
- `Email.HTML.Stack.Alignment` (enum)
