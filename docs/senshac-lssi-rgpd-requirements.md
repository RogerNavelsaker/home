# Sens*hac — Spanish LSSI-CE & RGPD / LOPDGDD Legal Requirements

Reference note for completing `NacoSolutions/senshac-content/legal/{es,ca,en}/legal-notice.mdx` and `privacy-policy.mdx` before final production launch.

## 1. LSSI-CE (Art. 10) — Aviso Legal (`legal-notice.mdx`)

Required service-provider identification:
- **Full legal name / Razón social** (currently only `Sens*hac`)
- **NIF / CIF** (currently missing)
- **Full physical / professional address** (currently only `Barcelona, España`)
- **Direct contact email** (`ester@senshac.com` — already present)
- **Mercantile Registry details** (*datos registrales*) — required only if operating as an SL/SA (not required for *autónoma*)

## 2. RGPD (Art. 13) & LOPDGDD — Política de Privacidad (`privacy-policy.mdx`)

- **Data Controller identity:** Full legal name, NIF, full address, and `ester@senshac.com`.
- **Purpose, legal basis, retention & ARCO-POL rights** (including right to complain to AEPD `aepd.es`): already present.
- **Data processors (*encargados del tratamiento*):** Ensure **Resend**, **Cal.com**, **Cloudflare**, and **Google Workspace** are explicitly listed.
- **Form consent:** `Acepto la política de privacidad` checkbox is already wired on all 3 forms (`direct`, `guided`, `consultation`).
- **Cookies:** No tracking/marketing cookies are used (only strictly necessary Cloudflare Turnstile security), so no cookie banner is needed; note this explicitly in the policy.
