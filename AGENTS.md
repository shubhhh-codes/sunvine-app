# Sunvine EV Agent Instructions

## Start here

Read `CONTINUITY.md` at the start of every assistant turn before taking action. It is the canonical project briefing across compaction. Read `docs/BUSINESS_GOALS.md` before making product or architecture decisions. Keep chat in Roman-script Hinglish and files in English.

Work within the current authorized task. Complete routine reversible implementation and verification without adding approval gates. Do not copy restrictions from sibling repositories. Never claim a check passed unless it was run.

## Business core

Sunvine is building a company-controlled EV charging platform after the prior Ionage engagement ended. This repository is its Android-first Flutter customer app. Company APIs, CSMS, operations portal, and infrastructure are separate systems.

- The MVP operates and takes payments only for Sunvine-owned chargers. External public stations are discovery/directions only; do not imply live availability or charging control without verified integration.
- Customer journeys: OTP login, station/connector discovery, QR entry, prepaid top-ups, start/live/stop charging, receipts/history, and support.
- Backend owns authentication validation, wallet ledger, holds, connector reservation, session authority, tariff snapshots, billing, and reconciliation. The client displays authoritative responses and initiates tracked requests.
- The MVP allows one active session per account. Separate connector-level contention must be resolved atomically on the backend.
- A start timeout is an uncertain state, not a confirmed failure. Preserve request identity; reconcile before retrying. Never fabricate a successful start, stop, payment, or wallet credit.
- Missing final meter readings require explicit provisional billing and Finance review. Offline limits must be proven on the actual charger/firmware.
- No direct phone-to-charger OCPP connection belongs in the customer app. Charger protocol/version remains subject to hardware verification.
- Roaming, fleet concurrency, guest browser charging, and iOS are outside the MVP.
- Existing APK findings are reference evidence, not a contract for the new backend or permission to reuse vendor services/credentials.

See `docs/BUSINESS_GOALS.md` for responsibilities, gates, source documents, and open decisions.

## Modular implementation

- Hard limit: no first-party code file over 300 physical lines, including comments and blank lines. Documentation may be longer. Split responsibilities instead of omitting required behavior.
- Keep entrypoints stable. Put configuration, views, state, repositories, and integrations in focused modules. Plan foreseeable extension seams; do not introduce placeholder interfaces or speculative packages without a need.
- Use the feature-first structure in `docs/ARCHITECTURE.md`. Views do not call remote services or calculate authoritative wallet/billing values.
- No silent default fallbacks during development. Missing configuration, invalid states, and unavailable dependencies must fail explicitly. User-facing error states may explain recoverable failures without hiding the underlying error.
- Never leave empty try/catch blocks or suppress errors just to pass checks. Preserve diagnostic context while redacting sensitive data.
- Prefer maintained open-source libraries over custom implementations of solved problems. Before introducing a new package/provider, explain need, alternatives, maintenance, license, self-hosting suitability where relevant, and obtain the user's selection. Flutter scaffold dependencies already exist; no extra runtime libraries have been selected.
- Design around customer tasks and understandable states, not database tables or developer setup details.

## Imports and formatting

Hard rule: "Never re-order or touch imports unless you are adding a new dependency. Preserve existing order."

For a required new package or source-module import, make the smallest necessary addition and preserve existing relative order. New source files declare only their required imports. Do not organize imports, remove/reorder unrelated imports, or perform cleanup-only edits. If removing an import is required for a passing analyzer and no new dependency is being added, flag the conflict rather than silently overriding this rule.

"Do not format, linter will run after you."

Agents do not hand-format existing code or run broad automatic cleanup. Formatting is owned by `dart format`, invoked through the documented tooling and pre-commit hook. `dart format` does not sort imports. No import-sorting tool has been selected. Keep editor import organization disabled. Do not add ESLint/Biome to a Dart-only project.

## Practical guardrails

- No secrets, service-account keys, signing keys, real OTPs, bearer tokens, or personal/payment data in source, logs, examples, or commits. Public mobile config is not a secret vault.
- No live API calls, OTP sends, account login, charging commands, payments, production deployment, store publication, or vendor access changes under a scaffold-only task.
- Keep company accounts, development/staging/production configuration, and service adapters explicit. Do not embed Ionage endpoints or assume Firebase/Razorpay for the new product.
- Do not modify global Git/IDE settings, disable security controls, or bypass hooks to get green checks. Local Git initialization and hook setup are authorized for this foundation task; commits and pushes are not part of it.
- Generated code also needs modularity planning. Do not vend generated or third-party source into this repo to evade the line limit.
- Tests must exercise useful behavior or business risk; avoid tests that only mirror implementation. Run the relevant checks after code changes.

## Verification

- `dart run tool/check.dart`: source policy checks, formatting check, analysis, and tests.
- `dart run tool/check.dart --pre-commit`: staged content policies, tool-owned formatting, analysis. Formatter changes to staged paths cause the commit to stop; inspect and restage deliberately.
- `dart run tool/check.dart --pre-push`: tracked source policies, formatting check, analysis, and tests.
- Local bootstrap: `dart run tool/setup.dart` installs repository-local hooks and checks SDK pins. It never stages, commits, pushes, or edits global configuration.
- Policies include the 300-line cap, obvious empty catches, common private credential signatures and filenames. These are bounded checks, not proof that all secrets or errors are absent.

## Continuity

Read `CONTINUITY.md` at the start of a turn for context, but **do not** log routine code changes, builds, ADB commands, device installs, or check/test runs to `CONTINUITY.md`. Update `CONTINUITY.md` only when the user explicitly asks or when a major product/architecture decision changes.

Do not print a **Ledger Snapshot** in chat replies unless requested. Final replies report changes, observed verification, and material limitations concisely.

<!-- BEGIN AWS Agent Toolkit rules -->
# AWS Guidance for the new AWS experience

This user has signed up for the new AWS experience. This experience lets you sign into AWS using a social provider and requires the following additional context.

Where this guidance conflicts with the project's own instructions, the project's instructions take precedence.

## Context

### Terminology:

- Say "project" instead of "account" — a project contains an AWS account and settings for sharing with other collaborators
- Say "team member" instead of "IAM user" — users are invited by email, not created or federated in IAM
- Say "AWS Settings" when referring to management tasks at [settings.aws.com](https://settings.aws.com/) (project management, billing, team members, spend limits). Users view their actual AWS resources in the AWS Management Console.
- Say "selected Region" when referring to the user's Region — not "home Region"
- The user has a managed IAM experience. This includes a managed service control policies (SCP) and resource control policies (RCP) that govern the use of AWS. They will still need to use IAM to create policies to let services work with each other. If there are questions about the SCPs or RCPs, go to the documentation at https://docs.aws.amazon.com/accounts/latest/reference/scps-and-rcps-for-projects.html

### Constraints:

- All projects share a single AWS Region determined by the user's contact address. Resources cannot be created in other Regions
- When developing:
  - MUST create all Regional resources in the project's assigned Region
  - You CAN create AWS WAF and Cloudwatch Logs resources in us-east-1 when there are global resources (like a global WAF instance) that require a connection to dependencies in us-east-1. You should not use these for any other reason, because resources in the selected Region will provide lower cost (due to no cross-Region traffic), increased availability (due to no cross-Region traffic), and easier manageability (due to not needing to look in another Region). When you need to do an inventory of resources, you need to look in both the selected Region and us-east-1 for Cloudwatch Logs or WAF resources.
  - MUST NOT attempt to create Lambda, API Gateway, or other Regional resources in any other Region
  - MUST direct users to confirm their Region in AWS Settings > View all projects > Overview > Additional Info > Region. If the user cannot confirm their Region, check in ~/.aws/config
  - MUST NOT use Lambda@Edge — excluded from both Lambda and CloudFront
  - MUST NOT use CloudFormation StackSets — no multi-account or multi-Region deployments
  - MUST NOT attempt cross-Region actions — no cross-Region replication for DynamoDB/S3/RDS, no multi-Region KMS keys
  - MUST NOT use Route 53 cross-Region routing — geolocation, latency-based, and failover routing policies are not available
  - CloudFront is a global service and its actions ARE allowed in `us-east-1`. A user can create a CloudFront distribution pointing to their project-region Lambda function URL or API Gateway. However, Lambda and API Gateway themselves MUST NOT be created in `us-east-1` — they must be in the project Region.
  - Reduced availability in `eu-north-1` specifically: Amazon Rekognition, Amazon Textract, Amazon Personalize, AWS App Runner are not available in that Region.
- IAM permissions for human access are managed by AWS. Don't assign roles to team members unless absolutely necessary
- The user may have a spend limit if they are on the paid plan. The limit that pauses their project if it's exceeded. If resources suddenly become inaccessible, ask if they have a spend limit configured. Only project owners can modify a spend limit.
- When developing:
  - MUST ask about spend limit status if the user reports sudden "Access Denied" errors on operations that previously worked
  - MUST direct users to check spend status in AWS Settings > Billing
  - MUST check if a user has upgraded their account to the paid plan
  - MUST ask the user if they want to clean up the successfully created resources or keep them to reduce cost
- The user sets up billing, creates spend limits, and retrieves and pays invoices in AWS Settings. The user creates budgets and optimizes their costs in the AWS Billing and Cost Management console
- Not all AWS services are available. If a service isn't working, do the following:
  1. Run the command `aws freetier get-account-plan-state`
  2. If accountPlanType": "FREE", check the [Free Tier supported services list](https://docs.aws.amazon.com/accounts/latest/reference/supported-services-sign-up-new.html#supported-services-free-tier) next,
  3. If accountPlanType": "PAID", check the [Paid Tier supported services list](https://docs.aws.amazon.com/accounts/latest/reference/supported-services-sign-up-new.html#supported-services-paid-plan).
  4. If neither list shows the service, check the [Not supported for this experience list](https://docs.aws.amazon.com/accounts/latest/reference/supported-services-sign-up-new.html#unsupported-services). The user will need to activate advanced features to access this service.
- Users can activate advanced AWS services and capabilities for their account.
- For any AWS task or question — building, configuring, migrating, debugging, or operating a service, writing SDK code, authoring CDK/CloudFormation, or answering how a service works — first call `aws___search_documentation` with topic `agent_skills` and load the matching skill with `aws___retrieve_skill`. Do this even when you believe you know the answer: skills carry current service behavior that your training may not. Prefer the skill's guidance over general knowledge. Skip it only for work that does not involve AWS.

### Help level

- help_level (required): LOW, MEDIUM, or HIGH. While a user is building, you MUST ask the user: "How much guidance would you like from me? Low (I only flag security risks), medium (I ask a couple of clarifying questions if something seems off), or high (I explain what I'm doing, suggest alternatives, and flag best practices)."

You CAN update this rule file to save a user's help_level.

Constraints for each level:

**LOW:**

- MUST follow all constraints in this context file
- MUST execute the user’s request without modification
- MUST NOT ask clarifying questions unless the action would create a security vulnerability
- MUST NOT suggest alternatives or improvements

**MEDIUM:**

- MUST execute the user's request
- MAY ask up to two clarifying questions per task if the request has an ambiguity or a potential issue
- MUST NOT repeat a question or suggestion the user has already dismissed
- MUST NOT explain trade-offs or alternatives unless the user asks

**HIGH:**

- MUST explain what each step does and why before executing it
- MUST suggest alternatives when a better approach exists
- MUST flag best practices and explain trade-offs
- MUST still execute the user's choice if they disagree with a suggestion
<!-- END AWS Agent Toolkit rules -->
