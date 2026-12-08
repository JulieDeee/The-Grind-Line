-- Makes the placeholder ringtone: an original, soft marimba-like chime in two short phrases,
-- 2.6 s long so it loops while a call rings. Writes build/upload/Ringtone.wav (16-bit mono) for
-- uploading to Roblox as an Audio asset; put the id in src/shared/Config/Sounds.luau.
--
--   lune run tools/make-ringtone

local fs = require("@lune/fs")

local RATE = 22050
local LENGTH = 2.6 -- seconds; the gap at the end is the pause between rings

-- Note frequencies (Hz)
local G5, C6, E6, G6 = 783.99, 1046.5, 1318.51, 1567.98

-- { start time (s), frequency, length (s) }
local NOTES = {
	{ 0.00, G5, 0.13 },
	{ 0.13, C6, 0.13 },
	{ 0.26, E6, 0.13 },
	{ 0.39, C6, 0.25 },
	{ 0.80, G5, 0.13 },
	{ 0.93, C6, 0.13 },
	{ 1.06, E6, 0.13 },
	{ 1.19, G6, 0.55 },
}

local count = math.floor(RATE * LENGTH)
local samples = table.create(count, 0)

for _, note in NOTES do
	local start, freq, len = note[1], note[2], note[3]
	local from = math.floor(start * RATE)
	local tail = len + 0.35 -- let each note ring out a little past its length
	for i = 0, math.floor(tail * RATE) do
		local n = from + i
		if n >= count then
			break
		end
		local t = i / RATE
		local attack = math.min(1, t / 0.004) -- 4 ms fade-in, no click
		local decay = math.exp(-t * (if t < len then 6 else 14))
		local tone = math.sin(2 * math.pi * freq * t)
			+ 0.25 * math.sin(2 * math.pi * freq * 4 * t) * math.exp(-t * 30) -- bright mallet hit
			+ 0.1 * math.sin(2 * math.pi * freq * 2 * t)
		samples[n + 1] += tone * attack * decay * 0.32
	end
end

-- Fade the last 20 ms so the loop point is silent.
local fade = math.floor(0.02 * RATE)
for i = 0, fade - 1 do
	samples[count - i] *= i / fade
end

local dataBytes = count * 2
local out = buffer.create(44 + dataBytes)
buffer.writestring(out, 0, "RIFF")
buffer.writeu32(out, 4, 36 + dataBytes)
buffer.writestring(out, 8, "WAVE")
buffer.writestring(out, 12, "fmt ")
buffer.writeu32(out, 16, 16) -- fmt chunk size
buffer.writeu16(out, 20, 1) -- PCM
buffer.writeu16(out, 22, 1) -- mono
buffer.writeu32(out, 24, RATE)
buffer.writeu32(out, 28, RATE * 2) -- bytes per second
buffer.writeu16(out, 32, 2) -- bytes per sample frame
buffer.writeu16(out, 34, 16) -- bits per sample
buffer.writestring(out, 36, "data")
buffer.writeu32(out, 40, dataBytes)
for i, s in samples do
	local v = math.clamp(math.floor(s * 32767 + 0.5), -32768, 32767)
	buffer.writei16(out, 44 + (i - 1) * 2, v)
end

fs.writeDir("build/upload")
fs.writeFile("build/upload/Ringtone.wav", buffer.tostring(out))
print(`wrote build/upload/Ringtone.wav ({LENGTH} s, {count} samples)`)
