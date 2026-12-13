# Metadata Privacy Benchmark (2026–2027)

Open **CC0 1.0 forensic test corpus**, reproducible **`ExifTool` + `c2patool` + `sips`** audit scripts, and independent laboratory results for evaluating browser-local and CLI metadata removal tools across modern 2026 file formats.

Maintained by the engineering team behind **[MetadataCleaner.org](https://metadatacleaner.org/)** (100% browser-local metadata & C2PA remover).

- Interactive CC0 Test Suite & 1-Click Browser Inspector: **https://metadatacleaner.org/metadata-test-files**
- Full Verbatim 8-Format CLI Audit Logs: **https://metadatacleaner.org/blog/exiftool-c2patool-verification-benchmark**
- 7-Tool Network-Capture Lab Test (2026–2027): **https://metadatacleaner.org/blog/best-metadata-removers-2026**
- Paid REST API & Native Streamable HTTP MCP Server: **https://metadatacleaner.org/developers** ([OpenAPI 3.1](https://metadatacleaner.org/openapi.json) · [MCP Manifest](https://metadatacleaner.org/.well-known/mcp.json))

---

## Why This Benchmark Exists

Most "best metadata remover" reviews never test a real file. In December 2026 lab testing with Chromium network capture, `ExifTool 13.66`, `c2patool 0.29.0`, and macOS `sips`, we uncovered four recurring failures across popular online scrubbers:

1. **Hidden Server Uploads**: Several web tools claiming privacy still send raw user images via `POST` / `FormData` to remote servers.
2. **Missed C2PA 2.x WebP Chunks**: C2PA 2.x stores WebP Content Credentials in a RIFF `C2PA` FourCC chunk (distinct from legacy `JUMB`). Tools that only strip `EXIF`/`XMP` or `JUMB` leave signed C2PA claims intact.
3. **Lossy HEIC → JPEG Conversion**: Many browser scrubbers re-encode iPhone `.heic` photos into `.jpg`, discarding Display P3 ICC profiles and inflating file size.
4. **Raw-Byte PDF XMP Leaks**: Incremental PDF updates (including `exiftool -all=` without linearization) can leave orphaned author/XMP strings readable inside raw PDF bytes, while Print-to-PDF approaches destroy clickable `/URI` hyperlinks and ATS text parsing.

---

## CC0 1.0 Forensic Test Corpus (`corpus/`)

All 8 fixtures are 100% synthetic, privacy-safe files released under **CC0 1.0 Public Domain** (no real personal coordinates or private documents):

| File | Size | Injected Forensic Payloads | SHA-256 |
|---|---:|---|---|
| `c2pa-signed-jpeg.jpg` | 42,361 B | EXIF, GPS, sRGB ICC + real `c2patool 0.29.0` APP11 JUMBF manifest | `f15ed428e99c375c31caf4f048b8b2c17a34a7fc5ce348d9cd0ed75a9a6a6072` |
| `c2pa-prompt-png.png` | 70,705 B | Stable Diffusion/Flux `Parameters` prompt chunk + IPTC AI flag + `c2patool` `caBX` | `65d4eee317060cc494683946e8ef9f2317fdae27a782e1b9e4a1f17728c3baf8` |
| `c2pa-2x-webp.webp` | 67,646 B | Official C2PA 2.x RIFF `C2PA` FourCC chunk + XMP + ICCP | `7e2e234fbac48cb806e63b23ed4439aa5a14e584f8be774cd4550caf9c936161` |
| `iphone-display-p3.heic` | 10,501 B | Apple Display P3 ICC (`iprp/colr`) + ISOBMFF Exif/GPS metadata | `6f0e3115644d075f4b8f99f185dae3964388261b5ae8bbac73d657e6d6a417fe` |
| `resume-hyperlinks-xmp.pdf` | 2,320 B | `/Info` Author/Creator + Catalog `/Metadata` XMP stream + clickable `/URI` hyperlink | `68b820e3eb8ca926e7952d4cff44ff42ba7fa91382514badc1f8d35aa4a94672` |
| `financial-formulas.xlsx` | 3,106 B | `docProps/core.xml` + `app.xml` + `custom.xml` + live `=SUM(B2:B4)` formula | `dceadc2123e9a7bc650c7d34bb2e5b23c120bd82cba14707fa0f1072eb52cc87` |
| `client-proposal.docx` | 2,695 B | `docProps/core.xml` + `app.xml` + `custom.xml` author/company fields | `0c36688e9cc75aaa47bfff66657d2901f515781328c803ce01e740f0f7b25e13` |
| `presentation-deck.pptx` | 3,263 B | `docProps/core.xml` + `app.xml` (Company/Manager/TotalTime) + `custom.xml` | `b6fb1348b856700d65a15755b122fc9084b62bbdb09048ff344cee5f20c36128` |

Verify fixture integrity locally:

```bash
cd corpus && shasum -a 256 -c SHA256SUMS.txt
```

---

> **Corpus Versioning Note (Reconciliation With Full-Resolution Blog Logs)**: The files in `corpus/` are compact, deterministic CC0 1.0 synthetic fixtures (1–71 KB) published for fast, reproducible CI and browser verification across all 8 formats. Larger byte counts cited in our December 2026 editorial blog post (e.g., 302 KB JPEG, 669 KB WebP, 113 KB HEIC) correspond to higher-resolution test frames run in the same `ExifTool 13.66` / `c2patool 0.29.0` pipeline. Every fixture in `corpus/` produces the exact same 0 privacy/provenance metadata tag outcome (while preserving essential display ICC color profiles).

## Reproducible Audit Commands

Run any fixture through your metadata remover of choice (or online at [metadatacleaner.org](https://metadatacleaner.org/)), then audit the cleaned output locally:

```bash
./scripts/verify.sh path/to/cleaned-file.webp
```

Or run the underlying CLI commands directly:

```bash
# 1. Inspect every remaining metadata tag with ExifTool
exiftool -G1 -s -a -u cleaned-file.jpg

# 2. Confirm zero C2PA Content Credentials remain (expects: Error: No claim found)
c2patool cleaned-file.webp

# 3. Verify macOS native HEIC decode and Display P3 ICC color profile preservation
sips -g pixelWidth -g pixelHeight -g profile cleaned-iphone.heic

# 4. Verify 0 raw-byte XMP / author leaks in PDF
grep -aEo '(Author|Creator|x:xmpmeta|dc:creator)' cleaned-resume.pdf
```

---

## Summary of 2026–2027 Lab Results

| Tool | Zero-Upload (Network Audited) | JPEG & WebP C2PA 2.x | iPhone HEIC (Display P3) | PDF Raw Bytes & `/URI` Links | Office (DOCX/XLSX/PPTX) | Notes & Honest Trade-Offs |
|---|---|---|---|---|---|---|
| **[MetadataCleaner.org](https://metadatacleaner.org/)** | **Yes — 0 bytes uploaded** (100% browser-local Web UI) | Lossless: JPEG `42.4 KB → 9.2 KB`, WebP `67.6 KB → 3.3 KB` (`c2patool`: No claim found) | **In-place lossless HEIC** (`10.5 KB → 10.5 KB`, Display P3 kept) | `2,320 B → 1,201 B` (**0 raw-byte leaks**, `/URI` intact) | Full `docProps` scrub; Excel `=SUM()` intact | **Unlimited free single files up to 25 MB (no login)**. Paid Credit Packs ($4.90+) & Pro ($9/mo) unlock 25-file ZIP batches, 100–500 MB local files, and a stateless edge **REST API & native MCP Server**. |
| **[ExifTool 13.66](https://exiftool.org/)** (CLI) | **Yes — local CLI** | Lossless & clean (`No claim found`) | Lossless | Incremental update can grow size (`2,320 B → 2,607 B`) & leave raw-byte strings unless linearized | Read-only / not for rewriting DOCX/XLSX | Gold-standard desktop CLI; requires terminal installation. |
| **[mat2](https://0xacab.org/jvoisin/mat2)** (CLI) | **Yes — local CLI** | Strips common metadata | Depends on local codec libs | Rewrites PDFs cleanly | Supported via Python libs | Strong Linux/desktop privacy CLI; requires local install. |
| **Typical Cloud Web Scrubbers** | **No** (files uploaded via HTTP POST to remote servers) | Often miss WebP `C2PA` 2.x or re-encode | Frequently unsupported or converted to JPEG | Uploads confidential CVs/contracts | Limited or server-processed | Requires trusting third-party server retention policies. |

---

## Honest Technical Boundary: Metadata vs. Pixel Watermarks (SynthID)

Removing file metadata (EXIF, GPS, IPTC `DigitalSourceType`, XMP, PNG prompt chunks, and C2PA Content Credentials) removes **100% of container-level provenance tags**, verified by `ExifTool` and `c2patool`.

However, **pure metadata stripping cannot remove pixel-frequency neural watermarks** such as [Google DeepMind SynthID](https://deepmind.google/technologies/synthid/) embedded in Gemini / Nano Banana 3 images. See our full technical explanation: [Can You Remove SynthID & C2PA Metadata from Gemini / Nano Banana 3 Images?](https://metadatacleaner.org/blog/can-you-remove-synthid-and-c2pa-from-gemini-nano-banana-3).

---

## Primary Standards & References

- [C2PA Technical Specification (Coalition for Content Provenance and Authenticity)](https://c2pa.org/)
- [ExifTool by Phil Harvey](https://exiftool.org/)
- [W3C PNG Specification](https://www.w3.org/TR/png-3/)
- [Google DeepMind SynthID](https://deepmind.google/technologies/synthid/)
- [MetadataCleaner Official Website & Tools Directory](https://metadatacleaner.org/all-tools)
