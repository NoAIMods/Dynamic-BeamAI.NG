-- Shared work budget: round-robin scheduling of per-vehicle work under a time
-- allowance. All adopted vehicles draw from one budget per frame, so the cost of
-- the persona engine stays flat as traffic grows instead of scaling with it.
local M = {}
M.__index = M

function M.new()
  return setmetatable({ order = {}, cursor = 1, usedMs = 0, budgetMs = 0, startedAt = 0 }, M)
end

-- Rebuild the visiting order from the live set. Ids are sorted so the order is
-- stable across frames; a stable order is what makes the cursor fair, because
-- every vehicle is visited exactly once per full rotation.
function M:sync(set)
  local order = {}
  for id in pairs(set) do
    order[#order + 1] = id
  end
  table.sort(order)
  self.order = order
  if self.cursor > #order then
    self.cursor = 1
  end
end

function M:begin(budgetMs)
  self.budgetMs = budgetMs
  self.usedMs = 0
  self.startedAt = os.clock()
end

function M:elapsedMs()
  return (os.clock() - self.startedAt) * 1000
end

-- Visit up to maxCount entries, stopping early once the budget is spent. The
-- budget check runs after each visit rather than before, so at least one vehicle
-- advances every frame even when the budget is already exhausted; otherwise a
-- single expensive frame could stall the rotation indefinitely.
function M:run(set, maxCount, fn)
  local n = #self.order
  if n == 0 then
    return 0
  end
  local visited = 0
  while visited < math.min(maxCount, n) do
    local id = self.order[self.cursor]
    self.cursor = self.cursor % n + 1
    local entry = set[id]
    if entry then
      fn(entry)
    end
    visited = visited + 1
    self.usedMs = self:elapsedMs()
    if self.usedMs >= self.budgetMs then
      break
    end
  end
  return visited
end

return M
