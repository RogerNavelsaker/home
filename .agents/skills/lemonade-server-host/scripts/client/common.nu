export def env-config [] {
  {
    base: ($env.LEMONADE_BASE? | default "http://ester-desktop:13305")
    model: ($env.LEMONADE_MODEL? | default "Qwen3.6-35B-A3B")
    pi_provider: ($env.PI_PROVIDER? | default "lemonade")
    pi_model: ($env.PI_MODEL? | default ($env.LEMONADE_MODEL? | default "Qwen3.6-35B-A3B"))
  }
}

export def chat-payload [
  prompt: string
  --model: string = ""
  --max-tokens: int = 64
  --thinking = false
] {
  let cfg = (env-config)
  let selected_model = if ($model | is-empty) { $cfg.model } else { $model }
  {
    model: $selected_model
    messages: [{role: "user", content: $prompt}]
    chat_template_kwargs: {enable_thinking: $thinking}
    max_tokens: $max_tokens
    temperature: 0
  }
}

export def post-json [
  path: string
  payload: record
  --timeout: int = 300
] {
  let cfg = (env-config)
  let url = $"($cfg.base)($path)"
  let body = ($payload | to json)
  curl -sS --max-time $timeout -H "Content-Type: application/json" -d $body $url | from json
}

export def get-json [
  path: string
  --timeout: int = 10
] {
  let cfg = (env-config)
  let url = $"($cfg.base)($path)"
  curl -sS --max-time $timeout $url | from json
}