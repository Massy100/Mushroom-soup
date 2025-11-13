extends Node

const ROLE_BASE_STATS = {
	"dps": {"hp": 50, "def": 20, "atk": 25},
	"healer": {"hp": 55, "def": 20, "atk": 5},
	"tank": {"hp": 50, "def": 40, "atk": 15}
}

const AFFILIATION_ADVANTAGES = {
	"fungus": "mold",
	"mold": "yeast",
	"yeast": "fungus"
}

const ROLE_ADVANTAGES = {
	"dps": "healer",
	"healer": "tank",
	"tank": "dps"
}

const TYPE_ADVANTAGES = {
	"poison": "hallucinogen",
	"hallucinogen": "spread",
	"spread": "poison"
}

const ADVANTAGE_MODIFIER = 0.30
