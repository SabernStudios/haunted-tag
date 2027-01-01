return {
	-- Playtime
	["Play for 5 minutes"] = {
		Category = "Playtime",
		Difficulty = "Easy",
		ProgressNeeded = 5*60,
		Rewards = {Coins = 50, XP = 70},
	},
	["Play for 10 minutes"] = {
		Category = "Playtime",
		Difficulty = "Medium",
		ProgressNeeded = 10*60,
		Rewards = {Coins = 70, XP = 100},
	},
	["Play for 15 minutes"] = {
		Category = "Playtime",
		Difficulty = "Medium",
		ProgressNeeded = 15*60,
		Rewards = {Coins = 80, XP = 120},
	},
	["Play for 30 minutes"] = {
		Category = "Playtime",
		Difficulty = "Hard",
		ProgressNeeded = 30*60,
		Rewards = {Coins = 100, XP = 150},
	},
	-- Powerup
	["Pick Up 5 Powerups"] = {
		Category = "Powerup",
		Difficulty = "Easy",
		ProgressNeeded = 5,
		Rewards = {Coins = 50},
	},
	["Pick Up 10 Powerups"] = {
		Category = "Powerup",
		Difficulty = "Medium",
		ProgressNeeded = 10,
		Rewards = {Coins = 80},
	},
	["Pick Up 15 Powerups"] = {
		Category = "Powerup",
		Difficulty = "Hard",
		ProgressNeeded = 15,
		Rewards = {Coins = 115, XP = 25},
	},
	-- NoTags
	["Play 1 Game Without Being Tagged"] = {
		Category = "NoTags",
		Difficulty = "Medium",
		ProgressNeeded = 1,
		Rewards = {Coins = 150, XP = 45},
	},
	["Play 2 Games Without Being Tagged"] = {
		Category = "NoTags",
		Difficulty = "Medium",
		ProgressNeeded = 2,
		Rewards = {Coins = 200, XP = 65},
	},
	["Play 3 Games Without Being Tagged"] = {
		Category = "NoTags",
		Difficulty = "Hard",
		ProgressNeeded = 3,
		Rewards = {Coins = 300, XP = 75},
	},
	-- Currency
	["Collect 100 Coins"] = {
		Category = "Currency",
		Difficulty = "Easy",
		ProgressNeeded = 100,
		Rewards = {XP = 100},
	},
	["Collect 200 Coins"] = {
		Category = "Currency",
		Difficulty = "Medium",
		ProgressNeeded = 200,
		Rewards = {XP = 150},
	},
	["Collect 500 Coins"] = {
		Category = "Currency",
		Difficulty = "Hard",
		ProgressNeeded = 500,
		Rewards = {XP = 250},
	},
	-- Tags
	["Tag 2 Players"] = {
		Category = "Tags",
		Difficulty = "Easy",
		ProgressNeeded = 2,
		Rewards = {Coins = 80, XP = 25},
	},
	["Tag 5 Players"] = {
		Category = "Tags",
		Difficulty = "Medium",
		ProgressNeeded = 5,
		Rewards = {Coins = 150, XP = 35},
	},
	["Tag 10 Players"] = {
		Category = "Tags",
		Difficulty = "Easy",
		ProgressNeeded = 10,
		Rewards = {Coins = 220, XP = 55},
	}
}
