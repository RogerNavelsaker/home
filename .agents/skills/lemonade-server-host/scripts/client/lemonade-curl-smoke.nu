#!/usr/bin/env nu
use ./common.nu *

let cfg = (env-config)

print "== health =="
get-json /api/v0/health | select status version model_loaded

print "== models =="
get-json /v1/models |
  get data |
  where {|m| ($m.id | str contains "Qwen3.6") or ($m.id | str contains "gemma-4-26") or ($m.id | str contains "gemma-4-31") } |
  select id labels recipe

print "== chat non-thinking =="
post-json /v1/chat/completions (chat-payload "Answer exactly: smoke-ok" --model $cfg.model --max-tokens 16) --timeout 420 |
  get choices.0.message.content

let model_info = (get-json /v1/models | get data | where id == $cfg.model | first)
if ($model_info.labels | any {|label| $label == "vision"}) {
  print "== image =="
  let red = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR42mP8z8BQDwAFgwJ/lw9LqAAAAABJRU5ErkJggg=="
  let image_payload = {
    model: $cfg.model
    messages: [{
      role: "user"
      content: [
        {type: "text", text: "What is the dominant color in this image? Reply with one word."}
        {type: "image_url", image_url: {url: $"data:image/png;base64,($red)"}}
      ]
    }]
    chat_template_kwargs: {enable_thinking: false}
    max_tokens: 32
    temperature: 0
  }
  post-json /v1/chat/completions $image_payload --timeout 300 |
    get choices.0.message.content
} else {
  print "== image skipped (model has no vision label) =="
}

print "== tool call =="
let tool_payload = {
  model: $cfg.model
  messages: [{role: "user", content: "Call the add_numbers tool with a=19 and b=23."}]
  chat_template_kwargs: {enable_thinking: false}
  tools: [{
    type: "function"
    function: {
      name: "add_numbers"
      description: "Add two integers"
      parameters: {
        type: "object"
        properties: {a: {type: "integer"}, b: {type: "integer"}}
        required: ["a", "b"]
      }
    }
  }]
  tool_choice: "auto"
  max_tokens: 128
  temperature: 0
}
post-json /v1/chat/completions $tool_payload --timeout 300 |
  get choices.0.message.tool_calls

print "== health after =="
get-json /api/v0/health | select status version model_loaded all_models_loaded