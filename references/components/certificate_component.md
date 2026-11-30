# Certificate Component Reference (Awareness Only)

## Contents
- Scope
- Referencing a Certificate
- Never Push a Pulled Certificate
- PGP Environment Extensions
- Expiry

## Scope

Certificate components (`type="certificate"` for X.509, `type="certificate.pgp"` for PGP, each private or public) hold keys the agent must not handle. The user creates or imports them in the Boomi GUI; the agent finds them by ID and references them. Do not create certificates through the API, and do not ask the user for a key or passphrase.

Find certificates with `bash <skill-path>/scripts/boomi-component-search.sh --type certificate,certificate.pgp`. CA certificates are not components.

## Referencing a Certificate

Every reference holds the certificate's bare component ID, even where the attribute name ends in `alias`.

| Where | Attribute / field | Certificate |
|-------|-------------------|-------------|
| PGP Encrypt step | `encryptalias`, `signalias` | recipient (public or private PGP), signer (private PGP) |
| PGP Decrypt step | `decryptalias`, `signalias` | private PGP, signer's PGP cert |
| HTTP Client connection `SSLOptions` | `clientsslalias`, `trustedcertalias` | private X.509, public X.509 |
| REST connection | fields `privateCertificate`, `publicCertificate` | private X.509 (client), public X.509 (trusted server) |

PGP step shape: `data_process_step.md` § PGP Encrypt / Decrypt. Connection shapes: `http_client_component.md`, `rest_connection_component.md`.

Deploying a process packages the certificates it references. Redeploy after a certificate changes.

## Never Push a Pulled Certificate

A pull returns placeholder values in `CertificateData` and `password`, not key material. Subject, issuer, validity and fingerprints on X.509 are readable.

Pushing a pulled `certificate.pgp` is accepted and leaves a certificate that fails at run time. `boomi-component-create.sh` and `boomi-component-push.sh` refuse both certificate types. Only restoring a prior version from Revision History in the GUI, then redeploying, repairs it. Pushing a pulled X.509 certificate is rejected by the platform (`The certificate appears to be invalid`).

## PGP Environment Extensions

A process declares a PGP certificate extensible once per certificate, not per step:

```xml
<PGPOverrides>
  <PGPOverride id="{CERT_ID}" name="{LABEL}" overrideable="true"/>
</PGPOverrides>
```

See `process_extensions.md` for the empty `processOverrides` warning. After a process declaring the certificate is deployed, set an override with `boomi-extensions.sh set -`:

```json
{"PGPCertificates":{"PGPCertificate":[{"id":"{DECLARED_CERT_ID}","value":"{REPLACEMENT_CERT_ID}"}]}}
```

Clear it with `{"id":"{DECLARED_CERT_ID}","useDefault":true}` on the same entry. The override replaces the certificate in every Encrypt and Decrypt step that references it, on the next execution, without a redeploy.

## Expiry

`bash <skill-path>/scripts/boomi-cert-expiry.sh [--days N]` lists X.509 certificates deployed to runtimes that expire within N days (default 30, includes already-expired), with component ID, runtime, environment and expiry date. PGP and undeployed certificates are not returned; for an X.509 certificate not deployed, read `Validity` `expireDate` from the pulled component.
