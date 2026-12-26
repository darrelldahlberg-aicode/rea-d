import test from 'node:test';
import assert from 'node:assert/strict';
import {receipt} from './inspect.mjs';
const origin = 'https://example.org';
const digest = '0'.repeat(64);
function fixture() {
  const request = {url: origin, method:'GET', cookies:[], headers:[]};
  const response = {status:404, cookies:[], headers:[]};
  return {operation:'inspect_web_network_capture', subject:{identity:{sha256:digest}},
    parameters:{sensitive_value_count:0}, evidence_id:'ev_'+digest,
    normalized_result:{total_records:1, records:[{reported:{request,response}}]}};
}
test('preserves failures without leaking URLs', () => {
  assert.deepEqual(receipt(fixture(),digest,origin),{evidence:'ev_'+digest,statuses:[404]});
});
for (const [name, mutate] of Object.entries({
  origin: e => e.normalized_result.records[0].reported.request.url += '.invalid',
  sensitive: e => e.parameters.sensitive_value_count++,
  partial: e => e.normalized_result.total_records++,
  identity: e => e.subject.identity.sha256 = '',
  cookie: e => e.normalized_result.records[0].reported.response.cookies.push({}),
  query: e => e.normalized_result.records[0].reported.request.url += '?q=test'
})) test('reject '+name, () => {
  const e = fixture();
  mutate(e);
  assert.throws(() => receipt(e,digest,origin));
});
