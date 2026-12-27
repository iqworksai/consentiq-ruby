# consentiq-ruby

Server-side Ruby SDK for ConsentIQ. Record consent from your backend, check whether a person
already consented, send events from your own systems through an inbound webhook, and verify the
webhooks ConsentIQ sends you.

Ruby 3.1 or later, tested on 3.1 to 4.1. No runtime dependencies: it uses only the standard
library (`net/http`, `openssl`, `json` and `erb`).

```bash
gem install consentiq
```

or in your Gemfile:

```ruby
gem 'consentiq'
```

## Set up

```ruby
require 'consentiq'

consentiq = ConsentIQ::Client.new(
  base_url: 'https://<your ConsentIQ host>',                 # as the integration guide shows it
  api_key: ENV.fetch('CONSENTIQ_KEY'),                       # server API key from the property's Credentials
  identity_secret: ENV.fetch('CONSENTIQ_IDENTITY_SECRET', nil) # optional, for consents.status
)
```

Keep the API key and secrets on your server. Never send them to a browser or an app.

## Record consent

```ruby
point = consentiq.consent_points.get('<consent point token>')
# point.consent_items: [#<ConsentIQ::Generated::ConsentPointItem consent_item_id, label, description, data_items, is_required>]

result = consentiq.consents.record(
  token: '<consent point token>',
  email: 'person@example.com',            # or phone: '+919876543210'
  items: { '<consent_item_id>' => true }, # every required item must be true
  channel: 'api',                         # optional: api, chatbot or ivr
  evidence_ref: 'order-1234',             # optional: what proves the person agreed
  idempotency_key: 'order-1234'           # recommended: your own ID for this one decision
)
result.consent_id
result.proof_hash
```

Each save carries an idempotency key, and a failed or timed-out request is retried with the same
key, so a retry returns the first record instead of creating a second one. Pass your own
`idempotency_key`, built from the order, call or message ID, so a repeat that starts on your side is
covered too, such as a redelivered message or a restarted process. A key is remembered for a day.

- It takes 8 to 128 letters, digits, `-` or `_`. Hash an ID that has other characters, such as a
  WhatsApp message ID: `OpenSSL::Digest::SHA256.hexdigest(message_id)`.
- Use a new key for each new decision. The same key with different input is refused with the code
  `idempotency_key_reused`.
- `result.replayed?` is true when ConsentIQ answered from an earlier save with the same key.

If `record` still fails after its retries, the error carries the key it used. Call it again with
that key and the same input:

```ruby
begin
  consentiq.consents.record(**input)
rescue ConsentIQ::Error => e
  raise unless e.may_have_succeeded?

  save_for_later(input.merge(idempotency_key: e.idempotency_key))
end
```

## Check existing consent

```ruby
status = consentiq.consents.status(
  token: '<consent point token>',
  identifier: 'person@example.com'
)
status.skip?      # true when the person already consented
status.consent_id
```

The client signs an identity token with `identity_secret`. To sign one yourself, for example to
hand it to a web page, use
`ConsentIQ.sign_identity_token(identifier:, consent_point_token:, secret:)`. Phone numbers must be
in E.164 form with their country code. An identifier ConsentIQ would refuse, such as an email
without a dot in its domain or a phone number too short to be valid, raises an `ArgumentError`
instead of signing a token the server cannot match. `ConsentIQ.normalize_identifier` gives the form
that gets signed.

Pass `redirect:` with a URL on one of the consent page's redirect origins to get it back signed as
`redirect_url` when `skip?` is true.

## Send events from your systems

Create an endpoint under **Settings > Inbound webhooks** in ConsentIQ and keep its URL and signing
secret.

```ruby
endpoint = consentiq.inbound_webhook(
  url: ENV.fetch('CONSENTIQ_INBOUND_URL'),
  secret: ENV.fetch('CONSENTIQ_INBOUND_SECRET')
)

endpoint.assert_consent(
  identifier: { type: 'email', value: 'person@example.com' },
  decisions: { '<consent_item_id>' => true },
  event_id: 'crm-event-123' # optional; a resend with the same id is ignored
)
endpoint.withdraw_consent(identifier: { type: 'email', value: 'person@example.com' },
                          decisions: { '<consent_item_id>' => false })
endpoint.update_dsr_status(request_id: 'DSR-0042', status: 'Completed')
```

`ConsentIQ::InboundWebhook.new(url:, secret:)` also works on its own, without an API key.

## Verify ConsentIQ's webhooks

```ruby
# Rails
class ConsentIQWebhooksController < ActionController::API
  def create
    webhook = ConsentIQ.verify_webhook(request.raw_post, request.headers, ENV.fetch('CONSENTIQ_WEBHOOK_SECRET'))
    if webhook.consent_event?
      webhook.consent_event.data.decisions.purposes # ...
    end
    head :ok
  rescue ConsentIQ::WebhookVerificationError
    head :bad_request
  end
end

# Sinatra or plain Rack
post '/hooks/consentiq' do
  webhook = ConsentIQ.verify_webhook(request.body.read, request.env, ENV.fetch('CONSENTIQ_WEBHOOK_SECRET'))
  # webhook.type, webhook.id, webhook.to_h ...
  200
end
```

Pass the raw body: the signature covers the exact bytes. Headers can be a Hash with any key case,
a Rack env, or Rails' `request.headers`; a header sent more than once is read as its values joined
with `, `. Any `v1` signature in the header that matches verifies, so a webhook signed with an old and
a new secret during a rotation passes.

`verify_webhook` returns a `ConsentIQ::VerifiedWebhook`:

- `type` and `id`
- `consent_event?`, `dsr_event?` and `test_event?`
- `consent_event`, `dsr_event` and `test_event`, the generated models, each `nil` for another kind of
  event; `typed_event`, the model for the exact type (such as `Generated::ConsentCreatedEvent`), `nil`
  for a type this version does not know; and `envelope`, the fields every event shares
- `to_h`, the decoded JSON with string keys

Fields a model does not name stay in its `additional_properties`, so an event from a newer ConsentIQ
still reads. A webhook that does not verify raises a `ConsentIQ::WebhookVerificationError` whose
`reason` is one of the `ConsentIQ::WebhookVerificationFailure` values (`missing_signature`,
`malformed_signature`, `timestamp_out_of_tolerance`, `signature_mismatch` or `invalid_payload`). An
empty secret raises an `ArgumentError`.

## Errors and retries

A refused request raises `ConsentIQ::Error` with `status`, `error_code`, `field` and `conflict_code`.
Network failures, timeouts, `429` and `5xx` answers are retried up to three times with backoff,
honoring `Retry-After` as whole seconds (digits only) or as an HTTP date, never waiting longer than
`max_delay:`; any other `Retry-After` value is ignored.
`may_have_succeeded?` is true when the request may have been recorded even though no answer arrived,
and `idempotency_key` is the key `consents.record` sent; the original network exception is the
error's `cause`. Tune it with `retries:` (`0` sends each request once), `base_delay:`, `max_delay:`
and `timeout:` (seconds), or pass your own `transport:` (see `ConsentIQ::NetHTTPTransport`).

- A redirect is never followed: a `3xx` raises `ConsentIQ::Error`, so the API key never reaches
  another host. A transport you pass yourself must not follow redirects either.
- A `2xx` answer that is not a JSON object, does not fit its model, lacks a required field or holds
  null in one the spec does not make nullable (at the top level or in any nested object, checked
  against the generated `REQUIRED_FIELDS` and `NON_NULL_FIELDS`), or is over 10 MiB raises `INVALID_RESPONSE` with `may_have_succeeded?` true, and is not retried. This covers every
  answer, consent page reads included.
- A non-`2xx` answer over 10 MiB keeps its status: it raises `HTTP_ERROR` and is retried only when
  that status would be.
- An inbound webhook endpoint made with `client.inbound_webhook` shares the client's transport.

Every secret (API key, identity secret, webhook and inbound signing secrets) is refused when empty,
so a missing environment variable fails loudly instead of signing with an empty key. An API key with
a line break is refused, and `inspect` on the client and an inbound webhook endpoint never shows a
secret. `Marshal.dump` and `YAML.dump` of either raise a `TypeError` rather than write one out.

## Development

```bash
bundle install
git clone https://github.com/iqworksai/consentiq-sdk-tests.git   # the shared conformance vectors
bundle exec rake test
bundle exec rubocop
```

The test suite asserts every case in `consentiq-sdk-tests/vectors/vectors.json`; set
`CONSENTIQ_SDK_VECTORS` to read them from elsewhere. CI pins the vectors to a fixed commit and
checks that a broken vector fails the suite.

`lib/consentiq/generated/` holds the models, enums, protocol constants and operations, generated
from the ConsentIQ OpenAPI spec, API version 1.0.0, webhook contract 2026-09-10
(`ConsentIQ::Generated::Protocol::API_VERSION` and `ConsentIQ::WEBHOOK_CONTRACT_VERSION`). Do not
edit those files by hand.

## License

MIT
