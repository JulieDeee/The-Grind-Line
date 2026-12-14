--!strict
-- (Milestone 11.4) Text the server sends to every screen that can be longer than an attribute
-- allows: an NPC's plan, a car's route and motion. Under Server Authority (its newer replication)
-- a text attribute holds at most 50 characters, so these go in a StringValue child of the same
-- name instead. Works the same with Server Authority off.

local LongText = {}

-- Sets (or makes) the text `name` on `holder`.
function LongText.set(holder: Instance, name: string, text: string)
	local value = holder:FindFirstChild(name)
	if value and value:IsA("StringValue") then
		if value.Value ~= text then
			value.Value = text
		end
		return
	end
	local made = Instance.new("StringValue")
	made.Name = name
	made.Value = text
	made.Parent = holder
end

-- The text `name` on `holder`, if it has arrived.
function LongText.get(holder: Instance, name: string): string?
	local value = holder:FindFirstChild(name)
	return if value and value:IsA("StringValue") then value.Value else nil
end

-- Calls `fn` whenever the text changes, including when it first arrives.
function LongText.onChanged(holder: Instance, name: string, fn: () -> ())
	local function watch(value: Instance)
		if value:IsA("StringValue") then
			value.Changed:Connect(fn)
			fn()
		end
	end
	local value = holder:FindFirstChild(name)
	if value then
		watch(value)
		return
	end
	local added: RBXScriptConnection
	added = holder.ChildAdded:Connect(function(child)
		if child.Name == name then
			added:Disconnect()
			watch(child)
		end
	end)
end

return LongText
