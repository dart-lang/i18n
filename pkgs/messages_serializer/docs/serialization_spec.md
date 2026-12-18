# Messages JSON Format Specification (v1)

A serialized message bundle is a single JSON array:

```json
[1, "<locale>", "<hash>", <message_0>, <message_1>, ...]
```

- `0`: format version (`1`).
- `1`: locale identifier (`String`, e.g. `"en"`, `"de_DE"`).
- `2`: 8-character template hash (`String`) shared across all locales of a bundle.
- `3+`: positional messages. A `null` entry marks a message stripped by shrinking.

## Message Encodings

- **Plain string (no placeholders):** `"Hello"`
- **Interpolated string (type `0`):** `[0, "About ", 0]` — alternating literal `String` segments and `int` argument indices.
- **Plural (type `1`):** `[1, argIndex, otherMsg, [marker, caseMsg, ...]]` — `marker` is an `int` for exact matches (`=0`, `=1`, ...) or a CLDR category name (`"zero"`, `"one"`, `"two"`, `"few"`, `"many"`).
- **Select (type `2`):** `[2, argIndex, otherMsg, {"case": caseMsg, ...}]`
- **Combined (type `3`):** `[3, subMsg0, subMsg1, ...]`
