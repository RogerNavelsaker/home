const API_KEY = process.env.GRIST_API_KEY;
const DOC_ID = process.env.GRIST_DOC_ID;
const HOST = process.env.GRIST_HOST || 'https://docs.getgrist.com';

if (!API_KEY || !DOC_ID) {
  console.error("Error: GRIST_API_KEY and GRIST_DOC_ID environment variables must be set.");
  process.exit(1);
}

const args = process.argv.slice(2);
if (args.length === 0) {
  console.error("Usage: grist-cli <command> [args]");
  console.error("Commands: tables, columns <tableId>, records <tableId> [filterJson], insert <tableId> <jsonRecords>, patch <tableId> <jsonRecords>, apply <jsonActions>");
  process.exit(1);
}

const command = args[0];

async function apiCall(method: string, path: string, body?: any) {
  const url = `${HOST}/api/docs/${DOC_ID}${path}`;
  const res = await fetch(url, {
    method,
    headers: {
      'Authorization': `Bearer ${API_KEY}`,
      'Content-Type': 'application/json'
    },
    body: body ? JSON.stringify(body) : undefined
  });
  if (!res.ok) {
    const err = await res.text();
    console.error(`API Error (${res.status}): ${err}`);
    process.exit(1);
  }
  return res.json();
}

async function main() {
  if (command === 'tables') {
    const data = await apiCall('GET', '/tables');
    console.log(JSON.stringify(data.tables, null, 2));
  } else if (command === 'columns') {
    const tableId = args[1];
    if (!tableId) throw new Error("Missing tableId");
    const data = await apiCall('GET', `/tables/${tableId}/columns`);
    console.log(JSON.stringify(data.columns, null, 2));
  } else if (command === 'records') {
    const tableId = args[1];
    if (!tableId) throw new Error("Missing tableId");
    let path = `/tables/${tableId}/records`;
    if (args[2]) {
      const filter = encodeURIComponent(args[2]);
      path += `?filter=${filter}`;
    }
    const data = await apiCall('GET', path);
    console.log(JSON.stringify(data.records, null, 2));
  } else if (command === 'insert') {
    const tableId = args[1];
    const recordsStr = args[2];
    if (!tableId || !recordsStr) throw new Error("Missing tableId or records JSON");
    const records = JSON.parse(recordsStr);
    const data = await apiCall('POST', `/tables/${tableId}/records`, { records });
    console.log(JSON.stringify(data, null, 2));
  } else if (command === 'patch') {
    const tableId = args[1];
    const recordsStr = args[2];
    if (!tableId || !recordsStr) throw new Error("Missing tableId or records JSON");
    const records = JSON.parse(recordsStr);
    const data = await apiCall('PATCH', `/tables/${tableId}/records`, { records });
    console.log(JSON.stringify(data, null, 2));
  } else if (command === 'apply') {
    const actionsStr = args[1];
    if (!actionsStr) throw new Error("Missing actions JSON array");
    const actions = JSON.parse(actionsStr);
    const data = await apiCall('POST', `/apply`, actions);
    console.log(JSON.stringify(data, null, 2));
  } else {
    console.error(`Unknown command: ${command}`);
    process.exit(1);
  }
}

main().catch(e => {
  console.error(e.message);
  process.exit(1);
});