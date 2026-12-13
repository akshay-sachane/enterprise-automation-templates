# Enterprise Automation & API Integration Templates

Reusable, production-style automation templates for enterprise IAM, Microsoft 365, and ITSM workflows. All scripts use generic placeholders and follow best practices for OAuth 2.0 authentication, structured error handling, and clean logging.

## Scripts Included

1. **`powershell/graph_oauth_user_lookup.ps1`**
   - Authenticates to Microsoft Graph API (`v1.0`) using **OAuth 2.0 Client Credentials**.
   - Queries user profile details and group memberships using OData `$filter` / `$select`.
   - Includes `try/catch` error handling and clean JSON output.

2. **`python/servicenow_table_api.py`**
   - Integrates with the **ServiceNow Table REST API** using Python `requests`.
   - Demonstrates querying open tasks (`sc_task` / `incident`) and posting structured Work Notes.
   - Uses environment variables for credentials (no hardcoded secrets).

## Security Note
Replace all placeholder values (`<TENANT_ID>`, `<CLIENT_ID>`, `<INSTANCE_URL>`, etc.) with environment variables or a secure vault before running in any environment.
