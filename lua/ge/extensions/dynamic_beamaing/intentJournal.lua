-- Intent journal: a bounded ring of resolved intents for the Cognition Monitor.
-- The journal is append-only from the engine's side and read-only from the UI's
-- side, so it needs no locking even though both run on the GE thread.
local M = {}

local capacity = 24
local entries = {}
local head = 0
local count = 0

function M.setCapacity(n)
  capacity = math.max(1, math.floor(n))
  M.clear()
end

function M.push(t, text)
    head = head % capacity + 1
    entries[head] = { t = t, text = text }
    if count < capacity then
        count = count + 1
    end
end

-- Oldest first, newest last. The UI renders in this order and scrolls to the
-- end, so reversing here would make the stream read backwards.
function M.snapshot()
  local out = {}
  for i = count - 1, 0, -1 do
    local index = (head - i - 1) % capacity + 1
    out[#out + 1] = entries[index]
  end
  return out
end

function M.clear()
  entries, head, count = {}, 0, 0
end

return M
