--!strict
-- Which working doors are the two leaves of one double door (Services/DoorService): hung at opposite
-- sides, in one line, their free edges meeting in the middle when they're shut. Found from where they
-- stand, so a builder has nothing to mark (Executive Development, 2026-12-28).
--
-- Pure: Vector3 only, no requires.

local DoorPairs = {}

-- A door as it stands shut: the middle of its hinge and of its slab.
export type Leaf = { hinge: Vector3, slab: Vector3 }

DoorPairs.GAP = 0.3 -- studs between the free edges (built: 0.06 and 0.12). A partition is thicker, so two
-- rooms' doors side by side are never taken for a pair
local LEVEL = 1 -- the same floor

-- From the hinge to the free edge, level: the slab's middle is the leaf's middle.
function DoorPairs.across(leaf: Leaf): Vector3
	return Vector3.new(leaf.slab.X - leaf.hinge.X, 0, leaf.slab.Z - leaf.hinge.Z) * 2
end

local function edge(leaf: Leaf): Vector3
	local to = leaf.hinge + DoorPairs.across(leaf)
	return Vector3.new(to.X, 0, to.Z)
end

local function meet(a: Leaf, b: Leaf): boolean
	if math.abs(a.slab.Y - b.slab.Y) > LEVEL or (edge(a) - edge(b)).Magnitude > DoorPairs.GAP then
		return false
	end
	local one, other = DoorPairs.across(a), DoorPairs.across(b)
	return one.Magnitude > 0.1 and other.Magnitude > 0.1 and one.Unit:Dot(other.Unit) < -0.95
end

-- The doors in groups, by their places in the list: one alone, or the two of a double door.
function DoorPairs.groups(leaves: { Leaf }): { { number } }
	local out, taken = {}, {}
	for i, leaf in leaves do
		if taken[i] then
			continue
		end
		local group = { i }
		for j = i + 1, #leaves do
			if not taken[j] and meet(leaf, leaves[j]) then
				taken[j] = true
				table.insert(group, j)
				break
			end
		end
		table.insert(out, group)
	end
	return out
end

-- Where a double door's one prompt goes: between its leaves, where they meet.
function DoorPairs.middle(a: Leaf, b: Leaf): Vector3
	local at = (edge(a) + edge(b)) / 2
	return Vector3.new(at.X, (a.slab.Y + b.slab.Y) / 2, at.Z)
end

return DoorPairs
