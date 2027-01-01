---
name: pr-description
description: Draft or rewrite pull request descriptions for actions/runner-images. Use when asked to write, shorten, or fix a PR description.
---

# PR descriptions

Write in plain English. State what changed. Remove any sentence that gives the reviewer no new information.

- Follow the [PR template](../../pull_request_template.md). Keep its sections and their order, and do not add text between them.
- Link the issue the PR addresses, if there is one.
- Write one sentence of motivation.
- Describe the change in one or two short bullets. Name the affected OS or architecture when the change does not apply to all images.
- Mention a test only if the PR adds or changes one.
- Keep details that affect compatibility, scope, or the review decision. Leave out routine steps, restated diffs, and statements that are always true, such as "The software report will be updated from the built image."
- Do not include internal-only details in a public PR.

Example of the description of changes:

> - Disabled the privacy experience on Windows 11 ARM64 using the [documented policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-privacy#disableprivacyexperience).
> - Added a test for the policy value.

Draft only. Do not edit a PR description without an explicit request.
