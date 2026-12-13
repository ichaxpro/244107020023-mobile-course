# Risk Register - Campus Notify

| ID | Risk | Related finding | Severity | Decision | Reason | Owner | Review trigger |
|---|---|---|---|---|---|---|---|
| R1 | Notes are stored unencrypted in SQLite | SEC-006 | Medium | Accepted | Course demo, no real personal data; app-private storage; backup disabled. | Developer | Before storing real user data |
| R2 | Authentication and tokens are mocks; client-side route guard only | SEC-007 | High if real | Accepted (beta only) | No real backend exists. Authorization must be enforced on the server before any real use. | Developer | When a real API is connected |
| R3 | Release is signed with the debug key | SEC-007 | Medium | Accepted (beta only) | Distribution is limited to invited testers via Firebase App Distribution. Not suitable for Play Store. | Developer | Before any public release |
| R4 | Certificate pinning not implemented | - | Medium | Not applied | The API domain is a placeholder, so there is nothing real to pin. Pinning without a rotation plan can lock users out. | Developer | When the real domain and certificate owner are known |
| R5 | Firebase API key may be unrestricted | SEC-008 | Low-Medium | Open | Needs a check in Google Cloud Console. | Developer | This week |
| R6 | Obfuscation is only a deterrent | SEC-002 | Low | Accepted | No secrets are stored in the client; it is not relied on as a control. | Developer | - |
| R7 | Outdated dependencies | SEC-009 | Medium | Open | CI now reports them; decisions per package still needed. | Developer | Each release |

Severity values are my own estimates. Accepted risks must be revisited at the
review trigger.
