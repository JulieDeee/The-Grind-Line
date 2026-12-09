--!strict
-- Default save data for a brand-new player.
-- Add new fields here freely (ProfileStore's Reconcile fills them in for existing players).
-- Renaming, moving or reshaping existing fields needs a step in Migrations.luau and a DataVersion bump.

local Migrations = require(script.Parent.Migrations)

export type Transaction = { amount: number, reason: string, time: number }

export type PlayerData = {
	DataVersion: number,
	Cash: number,
	TotalXP: number,
	Stars: number,
	Stats: {
		JobsCompleted: number,
		JobsNotFinished: number,
		LifetimeEarnings: number,
	},
	Bank: {
		Transactions: { Transaction }, -- newest first, capped
	},
	Inventory: {
		Items: { [string]: boolean }, -- itemId -> owned
	},
	Contacts: { [string]: { unlocked: boolean, jobsDone: number } },
	Settings: {
		Vibrate: boolean, -- the phone buzzes instead of ringing
	},
	FirstJoinTime: number,
	LastJoinTime: number,
}

local Template: PlayerData = {
	DataVersion = Migrations.CURRENT_VERSION,
	Cash = 0,
	TotalXP = 0,
	Stars = 0,
	Stats = {
		JobsCompleted = 0,
		JobsNotFinished = 0,
		LifetimeEarnings = 0,
	},
	Bank = {
		Transactions = {},
	},
	Inventory = {
		Items = {},
	},
	Contacts = {},
	Settings = {
		Vibrate = false,
	},
	FirstJoinTime = 0,
	LastJoinTime = 0,
}

return Template
