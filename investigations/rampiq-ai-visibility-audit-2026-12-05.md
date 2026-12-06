# REA-D Investigation: RampIQ AI Search Audit

Date: 2026-12-05
Target: https://github.com/darrelldahlberg-aicode/AI-visibility-Audit
Comparison source: https://rampiq.agency/blog/chatgpt-seo-indexing-ranking/

## Mission
Use the REA-D local investigation workflow to perform an evidence-backed, read-only analysis of the current AI Visibility Growth System. Compare the eight feature groups below against existing code and tests. Do not equate search indexing with visibility in AI answers, and do not treat vendor claims as verified ranking factors.

## Confirmed baseline from target README
The system documents a real collector; four isolated experiences; versioned scoring based on verified evidence; withheld scores if evidence is incomplete; contact gate; client portal; weekly monitoring; monthly audits; approval workflow; Shopify and WordPress safe-change adapters; snapshots and rollback; privacy-checked research automation. Verify each implementation in code before assigning a verdict.

## Checklist
1. Crawl and indexability: robots.txt, sitemap, HTTP status, redirects, meta robots, canonical tags, blocked assets, rendered content. Distinguish supported bot access from actual third-party index coverage.
2. Structured data: schema/JSON-LD, entity details, errors, applicability by client vertical.
3. Brand/entity consistency: website and third-party references, source reliability, accuracy, privacy.
4. AI answer testing: buyer questions, models, brand mentions, quoted citations and source links, factual checks, drift detection, repeated verdicts.
5. Content opportunities: missing buyer answers, topical structure, internal links, human-reviewed briefs.
6. Citation intelligence and competitors: referring source categorization, competitor comparisons, citation opportunities, false-positive safeguards.
7. Dashboard and measurement: trends, sampling, evidence provenance, issue severity, proof of improvement, separation of observed vs inferred impact.
8. Safe execution: prioritized fix queue; approvals, rollback, immutable historical score data, tenant boundaries, tests, integration with Content-Scaling/Adley only after review.

## Required deliverable
For each check, record **Existing**, **Partial**, **Missing**, or **Not verified**. Cite file paths, line numbers, exact revision SHA, tests, and any public references. Supply a deduplicated backlog ranked by client impact, engineering effort, implementation risk, and dependencies. Identify existing open issues/PRs before proposing new work. Specify test cases and acceptance criteria.

## Boundaries
Read-only investigation. No production edits, merging, deployments, modified scoring, client data, credentials, or automated publishing. Keep personal and Orbit work isolated. REA-D is an MCP/CLI tool used by a connected agent and this document is a queued investigation brief, not evidence that a REA analysis session has run.

## Suggested workflow
1. Pin current branch/commit of both repositories.
2. Inventory collectors, scoring, reports, UI, adapter modules and automated tests.
3. Reconstruct relevant processing paths with REA-D where appropriate.
4. Validate RampIQ public claims against independently available technical docs.
5. Produce the gap matrix and prioritized build plan in a follow-up report.
