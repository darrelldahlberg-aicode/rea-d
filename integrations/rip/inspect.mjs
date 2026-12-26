// Offline only. Pass a private metadata-only HAR, exact HTTPS origin and trusted REA CLI path.
// node inspect.mjs capture.har https://example.org ./node_modules/.bin/rea
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {readFileSync, statSync} from 'node:fs';
import {resolve} from 'node:path';
import {pathToFileURL} from 'node:url';

export function receipt(e, digest, origin) {
  const n = e.normalized_result;
  if (new URL(origin).origin !== origin || !origin.startsWith('https://') ||
      e.operation !== 'inspect_web_network_capture' || e.subject?.identity?.sha256 !== digest ||
      e.parameters?.sensitive_value_count !== 0 || !/^ev_[a-f0-9]{64}$/.test(e.evidence_id) ||
      !n?.records?.length || n.total_records !== n.records.length) {
    throw Error('Incomplete or mismatched REA evidence');
  }
  const statuses = n.records.map(({reported: {request, response}}) => {
    const url = new URL(request.url);
    if (request.method !== 'GET' || url.origin !== origin || url.username || url.password ||
        url.search || url.hash || request.postData || response.content?.text ||
        [request, response].some(x => x.headers.length || x.cookies.length) ||
        !Number.isInteger(response.status) || response.status < 100 || response.status > 599) {
      throw Error('Expected same-origin GET metadata only');
    }
    return response.status;
  });
  return {evidence: e.evidence_id, statuses};
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const [, , file, origin, cli] = process.argv;
  const path = resolve(file);
  const stat = statSync(path);
  if (!stat.isFile() || stat.size > 1048576) throw Error('Expected small local capture');
  const digest = createHash('sha256').update(readFileSync(path)).digest('hex');
  const output = execFileSync(resolve(cli), ['inspect-web-network-capture', path, 'har', '--format', 'json'],
    {timeout: 60000, maxBuffer: 4194304, stdio: ['ignore','pipe','ignore']});
  console.log(JSON.stringify(receipt(JSON.parse(output), digest, origin)));
}
