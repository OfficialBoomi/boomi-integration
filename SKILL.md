---
name: boomi-integration
description: Develops and deploys Boomi integrations, APIs, and platform services including Event Streams, Flow Services, and web service endpoints. Use when building, modifying, or deploying Boomi components (processes, profiles, connections, operations, maps, API components, EDI, Flow Services). Handles bi-directional sync, deployment automation, testing, and provides comprehensive Boomi reference documentation for complete solution development.
---

# Implementing Boomi with this Skill
This is the Boomi Process Development Framework - a reusable skill that enables AI coding agents to build Boomi integration processes programmatically. It provides CLI tools, reference documentation, and patterns for bi-directional synchronization with the Boomi platform API.

**Architecture**: The framework is separated from project components:
- **boomi-integration skill**: Reusable infrastructure, tools, documentation
- **active-development/** (project root): All working files - components, sync state, feedback

**Running CLI tools — resolve `<skill-path>` at the beginning of each session.** All script invocations in this skill use the placeholder `<skill-path>/scripts/...`. Reuse the result for every later call:

- [ ] Take the absolute path of this SKILL.md you just read and drop the trailing `/SKILL.md`. That directory is `<skill-path>`.
- [ ] Verify by running `bash <skill-path>/scripts/boomi-env-check.sh`. If bash reports "No such file," stop and re-locate the skill rather than guessing the path. (Doubles as your `.env` status check — see § First-Time User Detection.)
- [ ] Once resolved, treat `<skill-path>` as a fixed value for the session. Every subsequent invocation must re-emit the same path string verbatim — drift between calls (e.g. dropping `skills/boomi-integration/`) produces "No such file" errors even when the first call worked.

Run scripts from the project workspace directory (so `.env` and `active-development/` resolve correctly), but always invoke them with the full absolute `<skill-path>/scripts/...` path.

If you find yourself needing to craft custom curl - stop and discuss with the user before proceeding. This is unexpected.

If you attempt to call into the Boomi platform and get an auth error - stop and discuss with the user before proceeding. Repeated calls with invalid auth will get us locked out of the platform.

## Peripheral Skills
If the `boomi-marketplace` skill is available, it can search a portfolio of Boomi design patterns, use cases, and reusable assets. Before hand-building a process, consider offering it. With the user's approval you may import assets for reference or as reusable templates.

If the `boomi-connectordev` skill is available, it owns building, modifying, and publishing custom connectors with the Java Connector SDK. This skill configures and uses connectors that already exist.

## Documentation Architecture

**SKILL.md is the navigation hub**: This file contains file references and routing guidance. Other documentation files contain minimal cross-references by design - this prevents deep hierarchical dependencies (which causes skimming at lower levels) and keeps navigation centralized.

**Complex tasks require multiple files**: Most Boomi development tasks require consulting 3-5+ documentation files together. The "Use when" guidance throughout this file indicates which combinations to load for specific scenarios.

**Common multi-file workflows:**
- **Adding any step**: BOOMI_THINKING.md + process_component.md + steps/[step].md + dependency component docs
- **Creating connectors**: connection_component.md + operation_component.md + connector_step.md + BOOMI_THINKING.md
- **REST API on Advanced atom**: api_service_component.md + web_services_server_start_shape_operation.md + process_component.md + api_conversion_patterns.md
- **Map transformations**: map_component.md + map_component_functions.md + source/target profile docs
- **Event Streams**: event_streams_connection + operation + steps + platform_entities/event_streams.md
- **B2B/EDI Trading Partners**: trading_partner_component.md + trading_partner_steps.md + edi_profile_component.md (+ hl7_profile_component.md for HL7 v2) + platform_entities/edi_b2b.md
- **Find Changes (CDC)**: steps/find_changes_step.md + matching profile doc (flat_file_profile_component.md / xml_profile_component.md / database_profile_component.md) + process_component.md + BOOMI_THINKING.md (Converging Outcomes)
- **Disk V2 (File System)**: diskv2_connection_component + diskv2_connector_operation_component + diskv2_connector_step
- **MFT (Managed File Transfer)**: mft_v2_connection_component + mft_v2_connector_operation_component + mft_v2_connector_step. For existing `connectorType="thru-8SHH0W-thrumf-technology"` (Legacy) assets, see mft_connection_component + mft_connector_operation_component + mft_connector_step instead
- **SFTP**: sftp_connection_component + sftp_connector_operation_component + sftp_connector_step
- **Mail (IMAP) — Email send/receive/move**: mail_imap_connection_component + mail_imap_connector_operation_component + mail_imap_connector_step + (document_cache_component for attachments). For existing `connectorType="mail"` assets, see mail_component.md instead
- **MCP Server (AI Tool Exposure)**: mcp_server_connection_component + mcp_server_operation_component + mcp_server_start_step + platform_entities/mcp_server.md
- **Data Hub (MDM)**: datahub_connector_operation_component + connector_step + BOOMI_THINKING.md. The paired connection is bootstrapped by the `boomi-datahub` skill (`datahub-connection.sh bootstrap connector`), not built in the UI
- **Agent Step (AI Agent in process)**: agent_step.md
- **Flow Services**: fss_operation_component + fss_start_step + flow_service_component + platform_entities/flow.md
- **Debugging**: boomi_error_reference.md + relevant step/component docs
- **Branch & Merge** (opt-in only): branch_merge_guide.md + cli_tool_reference.md branch workflows section
- **Version management**: version_management_guide.md + cli_tool_reference.md version management section

## First-Time User Detection
§ Running CLI tools already verifies `<skill-path>` and reports `.env` status via `boomi-env-check.sh`. If `bash <skill-path>/scripts/boomi-folder-create.sh --test-connection` fails, route the user through `references/guides/user_onboarding_guide.md` or `/bc-integration:env-setup-guide`.

## Connection Discovery & Credential Security
**Connection re-use is recommended.** Pulling existing connections keeps credentials out of the conversation. Offer the connection discovery workflow first, but respect the user's choice if they prefer to provide credentials directly. See `references/BOOMI_THINKING.md` § Connection Discovery for the full workflow.

## Workspace Organization & Knowledge Base
### Physical Directory Structure & Documentation Inventory
**Core Mental Models:**
- `references/BOOMI_THINKING.md` - Core mental models and development philosophy (always read first)
- `references/guides/boomi_patterns.md` - Step-by-step implementation recipes for common integration scenarios (read when designing a new process or refactoring significantly)
- `references/guides/boomi_error_reference.md` - Error patterns, silent failures, and troubleshooting (read early in any troubleshooting effort)
- `references/guides/boomi_platform_reference.md` - Platform services catalog (Data Hub, Flow, API Gateway, B2B/EDI) with scope boundaries (read when designing a new process, evaluating designs that expand beyond integration, or refactoring significantly)
- `references/guides/problem_solving_guide.md` - Tiered escalation framework for handling unexpected situations, unknown components, and undocumented scenarios (read when encountering undocumented components or unexpected behavior)

**Step Type References:**
Step documentation in `references/steps/` covers all in-scope step types with working examples.

**Component Type References:**
Component documentation in `references/components/` covers all in-scope component types with working examples.

### Reading Discipline
**Required Reading for Boomi Work:**
When working on any Boomi process or component modifications:
1. **Always start by reading** `references/BOOMI_THINKING.md` - contains essential Boomi development philosophy and patterns
2. **Then load specific references** based on the task:
   - Building/modifying a process? Load `references/components/process_component.md`
   - Adding a specific step? Load `references/steps/[step_type].md` (e.g., `rest_connector_step.md`, `map_step.md`)
   - Creating a component? Load `references/components/[component_type].md`

**READ BEFORE WRITING**: Always read `references/steps/[step_type].md` completely before generating XML. Validation errors typically mean the XML doesn't match documented structure.

**Large Profiles**: When attempting to read a profile file and encountering a "file too large" error, immediately run `boomi-profile-inspect.py` (Python stdlib) on it. This generates a searchable `distilled_<name>.json` file alongside the source profile XML. Search that file for field keys/paths, and grep the original XML by key if comments are needed.

**External Documentation Strategy:**
Default to local `references/` — curated for this skill. Beyond it, don't answer platform behavior from memory: start at `https://developer.boomi.com/llms.txt` (root, no `/md`), which fans out to per-section indexes of every page that has a Markdown twin. Fetch a listed page as Markdown by prepending `/md` and appending `.md` (`https://developer.boomi.com/md/docs/Connectors/Testing_connector.md`); unlisted paths return 404 with an HTML body despite the extension, so branch on status and fall back to the HTML page. Prefer the `.md` form for `/docs/api/*` — same operations and schemas at a fraction of the HTML's size — and link users the frontmatter `canonical_html_url`, never the spec JSON. `help.boomi.com` (HTML) works, `community.boomi.com` does not (JavaScript-heavy); if all sources fail, ask the user to paste content — don't proceed without critical information.

**Skill Repository:**
```
 boomi-integration/                   # full skill path provided at skill load time
├── SKILL.md                     # Main skill definition and navigation hub
├── README.md                    # Installation and setup for new users
│
├── references/             # Comprehensive Boomi platform knowledge base
│   ├── BOOMI_THINKING.md        # Core mental models and development philosophy (always read first)
│   │
│   ├── guides/                  # Topical guidance and workflow docs
│   │   ├── user_onboarding_guide.md     # First-time user setup: .env creation, connection testing
│   │   ├── cli_tool_reference.md        # Read when: using CLI tools - command syntax, workflows, sync state, error recovery
│   │   ├── pulling_components.md        # Read when: user provides platform URL or component ID to work on
│   │   ├── process_testing_guide.md     # Read when: deploying and testing processes - execution workflows, log analysis
│   │   ├── api_conversion_patterns.md   # Read when: converting process to API or building WSS listeners
│   │   ├── parameter_value_types.md     # Use when: configuring `<parametervalue>` elements anywhere (Notify/Message placeholders, Set Properties source values, connector/lookup inputs)
│   │   ├── boomi_patterns.md            # Step-by-step implementation recipes for common scenarios
│   │   ├── boomi_error_reference.md     # Error patterns, silent failures, and troubleshooting
│   │   ├── problem_solving_guide.md     # Tiered escalation framework for unknown components, unexpected behavior, undocumented scenarios
│   │   ├── boomi_platform_reference.md  # Platform services catalog (Data Hub, Flow, APIM, B2B/EDI) with scope boundaries
│   │   ├── api_endpoint_guide.md        # Sample developer friendly APIs for experimentation
│   │   ├── branch_merge_guide.md        # Read when: user explicitly requests branch/merge workflows — branch lifecycle, merge requests, conflict resolution (opt-in, do not use unless directed)
│   │   ├── branch_merge_api_behavior.md # API-level branch semantics — last resort when CLI tools don't cover an edge case. Use branch_merge_guide.md if at all possible.
│   │   ├── version_management_guide.md  # Read when: viewing component version history, comparing versions, or rolling back to a prior version
│   │   ├── event_streams_rest_api.md    # REST produce API reference (auth, payloads, limits) — for direct REST integration with Event Streams topics
│   │   └── edi_sap_patterns.md          # Read when: EDI ↔ SAP IDoc integration — IDoc segment hierarchy/cardinality, qualifier-driven routing (DTM/NAD → IDoc fields), composite decomposition, cross-reference table design, Z-segment handling
│   │
│   ├── components/              # Component XML reference documentation
│   │   ├── process_component.md              # Use when: creating/editing process XML - shape positioning, dragpoint connections, canvas structure, and process options (Process Mode/workload, allowSimultaneous, updateRunDates, enableUserLog, purgeDataImmediately, processLogOnErrorOnly, stopProcessingIfZeroDocuments)
│   │   ├── process_route_component.md         # Use when: building the routing table for a Process Route step - mapping route keys to subprocess GUIDs and return paths to subprocess Return Documents shapes. Pairs with steps/process_route_step.md.
│   │   ├── json_profile_component.md         # Use when: defining JSON document schemas for validation, accessing JSON fields in Maps/Set Properties, consolidating array elements
│   │   ├── xml_profile_component.md          # Use when: defining XML document schemas with namespaces, accessing XML elements/attributes in Maps/Set Properties
│   │   ├── flat_file_profile_component.md    # Use when: defining CSV/delimited file schemas, creating placeholder profiles for Map component sources
│   │   ├── edi_profile_component.md          # Use when: defining EDI document schemas, troubleshooting EDI parsing failures, understanding Boomi-specific EDI configuration. Includes Transaction Set ID → GS-01 mapping and HIPAA GS-08 Implementation Convention codes.
│   │   ├── hl7_profile_component.md          # Use when: building or editing an HL7 v2 EDI profile (`standard="hl7"`) - Header-only structure, CR terminator, the compId composite model and expansion, write path and escaping, the repeating-field data-loss trap, version differences. Read with edi_profile_component.md.
│   │   ├── database_profile_component.md     # type: "profile.db". Use when: defining request/response structure for the Database (Legacy) connector - SQL statements, stored procedures, dynamic vs standard insert/update/delete, result-set columns. NOT for Database V2 (which uses JSON profiles).
│   │   ├── map_component.md                  # Use when: creating field-to-field transformations between profiles, understanding map generation rules and mapping patterns
│   │   ├── map_component_functions.md        # Use when: applying transformations within maps - string manipulation, date formatting, numeric/math, lookups (cross reference, simple, document cache, SQL), connector calls, custom scripting, and process/document property get-set
│   │   ├── map_script_component.md           # Use when: creating a standalone reusable map-scripting component (type="script.mapping", Groovy or JavaScript) and referencing it from a Map's Scripting function instead of an inline script
│   │   ├── user_defined_function_component.md # type: "transform.function". Use when: you need to chain multiple map functions together — a plain Map component forbids wiring one function into another, so a User-Defined Function (UDF) packages the multi-step pipeline into one reusable component. Also for consuming a UDF from a map (FunctionStep category="userdefined") or editing a UDF that deployed processes already reference
│   │   ├── process_script_component.md       # Use when: creating a standalone reusable Process Script component (type="script.processing", Groovy or JavaScript) and referencing it from a Data Process Custom Scripting step via useComponent="true" instead of an inline script
│   │   ├── xslt_stylesheet_component.md      # Use when: transforming XML with XSLT — creating an XSLT Stylesheet component (type="xslt") and referencing it from a Data Process XSLT Transformation step (process type 16); security settings, boomi:get-ddp/set-ddp
│   │   ├── rest_connection_component.md      # connectorType: "officialboomi-X3979C-rest-prod". Use when: creating REST API connections - base URLs, authentication patterns, timeouts, connection pooling
│   │   ├── rest_connector_operation_component.md # Use when: defining REST operations - HTTP methods, resource paths, headers, query parameters, request/response profiles
│   │   ├── openapi_connection_component.md   # connectorType: "officialboomi-X3979C-opena2-prod". Use when: creating OpenAPI connector connections - spec location (`spec`), base server URL, authentication (NONE/API_KEY/BASIC), API-key location, connection pooling
│   │   ├── openapi_connector_operation_component.md # Use when: defining OpenAPI operations from an OpenAPI 3.0+ spec (hand-authored or imported) - HTTP method, endpoint path, request/response JSON profiles, path/query/header parameters via cookie metadata + base64-keyed Dynamic Operation Properties
│   │   ├── certificate_component.md          # types: "certificate", "certificate.pgp". Use when: referencing X.509/PGP certificates by component ID (mutual TLS on connections, PGP steps, PGP environment extensions), checking certificate expiry, or about to push a pulled certificate (never)
│   │   ├── http_client_component.md          # connectorType: "http". Use when: working with existing HTTP Client assets, or when the user explicitly requests HTTP Client. Never select HTTP over REST on agent judgment alone
│   │   ├── database_connection_component.md      # subType: "database" — Database (Legacy). Use when: creating Database (Legacy) connections - host/port/dbname, driver type, connection pooling, write-SQL-to-file. NOT Database V2.
│   │   ├── databasev2_connection_component.md    # connectorType: "officialboomi-X3979C-dbv2da-prod". Use when: creating database connections - JDBC URLs, drivers, credentials, connection management
│   │   ├── database_connector_operation_component.md   # subType: "database" — Database (Legacy). Use when: defining Database (Legacy) Get/Send actions - commit options, JDBC batching, batch count/max rows, ReadProfile/WriteProfile references. SQL lives in the profile.db. NOT Database V2.
│   │   ├── databasev2_connector_operation_component.md # Use when: defining database operations - SQL queries, dynamic operations, GET/INSERT/UPDATE/DELETE, response profiles
│   │   ├── event_streams_connection_component.md # connectorType: "officialboomi-X3979C-events-prod". Use when: creating Boomi Event Streams connections - environment tokens, cloud service authentication
│   │   ├── event_streams_listen_operation_component.md # Use when: defining Listen operations for continuous event-driven or pub/sub processing (start shape subscribers); dead-letter queue behavior (Shared + transacted + maxRetries)
│   │   ├── event_streams_consume_operation_component.md # Use when: defining Consume operations for on-demand message batch retrieval (mid-process - not event triggered or pub/sub); reprocessing a dead-letter queue (consumeFromDeadLetter)
│   │   ├── event_streams_produce_operation_component.md # Use when: defining Produce operations for publishing messages to Boomi Event Streams topics (pub/sub publishers)
│   │   ├── salesforce_connection_component.md    # connectorType: "salesforce". Use when: working with Salesforce connections (GUI-created only, but able to be used by this skill) - OAuth flows, session authentication
│   │   ├── salesforce_connector_operation_component.md # Use when: working with existing Salesforce operations (GUI-imported) - filters, field selection, query options
│   │   ├── boomi_for_sap_connection_component.md # connectorType: "invixoconsultinggroupas-OZI90V-boomia-prod". Use when: creating SAP connections via Boomi for SAP Core - endpoint URLs, credentials, timeouts
│   │   ├── boomi_for_sap_connector_operation_component.md # Use when: defining SAP object queries with filters and field selection, working with Core-exposed services
│   │   ├── datahub_connector_operation_component.md # subType: "officialboomi-X3979C-boomid-prod" — Boomi Data Hub (MDM). Use when: reading/writing golden records or quarantine entries - operation selected by customOperationType, never a legacy action="UPSERT". NOT the legacy Master Data Hub connector. Paired connection: bootstrap via the boomi-datahub skill, not the UI.
│   │   ├── custom_connector_connection_component.md # Use when: creating connections for custom SDK connectors - connector type format, GenericConnectionConfig structure
│   │   ├── custom_connector_operation_component.md # Use when: creating operations for custom SDK connectors - subType selects the connector build, operationType/customOperationType contract, integer/boolean/customproperties field types, per-document field overrides. Not the REST operation template
│   │   ├── diskv2_connection_component.md       # connectorType: "disk-sdk". Use when: creating Disk V2 connections - local/network file system access, directory configuration, cloud runtime restrictions
│   │   ├── diskv2_connector_operation_component.md # Use when: defining Disk V2 operations - file CREATE/UPSERT/GET/QUERY/LIST/DELETE/LISTEN, filters, actionIfFileExists, directory overrides
│   │   ├── mft_v2_connection_component.md      # connectorType: "officialboomi-X3979C-manage-prod" — Boomi Managed File Transfer. Use when: creating MFT connections - OAuth 2.0 client credentials from a Boomi MFT Connector endpoint
│   │   ├── mft_v2_connector_operation_component.md # connectorType: "officialboomi-X3979C-manage-prod". Use when: defining MFT List/Get/Create operations - File Metadata vs File (with content) List (content List consumes files), Get ID input, File ID filter, file name, per-action tracked properties
│   │   ├── mft_connection_component.md         # connectorType: "thru-8SHH0W-thrumf-technology" — Boomi Managed File Transfer (Legacy). Use when: working with existing Legacy MFT assets - Thru partner connector credentials. NOT Boomi Managed File Transfer (SDK)
│   │   ├── mft_connector_operation_component.md # Legacy MFT. Use when: working with existing Legacy MFT operations - file pickup, drop-off, status updates. NOT Boomi Managed File Transfer (SDK)
│   │   ├── sftp_connection_component.md        # connectorType: "officialboomi-X3979C-sftpvx-prod" — SFTP. Use when: creating SFTP connections, or pinning the server host key (Known Host Entry)
│   │   ├── sftp_connector_operation_component.md # Use when: defining SFTP Write/Read/List operations, or setting any SFTP directory value
│   │   ├── mail_imap_connection_component.md   # connectorType: "mailsdk". Use when: creating Mail (IMAP) connections - SMTP outbound + IMAP inbound, Basic Auth or OAuth 2.0, connection security (NONE/SSL_TLS/STARTTLS)
│   │   ├── mail_imap_connector_operation_component.md # Use when: defining Mail (IMAP) operations - Receive (query with filters, attachment cache), Send (with attachments via cache), Move (folder-to-folder with request profile)
│   │   ├── mail_component.md                 # connectorType: "mail" — Mail (legacy, SMTP send + POP3 get). Use when: working with existing Mail assets or when the user explicitly requests Mail. Never choose over Mail (IMAP) on agent judgment alone. NOT Mail (IMAP)
│   │   ├── web_services_server_start_shape_operation.md # connectorType: "wss". Use when: converting process to API, creating HTTP listener endpoints, defining request/response profiles for Boomi processes to be exposed as web services/ API end points
│   │   ├── api_service_component.md          # type: "webservice". Use when: deploying REST APIs to Advanced atoms (wraps WSS Listen processes under a curated URL tree; REST only)
│   │   ├── fss_operation_component.md    # connectorType: "fss". Use when: creating Flow Services Server operations for Flow-callable Integration processes
│   │   ├── flow_service_component.md     # Use when: wrapping Integration processes as Flow-discoverable services, exposing actions to Boomi Flow
│   │   ├── mcp_server_connection_component.md  # connectorType: "officialboomi-X3979C-mcp-prod". Use when: creating MCP Server connections - server naming, authentication, conversation starters
│   │   ├── mcp_server_operation_component.md   # Use when: defining MCP tools - JSON schema for tool parameters, HTML encoding, dynamic operation fields
│   │   ├── trading_partner_component.md       # Use when: creating B2B/EDI trading partner components - X12 ISA/GS or EDIFACT UNB/UNG/UNH control info, AS2 config, document types, tracked fields, acknowledgments
│   │   ├── cross_reference_table_component.md # Use when: creating static lookup tables for value translation between systems, using cross reference lookups in maps or parameter values (Set Properties, Message, Notify)
│   │   ├── process_property_component.md    # Use when: creating typed, reusable process property collections for environment-specific config, reading process property values in Set Properties or Groovy scripts
│   │   ├── document_cache_component.md      # Use when: creating Document Cache components - defining indexes, keys, profile types for in-memory document caching
│   │   └── process_extensions.md              # Use when: making connections, operations, DPPs, process property components, or cross reference tables configurable per-environment via processOverrides and the Environment Extensions API
│   │
│   ├── steps/                   # Process step XML reference documentation
│   │   ├── start_step.md        # Process entry points. Use when configuring new process canvases - includes scheduled, manual, and listener API processes
│   │   ├── rest_connector_step.md    # REST API calls. Use when: calling external HTTP/REST APIs (for `connectorType="http"`: see components/http_client_component.md)
│   │   ├── database_connector_step.md   # connectorType: "database" — Database (Legacy). Use when: using the Database (Legacy) connector in a process - Get/Send actions driven by a profile.db, input parameter binding. NOT Database V2.
│   │   ├── databasev2_connector_step.md # Database operations. Use when: querying/updating databases, executing SQL, working with relational data
│   │   ├── salesforce_connector_step.md # Salesforce operations (requires GUI setup). Use when: querying/updating Salesforce objects, working with CRM data
│   │   ├── boomi_for_sap_step.md    # Boomi for SAP operations. Use when: querying Core-exposed SAP objects with JSON responses, runtime parameter binding for SAP filters
│   │   ├── custom_connector_step.md # Custom SDK connectors. Use when: using connectors built with Boomi's Java Connector SDK
│   │   ├── diskv2_connector_step.md # Disk V2 file operations. Use when: reading, writing, querying, listing, or deleting files on local/network file systems
│   │   ├── mft_v2_connector_step.md # connectorType: "officialboomi-X3979C-manage-prod" — Boomi Managed File Transfer. Use when: listing, downloading, or uploading files via Boomi MFT - List as Start, Get ID from fileId, per-document File Name override
│   │   ├── mft_connector_step.md    # connectorType: "thru-8SHH0W-thrumf-technology" — Legacy MFT. Use when: working with existing Legacy MFT steps (Thru). NOT Boomi Managed File Transfer (SDK)
│   │   ├── sftp_connector_step.md   # Use when: adding SFTP Write/Read/List steps - document properties, parameters, List input document
│   │   ├── mail_imap_connector_step.md # Mail (IMAP) connector step. Use when: sending email via SMTP, receiving email via IMAP (with attachment handling), or moving messages between mailbox folders (for `connectorType="mail"`: see components/mail_component.md)
│   │   ├── event_streams_steps.md   # Event Streams operations. Use when: pub/sub messaging, event-driven processing, async communication between processes
│   │   ├── agent_step.md            # AI Agent step. Use when: integrating Agent Control Tower agents into processes, or sending files to an agent for extraction/review
│   │   ├── message_step.md      # Template engines for generating content. Use when: building payloads, creating test data, clearing documents
│   │   ├── map_step.md          # Data transformation between profiles. Use when: transforming existing structured data between different schemas
│   │   ├── set_properties_step.md # Variable creation (DDPs/DPPs). Use when: extracting values for later use, building dynamic paths, managing state, setting arbitrary variables
│   │   ├── data_process_step.md # Document manipulation and custom scripting. Use when: PGP encrypting/decrypting/signing documents, transforming data Maps can't handle, splitting/combining documents, encoding/compression, custom scripted logic, XSLT transformations
│   │   ├── data_process_custom_scripting.md # Use when: writing Groovy (1.5/2.4) or JavaScript in Data Process steps, either inline or referencing a reusable Process Script component - development philosophy, dataContext patterns, property management, language tokens, critical rules
│   │   ├── decision_step.md     # Conditional routing based on comparisons. Use when: implementing if/then logic, routing based on property values or field comparisons
│   │   ├── route_step.md        # Multi-path conditional routing. Use when: routing documents to 3+ paths based on a value (switch/case), replacing chained decision steps
│   │   ├── business_rules_step.md # Named-rule document validation with Accepted/Rejected routing. Use when: validating a document against one or more conditions where the failure reason must be reported, or replacing Decision chains that exist only to validate
│   │   ├── branch_step.md       # Sequential multi-path document routing. Use when: same data needs different processing for different targets or a process should execute multiple distinct workflows
│   │   ├── find_changes_step.md # Change Data Capture routing (shapetype changedatacapture). Use when: detecting Add/Update/Delete between full-dataset executions via a runtime-stored snapshot; single inbound, three labeled outputs. Flat File / XML / DB profiles only (no JSON)
│   │   ├── flow_control_step.md # Batching and parallel fiber execution. Use when: serializing downstream steps per-document, splitting documents into batches, or spreading documents across parallel threads/processes
│   │   ├── process_call_step.md # Subprocess invocation and return handling. Use when: modularizing logic, enabling test mode for listener-based processes, combining documents across branches, wiring multiple return paths so they stay readable on the canvas
│   │   ├── process_route_step.md # Use when: dynamically selecting which subprocess runs from a route key resolved at execution time (vs a static Process Call). Requires a Process Route component, the resource::rout: reference prefix, and independent deploy of every participant.
│   │   ├── try_catch_step.md    # Error handling and exception routing. Use when: wrapping operations that may fail, implementing process-wide error handling
│   │   ├── exception_step.md   # Terminate execution with error message. Use when: failing a document or process on validation failure, unhappy-path exits from Decision/Route
│   │   ├── notify_step.md       # Debug logging with variable substitution. Use when: debugging execution flow, logging property values, logging document payloads at certain points in a process
│   │   ├── return_documents_step.md # Terminal step returning documents to caller. Use when: ending subprocess execution and returning data to parent, returning API responses, deciding between one shared terminal and one per outcome
│   │   ├── stop_step.md         # Terminal step ending path without returning documents. Use when: ending a processing path on success without data return, halting execution after unhappy-path Decision/Route
│   │   ├── fss_start_step.md    # Flow Services Server start step. Use when: creating process entry points for Flow-callable Integration processes
│   │   ├── mcp_server_start_step.md  # MCP Server entry point. Use when: creating listener processes that expose tools to AI agents via MCP protocol
│   │   ├── trading_partner_steps.md # B2B/EDI start and send shapes. Use when: building processes that receive from or send to trading partners via AS2, FTP, SFTP, etc.
│   │   ├── document_cache_steps.md # Document Cache steps (Add, Retrieve, Remove). Use when: adding documents to cache, retrieving cached documents, removing from cache, using cache lookups as parameter sources
│   │   └── shape_notes.md       # Canvas annotations visible in GUI, one per shape, ~300 character hard limit each (count them, do not eyeball). Use when: user explicitly requests adding documentation notes to process shapes
│   │
│   └── platform_entities/       # Platform service configuration and management
│       ├── edi_b2b.md           # B2B/EDI architecture, trading partner concepts, supported standards, acknowledgment flows, transaction pair dependencies, X12↔EDIFACT equivalence, validation, translate-vs-correct rule, communication connectors. Use when: orienting on B2B/EDI concepts before building trading partner components or processes; asked to fix, patch, default, or override partner EDI data; designing EDI rejections; EDI audit or record-retention questions
│       ├── event_streams.md     # Topics, subscriptions, dead-letter queues, and GraphQL entity management
│       ├── boomi_for_sap.md     # Boomi for SAP architecture, scope boundaries, JSON-formatted SAP integration via Core module
│       ├── flow.md              # Boomi Flow integration: FSS deployment workflow, Flow Service components, multi-platform development (build Integration first, then Flow)
│       ├── mcp_server.md          # MCP Server architecture, URL patterns, client configuration, known limitations (Technology Preview)
│       └── shared_web_server.md   # Shared web server: API tiers, per-port auth types, .env-driven WSS testing model, and SharedServerInformation API limits
│
└── scripts/                       # CLI tools — invoke as <skill-path>/scripts/<tool>.sh
    ├── boomi-common.sh          # Shared utilities sourced by all tools
    ├── boomi-env-check.sh       # Report which .env vars are set (without revealing values) and which tools are installed (pre-flight)
    ├── boomi-folder-create.sh   # Create organized project folders on platform
    ├── boomi-folder-list.sh     # List a folder's child folders or whole subtree (id + fullPath)
    ├── boomi-folder-rename.sh   # Rename a folder in place (id, parent, contents unchanged)
    ├── boomi-component-create.sh # Create new components and push to platform
    ├── boomi-component-push.sh  # Update existing components with local changes
    ├── boomi-component-pull.sh  # Download components with dependency resolution
    ├── boomi-deploy.sh          # Deploy components to runtime environment
    ├── boomi-schedule.sh        # Get/set/enable/disable process run schedules
    ├── boomi-test-execute.sh    # Trigger process execution via platform API
    ├── boomi-wss-test.sh        # Test WSS listener endpoints via shared web server
    ├── boomi-shared-server-info.sh # Fetch atom apiType, url, minAuth — run before authoring any listener
    ├── boomi-execution-query.sh # Query execution records and download logs for any process type
    ├── boomi-cert-expiry.sh    # List X.509 certificates deployed to runtimes that expire within N days
    ├── boomi-profile-inspect.py # Extract field metadata from large profiles (Python stdlib only)
    ├── boomi-undeploy.sh        # Remove deployments from runtime environment
    ├── boomi-version-history.sh # List component version history (versions, dates, branch, current status)
    ├── boomi-component-diff.sh  # Compare two versions of a component (structured JSON diff)
    ├── boomi-component-search.sh # Query components by folder (flat or --recursive)/name/type/reference; writes JSON to active-development/inventories/
    ├── boomi-extensions.sh      # Get/set environment extension values via EnvironmentExtensions API; auto-snapshots current state before every write
    ├── event-streams-setup.sh   # Create Event Streams topics and subscriptions
    └── boomi-branch.sh         # Branch and merge operations (default, list, create, delete, merge, status)
```

**User Project Workspace** (separate for each project):
```
user-project/
├── .env                        # Credentials (gitignored)
└── active-development/         # All working files (ephemeral — cleaned up on review)
    ├── <component-type>/       # Created on demand, named after the platform's lowercase component-type identifier (e.g. process/, transform.map/, profile.json/, connector-action/, connector-settings/)
    ├── .sync-state/            # Sync tracking
    ├── feedback/               # Test results (created on demand)
    └── inventories/            # Component-search results (created on demand)
```

Component folders use the platform's lowercase component-type identifier (matches the component XML's `type=` attribute). On the **pull** path, `boomi-component-pull.sh` does the `mkdir -p` for you. On the **create-from-scratch** path, run `mkdir -p active-development/<component-type>/` before writing the new component XML.

Most UI labels match the identifier directly; the non-obvious cases are: Connection → `connector-settings`, Operation → `connector-action`, Map → `transform.map`. Profile sub-types use `profile.<format>` (`profile.json`, `profile.xml`, `profile.edi`, `profile.flatfile`, `profile.db`). Full table in `references/guides/cli_tool_reference.md`.

Workspaces created before this convention may still use legacy plural folders (`processes/`, `profiles/`, `connections/`, `operations/`, `maps/`, `flow-services/`, `document-caches/`). If you encounter them, raise it with the user and offer to migrate to the component-type identifier convention. Don't silently extend the legacy layout, but don't arbitrarily change the convention without a discussion.

## Development Philosophy

**Project-First Organization:**
Create dedicated Boomi platform folders for each integration/feature/API using the naming convention: `ProjectName-ShortDescription` (e.g., `AcmeMVP-InventorySync`). Never push components without a folder ID.

**Complete Programmatic Development:**
- Implement ALL steps programmatically (Set Properties, Maps, REST connectors, Decision, Process Components)
- Read `references/` documentation BEFORE writing code
- Fix XML structure when errors occur rather than escalating to GUI
- Use GUI only for true platform limitations: OAuth user authorization grant flows, metadata refresh, branded connector initial import
- Out-of-scope or undocumented types: Follow escalation framework in `references/guides/problem_solving_guide.md`

**Key Boomi Concepts** (from `BOOMI_THINKING.md`):
- Documents flow sequentially through steps (pipeline model)
- Steps = canvas instances, Components = reusable definitions
- Profile-first development: create profiles before referencing fields
- Push-as-you-go: create → push → use generated IDs for next component
- Properties (DDP/DPP) carry data through process
- Complex projects: wireframe first, then incrementally add/update steps (push after each)

## Critical Boomi Issues
Boomi has several silent failure patterns that are critical to understand. These don't throw errors but produce wrong behavior. **Read `references/guides/boomi_error_reference.md` early in any troubleshooting effort** — most debugging dead-ends trace back to a known issue.

**Most Critical Patterns:**
1. **Message step Quote Escaping with a JSON body** - Use `"'{1}'"` not `"{1}"` in JSON - single quotes toggle curly-brace {} variable substitution mode. Example valid message shape content with JSON: `'{"example":"'{1}'"}'`. Message steps without JSON don't generally require this toggle.
2. **Environment Variables Don't Work** - XML components need actual credential values, not `${ENV_VAR}` references
3. **Parent-Subprocess Deployments** - Must redeploy parent after updating subprocess to pick up changes

**Quick diagnostic:** Variables appearing literally? → Issue #1. API auth failures? → Issue #2. Subprocess changes ignored? → Issue #3.

## Core Development Workflow

### Component Lifecycle: Prefer Existing Over New
**Decision Framework:**
1. **Connections**: Resolve via connection discovery workflow first (see § Connection Discovery above)
2. **Other components**: Check for existing components to update/reuse before creating new ones
3. Update when possible: Use push/pull workflow for existing components
4. Create only when necessary: New components only when genuinely needed
5. Consolidate, don't duplicate: Enhance existing similar components

See `references/guides/cli_tool_reference.md` for workflow selection and command syntax.

### Pulling Components with Dependencies
When user provides component ID or platform URL: Pull the component, scan for dependencies, pull missing ones recursively. See `references/guides/pulling_components.md` for complete workflow.

**XML Modification Philosophy:**
- Leave pulled XML as-is (if platform accepted it, it's valid)
- Create new components using minimal format from templates
- Don't normalize existing verbose XML

## Architecture and Key Concepts

**Local-First Development Model:**
1. **Local Development**: Create/edit XML files in `active-development/` folder
2. **Platform Sync**: CLI tools handle bi-directional sync with Boomi platform
3. **State Tracking**: `.sync-state/` maintains component IDs, versions, conflict detection
4. **Testing Integration**: Integrated deployment, execution, result polling, log extraction
5. **Knowledge Base**: `references/` contains patterns and templates

**Sync State Management:**
The `.sync-state/` directory tracks component synchronization (IDs, versions, conflict detection). Managed automatically by CLI tools—never manually edit.

**CLI Tools:**
Specialized tools handle the development lifecycle. All tools are bash scripts (except profile-inspect which is Python stdlib). They require `curl` and `jq` (plus `unzip` for `boomi-execution-query.sh --logs`) and source credentials directly from `.env` — no Python dependencies, no virtual environments.

- `boomi-env-check.sh` - Pre-flight diagnostic; reports which `.env` variables are set without revealing values, and which required CLI tools are installed
    - No arguments

- `boomi-folder-create.sh` - Create project folders on platform
    - Required: `folder_name` (positional)
    - Optional: `--parent-folder-id`, `--test-connection`

**Every `--branch` flag below defaults to the account default branch, not main** — an account-wide setting, main unless the account sets otherwise. Pass `--branch main` to force main; `boomi-branch.sh default` reports the setting. Create and push always print the branch the platform used; an unqualified pull prints the branch it read from. See `references/guides/branch_merge_api_behavior.md` § Account Default Branch.

- `boomi-component-create.sh` - Create new component on platform (generates component ID)
    - Required: `file_path` (positional)
    - Optional: `--branch`, `--test-connection`

- `boomi-component-push.sh` - Update existing component on platform
    - Required: `file_path` (positional)
    - Optional: `--branch`, `--account-default` (push unqualified on purpose), `--test-connection`, `--force` (bypass content hash check — needed for rollback pushes)

- `boomi-component-pull.sh` - Download component from platform to local
    - Required: `--component-id`
    - Optional: `--branch`, `--target-path`, `--version N` (retrieve a specific historical version)

- `boomi-deploy.sh` - Deploy process to runtime environment
    - Required: `file_path` (positional)
    - Optional: `--deployment-notes`, `--list-environments`
    - Auto-detects branch from the XML's `branchId`, then sync state. Deploying from a branch needs no merge to main.
    - Replaces any existing deployment of this process in the target environment — on every branch, main included. Consult the user first when a redeploy is not clearly intended.

- `boomi-version-history.sh` - List component version history via ComponentMetadata/query
    - Required: `--component-id`
    - Optional: `--branch` (filter by branch name), `--current` (current version on the account default branch only)
    - Also writes the unmodified response to `active-development/inventories/version_history_<timestamp>.json`; the printed table omits `branchId`

- `boomi-component-diff.sh` - Compare two versions of a component via ComponentDiffRequest
    - Required: `--component-id`, `--source <N>`, `--target <N>`

- `boomi-component-search.sh` - Query components by `--folder <id|name|%pattern%|path>` (flat by default; add `--recursive` for the whole subtree), `--name <%pattern%>`, `--type <csv>` (API-level types — `connector-settings`=connection, `connector-action`=operation), or `--related-to <id>` ("Where Used"; cannot combine with other filters; `--branch <name|id>` scopes it to a branch, defaulting to `BOOMI_DEFAULT_BRANCH_ID`). Writes `active-development/inventories/component_search_<timestamp>.json`; implicit `currentVersion=true`, `deleted=false` on non-related-to queries — which scopes results to the account default branch.
    - 0 components in a folder usually means they sit in subfolders — retry with `--recursive` before reporting the folder empty.

- `boomi-folder-list.sh` - List folders as `id<TAB>fullPath`, plus `active-development/inventories/folder_list_<timestamp>.json`
    - No args lists top-level folders; `--folder <id|name|%pattern%|path>` lists its children, `--recursive` its whole subtree

- `boomi-folder-rename.sh` - Rename a folder; its id, parent, and contents are unchanged, so components' `folderId` stays valid
    - Required: `--folder <id|name|path>` (must resolve to one folder), `--new-name <name>`
    - Refuses a name a sibling folder already uses (the platform itself would accept the duplicate)

- `boomi-branch.sh` - Branch and merge operations (merge subcommands only for Branch & Merge enabled accounts)
    - `default` — report the account default branch (read-only). Runs on any account; it queries component metadata, not the Branch endpoints.
    - `list` — list all branches
    - `create --name NAME --parent NAME` — create branch from parent
    - `delete --branch NAME_OR_ID` — delete a branch
    - `merge --source NAME --dest NAME [--strategy OVERRIDE|CONFLICT_RESOLVE]` — create merge request
    - `merge-status --id ID` — check merge request status and component details
    - `merge-execute --id ID` — execute a pending merge
    - `merge-revert --id ID` — revert a completed merge (permanent)
    - `merge-delete --id ID` — cancel a pending merge request

- `boomi-undeploy.sh` - Remove deployments from a runtime environment
    - Modes: `<deploymentId>` (direct removal), `--by-component <file_path>` (lookup and remove via component file)

- `boomi-schedule.sh` - Get, set, and enable/disable run schedules for a deployed process
    - A newly deployed process has no schedule; set one here after deploying

- `boomi-test-execute.sh` - Trigger process execution via platform API and return execution ID
    - Required: `--process-id`
    - Optional: `--test-data`, `--no-wait`

- `boomi-wss-test.sh` - Test WSS listener endpoints via the shared web server
    - Required: `--path` (e.g., `/ws/simple/createOrder`)
    - Optional: `--method` (default POST), `--data` (inline JSON or file path), `--content-type` (default `application/json`)
    - Auth is driven entirely by `.env`: `SERVER_AUTH_TYPE` declares the scheme (`basic | bearer | none`), and the script reads the matching credential vars. Unset `SERVER_AUTH_TYPE` falls back to inference with hard-fail on ambiguity. See `references/platform_entities/shared_web_server.md` for the full model.

- `boomi-shared-server-info.sh` - Fetch atom `apiType`, default-port `url`/`auth`, and atom-wide `minAuth` from `SharedServerInformation` (run before authoring any WSS listener or API Service Component)
    - Optional: `<atom-id>` (positional, defaults to `$BOOMI_TEST_ATOM_ID`)

- `boomi-cert-expiry.sh [--days N]` - List deployed X.509 certificates expiring within N days (default 30)
    - Optional: `--days N` (default 30; includes already-expired)

- `boomi-execution-query.sh` - Query execution records and download logs for any process type
    - Optional: `--process-id`, `--status`, `--since`, `--limit` (default 3)
    - Log download: `--execution-id <id> --logs` (requires `unzip`; exits non-zero rather than reporting an empty log if extraction fails)

- `boomi-profile-inspect.py` (Python stdlib) - Extract field inventory from large profiles
    - Required: `profile_path` (positional)
    - Optional: `--all` (JSON only: also list container nodes)
    - Use when: A profile file is too large to read directly. Writes a `distilled_<name>.json` file alongside the source profile XML.
    - Python stdlib only — no pip dependencies

- `event-streams-setup.sh` - Create and manage Event Streams topics, subscriptions, and tokens
    - Commands: `query-tokens`, `create-token <name> [consume] [produce]`, `provision-connection <name> <token-name> <folder-id>`, `create-topic <name>`, `list-topics`, `query-topic <name>`, `create-subscription <topic> <name>`, `rest-produce <topic> <payload> [token-name]`

- `boomi-extensions.sh` - Read and write environment extension *values* via the EnvironmentExtensions API
    - Commands: `get`, `set --file <path>`, `set -` (stdin), `--help`
    - Scope: values only; *declarations* (`<bns:processOverrides>`) go through `boomi-component-push.sh`. See `references/components/process_extensions.md` for payload shapes, partial-write behavior, and pre-write snapshots.

The CLI tools reside at `<skill-path>/scripts/`. They are not in a given active development workspace.

See `references/guides/cli_tool_reference.md` for workflows, error recovery, and usage patterns.

Re-use existing connections (see § Connection Discovery above). Component XML requires actual credential values, not environment variables. See `references/guides/cli_tool_reference.md` for patterns.

**Environment Variables:**
Required for building and testing. Full setup in `references/guides/user_onboarding_guide.md`.
- Platform API: `BOOMI_API_URL`, `BOOMI_USERNAME`, `BOOMI_API_TOKEN`, `BOOMI_ACCOUNT_ID`, `BOOMI_ENVIRONMENT_ID`, `BOOMI_TEST_ATOM_ID`, `BOOMI_VERIFY_SSL`, `BOOMI_TARGET_FOLDER`
- Shared Web Server: `SERVER_BASE_URL`, `SERVER_AUTH_TYPE` (`basic | bearer | none`; unset = infer), `SERVER_USERNAME` + `SERVER_TOKEN` (Basic), `SERVER_BEARER_TOKEN` (Bearer), `SERVER_VERIFY_SSL` — used for WSS testing and **FSS connectivity** (see `references/guides/process_testing_guide.md`, `references/platform_entities/flow.md`). Boomi public cloud runtimes only support Basic; local runtimes can use other auth modes — see `references/platform_entities/shared_web_server.md` before assuming Basic is required.
- Partner / Sub-Account (optional): `PARTNER_OVERRIDE` (`true` to route through Partner API), `PARTNER_SUB_ACCOUNT` (sub-account ID). Both must be set together. `BOOMI_ACCOUNT_ID` must be the parent partner account; the API token must come from it. One sub-account at a time.

## Development Patterns

### Push-as-You-Go Workflow (Recommended)
1. Create component locally → Push immediately → Verify sync state
2. Read `.sync-state/` for generated component IDs
3. Update dependent components with actual GUIDs
4. Repeat for next component

**Dependency order (per section):** When a step needs a component, create its dependencies first: profiles → connections → operations → then the step.

**Complex processes:** Create wireframe with placeholder steps first, push, then incrementally update step-by-step (push after each).

**Anti-pattern:** Creating many components locally before pushing causes "big bang" sync failures.

### Web Services Listener Pattern
Complete guidance in `references/guides/api_conversion_patterns.md`. Quick decisions:
- **Before building any listener or API**: run `bash <skill-path>/scripts/boomi-shared-server-info.sh` and route by `apiType` — `basic`/`intermediate` → bare WSS listener; `advanced` → API Service Component
- Converting existing process to API? → Wrap it
- Building new API endpoint? → Wrapper + subprocess pattern
- Deployment issues? → Check atom API tier compatibility

### Iterative Development Workflow

**Default: Push for Review**
Load `BOOMI_THINKING.md` + relevant references → Create/modify XML → Verify Message/Notify quote escaping → Push.

**Full Deploy & Test**
**REQUIRED: Read `references/guides/process_testing_guide.md` before running any tests.** The testing workflow has critical constraints that affect how you approach testing different process types.

When you need to test a process: Push → Deploy (`boomi-deploy.sh`) → Wait 10-15s → Execute tests → Analyze results.

**Critical ExecutionRequest Limitation:** The Boomi API cannot inject document payloads into process executions. The `--test-data` flag is for Process Properties only (rarely used). Injecting test payloads is best achieved with message set properties steps in the process canvas. 

Review references/guides/process_testing_guide.md for more info about methods and techniques to work with test payloads.

**Testing Philosophy**
- Projects vary - simple one-shots may not need testing; interactive sessions where users test in GUI don't require your testing.
- When working autonomously on end-to-end projects, test frequently: build a section → add Notify steps to log outputs → deploy → run → review logs.
- When building a listener process, test via curl to the WSS endpoint (see `references/guides/process_testing_guide.md` for URL construction).
- When testing subprocess logic in isolation, you can add a temporary Message step with test payload at the start.

**Push vs Deploy:** Push = design-time update (GUI visible, not executable). Deploy = runtime update (executable, required for testing).

**Handling Validation Errors:**
Read error → Check `references/steps/` documentation → Compare with examples → Fix XML → Retry. Common issues: wrong shapetype, wrong configuration element, missing attributes (see `references/guides/boomi_error_reference.md` Issue #8).

For situations beyond validation errors — unknown components, unexpected API behavior, undocumented features — see `references/guides/problem_solving_guide.md`.

### Critical Deployment Pattern
**Parent-Subprocess Dependency:** When updating subprocesses, ALWAYS redeploy parent to pick up changes. The parent deploy includes the subprocess — deploying the subprocess alone will not cause the parent to reflect those changes.

```bash
# 1. Update subprocess
bash <skill-path>/scripts/boomi-component-push.sh subprocess.xml

# 2. CRITICAL: Redeploy parent
bash <skill-path>/scripts/boomi-deploy.sh parent-wrapper.xml

# 3. Test
```

**Exception — Standalone subprocess testing or execution:** When testing a subprocess in isolation via `boomi-test-execute.sh` (not through its parent), the subprocess must be deployed independently. The runtime will otherwise run a stale version that doesn't reflect recent pushes unless the subprocess itself is deployed.

This also applies to designs where a subprocess may either run independently or be called by a parent - in that scenario also the subprocess must be deployed independently in addition to deploying the parent process.

```bash
# Isolated subprocess testing
bash <skill-path>/scripts/boomi-component-push.sh subprocess.xml
bash <skill-path>/scripts/boomi-deploy.sh subprocess.xml  # Required for standalone execution
bash <skill-path>/scripts/boomi-test-execute.sh --process-id <subprocess-guid>
```

**Exception — Process Route:** its subprocesses are not bundled with the parent; deploy the changed component itself. See `references/steps/process_route_step.md`.

See `references/guides/boomi_error_reference.md` Issue #3 for details.

### Folder Management & Component Creation
**Organization Hierarchy:**
- Root → Target folder (`BOOMI_TARGET_FOLDER`) → Project-Specific → Components
- **When `BOOMI_TARGET_FOLDER` is set, build under it** — deviate only on explicit user instruction; if elsewhere seems better (e.g. existing account conventions), ask first
- **ALL components MUST go into organized folders**, never create components into the account root
- Create project folders using naming convention `ProjectName-ShortDescription`, e.g. `bash <skill-path>/scripts/boomi-folder-create.sh "AcmeCorp-EmailNotification"`

**Component Creation Workflow:**
```bash
# 1. Create project folder with proper naming convention
bash <skill-path>/scripts/boomi-folder-create.sh "Acme-MVP-WeatherAPI"
# Returns: folder_abc123def

# 2. Create components with folderId in XML (push after each to get IDs for dependencies)
bash <skill-path>/scripts/boomi-component-create.sh active-development/<profile-type>/MyProfile.xml  # <profile-type> is the component-type identifier, e.g. profile.json, profile.xml
```

**Critical Requirements:**
- Use actual folder GUID in `folderId` attribute (not `folderFullPath`)
- Use descriptive names: `SystemName_Action_Type` (e.g., `Petstore_GetPet_Response_JSON_Profile`)
- Keep componentId and version as empty strings for CREATE operations
- Reference templates in `references/components/`

See `references/guides/boomi_error_reference.md` Issue #7 for folder placement verification.

**Handling Blocked Dependencies:**
When dependencies are unavailable (missing credentials, GUI-required components, API access pending), use placeholder pattern: Create named placeholder step → Add parallel test Message step with mock data → Route both to downstream logic → Replace placeholder when dependency available. Inform user of blocking issue.

**GUI-Required Components:** OAuth flows (browser authorization) and branded connectors (Salesforce, NetSuite - metadata import) require GUI for initial setup. For all connections, follow the connection discovery workflow (see § Connection Discovery above) — re-use existing connections or have the user create new ones in the GUI. Once pulled, preserve encrypted values exactly during subsequent pull/push cycles. **REST Client and custom SDK connector connections are exceptions: never re-push a pulled one** — the pulled `type="password"` value is not the password, and pushing it back breaks authentication with no design-time error. Have the user make the edit in the GUI instead. See `references/guides/boomi_error_reference.md` Issue #39, `references/components/rest_connection_component.md` § Password Encryption, and `references/components/custom_connector_connection_component.md` § Password Handling.

### Step Addition Workflow
**ALWAYS read `references/steps/[step_type].md` completely before writing XML.**

**Sequential Process:**
1. Read complete step documentation (study reference examples)
2. Create required dependencies for this step (profiles, connections, operations as needed)
3. Follow exact XML structure from documentation
4. Validate before push
5. Read sync state and update dependent component references

**Wiring rule:** wire every outcome of a multi-path step. Wire an outcome with no work to its own Stop with `continue="true"`. See `references/BOOMI_THINKING.md` § Dragpoints and Output Path Wiring.

**Converging rule:** never wire two outcomes of one step to the same target step — the labels overprint and the canvas becomes unreadable. Interpose one inert Notify per outcome; see `references/BOOMI_THINKING.md` § Converging Outcomes.

**Common XML Mistakes** (see `references/guides/boomi_error_reference.md` Issue #8):
- Set Properties: Use `shapetype="documentproperties"` NOT `"setproperties"`
- Map step: Simple `<map mapId="guid"/>` with no child elements
- Missing display attributes: Include `name` and `propertyName` for GUI

## Reference

**Boomi Terminology:**
- **Steps** = Canvas elements (formerly "shapes")
- **Components** = Reusable definitions referenced by steps
- **Documents** = Data chunks flowing through process
- **DDP** = Dynamic Document Property (per-document variable)
- **DPP** = Dynamic Process Property (process-wide variable)

**Authentication:**
- API Token format: `BOOMI_TOKEN.{username}`
- Credentials: Username + API token (not password)

**Deployment:**
- Always use environment IDs (GUIDs), not environment names

**Development Guidelines:**
- Never manually edit sync state files
- Build processes elegantly and simply (visually interpretable by moderately-tenured Boomi developers)
- Avoid convoluted scripting when simpler approaches exist
- If user makes GUI changes, re-pull component before editing
