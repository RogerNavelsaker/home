#!/usr/bin/env nu
use ./common.nu *

let cfg = (env-config)
let concurrency = (($env.CONCURRENCY? | default "5") | into int)
let rounds = (($env.ROUNDS? | default "3") | into int)
let max_tokens = (($env.MAX_TOKENS? | default "96") | into int)
let out_dir = ($env.OUT_DIR? | default "/tmp/lemonade-benchmarks")
mkdir $out_dir
let stamp = (date now | format date "%Y%m%d-%H%M%S")
let csv = $"($out_dir)/lemonade-curl-stress-($stamp).csv"

def run-one [round: int, slot: int, model: string, max_tokens: int] {
  let payload = (chat-payload $"Stress slot ($slot) round ($round). Reply exactly: stress-ok-($round)-($slot)" --model $model --max-tokens $max_tokens)
  let start = (date now)
  try {
    let result = (post-json /v1/chat/completions $payload --timeout 420)
    let elapsed = ((((date now) - $start) | into int) / 1000000 | math round)
    {
      round: $round
      slot: $slot
      ok: true
      ms: $elapsed
      finish: ($result.choices.0.finish_reason? | default "")
      content_prefix: (($result.choices.0.message.content? | default "") | str substring 0..120)
      error: ""
    }
  } catch {|e|
    let elapsed = ((((date now) - $start) | into int) / 1000000 | math round)
    {
      round: $round
      slot: $slot
      ok: false
      ms: $elapsed
      finish: ""
      content_prefix: ""
      error: ($e.msg? | default ($e | into string))
    }
  }
}

print $"stress csv: ($csv)"
let rows = (
  1..$rounds | each {|round|
    print $"round ($round)"
    1..$concurrency | par-each {|slot| run-one $round $slot $cfg.model $max_tokens }
  } | flatten
)

$rows | save -f $csv
let ok_count = ($rows | where ok == true | length)
let bad_count = ($rows | where ok == false | length)
let max_ms = ($rows | get ms | math max)
let avg_ms = ($rows | get ms | math avg)
{
  total: ($rows | length)
  ok: $ok_count
  bad: $bad_count
  max_ms: $max_ms
  avg_ms: $avg_ms
  csv: $csv
}

get-json /api/v0/health | select status model_loaded all_models_loaded