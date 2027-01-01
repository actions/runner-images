---
name: pr-validation-comment
description: Draft short PR or issue comments about validation results in actions/runner-images. Use when asked to report a test build, a reproduction attempt, or a validation gap.
---

# Validation comments

State what you tested, what happened, and link to the result. One or two sentences are usually enough.

- A successful build does not prove that a reported issue is fixed. Say the issue did not reproduce only if someone checked the reported scenario on the built image.
- If validation is pending or covers only some affected images, say so plainly.
- Do not invent results or links. Do not include internal-only details in a public comment.
- Avoid filler: no summary of the PR, no restating the issue, no generic conclusions.

Example after checking the reported scenario:

> Ran a [test build](<build-url>) for Windows 11 ARM64. The WSL update prompt did not appear.

Example when validation is incomplete:

> The [Windows 2022 build](<build-url>) passed. Windows 2025 has not been tested yet.

Draft only. Do not post a comment without an explicit request.
