-- Makes two original placeholder sounds (16-bit mono WAV) in build/upload for uploading to Roblox
-- as Audio assets; put the ids in src/shared/Config/Sounds.luau.
--   * Mower.wav: a small push-mower engine, 2 s, loops seamlessly (the end runs into the start).
--   * Cash.wav: a cash register "cha-ching": a drawer rattle, then a bright bell and a few coins.
--
--   lune run tools/make-sounds

local fs = require("@lune/fs")

local RATE = 22050

-- Repeatable noise (no Random in Lune): a simple LCG returning -1..1.
local seed = 12345
local function noise(): number
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed / 1073741824 - 1
end

local function writeWav(path: string, samples: { number })
	local count = #samples
	local dataBytes = count * 2
	local out = buffer.create(44 + dataBytes)
	buffer.writestring(out, 0, "RIFF")
	buffer.writeu32(out, 4, 36 + dataBytes)
	buffer.writestring(out, 8, "WAVE")
	buffer.writestring(out, 12, "fmt ")
	buffer.writeu32(out, 16, 16)
	buffer.writeu16(out, 20, 1) -- PCM
	buffer.writeu16(out, 22, 1) -- mono
	buffer.writeu32(out, 24, RATE)
	buffer.writeu32(out, 28, RATE * 2)
	buffer.writeu16(out, 32, 2)
	buffer.writeu16(out, 34, 16)
	buffer.writestring(out, 36, "data")
	buffer.writeu32(out, 40, dataBytes)
	for i, s in samples do
		local v = math.clamp(math.floor(s * 32767 + 0.5), -32768, 32767)
		buffer.writei16(out, 44 + (i - 1) * 2, v)
	end
	fs.writeFile(path, buffer.tostring(out))
	print(`wrote {path} ({string.format("%.2f", count / RATE)} s)`)
end

-- Scales so the loudest sample is `peak`.
local function normalize(samples: { number }, peak: number)
	local top = 0
	for _, s in samples do
		top = math.max(top, math.abs(s))
	end
	if top > 0 then
		for i, s in samples do
			samples[i] = s / top * peak
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Mower: a one-cylinder engine firing 26 times a second (whole number of firings in the loop, so
-- it repeats cleanly). Each firing is a short thump of low tone and filtered noise; everything
-- wraps around the end of the buffer so the loop has no seam.
----------------------------------------------------------------------------------------------------
local function mower(): { number }
	local length = 2
	local count = RATE * length
	local samples = table.create(count, 0)
	local firings = 26 * length
	local pulseLen = math.floor(RATE * 0.05)
	for f = 0, firings - 1 do
		local start = math.floor(f / firings * count + noise() * RATE * 0.0015)
		local strength = 0.85 + 0.15 * noise()
		local low = 0
		for i = 0, pulseLen - 1 do
			local t = i / RATE
			local env = math.exp(-t * 70) * math.min(1, t / 0.0015)
			-- one-pole low-pass on the noise for a muffled "putt"
			low += (noise() - low) * 0.18
			local v = (
				0.9 * math.sin(2 * math.pi * 95 * t)
				+ 0.45 * math.sin(2 * math.pi * 190 * t)
				+ 1.6 * low
			)
				* env
				* strength
			local n = (start + i) % count + 1
			samples[n] += v
		end
	end
	-- Steady blade whir and exhaust hiss under the firings.
	local hiss = 0
	for i = 1, count do
		local t = (i - 1) / RATE
		hiss += (noise() - hiss) * 0.05
		samples[i] += 0.12 * math.sin(2 * math.pi * 52 * t) + 0.18 * hiss
	end
	-- Gentle low-pass over the whole loop, run twice around so the filter has settled at the seam.
	local out = table.create(count, 0)
	local y = 0
	for pass = 1, 2 do
		for i = 1, count do
			y += (samples[i] - y) * 0.35
			if pass == 2 then
				out[i] = y
			end
		end
	end
	normalize(out, 0.8)
	return out
end

----------------------------------------------------------------------------------------------------
-- Cash register: "cha" (the drawer: a rattle of clicks and a noise burst), then "ching" (a bright
-- bell, two strikes close together), then a few small coin taps.
----------------------------------------------------------------------------------------------------
local function cash(): { number }
	local length = 1.5
	local count = math.floor(RATE * length)
	local samples = table.create(count, 0)
	local function add(at: number, t: number, v: number)
		local n = math.floor(at * RATE) + math.floor(t * RATE) + 1
		if n >= 1 and n <= count then
			samples[n] += v
		end
	end

	-- "Cha": band-limited noise burst with a quick rattle of clicks.
	local hp, lp = 0, 0
	for i = 0, math.floor(RATE * 0.11) do
		local t = i / RATE
		local raw = noise()
		lp += (raw - lp) * 0.6
		hp = raw - lp -- keep the bright part
		local env = math.exp(-t * 32) * math.min(1, t / 0.002)
		add(0, t, hp * env * 0.7)
	end
	for k = 0, 5 do
		local at = 0.01 + k * 0.014
		for i = 0, math.floor(RATE * 0.006) do
			local t = i / RATE
			add(at, t, noise() * math.exp(-t * 900) * (0.9 - k * 0.12))
		end
	end

	-- "Ching": a bell with slightly out-of-tune upper partials, struck twice.
	local function bell(at: number, base: number, gain: number)
		local partials =
			{ { 1, 1.0, 3.2 }, { 2.01, 0.55, 4.5 }, { 2.76, 0.4, 6 }, { 4.07, 0.22, 9 }, { 5.4, 0.12, 13 } }
		for i = 0, math.floor(RATE * (length - at)) do
			local t = i / RATE
			local attack = math.min(1, t / 0.0015)
			local v = 0
			for _, p in partials do
				v += math.sin(2 * math.pi * base * p[1] * t) * p[2] * math.exp(-t * p[3])
			end
			add(at, t, v * attack * gain)
		end
	end
	bell(0.13, 2093, 0.42) -- C7
	bell(0.2, 2637, 0.3) -- E7

	-- A few coins settling.
	for _, c in { { 0.3, 4200 }, { 0.38, 5100 }, { 0.47, 4650 }, { 0.6, 5600 } } do
		for i = 0, math.floor(RATE * 0.08) do
			local t = i / RATE
			add(c[1], t, math.sin(2 * math.pi * c[2] * t) * math.exp(-t * 60) * 0.18)
		end
	end

	-- Fade the very end to silence.
	local fade = math.floor(0.05 * RATE)
	for i = 0, fade - 1 do
		samples[count - i] *= i / fade
	end
	normalize(samples, 0.85)
	return samples
end

fs.writeDir("build/upload")
writeWav("build/upload/Mower.wav", mower())
writeWav("build/upload/Cash.wav", cash())
