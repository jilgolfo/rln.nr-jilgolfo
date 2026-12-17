# {{Component name}}

## {{Project name}}

## Table of Contents

- [Overview](#overview)
  - [Background](#background)
- [Coverage](#coverage)
  - [Target Code and Revision](#target-code-and-revision)
  - [Supporting Documentation](#supporting-documentation)
  - [Circuit List](#circuit-list)
  - [Status](#status)
  - [Dependencies](#dependencies)
- [Formal Verification](#formal-verification)
  - [Regeneration](#regeneration)
  - [Circuits](#circuits)
    - [{{Circuit name}}](#{{circuit-heading-fragment}})
- [Our Methodology](#our-methodology)

# Overview

## Background

{{In one short paragraph, explain in plain language what the protocol does for its users.}}

{{Briefly describe the formal verification work performed and what the proofs checked. Attribute the work to the team identified in the project record.}}

In this branch of {{Project name}}, we aim to prove soundness and completeness for the circuits in scope. {{If the project owner supplied a formal specification, link it and state that both claims are derived from it. Otherwise state that we automatically generated the circuit specifications and defined both claims relative to them.}}

# Coverage

## Target Code and Revision

{{Briefly describe the formal verification work and the code it covered.}}

The following components were in scope.

- [{{In-scope repository or component}}]({{commit-pinned-component-url}})

<!-- List documented exclusions only. Identify the source revision and the tested formalization revision by role, even when they coincide. -->

The following components were outside the formal verification scope.

- [{{Excluded component}}]({{commit-pinned-exclusion-url}})

The initial review used the following source revisions.

- {{Source repository or snapshot}} — [`{{source revision}}`]({{commit-pinned-source-url}})

The verification used the following revisions.

- {{Tested code or formalization}} — `{{verification revision}}` ([verification record]({{verification-record-url}}))

The review used the following repository clone.

- [{{Audit clone name}}]({{audit-clone-url}})

All file references in this document use Unix-style paths relative to the project’s root directory. Third-party code and dependencies are outside the review scope except where explicitly included.

## Supporting Documentation

The following project documentation was available to the review team.

- [{{Project document title}}]({{document-url}})

This repository also references the following sources.

- [{{Cited document or verification record}}]({{citation-url}})

## Circuit List

<!-- Give each reviewed entry point its own row and pinned source link. -->

| Circuit | Pinned source entry |
| --- | --- |
| [{{Circuit name}} ({{entry point}})](#circuit-{{entry-id}}) | [`{{source file}}`]({{commit-pinned-entry-url}}) |

## Status

<!-- If source review found a missing constraint, open this section with the exact operand, missing check, promised requirement and supported effect. Cite the requirement and code. Name the affected entry only when its caller and constraint path have been checked. Follow with what Lean proved under which hypotheses or at which helper, and whether the original entry claim is proved, open or formally refuted at that scope. -->

{{State whether the client supplied the formal specification, the review team derived it, or both contributed. Identify the source material.}}

{{Give the number of gap decisions for each circuit and the number with human review pending. List each clause left out of the ideal specification in one sentence that says what an attacker is free to do, and link its row in the specification decisions.}}

{{State the build result and the scope of the separate satisfiability checks. Count each proposition row under its direction. State whether the full soundness and completeness implications were proved.}}

| Proposition status | Soundness rows | Completeness rows |
| --- | ---: | ---: |
| Verified | {{count}} | {{count}} |
| Verified under logical assumptions | {{count}} | {{count}} |
| Partially verified | {{count}} | {{count}} |
| Pending without a checked result | {{count}} | {{count}} |
| Disproved in the current tables | {{count}} | {{count}} |
| **Total** | **{{soundness total}}** | **{{completeness total}}** |

{{Explain the conditions on verified results and the remaining gaps or refutations. Link the relevant propositions or trust boundaries.}}

## Dependencies

| Dependency | Pinned source |
| --- | --- |
| {{Dependency name}} | [`{{revision}}`]({{dependency-source-url}}) |

# Formal Verification

## Regeneration

To rerun the build with an AI agent, open the checkout and ask the agent to follow the build instructions in [AGENTS.md](AGENTS.md).

To run the checks yourself, start at the root of a clean checkout of the revision of this agent review and check your tool versions and build parameters against the [prerequisites](AGENTS.md#prerequisites) and [build record](build-parameters.json).

<!-- Replace the command placeholders with the tested commands and required arguments from AGENTS.md. For a source-only revision, replace the command blocks and result instructions with the current proof availability. -->

To check a selected circuit proof, run

```sh
{{scoped-proof-replay-command}}
```

To regenerate the translations and check all published Lean proofs for the release, run

```sh
{{clean-release-replay-command}}
```

{{Give the expected success output and checked declaration count. Explain how to match those results to the theorem and trust report for each claimed proof in the proposition list.}} See the [checkout replay instructions](AGENTS.md#replay).

## Circuits

<!-- Use the Markdown heading’s generated fragment for each circuit’s contents link. Preserve underscores in circuit names. Repeat the entry block below it for each reviewed entry point. Replace the Patches link with plain text “Patches (unpatched)” when the entry has no local patches. Ignore empty-directory markers. Mark pending artifacts in plain text. -->

<a name="circuit-{{circuit-id}}"></a>

### {{Circuit name}}

<a name="circuit-{{entry-id}}"></a>

#### {{Entry point}}

- [Specification]({{package-path}}/specification/SPECIFICATION.md)
- [Specification Decisions]({{package-path}}/specification/SPEC_DECISIONS.md)
- [Patches]({{package-path}}/patches/)
- [Proposition List]({{package-path}}/specification/PROPOSITIONS.md)
- [Trust Boundary]({{circuit-index-package-path}}/TRUSTBOUNDARY_INDEX.md)

# Our Methodology

We document each formalization step, from the circuit specification to the theorem checked in Lean. This gives the project team and human reviewers a clear view of the trust boundary. They can see what the proof establishes, which assumptions it uses, and which checks the surrounding system must enforce.
