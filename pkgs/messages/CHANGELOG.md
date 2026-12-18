## 0.3.0-wip

- Adapt to output data files to assets.
- Migrate `examples_flutter` to `package:material_ui` and allow `intl: ^0.20.0`.
- Apply the `cleaner` passed to `Message.generateString` to each literal
  segment of a `StringMessage`, instead of ignoring it, or throwing, for
  messages with arguments.
- Replace `MessageList`, `JsonDeserializer`, and `PluralSelector` with a
  zero-dependency `MessageBundle` and `PluralRule` API using JSON format v1.

## 0.2.0

- Remove `IntlObject` interface.
- Introduce `PluralRules` to retrieve the correct message for plurals.

## 0.1.1

- Update README.

## 0.1.0

- Initial version.
