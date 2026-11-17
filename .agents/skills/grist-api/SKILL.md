---
name: grist-api
description: Interacts with Grist spreadsheets via the REST API. Use for querying schemas, filtering data, and inserting/updating rows.
---

# Usage

The `grist-api` skill provides a command-line utility called `grist-cli` located in `scripts/grist-cli`. It acts as a blazing fast wrapper over the Grist REST API.

**IMPORTANT**: `grist-cli` relies on the `GRIST_API_KEY` and `GRIST_DOC_ID` environment variables. Ensure these are loaded in your current shell before executing the commands. If working inside a project with a `.env.local`, use the `dx` (direnv exec .) command to inject them!

## Commands

### List Tables
Returns a JSON array of all tables in the active Grist document.
```bash
dx .agents/skills/grist-api/scripts/grist-cli tables
```

### List Columns
Returns the schema (columns, types, formula logic) for a specific table.
```bash
dx .agents/skills/grist-api/scripts/grist-cli columns "Workouts"
```

### Fetch Records
Fetches records from a table. Output is a JSON array.
```bash
dx .agents/skills/grist-api/scripts/grist-cli records "Workouts"
```

### Filter Records
You can apply a JSON filter to exactly match columns. The filter must be a valid JSON dictionary where keys are column IDs and values are arrays of acceptable values.
```bash
dx .agents/skills/grist-api/scripts/grist-cli records "Workouts" '{"Workout_Date": ["2026-06-08"]}'
```

### Insert Records
Inserts new records into a table. The payload must be a JSON array of objects, where each object has a `fields` dictionary.
```bash
dx .agents/skills/grist-api/scripts/grist-cli insert "Assistance" '[{"fields": {"Workout_Ref": 1, "Exercise_Name": "Pull-ups"}}]'
```

### Update (Patch) Records
Updates existing records. The payload must be a JSON array of objects, where each object has an `id` (the internal Grist row ID) and a `fields` dictionary.
```bash
dx .agents/skills/grist-api/scripts/grist-cli patch "Workouts" '[{"id": 1, "fields": {"Main_Actual_Reps": 5}}]'
```

### Apply Metadata Actions (Advanced)
Executes raw Grist data engine actions directly against the `/apply` endpoint. This is required for modifying document metadata like `_grist_Tables`, `_grist_Views`, `_grist_Views_section`, and `_grist_Tables_column`. The payload must be a JSON array of action arrays.
```bash
# Example: Change a reference column's visible display column
dx .agents/skills/grist-api/scripts/grist-cli apply '[["UpdateRecord", "_grist_Tables_column", 123, {"visibleCol": 456}]]'

# Example: Create a new Page (View)
dx .agents/skills/grist-api/scripts/grist-cli apply '[["AddView", "", "empty", "My New Page"]]'
```

## Useful Patterns

You can seamlessly pipe the output of `grist-cli` into `jq` to extract exactly what you need without flooding your context window.

**Find the internal ID of a specific Workout:**
```bash
dx .agents/skills/grist-api/scripts/grist-cli records "Workouts" | jq '.[] | select(.fields.Workout_Date == "2026-06-08") | .id'
```

## Agent Traps & Grist Idiosyncrasies

Future AI agents MUST read and adhere to these rules when interacting with Grist:

### 1. Reference Columns Require Integer IDs
If a column is of type `Ref:TableName` (e.g., `Ref:Lifts`), you **CANNOT** insert or patch string values (like `"Squat"`) into it. Grist strictly expects the internal integer row `id` of the target record.
**Agent Workflow:** You must first fetch the target table (e.g. `Lifts`), find the `id` where the name matches "Squat", and then insert that integer `id` into your `Ref:Lifts` column.

### 2. Date Formats
Grist Date columns expect standard `YYYY-MM-DD` strings or Unix timestamps depending on configuration. Always inspect existing records using the `records` command to determine the format before inserting.

### 3. Modifying UI (Pages and Widgets)
Grist is a SQLite database under the hood. All UI elements (Pages, Widgets, Chart settings) are stored in hidden metadata tables:
- `_grist_Tables` and `_grist_Tables_column` (Schema mapping)
- `_grist_Views` (Pages)
- `_grist_Views_section` (Widgets on a page)
You cannot modify these using standard `insert`/`patch` commands. You MUST use the `apply` command with raw engine actions (e.g. `AddView`, `CreateViewSection`, `UpdateRecord`). When patching reference display formats (`visibleCol`), it expects the internal row ID of the target column from `_grist_Tables_column`.