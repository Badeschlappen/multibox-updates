-- AZS AutoPick 8: empfiehlt Karten, je nach Klasse des Helden. Der Spieler bestaetigt mit einer Taste.
-- Das Spiel nimmt eine Kartenwahl nur von echten Eingaben an. AutoPick sendet deshalb nichts ans Spiel:
-- Es markiert die empfohlene Karte und stellt die Auswahl darauf, Enter oder die Zahl nimmt sie.
-- Neu in 12: Reihenfolge der Boni je Zauber, Grenzen der Abklingzeit und Schmuck je nach Krit (Magier, myyst).
-- Neu in 9: Y statt Alt (Alt kommt im Spiel nicht als Taste an), auch fuer das empfohlene Wuerfeln.
-- Neu in 7: eine zweite Taste fuer Enter. Nur im Ereignis eines echten Tastendrucks,
-- ein Druck = hoechstens eine Auswahl, ueber den Tastenweg des Spiels (alle Pruefungen des Spiels gelten).
-- Nimmt das Spiel das dreimal nicht an, bleibt es bei dieser Auswahl bei Enter und der Zahl.
--   MAGE:   Fire Mage Build (by myyst)
--   PRIEST: Holy Priest Build (by Zabelix)
--   ROGUE:  Rogue Build (by Yami)
--   WARRIOR, PALADIN, HUNTER, WARLOCK, SHAMAN, DEATHKNIGHT, DRUID, MONK, DEMONHUNTER:
--   eigene Schaetzung (kein Guide)
-- /autopick        oeffnet das Einstellfenster (kurz: /ap)
-- /autopick hilfe  zeigt alle Befehle
-- /autopick werte  zeigt, wie Schmuck bewertet wird und welche Schmucktexte AutoPick nicht versteht
-- Neu in 6: Stichwoerter nach dem echten Wortlaut der Karten (englisch und deutsch), Saetze mit Ausloeser,
-- Obergrenzen der Werte, Fueller in den Profilen, Zauber- und Schmucknamen in beiden Sprachen,
-- "oder Enter" nur, solange der Rahmen des Spiels auf der empfohlenen Karte liegt.

local VERSION = "12";

-- spells: hoeher = lieber, was fehlt bekommt 0. Ab 80 Kernzauber, 20 bis 40 Fueller
--         (Startzauber und Brauchbares: wird genommen, wenn nichts Besseres da ist, statt zu wuerfeln).
-- banish: Verbannen wird empfohlen, solange Banish-Ladungen da sind.
-- jewels: Teile des Schmucknamens (klein), wichtigstes zuerst. keys: die festen Schluessel des Spiels
--         (AZS_GEN.jewels / AZS_GEN.amulets), damit der Wunsch in jeder Sprache passt.
-- boosts: welcher Bonus einer Aufwertung zuerst zaehlt. Buchstaben des Spiels: d Schaden, c Abklingzeit, t Ziele,
--         a Flaeche, u Dauer; was in einem Text zusammen steht, ist gleich gut. cd: ab dieser Abklingzeit
--         (Sekunden) bringt weniger Abklingzeit nichts mehr.
-- jewels: below = nur gewuenscht, solange der Wert darunter liegt; from = erst, wenn alle Werte erreicht sind
--         (Stand des Helden, AZS_RUNSTATS); cap = bis das getragene Stueck so viel Prozent gibt.
-- Schmuck fuer die geschaetzten Profile: Crit zuerst, dann Schaden.
local DEFAULT_JEWELS = {
	{ "master dragonslayer", keys = { "dragonslayer" } },
	{ "mark of the chosen", "mal der erwählten", keys = { "chosen" } },
	{ "blackhand", keys = { "blackhand" } },
	{ "accuria", keys = { "accuria" } },
};

local PROFILES = {
	MAGE = {
		name = "Fire Mage (myyst)",
		spells = {
			pyroblast      = 100, -- Spell 1
			fireball       = 95,  -- Spell 2
			ice_barrier    = 80,  -- Spell 4, Sicherheit
			-- Spell 3: irgendein Feuerzauber
			living_bomb    = 70,
			flamestrike    = 68,
			blast_wave     = 66,
			dragons_breath = 64,
			fire_blast     = 62,
			frostfire_bolt = 60,
		},
		boosts = {
			pyroblast = { "d", "t", "c", cd = 1.4 },
			fireball  = { "c", "td", cd = 0.4 },
		},
		banish = { ice_block = true, icy_veins = true },
		jewels = {
			{ "mark of the chosen", "mal der erwählten", keys = { "chosen" }, cap = 70 },
			{ "master dragonslayer", keys = { "dragonslayer" }, below = { crit = 100 } },
			{ "onyxia tooth", keys = { "onyxia_tooth" } },
			{ "blackhand", keys = { "blackhand" }, from = { crit = 100 } },
			{ "accuria", keys = { "accuria" }, from = { crit = 100, echo = 100 } },
		},
	},
	ROGUE = {
		name = "Rogue (Yami)",
		spells = {
			eviscerate   = 100, -- Spell 1
			backstab     = 95,  -- Spell 2
			blade_flurry = 80,  -- Spell 3, nur einmal nehmen
			sinister_strike = 30, -- Startzauber
		},
		once = { blade_flurry = true },
		banish = { adrenaline_rush = true, gouge = true, slice_and_dice = true },
		jewels = {
			{ "mark of the chosen", "mal der erwählten", keys = { "chosen" } },
			{ "master dragonslayer", keys = { "dragonslayer" } },
			{ "reaper's amulet", "reaper" },
			{ "blackhand", keys = { "blackhand" } },
			{ "selfheal", "self-heal", "heals you", "heilt dich" },
		},
	},
	-- Warrior und Paladin: eigene Schaetzung, kein Guide. Flaechenschaden + Selbstheilung/Schutz.
	WARRIOR = {
		name = "Warrior (eigene Schaetzung)",
		spells = {
			whirlwind     = 100,
			bladestorm    = 95,
			cleave        = 90,
			victory_rush  = 80, -- Heilung
			thunder_clap  = 70,
			shockwave     = 65,
			heroic_throw  = 60,
			mortal_strike = 55,
			bloodthirst   = 50,
			execute       = 35,
			rend          = 30,
			battle_shout  = 30,
			shield_slam   = 25,
			shield_wall   = 25, -- Schutz
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	PALADIN = {
		name = "Paladin (eigene Schaetzung)",
		spells = {
			divine_storm            = 100,
			consecration            = 95,
			avengers_shield         = 90,
			sacred_shield           = 80, -- Schutz
			holy_wrath              = 70,
			hammer_of_the_righteous = 65,
			exorcism                = 60,
			crusader_strike         = 55,
			holy_shock              = 50,
			hammer_of_wrath         = 35,
			judgement               = 35,
			holy_shield             = 30, -- Schutz
			avenging_wrath          = 30,
			divine_shield           = 25, -- Schutz
			holy_light              = 25, -- Heilung
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	-- Hunter und Warlock: ebenfalls eigene Schaetzung, kein Guide.
	HUNTER = {
		name = "Hunter (eigene Schaetzung)",
		spells = {
			multi_shot      = 100,
			volley          = 95,
			explosive_shot  = 90,
			explosive_trap  = 85,
			aimed_shot      = 75,
			chimera_shot    = 70,
			rapid_fire      = 65,
			immolation_trap = 60,
			kill_command    = 55,
			arcane_shot     = 50,
			serpent_sting   = 35,
			kill_shot       = 35,
			black_arrow     = 35,
			auto_shot       = 30, -- Startzauber
			steady_shot     = 30,
			aspect_of_the_turtle = 25, -- Schutz
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	WARLOCK = {
		name = "Warlock (eigene Schaetzung)",
		spells = {
			rain_of_fire        = 100,
			corruption          = 95,
			shadowflame         = 90,
			drain_life          = 85, -- Heilung
			hellfire            = 80,
			chaos_bolt          = 75,
			shadow_bolt         = 70,
			unstable_affliction = 65,
			curse_of_agony      = 60,
			haunt               = 55,
			immolate            = 40,
			soul_fire           = 35,
			searing_pain        = 30,
			shadowfury          = 30,
			metamorphosis       = 30,
			death_coil          = 25, -- Heilung
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	-- Shaman, Death Knight, Druid, Monk: eigene Schaetzung, kein Guide.
	SHAMAN = {
		name = "Shaman (eigene Schaetzung)",
		spells = {
			chain_lightning  = 100,
			magma_totem      = 95,
			fire_nova        = 90,
			lightning_shield = 85, -- Schutz
			lava_burst       = 80,
			feral_spirit     = 75,
			flame_shock      = 70,
			riptide          = 65, -- Heilung
			lightning_bolt   = 60,
			searing_totem    = 55,
			earth_shock      = 35,
			lava_lash        = 35,
			stormstrike      = 35,
			frost_shock      = 30,
			healing_wave     = 30, -- Heilung
			bloodlust        = 30,
			heroism          = 30,
			rockbiter        = 25,
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	DEATHKNIGHT = {
		name = "Death Knight (eigene Schaetzung)",
		spells = {
			death_and_decay    = 100,
			blood_boil         = 95,
			howling_blast      = 90,
			death_strike       = 85, -- Heilung
			unholy_blight      = 80,
			pestilence         = 75,
			summon_gargoyle    = 70,
			icebound_fortitude = 65, -- Schutz
			scourge_strike     = 60,
			obliterate         = 55,
			plague_strike      = 35,
			dk_death_coil      = 35,
			heart_strike       = 35,
			frost_strike       = 35,
			icy_touch          = 30, -- Startzauber
			anti_magic_shell   = 25, -- Schutz
			horn_of_winter     = 25,
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	DRUID = {
		name = "Druid (eigene Schaetzung)",
		spells = {
			hurricane     = 100,
			starfall      = 95,
			moonfire      = 90,
			insect_swarm  = 85,
			rejuvenation  = 80, -- Heilung
			typhoon       = 75,
			starfire      = 70,
			swipe         = 65,
			barkskin      = 60, -- Schutz
			wild_growth   = 55,
			wrath         = 30, -- Startzauber
			thorns        = 30,
			regrowth      = 30, -- Heilung
			mangle        = 30,
			shred         = 30,
			lacerate      = 30,
			berserk       = 25,
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	MONK = {
		name = "Monk (eigene Schaetzung)",
		spells = {
			spinning_crane_kick    = 100,
			rushing_jade_wind      = 95,
			fists_of_fury          = 90,
			breath_of_fire         = 85,
			expel_harm             = 80, -- Heilung
			strike_of_the_windlord = 75,
			keg_smash              = 70,
			chi_burst              = 65,
			rising_sun_kick        = 60,
			fortifying_brew        = 55, -- Schutz
			whirling_dragon_punch  = 40,
			tiger_palm             = 35,
			blackout_kick          = 35,
			chi_wave               = 35,
			hundred_hand_slap      = 35,
			chi_explosion          = 35,
			exploding_keg          = 35,
			invoke_xuen            = 35,
			storm_earth_and_fire   = 35,
			jab                    = 30, -- Startzauber
			crackling_jade_lightning = 30,
			charging_ox_wave       = 30,
			chi_orbit              = 30,
			touch_of_death         = 30,
			healing_sphere         = 25, -- Heilung
			renewing_mist          = 25, -- Heilung
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	DEMONHUNTER = {
		name = "Demon Hunter (eigene Schaetzung)",
		spells = {
			blade_dance     = 100,
			immolation_aura = 95,
			eye_beam        = 90,
			throw_glaive    = 85,
			blur            = 80, -- Schutz
			chaos_nova      = 75,
			sigil_of_flame  = 70,
			spirit_bomb     = 65,
			soul_cleave     = 60, -- Heilung
			chaos_strike    = 55,
			fel_devastation = 40,
			felblade        = 35,
			fel_rush        = 35,
			the_hunt        = 35,
			fiery_brand     = 35,
			dh_metamorphosis = 35,
			void_ray        = 35,
			collapsing_star = 35,
			demons_bite     = 30, -- Startzauber
			shear           = 30,
			void_metamorphosis = 30,
			demon_spikes    = 25, -- Schutz
			consume         = 25,
		},
		banish = {},
		jewels = DEFAULT_JEWELS,
	},
	PRIEST = {
		name = "Holy Priest (Zabelix)",
		spells = {
			smite          = 100, -- Spell 1
			lightwell      = 95,  -- Spell 2
			pw_shield      = 80,  -- Spell 3, defensiv
			power_infusion = 60,  -- Spell 4 (spaeter von Hand verbannen)
			holy_nova      = 55,  -- Spell 5 (ab ca. 30 m Reichweite von Hand verbannen)
			-- Spell 6: freie Wahl
			holy_fire      = 50,
			penance        = 48,
			renew          = 40,
			circle_of_healing = 30, -- Heilung
		},
		banish = { dispersion = true },
		jewels = {
			{ "hand of justice", keys = { "hoj" } },
			{ "master dragonslayer", keys = { "dragonslayer" } },
			{ "blackhand", keys = { "blackhand" } },
			{ "charm of the fated hour" },
			{ "ashen band of destruction", keys = { "ashen_band" } },
			{ "accuria", "elementium signet", keys = { "accuria", "elementium_signet" } },
			{ "eye of hakkar", "choker of the fire lord", keys = { "eye_of_hakkar", "fire_lord" } },
			{ "star of mystaria", keys = { "star_of_mystaria" } },
		},
	},
};


-- ---------------------------------------------------------------------------
-- Einstellungen und eigene Regeln (werden gespeichert: SavedVariables AZS_AUTOPICK)
-- ---------------------------------------------------------------------------
local EMPTY = { name = "eigene Regeln (kein Profil)", spells = {}, banish = {}, jewels = {} };
local CORE = 80; -- ab dieser Prioritaet gilt ein Zauber als Kernzauber (Platz wird freigehalten)

-- Kleinschreibung ohne die Laendereinstellung des Rechners: string.lower kann dort Umlaute zerstoeren.
-- Feste Tabelle statt Rechnen mit Zeichennummern.
local LOWER = {};
do
	local big, small = "ABCDEFGHIJKLMNOPQRSTUVWXYZ", "abcdefghijklmnopqrstuvwxyz";
	for i = 1, 26 do
		LOWER[string.sub(big, i, i)] = string.sub(small, i, i);
	end
end
local function Lower(s)
	s = string.gsub(s or "", "[A-Z]", LOWER);
	s = string.gsub(s, "Ä", "ä");
	s = string.gsub(s, "Ö", "ö");
	s = string.gsub(s, "Ü", "ü");
	return s;
end

local function Trim(s)
	s = string.gsub(s or "", "^%s+", "");
	s = string.gsub(s, "%s+$", "");
	return s;
end

-- Zahl der Zeichen (nicht Bytes): Umlaute und "·" zaehlen einfach
local function Chars(s)
	local _, n = string.gsub(s or "", "[^\128-\191]", "");
	return n;
end

local DEFAULTS = {
	on = true,      -- AutoPick an
	banish = true,  -- Verbannen empfehlen, wenn eine unerwuenschte Karte dabei ist
	reroll = true,  -- kostenloses Wuerfeln empfehlen, wenn nichts Passendes dabei ist
	skip = false,   -- Ueberspringen (gibt Gold) empfehlen, wenn nichts Passendes dabei ist
	slots = true,   -- Zauberplaetze fuer Kernzauber freihalten
	enter = true,   -- Auswahlrahmen des Spiels auf die empfohlene Karte stellen (Enter nimmt sie)
	confirm = "y", -- zweite Taste zum Bestaetigen: y oder enter (keine)
	chat = true,    -- jede Empfehlung im Chat melden
	delay = 0.5,    -- Sekunden, bis die Empfehlung angezeigt wird
	goldroll = true,  -- Wuerfeln fuer Gold empfehlen, wenn kein kostenloser Wurf mehr da ist
	goldmax = 1,      -- hoechstens so viele bezahlte Wuerfe je Kartenauswahl
	goldkeep = 0,     -- so viel Gold bleibt immer uebrig
	focus = "beides", -- Schmuck bewerten nach: schaden, schutz, beides
};

local function DB()
	if type(AZS_AUTOPICK) ~= "table" then
		AZS_AUTOPICK = {};
	end
	return AZS_AUTOPICK;
end

-- Ein gespeicherter Wert von falscher Art (kaputte Datei, alte Version) zaehlt nicht: dann gilt der Standard.
local function Opt(k)
	local v = DB()[k];
	if v == nil or type(v) ~= type(DEFAULTS[k]) then
		return DEFAULTS[k];
	end
	return v;
end

local function Class()
	local _, class = UnitClass("player");
	return class or "?";
end

local function Profile()
	return PROFILES[Class()] or EMPTY;
end

-- eigene Aenderungen, getrennt je Klasse. Gespeicherte Werte werden einmal geprueft: Was nicht passt, fliegt raus.
local cleaned = setmetatable({}, { __mode = "k" });
local function Custom()
	local db = DB();
	if type(db.custom) ~= "table" then
		db.custom = {};
	end
	local c = Class();
	if type(db.custom[c]) ~= "table" then
		db.custom[c] = {};
	end
	local t = db.custom[c];
	if not cleaned[t] then
		cleaned[t] = true;
		for _, name in ipairs({ "prio", "banish", "max", "jewels" }) do
			if type(t[name]) ~= "table" then
				t[name] = {};
			end
		end
		for k, v in pairs(t.prio) do
			if type(k) ~= "string" or type(v) ~= "number" then t.prio[k] = nil; end
		end
		for k, v in pairs(t.max) do
			if type(k) ~= "string" or type(v) ~= "number" then t.max[k] = nil; end
		end
		for k, v in pairs(t.banish) do
			if type(k) ~= "string" or type(v) ~= "boolean" then t.banish[k] = nil; end
		end
		local wishes = {};
		for _, w in ipairs(t.jewels) do
			if type(w) == "string" and w ~= "" then
				table.insert(wishes, w);
			end
		end
		t.jewels = wishes;
	end
	return t;
end

local function Say(text)
	if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
		DEFAULT_CHAT_FRAME:AddMessage("|cff69ccf0AutoPick:|r " .. tostring(text));
	end
end

local function Prio(key)
	local v = Custom().prio[key];
	if type(v) == "number" then
		return v;
	end
	return Profile().spells[key] or 0;
end

local function Banned(key)
	local v = Custom().banish[key];
	if type(v) == "boolean" then
		return v;
	end
	return Profile().banish[key] and true or false;
end

-- hoechster Rang, bis zu dem ein Zauber aufgewertet wird (nil = kein Limit)
local function MaxRank(key)
	local v = Custom().max[key];
	if type(v) == "number" then
		return v > 0 and v or nil;
	end
	local once = Profile().once;
	return (once and once[key]) and 1 or nil;
end

local function Owned(key)
	for _, s in ipairs(AZS_SPELLS or {}) do
		if s.key == key then
			return true;
		end
	end
	return false;
end

-- Wie viele Kernzauber mit hoeherer Prioritaet fehlen noch?
local function MissingCore(p)
	local n, seen = 0, {};
	local function check(key)
		if not seen[key] then
			seen[key] = true;
			local q = Prio(key);
			if q >= CORE and q > p and not Owned(key) and not Banned(key) then
				n = n + 1;
			end
		end
	end
	for key in pairs(Profile().spells) do check(key); end
	for key in pairs(Custom().prio) do check(key); end
	return n;
end

-- Abzug fuer eine Aufwertung, die nicht den wichtigsten Bonus des Guides bringt. Rueckgabe: Abzug, Zusatz zum Grund
local BOOST_NAMES = { d = "Schaden", c = "Abklingzeit", t = "Ziele", a = "Fläche", u = "Dauer" };
local function BoostCost(key, c)
	local plan = Profile().boosts and Profile().boosts[key];
	if not plan then
		return 0, "";
	end
	local done = false; -- Abklingzeit schon kurz genug?
	for _, s in ipairs(AZS_SPELLS or {}) do
		local cd = tonumber(s.cdmax) or 0;
		if s.key == key and plan.cd and cd > 0 and cd <= plan.cd + 0.001 then
			done = true;
		end
	end
	local has, any, other = {}, false, false;
	for code in string.gmatch(tostring(c.lines or ""), "(%a)%d+") do
		has[code], any = true, true;
		other = other or code ~= "c";
	end
	if not any then
		return 0, "";
	end
	if done and not other then
		return 400, ", Abklingzeit ist schon kurz genug";
	end
	local step = 0;
	for _, codes in ipairs(plan) do
		if not (done and codes == "c") then
			for code in string.gmatch(codes, "%a") do
				if has[code] then
					return step * 30, ", bringt " .. BOOST_NAMES[code];
				end
			end
			step = step + 1;
		end
	end
	return step * 30, "";
end

-- Punkte einer Zauberkarte. Rueckgabe: Punkte, passt (true = steht in der Liste und ist erlaubt), Grund
local function SpellScore(c, hand)
	local key = c.key or "";
	local rarity = tonumber(c.rarity) or 0;
	local isNew = tonumber(c.new) == 1;
	local dash = string.sub(key, 1, 5) == "dash_"; -- Sprintkarten brauchen keinen Platz
	local p = Prio(key);
	if Banned(key) then
		return rarity, false, "steht auf der Verbannen-Liste";
	end
	local max = MaxRank(key);
	if p <= 0 then
		-- Ein Zauber, den der Held schon hat, wird durch die Karte staerker: Das passt immer, mit niedriger Wertung.
		-- Ausnahme: Der Spieler hat ihn selbst auf 0 ("nie") gesetzt oder das Rang-Limit ist erreicht.
		if not isNew and not dash and Custom().prio[key] == nil
			and not (max and (tonumber(c.rank) or 1) > max) then
			return 100000 + 100 + rarity, true, "Aufwertung, nicht in der Liste", "Aufwertung";
		end
		if isNew and not dash then
			return 10000 + rarity, false, "nicht in der Liste";
		end
		return 40000 + rarity, false, "nicht in der Liste, braucht aber keinen Platz";
	end
	if max and not isNew and (tonumber(c.rank) or 1) > max then
		return 30000 + rarity, false, "Rang-Limit " .. max .. " erreicht";
	end
	if isNew and not dash and Opt("slots") then
		local sl, slm = tonumber(hand.sl), tonumber(hand.slm);
		if sl and slm and slm > sl and p < 1000 then
			local missing = MissingCore(p);
			if missing >= slm - sl then
				return 20000 + p * 10 + rarity, false, "Platz bleibt frei für Kernzauber";
			end
		end
	end
	if not isNew then
		-- bekannte Zauber hochleveln ist besser als neue Nebenzauber
		local cost, more = BoostCost(key, c);
		return 100000 + (p + 5) * 10 - cost + rarity, true, "Aufwertung, Prio " .. p .. more, "Aufwertung";
	end
	return 100000 + p * 10 + rarity, true, "neu, Prio " .. p, p >= CORE and "Kernzauber" or "neu";
end

-- Deutsche Namen (das Spiel zeigt Schmuck auf Deutsch): englischer Teil -> deutsche Teile.
-- Die Namen stammen aus den Sprachdateien des Spiels (Generated\Content_deDE.lua).
local GERMAN = {
	["blackhand"]               = { "schwarzfaust" },
	["master dragonslayer"]     = { "meisterdrachentöter", "drachentöter" },
	["onyxia tooth"]            = { "onyxiazahn" },
	["hand of justice"]         = { "hand der gerechtigkeit" },
	["star of mystaria"]        = { "stern von mystaria" },
	["eye of hakkar"]           = { "auge hakkars" },
	["choker of the fire lord"] = { "feuerfürst" },
	["reaper's amulet"]         = { "amulett des schnitters" },
	["charm of the fated hour"] = { "schicksalsstunde" },
	["ashen band of destruction"] = { "aschenband der zerstörung" },
	["elementium signet"]       = { "elementiumsiegel" },
};

local function Matches(name, w)
	if string.find(name, w, 1, true) then
		return true;
	end
	for _, g in ipairs(GERMAN[w] or {}) do
		if string.find(name, g, 1, true) then
			return true;
		end
	end
	return false;
end

-- Fester Schluessel einer Schmuckkarte. Die Karte selbst nennt nur den Namen in der Sprache des Spielers;
-- das Spiel fuehrt aber eine Liste aller Stuecke (AZS_GEN.jewels, AZS_GEN.amulets: key und englischer Name)
-- und die Uebersetzung (AZS_L). Fehlt eines davon, gibt es keinen Schluessel und es zaehlen die Namensteile.
local jewelSource, jewelByName, jewelNames = nil, {}, {};
local function JewelTables()
	local gen = AZS_GEN;
	if type(gen) ~= "table" or (type(gen.jewels) ~= "table" and type(gen.amulets) ~= "table") then
		return false;
	end
	if jewelSource ~= gen then
		jewelSource, jewelByName, jewelNames = gen, {}, {};
		local function Add(list)
			if type(list) ~= "table" then
				return;
			end
			for _, e in ipairs(list) do
				if type(e) == "table" and type(e.key) == "string" and type(e.name) == "string" then
					local names = { Lower(e.name) };
					local loc = type(AZS_L) == "table" and AZS_L[e.name];
					if type(loc) == "string" and Lower(loc) ~= names[1] then
						table.insert(names, Lower(loc));
					end
					jewelNames[e.key] = names;
					for _, n in ipairs(names) do
						jewelByName[n] = e.key;
					end
				end
			end
		end
		Add(gen.jewels);
		Add(gen.amulets);
	end
	return true;
end

local function JewelKey(c)
	if not JewelTables() then
		return nil;
	end
	local name = Lower(c.name or "");
	if name == "" then
		return nil;
	end
	if jewelByName[name] then
		return jewelByName[name];
	end
	-- der Name steht vielleicht mit Zusatz auf der Karte: den laengsten bekannten Namen darin suchen
	local best, bestLen = nil, 0;
	for n, key in pairs(jewelByName) do
		if string.len(n) > bestLen and string.find(name, n, 1, true) then
			best, bestLen = key, string.len(n);
		end
	end
	return best;
end

local function WornAmulet()
	for _, g in ipairs(AZS_GEAR or {}) do
		if g.slot == "amulet" then
			return g;
		end
	end
	return nil;
end

-- ---------------------------------------------------------------------------
-- Schmuck bewerten: wie viel Schaden oder Schutz bringt die Karte?
-- ---------------------------------------------------------------------------
-- Art, Punkte je Einheit, Sonderfall, Stichwoerter, Zusaetze. Das Genauere steht zuerst.
-- Die Stichwoerter folgen dem Wortlaut auf den Karten des Spiels, englisch und deutsch.
--   "abs"   = der Betrag zaehlt ("-10% Abklingzeit" ist gut)
--   "hp"    = eine Zahl ohne % wird in Prozent der maximalen Gesundheit umgerechnet
--   "count" = Stueckzahl ("+1 Ziel"), gilt nicht fuer Prozentwerte
--   "gold"  = Goldbetrag
--   "est"   = Sondereffekt: zaehlt nach Seltenheit, die Zahl im Text sagt wenig
--   "fix"   = Sondereffekt mit festem Wert
-- Zusaetze: mid = bei einem ganzen Satz zaehlt die erste Zahl darin ("Each kill heals 5 health")
--           cap = der Wert hat im Spiel eine Obergrenze (Name in AZS_RUNSTATS und AZS_CAPS)
local STATS = {
	{ "def", 2.0, "abs", { "damage reduction", "damage taken", "less damage", "schadensverringerung", "schadensreduk", "erlittene", "weniger schaden" }, { cap = "red" } },
	{ "def", 40, "count", { "extra li", "return to life", "zusätzliche leben", "zusätzliches leben", "rückkehr ins leben" }, { cap = "lives" } },
	{ "def", 30, "fix", { "killing blow", "tödlicher treffer" } },
	{ "def", 1.5, nil, { "lifesteal", "leech", "lebensraub", "heals you", "heilt dich", "damage dealt" }, { mid = true } },
	{ "def", 0.3, nil, { "thorns", "dornen", "attackers take", "angreifer erleiden" }, { mid = true } },
	{ "def", 3.0, "hp", { "per kill", "pro kill", "kill heals", "kill heilt" }, { mid = true } },
	{ "off", 0, "est", { "explode", "explodier" } },
	{ "off", 0, "est", { "jump", "springen", "splash", "verteilen", "strike again", "erneut" } },
	{ "off", 8, "fix", { "ready again", "wieder bereit" } },
	{ "def", 6, "fix", { "stun", "betäub" } },
	{ "off", 1.0, nil, { "cast twice", "double cast", "doppelt gewirkt", "doppelzauber", "double strike", "doppelschlag", "echo" }, { cap = "echo" } },
	{ "off", 0.5, nil, { "critical damage", "crit damage", "critical strike damage", "kritischer schaden", "kritischen schaden", "krit. schaden" } },
	{ "off", 1.2, nil, { "critical", "crit", "kritisch", "krit." }, { cap = "crit" } },
	{ "off", 0.6, nil, { "damage over time", "schaden über zeit" }, { mid = true } },
	{ "def", 1.0, "hp", { "shield", "absorb", "schild", "schirmt" } },
	{ "def", 8.0, "hp", { "health per second", "per second", "regen", "pro sekunde" } },
	{ "def", 0.8, "hp", { "health", "gesundheit", "leben" } },
	{ "def", 0.5, nil, { "armor", "rüstung", "dodge", "block", "ausweich" } },
	{ "off", 1.3, "abs", { "cooldown", "abklingzeit" }, { cap = "cdr" } },
	{ "util", 0.5, nil, { "movement", "move speed", "bewegung", "lauftempo" } },
	{ "off", 1.0, nil, { "haste", "attack speed", "cast speed", "tempo" } },
	{ "util", 0.2, nil, { "pickup", "aufsammel", "aufheb", "sammel" } },
	{ "off", 0.4, nil, { "area", "wirkungsbereich", "radius", "fläche" } },
	{ "off", 6.0, "count", { "target", "ziel" } },
	{ "off", 0.3, nil, { "duration", "dauer" } },
	{ "util", 0.2, "gold", { "gold" } },
	{ "util", 0.3, nil, { "experience", "erfahrung", " xp" } },
	{ "util", 0.5, nil, { "luck", "glück" } },
	{ "def", 0.3, nil, { "buff", "stärkungseffekt" }, { mid = true } },
	{ "off", 1.0, nil, { "strength", "stärke" } },
	{ "off", 1.0, nil, { "damage", "schaden" } },
};

-- Gewichte fuer Schaden, Schutz, Sonstiges und der Name fuer die Anzeige
local FOCUS = {
	schaden = { 1, 0.35, 0.15, "Schaden" },
	schutz  = { 0.35, 1, 0.15, "Schutz" },
	beides  = { 1, 1, 0.15, "Schaden und Schutz" },
};

local function Focus()
	local f = Opt("focus");
	return FOCUS[f] and f or "beides";
end

local function Round(x)
	return math.floor(x + 0.5);
end

local function Num(s)
	local n = string.match(s or "", "%-?%d+[%.,]?%d*");
	if not n then
		return nil;
	end
	return tonumber((string.gsub(n, ",", ".")));
end

local function StatOf(text, pct)
	for _, s in ipairs(STATS) do
		if not (s[3] == "count" and pct) then
			for _, w in ipairs(s[4]) do
				if string.find(text, w, 1, true) then
					return s;
				end
			end
		end
	end
	return nil;
end

-- Wie viel von diesem Wert zaehlt noch? Das Spiel nennt den Stand (AZS_RUNSTATS) und die Obergrenzen
-- (AZS_GetStatCaps / AZS_CAPS), alles in Prozent. Zusatzleben: hoechstens 2. nil = nicht bekannt, keine Grenze.
local function Room(name)
	local run = AZS_RUNSTATS;
	if type(run) ~= "table" then
		return nil;
	end
	local have = tonumber(run[name]);
	if not have then
		return nil;
	end
	if name == "lives" then
		return math.max(0, 2 - have);
	end
	local caps = AZS_CAPS;
	if type(AZS_GetStatCaps) == "function" then
		local ok, t = pcall(AZS_GetStatCaps);
		if ok and type(t) == "table" then
			caps = t;
		end
	end
	local cap = type(caps) == "table" and tonumber(caps[name]) or nil;
	if not cap and name == "red" then
		cap = tonumber(run.cap);
	end
	if not cap or cap <= 0 then
		return nil;
	end
	return math.max(0, cap - have);
end

local function Points(s, amount, pct, signed, capped)
	local special = s[3];
	if special == "abs" and not signed then
		amount = math.abs(amount);
	elseif special == "hp" and not pct then
		local hpm = tonumber(AZS_RUN and AZS_RUN.hpm) or 0;
		amount = hpm > 0 and amount / hpm * 100 or amount * 0.1;
	elseif special == "gold" and not pct then
		amount = amount * 0.1;
	end
	if capped and amount > 0 and s[5] and s[5].cap then
		local room = Room(s[5].cap);
		if room and amount > room then
			amount = room; -- ueber der Obergrenze bringt der Wert nichts mehr
		end
	end
	return amount * s[2];
end

-- Schaetzung fuer einen Effekt ohne brauchbare Zahl
local function Estimate(c)
	return 6 + 3 * (tonumber(c.rarity) or 0);
end

local function Worth(s, c, amount, pct, capped)
	if s[3] == "est" then
		return Estimate(c);
	elseif s[3] == "fix" then
		return s[2];
	elseif not amount then
		return Estimate(c);
	end
	return Points(s, amount, pct, false, capped);
end

-- Texte, die die Bewertung nicht versteht, werden gesammelt (hoechstens 40, Zahlen als N).
-- /autopick werte zeigt sie: So kommt der echte Wortlaut aus dem Spiel zusammen.
local UNKNOWN_MAX = 40;
local function Note(text)
	text = Trim((string.gsub(text or "", "%d+[%.,]?%d*", "N")));
	if text == "" then
		return;
	end
	local db = DB();
	if type(db.unknown) ~= "table" then
		db.unknown = {};
	end
	for _, t in ipairs(db.unknown) do
		if t == text then
			return;
		end
	end
	if #db.unknown < UNKNOWN_MAX then
		table.insert(db.unknown, text);
	end
end

-- Nur eine Zeitangabe ("every 60 sec", "at most once every 30 sec"): sagt nichts ueber den Wert.
local function OnlyTiming(text)
	return string.find(text, "^every%s+%d+[%.,]?%d*%s*sec%.?$") or string.find(text, "^alle%s+%d+[%.,]?%d*%s*sek%.?$")
		or string.find(text, "at most once", 1, true) or string.find(text, "höchstens alle", 1, true);
end

-- Satz mit Ausloeser: "Each hit grants +2% damage for 5 sec", "Treffer gewähren mit 10% Chance 8 Sek. lang +20% Schaden",
-- "Alle 30 Sek. für 10 Sek. +15% Schaden". Der Wert gilt nur zeitweise.
local function IsProc(text)
	return string.find(text, "grant", 1, true) or string.find(text, "gewähr", 1, true)
		or string.find(text, "erhältst du", 1, true) or string.find(text, "sek%.?%s+lang")
		or string.find(text, "alle%s+%d+[%.,]?%d*%s*sek%.?%s+für%s+%d");
end

local PROC_SHARE = 0.35; -- ein zeitweiser Wert zaehlt zu gut einem Drittel

-- Bewertet einen Satz mit Ausloeser als Ganzes, eingeordnet nach dem, was er gibt (nicht nach dem Ausloeser).
-- Traegt die Punkte in v ein. Rueckgabe: erkannt?
local function ProcValue(text, c, v)
	-- die Sperrzeit am Ende sagt nichts ueber den Wert
	local cut = string.find(text, "at most once", 1, true) or string.find(text, "höchstens alle", 1, true);
	if cut then
		text = string.sub(text, 1, cut - 1);
	end
	-- was gegeben wird, hat ein Vorzeichen ("+20% damage"); Ausloeser und Dauer haben keins ("10% chance", "8 sec")
	local found = {};
	for num, pct, words in string.gmatch(text, "([%+%-]%d+[%.,]?%d*)%s*(%%?)%s*([^,%+%-]*)") do
		local s = StatOf(words, pct == "%");
		if s then
			table.insert(found, { s[1], Worth(s, c, Num(num) or 0, pct == "%", false) });
		end
	end
	if #found > 0 then
		-- "+15% damage or +15% critical strike chance": immer nur eines davon, also der Schnitt
		local alt = string.find(text, " or ", 1, true) or string.find(text, " oder ", 1, true);
		local share = PROC_SHARE / (alt and #found or 1);
		for _, f in ipairs(found) do
			v[f[1]] = v[f[1]] + f[2] * share;
		end
		return true;
	end
	-- keine Zahl mit Vorzeichen: nach dem Gegebenen einordnen und nach Seltenheit schaetzen
	local gift = string.match(text, "grants?%s+(.+)$") or string.match(text, "sek%.?%s+lang%s+(.+)$")
		or string.match(text, "für%s+%d+[%.,]?%d*%s*sek%.?%s+(.+)$") or string.match(text, "gewähr%a*%s+(.+)$")
		or string.match(text, "erhältst du%s+(.+)$") or text;
	local s = StatOf(gift, true);
	if s then
		v[s[1]] = v[s[1]] + Worth(s, c, nil, true, false);
		return true;
	end
	return false;
end

-- Was bringt die Karte? Rueckgabe: { off, def, util } in Punkten, und ob ueberhaupt etwas erkannt wurde.
local function JewelValue(c)
	local v = { off = 0, def = 0, util = 0 };
	local known, fromDetail = false, false;
	-- detail: was sich wirklich aendert, `Name=vorher=nachher=Richtung`, mit "^" verbunden
	for entry in string.gmatch(c.detail or "", "[^%^]+") do
		local name, from, to, way = string.match(entry, "^(.-)=(.-)=(.-)=(.)$");
		local after = Num(to);
		if name and after then
			local pct = string.find(to, "%", 1, true) ~= nil;
			local s = StatOf(Lower(name), pct);
			if s then
				known, fromDetail = true, true;
				local delta = math.abs(after - (Num(from) or 0));
				if way == "=" then
					delta = 0;
				elseif way == "-" then
					delta = -delta;
				end
				v[s[1]] = v[s[1]] + Points(s, delta, pct, true, false);
			else
				Note("Wert: " .. name);
			end
		end
	end
	-- effect: was die Karte gibt, mit Komma getrennt ("+12% damage, +5% critical strike")
	local parts = {};
	for part in string.gmatch(c.effect or "", "[^,]+") do
		table.insert(parts, Trim(part));
	end
	-- Ein Satz mit Ausloeser gehoert zusammen, auch wenn Kommas darin stehen: ab dort alles als ein Stueck.
	local proc;
	for i, part in ipairs(parts) do
		if IsProc(Lower(part)) then
			proc = table.concat(parts, ", ", i);
			for j = #parts, i, -1 do
				table.remove(parts, j);
			end
			break;
		end
	end
	for _, part in ipairs(parts) do
		local text = Lower(part);
		if text ~= "" and not OnlyTiming(text) then
			local s;
			local num, pct, words = string.match(text, "^([%+%-]?%d+[%.,]?%d*)%s*(%%?)%s*(.+)$");
			if not num then
				words, num, pct = string.match(text, "^(.-)%s*([%+%-]%d+[%.,]?%d*)%s*(%%?)$");
			end
			if num then
				s = StatOf(words or "", pct == "%");
				if s then
					known = true;
					if not fromDetail then
						v[s[1]] = v[s[1]] + Worth(s, c, Num(num) or 0, pct == "%", true);
					end
				end
			else
				-- ganzer Satz ohne Zahl am Anfang oder Ende
				s = StatOf(text, true);
				if s then
					known = true;
					-- nicht doppelt zaehlen, wenn detail den Wert schon geliefert hat
					if not fromDetail then
						local amount, apct;
						if s[5] and s[5].mid then
							local n, p = string.match(text, "(%d+[%.,]?%d*)%s*(%%?)");
							if n then
								amount, apct = Num(n), p == "%";
							end
						end
						v[s[1]] = v[s[1]] + Worth(s, c, amount, apct, true);
					end
				end
			end
			if not s then
				Note(part);
			end
		end
	end
	if proc then
		local add = { off = 0, def = 0, util = 0 };
		if ProcValue(Lower(proc), c, add) then
			known = true;
			if not fromDetail then
				v.off, v.def, v.util = v.off + add.off, v.def + add.def, v.util + add.util;
			end
		else
			Note(proc);
		end
	end
	if c.mode == "gold" and not known then
		known = true;
		v.util = v.util + 1;
	end
	return v, known;
end

-- Gilt ein Platz der Wunschliste gerade? Ohne Angaben des Spiels gilt er immer.
local function WishNow(words)
	local run = AZS_RUNSTATS;
	if type(run) == "table" and tonumber(run.crit) then
		for stat, v in pairs(words.below or {}) do
			if (tonumber(run[stat]) or 0) >= v then
				return false;
			end
		end
		for stat, v in pairs(words.from or {}) do
			if (tonumber(run[stat]) or 0) < v then
				return false;
			end
		end
	end
	if words.cap and words.keys then
		for _, g in ipairs(AZS_GEAR or {}) do
			-- die erste Prozentzahl im Text des getragenen Stuecks
			local now = Num(string.match(tostring(g.text or ""), "(%d+[%.,]?%d*)%s*%%"));
			if now and now >= words.cap then
				local key = JewelKey(g);
				for _, k in ipairs(words.keys) do
					if k == key then
						return false;
					end
				end
			end
		end
	end
	return true;
end

-- Punkte einer Schmuckkarte. Rueckgabe: Punkte, passend, Grund, kurzer Grund fuer die Markierung
local function JewelScore(c)
	local name = Lower((c.name or "") .. " " .. (c.effect or ""));
	local key = JewelKey(c);
	local v, known = JewelValue(c);
	local focus = Focus();
	local w = FOCUS[focus];
	local value = v.off * w[1] + v.def * w[2] + v.util * w[3];
	local useful = (focus ~= "schutz" and v.off > 0) or (focus ~= "schaden" and v.def > 0);
	local score = value + (tonumber(c.rarity) or 0) * 2;
	local fits = useful or not known;
	local why = known and string.format("Wert %d: Schaden %d, Schutz %d", Round(value), Round(v.off), Round(v.def))
		or "seltenste Karte, Werte nicht erkannt";
	local short = known and ("Wert " .. Round(value)) or nil;
	local own, listed = false, false;
	for j, wish in ipairs(Custom().jewels) do
		-- der Wunsch passt auf den Text der Karte, auf den Schluessel oder auf den Namen in der anderen Sprache
		local hit = string.find(name, wish, 1, true) ~= nil or (key ~= nil and wish == key);
		if not hit and key then
			for _, n in ipairs(jewelNames[key] or {}) do
				if string.find(n, wish, 1, true) then
					hit = true;
					break;
				end
			end
		end
		if hit then
			score = score + 100000 - j * 100;
			own, fits, why, short = true, true, "eigener Wunsch " .. j, "dein Wunsch";
			break;
		end
	end
	if not own then
		local rank = 0;
		for _, words in ipairs(Profile().jewels) do
			local hit, now = false, WishNow(words);
			rank = rank + (now and 1 or 0);
			if now and key and words.keys then
				for _, k in ipairs(words.keys) do
					if k == key then
						hit = true;
						break;
					end
				end
			end
			if now and not hit then
				for _, word in ipairs(words) do
					if Matches(name, word) then
						hit = true;
						break;
					end
				end
			end
			if hit then
				-- Die Wunschliste ist eine Rangfolge: Platz 1 zaehlt 52 Punkte, jeder Platz danach 8 weniger, mindestens 12.
				score = score + math.max(12, 60 - 8 * rank);
				listed, fits, short = true, true, "Wunschliste";
				why = known and (why .. ", Wunschliste Platz " .. rank) or ("Wunschliste Platz " .. rank);
				break;
			end
		end
	end
	-- ein getragenes Amulett nur fuer ein gewuenschtes hergeben
	if c.mode == "amulet" and not own and not listed and WornAmulet() then
		score = score - 1000000;
		fits, short = false, nil;
		why = "würde dein Amulett ersetzen";
	end
	return score, fits, why, short;
end

-- Was tun mit dieser Hand? Rueckgabe: "pick"/"banish"/"reroll"/"goldroll"/"skip", Kartennummer, Grund,
-- kurzer Grund fuer die Markierung (nur bei einer passenden Karte)
local function Decide(hand, failed, chain)
	local cards = hand.cards or {};
	if #cards == 0 then
		return nil;
	end
	failed = failed or {};
	chain = chain or { paid = 0 };
	local spell = hand.kind == "spell";
	if spell and Opt("banish") and not failed.banish and (tonumber(hand.bn) or 0) > 0 then
		for i, c in ipairs(cards) do
			if Banned(c.key or "") then
				return "banish", i, "Verbannen-Liste";
			end
		end
	end
	local best, bestScore, bestFits, bestWhy, bestShort = nil, nil, false, nil, nil;
	for i, c in ipairs(cards) do
		local s, fits, why, short;
		if spell then
			s, fits, why, short = SpellScore(c, hand);
		else
			s, fits, why, short = JewelScore(c);
		end
		if not bestScore or s > bestScore then
			best, bestScore, bestFits, bestWhy, bestShort = i, s, fits, why, short;
		end
	end
	if not bestFits then
		local free = tonumber(hand.rr) or 0;
		if not failed.reroll then
			if free > 0 then
				if Opt("reroll") then
					return "reroll", nil, "nichts Passendes dabei";
				end
			elseif Opt("goldroll") then
				-- kein kostenloser Wurf mehr: fuer Gold, wenn es reicht und die Grenzen es erlauben
				local cost = tonumber(hand.rc) or 0;
				local gold = tonumber(AZS_RUN and AZS_RUN.gold) or 0;
				if cost > 0 and gold >= cost and gold - cost >= (tonumber(Opt("goldkeep")) or 0)
					and (chain.paid or 0) < (tonumber(Opt("goldmax")) or 1) then
					return "goldroll", nil, "nichts Passendes dabei";
				end
			end
		end
		if Opt("skip") and not failed.skip then
			return "skip", nil, "nichts Passendes dabei";
		end
	end
	return "pick", best, bestWhy, bestFits and bestShort or nil;
end

-- ---------------------------------------------------------------------------
-- Ablauf
-- Das Spiel nimmt eine Kartenwahl nur von einer echten Eingabe an (Taste, Klick, Gamepad, Touch).
-- AutoPick sendet deshalb nichts ans Spiel. Es entscheidet, markiert die Empfehlung und stellt die
-- Auswahl des Spiels auf die Karte. Der Spieler bestaetigt selbst mit einer Taste.
-- ---------------------------------------------------------------------------
local function CardName(c)
	if not c then
		return "?";
	end
	return c.name or (c.spell and AZS_SpellName and AZS_SpellName(tonumber(c.spell) or 0)) or c.key or "?";
end

-- hands/picks: empfohlene Karten. adv...: weitere Empfehlungen.
-- banished/rerolls/goldspent: was der Spieler davon erkennbar befolgt hat.
local stats;
local lastLvl = 0;

local function ResetStats()
	stats = { picks = {}, order = {}, hands = 0, advBanish = 0, advReroll = 0, advSkip = 0,
		banished = 0, rerolls = 0, goldspent = 0 };
end
ResetStats();

local function CountPick(name)
	if not stats.picks[name] then
		stats.picks[name] = 0;
		table.insert(stats.order, name);
	end
	stats.picks[name] = stats.picks[name] + 1;
	stats.hands = stats.hands + 1;
end

-- Markierung -------------------------------------------------------------------
local WHITE = "Interface\\Buttons\\WHITE8X8";
local MARK_R, MARK_G, MARK_B = 0.30, 1.00, 0.45;
local mark, hint, buttonMark; -- Rahmen auf der Karte, Hinweis ueber den Karten, Rahmen um Wuerfeln/Ueberspringen

-- Rand um einen Rahmen, ohne Farbangabe gruen
local function Outline(fr, thick, r, g, b)
	local function Edge()
		local t = fr:CreateTexture(nil, "OVERLAY");
		t:SetTexture(WHITE);
		t:SetVertexColor(r or MARK_R, g or MARK_G, b or MARK_B, 0.95);
		return t;
	end
	local top, bottom, left, right = Edge(), Edge(), Edge(), Edge();
	top:SetHeight(thick);
	top:SetPoint("TOPLEFT", fr, "TOPLEFT", 0, 0);
	top:SetPoint("TOPRIGHT", fr, "TOPRIGHT", 0, 0);
	bottom:SetHeight(thick);
	bottom:SetPoint("BOTTOMLEFT", fr, "BOTTOMLEFT", 0, 0);
	bottom:SetPoint("BOTTOMRIGHT", fr, "BOTTOMRIGHT", 0, 0);
	left:SetWidth(thick);
	left:SetPoint("TOPLEFT", fr, "TOPLEFT", 0, 0);
	left:SetPoint("BOTTOMLEFT", fr, "BOTTOMLEFT", 0, 0);
	right:SetWidth(thick);
	right:SetPoint("TOPRIGHT", fr, "TOPRIGHT", 0, 0);
	right:SetPoint("BOTTOMRIGHT", fr, "BOTTOMRIGHT", 0, 0);
end

-- Masse im Kartenfeld des Spiels (Cards.lua): Die Unterzeile endet etwa 92 unter dem oberen Rand,
-- die Karten beginnen bei 118. Dazwischen muessen Schild und Hinweis Platz finden.
local TAG_H, HINT_H, HINT_Y = 20, 22, -94;

-- Die Markierungen nehmen keine Maus: Klicks gehen weiter an die Karte darunter.
local function CardMark()
	if not mark then
		local m = CreateFrame("Frame", "AZSAutoPickMark", UIParent);
		m:EnableMouse(false);
		Outline(m, 4);
		local glow = m:CreateTexture(nil, "ARTWORK");
		glow:SetTexture(WHITE);
		glow:SetVertexColor(MARK_R, MARK_G, MARK_B, 0.07);
		glow:SetAllPoints(m);
		-- Schild mit dem Text direkt ueber der Karte
		m.tag = m:CreateTexture(nil, "ARTWORK");
		m.tag:SetTexture(WHITE);
		m.tag:SetVertexColor(0.03, 0.09, 0.05, 0.92);
		m.tag:SetHeight(TAG_H);
		m.tag:SetPoint("BOTTOMLEFT", m, "TOPLEFT", 0, 0);
		m.tag:SetPoint("BOTTOMRIGHT", m, "TOPRIGHT", 0, 0);
		m.text = m:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall");
		m.text:SetTextColor(MARK_R, MARK_G, MARK_B);
		m.text:SetPoint("CENTER", m.tag, "CENTER", 0, 0);
		m:Hide();
		mark = m;
	end
	return mark;
end

local function Hint()
	if not hint then
		local h = CreateFrame("Frame", "AZSAutoPickHint", UIParent);
		h:EnableMouse(false);
		h:SetWidth(460);
		h:SetHeight(HINT_H);
		local bg = h:CreateTexture(nil, "ARTWORK");
		bg:SetTexture(WHITE);
		bg:SetVertexColor(0.03, 0.09, 0.05, 0.92);
		bg:SetAllPoints(h);
		Outline(h, 2);
		h.text = h:CreateFontString(nil, "OVERLAY", "GameFontNormal");
		h.text:SetTextColor(MARK_R, MARK_G, MARK_B);
		h.text:SetPoint("CENTER", h, "CENTER", 0, 0);
		h:Hide();
		hint = h;
	end
	return hint;
end

local function ButtonMark()
	if not buttonMark then
		local o = CreateFrame("Frame", "AZSAutoPickButtonMark", UIParent);
		o:EnableMouse(false);
		Outline(o, 3);
		o:Hide();
		buttonMark = o;
	end
	return buttonMark;
end

local warn; -- roter Hinweis ueber der Kartenauswahl, siehe UpdateWarn

local function HideMarks()
	if mark then mark:Hide(); end
	if hint then hint:Hide(); end
	if buttonMark then buttonMark:Hide(); end
	if warn then warn:Hide(); end
end

-- Mitspieler tot ----------------------------------------------------------------
-- Am 12.12.2026 nahm das Spiel zweimal keine Wahl an (auch kein Wuerfeln, kein Ueberspringen), waehrend der Host tot
-- war. Solange die Karten offen sind, kann der Held nicht laufen. Esc legt einen Stufenaufstieg fuer spaeter
-- zurueck. AutoPick zeigt das nur an: Druecken muss der Spieler, gesendet wird nichts. Nur lesen.
local function FriendDown()
	local r = AZS_REVIVE; -- Revive.lua des Spiels: down = 1, wenn der eigene Held liegt; friends = die liegenden Mitspieler
	if type(r) == "table" then
		if tonumber(r.down) == 1 then
			return false; -- der eigene Held liegt: Esc hilft ihm nicht weiter
		end
		if type(r.friends) == "table" and r.friends[1] then
			return true;
		end
	end
	if type(UnitExists) == "function" and type(UnitIsDeadOrGhost) == "function" then
		for i = 1, 4 do
			local u = "party" .. i;
			if UnitExists(u) and UnitIsDeadOrGhost(u) then
				return true;
			end
		end
	end
	return false;
end

-- Gibt es zu dieser Hand den Rat "Esc, spaeter T"? Schmuck aus Truhen laesst sich im Spiel nicht zuruecklegen.
local function EscHelps(h)
	if not (h and h.kind == "spell") then
		return false;
	end
	local ok, down = pcall(FriendDown);
	return ok and down or false;
end

-- Taste, die im Spiel die gesammelten Stufenaufstiege oeffnet (Standard: T)
local function LevelsKey()
	local ok, key = pcall(function() return GetBindingKey("AZS_OPENLEVELS"); end);
	return ok and type(key) == "string" and key ~= "" and key or "T";
end

-- Zeigt den Hinweis oder nimmt ihn weg. Er steht ueber der Kartenauswahl und verdeckt keine Karte.
local function UpdateWarn(h)
	local cards = _G["AZSCardsFrame"];
	if not (cards and EscHelps(h)) then
		if warn then warn:Hide(); end
		return;
	end
	if not warn then
		local w = CreateFrame("Frame", "AZSAutoPickWarn", UIParent);
		w:EnableMouse(false);
		w:SetWidth(520);
		w:SetHeight(34);
		local bg = w:CreateTexture(nil, "ARTWORK");
		bg:SetTexture(WHITE);
		bg:SetVertexColor(0.16, 0.02, 0.02, 0.95);
		bg:SetAllPoints(w);
		Outline(w, 3, 1.00, 0.35, 0.25);
		w.text = w:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge");
		w.text:SetTextColor(1.00, 0.85, 0.30);
		w.text:SetPoint("CENTER", w, "CENTER", 0, 0);
		w:Hide();
		warn = w;
	end
	if not warn:IsShown() then
		warn:SetParent(cards);
		warn:ClearAllPoints();
		warn:SetPoint("BOTTOM", cards, "TOP", 0, 6);
		warn:SetFrameLevel(cards:GetFrameLevel() + 10);
		warn.text:SetText("Mitspieler tot: Esc drücken, später " .. LevelsKey());
		warn:Show();
	end
end

-- Schreibt den Text auf das Schild. Passt er mit dem kurzen Grund nicht ueber die Karte, kommt der Text ohne Grund.
-- Rueckgabe: der Text, der jetzt dort steht.
local function SetMarkText(m, card, text, plain)
	m.text:SetText(text);
	if plain and plain ~= text then
		local w = m.text.GetStringWidth and m.text:GetStringWidth();
		local room = card and card.GetWidth and card:GetWidth();
		if type(w) == "number" and type(room) == "number" and room > 0 and w > room then
			m.text:SetText(plain);
			return plain;
		end
	end
	return text;
end

-- Rahmen auf Karte i. Er haengt an der Karte und bewegt sich mit ihr.
local function ShowCardMark(i, text, plain)
	local card = _G["AZSCard" .. i];
	if not card then
		return false;
	end
	local m = CardMark();
	m:SetParent(card);
	m:ClearAllPoints();
	m:SetPoint("TOPLEFT", card, "TOPLEFT", -3, 3);
	m:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 3, -3);
	m:SetFrameLevel(card:GetFrameLevel() + 5);
	local shown = SetMarkText(m, card, text, plain);
	m:Show();
	return true, shown;
end

-- Hinweis ueber den Karten, dazu ein Rahmen um den passenden Knopf des Spiels (Wuerfeln, Ueberspringen)
local function ShowHint(text, buttonName)
	local h = Hint();
	local cards = _G["AZSCardsFrame"];
	h:ClearAllPoints();
	if cards then
		h:SetParent(cards);
		h:SetPoint("TOP", cards, "TOP", 0, HINT_Y);
		h:SetFrameLevel(cards:GetFrameLevel() + 10);
	else
		h:SetParent(UIParent);
		h:SetPoint("CENTER", UIParent, "CENTER", 0, 200);
	end
	h.text:SetText(text);
	h:Show();
	local b = buttonName and _G[buttonName];
	if b then
		local o = ButtonMark();
		o:SetParent(b);
		o:ClearAllPoints();
		o:SetPoint("TOPLEFT", b, "TOPLEFT", -3, 3);
		o:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 3, -3);
		o:SetFrameLevel(b:GetFrameLevel() + 5);
		o:Show();
	end
	return true;
end

-- Welche Karte umrahmt das Spiel gerade? Enter und B wirken im Spiel auf diese Karte.
-- Das Spiel sagt es nicht. AutoPick sieht aber zu, wenn die Maus auf eine Karte kommt (oder auf den
-- Verbannen-Knopf darunter), und merkt sich die Nummer. Das liest nur mit und aendert nichts am Spiel.
-- Die Pfeiltasten liest AutoPick am Tastenskript der Kartenauswahl mit (siehe WatchKeys).
-- Das Gamepad bewegt den Rahmen auch: Das bekommt AutoPick nicht mit.
local gameFocus = 1; -- das Spiel faengt bei Karte 1 an und behaelt den Rahmen von Auswahl zu Auswahl
local watched = setmetatable({}, { __mode = "k" });
local function WatchCards()
	for i = 1, 4 do
		local function Seen()
			gameFocus = i;
		end
		for _, name in ipairs({ "AZSCard" .. i, "AZSCard" .. i .. "Banish" }) do
			local fr = _G[name];
			if type(fr) == "table" and not watched[fr] then
				watched[fr] = true;
				if fr.HookScript then
					fr:HookScript("OnEnter", Seen);
				elseif fr.GetScript and fr.SetScript then
					local old = fr:GetScript("OnEnter");
					fr:SetScript("OnEnter", function(...)
						if old then
							old(...);
						end
						Seen();
					end);
				end
			end
		end
	end
end

-- Stellt die Auswahl des Spiels auf Karte i, so wie die Maus ueber der Karte. Das sendet nichts.
-- Enter (Karte nehmen) und B (verbannen) wirken im Spiel auf die ausgewaehlte Karte.
local function FocusCard(i)
	local card = _G["AZSCard" .. i];
	local script = card and card.GetScript and card:GetScript("OnEnter");
	if script then
		script(card);
		gameFocus = i;
	end
end

-- Empfehlung ------------------------------------------------------------------
-- So lange wird die Auswahl nach dem Anzeigen auf die Karte gestellt. Danach nicht mehr,
-- damit AutoPick nicht gegen die Maus des Spielers arbeitet.
local FOCUS_TIME, FOCUS_STEP = 1.5, 0.1;
-- Folgt eine Auswahl direkt auf eine andere (neu gewuerfelt, verbannt), laufen die alten Karten noch
-- kurz hinaus. So lange wartet die Markierung mindestens, auch bei Wartezeit 0.
local MIN_FOLLOW = 0.35;
local MARK_CHARS = 44; -- so viele Zeichen passen sicher auf das Schild ueber der Karte
local hand, rec, prev, showAt, again = nil, nil, nil, 0, false;
local said = nil; -- Chat-Zeile, die fuer diese Hand schon gemeldet ist
local chain = { paid = 0 }; -- bezahlte Wuerfe in dieser Kartenauswahl (laeuft ueber neu gewuerfelte Haende weiter)
local toldEnter = false; -- der Hinweis zu Enter kommt einmal je Sitzung
local lastError = nil; -- derselbe Fehler wird nur einmal gemeldet

-- Zweite Taste zum Bestaetigen (Y) -----------------------------------------------
-- Y tut, was gerade empfohlen ist: die Karte nehmen (wie ihre Zahl) oder neu wuerfeln (wie R).
-- Grundsatz: Eine Karte wird nur genommen, wenn ein Mensch in diesem Moment eine Taste drueckt. KeyPressed
-- laeuft nur im Tastenereignis des Spiels, nie aus OnUpdate, nie nach Zeit. Es ruft das Tastenskript der
-- Kartenauswahl so auf, als waere die Zahl der Karte (oder R) gedrueckt: Damit gelten alle Pruefungen des Spiels
-- (Einblendung, offenes Menue, Rueckfrage beim Amulett).
-- OnUpdate liest nur mit: Ist die Taste losgelassen? Kam die Auswahl an?
-- So kommen die Tasten im Spiel an (Cards.lua): Die Kartenauswahl AZSCardsFrame hat ein Skript OnKeyDown.
-- Es merkt sich den Druck und fuehrt ihn 0,1 s spaeter aus, wenn keine Wiederholung folgt (eine gehaltene
-- Taste wiederholt sich, ein Loslassen meldet das Spiel nicht). Eine Auswahl-Taste, die in den ersten
-- 0,55 s einer Hand gedrueckt wird, verwirft das Spiel.
-- Y ist bei offenen Karten frei (X, B und R sind es nicht); sonst oeffnet es die Tasche. Umschalt, Strg und Alt gehen
-- nicht: belegt oder vom Spiel nicht als Taste gemeldet. Z steht dabei, falls das Spiel die Taste nach ihrer Lage auf
-- der amerikanischen Tastatur benennt: Dort sind Y und Z vertauscht.
local KEYNAMES = { Y = true, Z = true };
-- So lange nach dem Erscheinen einer Hand zaehlt die Taste nicht: Die alten Karten laufen bis 0,26 s hinaus,
-- danach verwirft das Spiel Auswahl-Tasten noch 0,55 s lang.
local KEY_GUARD = 0.9;
local KEY_CHECK = 1.1; -- so lange nach dem Druck muss die Hand gewechselt haben, sonst nahm das Spiel ihn nicht an
-- Eine gehaltene Taste meldet sich immer wieder: zum ersten Mal spaetestens nach 1 s, danach mindestens alle 0,5 s.
local KEY_REPEAT = 1.1;
local KEY_NEXT = 0.55;
local keyFrom = 0;
local heard, again = nil, false; -- letztes Tastenereignis; war es womoeglich schon eine Wiederholung?
local armed = false; -- die Taste war losgelassen, seit die Markierung steht
local tried = nil;    -- { hand, at }: dieser Druck ging ans Spiel; bis das geklaert ist, zaehlt kein weiterer
local keyFailed = false; -- das Spiel nimmt die Taste nicht: fuer diese Auswahl nur Enter und Zahl (OnCards setzt zurueck)
-- Ein einzelner Druck kann verloren gehen: Das Spiel fuehrt eine Taste erst 0,1 s spaeter aus und merkt sich nur die
-- letzte. Meldet sich bis dahin eine andere Taste (Laufen), faellt die Wahl weg. Darum zaehlt erst der dritte Fehlversuch.
-- Jeder Versuch braucht einen neuen Druck des Spielers, AutoPick wiederholt nichts selbst.
local KEY_MISSES = 3;
local misses = 0;
local toldKey = false;   -- der Hinweis zur zweiten Taste kommt einmal je Sitzung
local gameKeyDown = nil; -- das Tastenskript der Kartenauswahl, so wie das Spiel es gesetzt hat

-- Umschalt, Strg und Alt (bis Version 8) gibt es nicht mehr: alles ausser "enter" heisst Y.
local function Confirm()
	return Opt("confirm") == "enter" and "enter" or "y";
end

local function ConfirmName()
	return Confirm() == "y" and "Y" or "nur Enter und Zahl";
end

-- Einstellung von Hand geaendert: Dann darf die Taste es noch einmal versuchen.
local function SetConfirm(v)
	DB().confirm = v;
	keyFailed, misses = false, 0;
end

local function ConfirmLine()
	local c = Confirm();
	if c == "enter" then
		return "nur Enter und die Zahl";
	end
	return "Y. Enter, die Zahl und R gehen immer."
		.. (keyFailed and " (Das Spiel hat die Taste bei dieser Auswahl nicht angenommen.)" or "");
end

-- Ohne Tastenskript des Spiels gibt es nichts mitzulesen, dann gibt es diese Taste nicht.
local function KeyOn()
	return not keyFailed and Confirm() == "y" and gameKeyDown ~= nil;
end

-- Ist die Taste noch gehalten? Ein Loslassen meldet das Spiel nicht, darum gilt: keine Wiederholung mehr gekommen.
local function Held(now)
	return heard ~= nil and now - heard < (again and KEY_NEXT or KEY_REPEAT);
end

-- Wort auf dem Schild: "Y" oder "Enter"
local function ConfirmWord()
	return KeyOn() and "Y" or "Enter";
end

local function IsRoll(r)
	return r.what == "reroll" or r.what == "goldroll";
end

-- Texte fuer das Wuerfeln: "Y oder R"
local function RollKey()
	return KeyOn() and "Y oder R" or "R";
end

local function Shown(name)
	local fr = _G[name];
	return type(fr) == "table" and fr.IsShown and fr:IsShown() and true or false;
end

-- Wuerde ein Druck auf diese Taste jetzt zaehlen? Genau dann steht die Taste auch auf dem Schild.
local function KeyCounts(now)
	local r = rec;
	if not (r and r.marked and hand and AZS_CARDS == hand and Opt("on") and KeyOn()) then
		return false;
	end
	if r.what == "pick" then
		if not (r.i and mark and mark:IsShown()) then
			return false;
		end
	elseif not IsRoll(r) then
		return false; -- ueberspringen und verbannen: X und B wie bisher
	end
	if tried or now < keyFrom then
		return false;
	end
	if not Shown("AZSCardsFrame") or Shown("AZSReplaceConfirm") then
		return false; -- die Rueckfrage beim Amulett beantwortet nur Enter oder Esc
	end
	if type(AZS) == "table" and type(AZS.MenuOpen) == "function" then
		local ok, open = pcall(AZS.MenuOpen);
		if not ok or open then
			return false;
		end
	end
	return true;
end

-- Ein echter Tastendruck auf Y. Wird nur aus dem Tastenereignis des Spiels aufgerufen.
local function KeyPressed()
	local now = GetTime();
	local was = armed;
	armed = false; -- erst wieder nach dem Loslassen: Halten und Tastenwiederholung zaehlen nicht
	again = Held(now);
	heard = now;
	if not was or again or not KeyCounts(now) then
		return;
	end
	tried = { hand = hand, at = now };
	-- der Weg der Zahl oder von R, mit allen Pruefungen des Spiels. Die Zahl statt Enter: Ueber Multibox wandert die
	-- Maus mit und verschiebt den Rahmen des Spiels. Die Zahl nimmt trotzdem genau die empfohlene Karte.
	gameKeyDown(_G["AZSCardsFrame"], IsRoll(rec) and "R" or tostring(rec.i));
end

local function OnGameKey(_, key)
	if KEYNAMES[key] then
		KeyPressed();
	elseif (key == "LEFT" or key == "RIGHT") and hand and AZS_CARDS == hand and not Shown("AZSReplaceConfirm") then
		-- Pfeiltasten verschieben den Rahmen des Spiels: mitlesen, damit das Schild stimmt
		local n = gameFocus + (key == "LEFT" and -1 or 1);
		if n >= 1 and n <= #hand.cards then
			gameFocus = n;
		end
	end
end

-- Haengt sich hinter das Tastenskript der Kartenauswahl. Das Skript des Spiels laeuft unveraendert zuerst.
local keyWatched = setmetatable({}, { __mode = "k" });
local function WatchKeys()
	local cards = _G["AZSCardsFrame"];
	if type(cards) ~= "table" or keyWatched[cards] then
		return;
	end
	keyWatched[cards] = true;
	local old = cards.GetScript and cards:GetScript("OnKeyDown");
	gameKeyDown = type(old) == "function" and old or nil;
	if not gameKeyDown then
		return; -- ohne Tastenskript des Spiels gibt es hier nichts mitzulesen
	end
	if cards.HookScript then
		cards:HookScript("OnKeyDown", OnGameKey);
	elseif cards.SetScript then
		cards:SetScript("OnKeyDown", function(...)
			old(...);
			OnGameKey(...);
		end);
	end
end

local function KeyFail(text)
	if not keyFailed then
		keyFailed = true; -- das Schild zeigt ab jetzt wieder "oder Enter"; kein weiterer Versuch bei dieser Auswahl
		Say(text);
		if rec and rec.marked and IsRoll(rec) then
			rec.mark = string.gsub(rec.mark, "Y oder R", "R");
			pcall(ShowHint, rec.mark, rec.button);
		end
	end
end

-- Ein Druck auf Y ist nicht angekommen.
local function KeyMissed()
	misses = misses + 1;
	if misses < KEY_MISSES then
		Say("Y kam nicht an. Bitte die Lauftasten loslassen und noch einmal Y drücken.");
	elseif EscHelps(hand) then
		KeyFail("Das Spiel nimmt gerade keine Wahl an. Vermutlich, weil ein Mitspieler tot ist: Esc drücken, später " .. LevelsKey() .. ".");
	else
		KeyFail("Das Spiel hat Y dreimal nicht angenommen. Bitte Enter, die Zahl oder R drücken. Geht das auch nicht: Esc legt einen Stufenaufstieg zurück.");
	end
end

-- Laeuft in OnUpdate und liest nur mit. Nimmt nie eine Karte.
local function KeyWatch(now)
	local usable = rec and rec.marked and (rec.what == "pick" or IsRoll(rec));
	if not usable then
		armed = false;
	elseif not Held(now) then
		armed = true;
	end
	if tried then
		if AZS_CARDS ~= tried.hand or not Shown("AZSCardsFrame") then
			tried = nil; -- die Hand hat gewechselt: angenommen
		elseif Shown("AZSReplaceConfirm") then
			tried.asked = true; -- das Spiel fragt nach (Amulett ersetzen): angekommen
		elseif now - tried.at >= KEY_CHECK then
			local asked = tried.asked;
			tried = nil;
			if not asked then
				KeyMissed();
			end
		end
	end
end

-- neue Hand (ganz = true) oder neu bewertet: Die Taste muss erst wieder losgelassen gewesen sein.
local function KeyReset(ganz)
	armed = false;
	if ganz then
		tried = nil;
	end
end


-- Text auf dem Schild der Karte. "oder Enter" (oder Y) und "mit B" stehen nur da, solange der Rahmen des Spiels
-- auf der empfohlenen Karte liegt. Rueckgabe: Text mit kurzem Grund, Text ohne Grund.
local function MarkText(r)
	local here = Opt("enter") and gameFocus == r.i;
	if r.what == "pick" then
		local key = "Taste " .. r.i .. ((here or KeyOn()) and (" oder " .. ConfirmWord()) or "");
		local plain = "AutoPick: " .. key;
		local full = plain;
		if r.short then
			if Chars(plain .. " · " .. r.short) <= MARK_CHARS then
				full = plain .. " · " .. r.short;
			elseif Chars(key .. " · " .. r.short) <= MARK_CHARS then
				full = key .. " · " .. r.short; -- ohne "AutoPick:", damit der Grund noch Platz hat
			end
		end
		return full, plain;
	elseif r.what == "banish" then
		local text = here and "AutoPick: verbannen mit B" or "AutoPick: verbannen (Maus drauf, B)";
		return text, text;
	end
	return r.mark, r.mark;
end

local function Present(r)
	HideMarks();
	pcall(WatchCards);
	pcall(WatchKeys);
	if r.i and Opt("enter") then
		pcall(FocusCard, r.i);
	end
	local ok, shown, text;
	if r.i then
		local full, plain = MarkText(r);
		r.mark = full;
		ok, shown, text = pcall(ShowCardMark, r.i, full, plain);
		if ok and shown and text then
			r.mark = text;
		end
	else
		ok, shown = pcall(ShowHint, r.mark, r.button);
	end
	r.marked = (ok and shown) and true or false;
end

-- Die Maus des Spielers kann den Rahmen des Spiels verschieben: Dann stimmt "oder Enter" nicht mehr.
local function RefreshMark(r)
	if r.i and r.marked and mark and mark:IsShown() then
		local full, plain = MarkText(r);
		if full ~= r.mark and plain ~= r.mark then
			r.mark = SetMarkText(mark, _G["AZSCard" .. r.i], full, plain);
		end
	end
end

local function Advise(h, now, again)
	local gold = tonumber(AZS_RUN and AZS_RUN.gold) or 0;
	local rr, bn = tonumber(h.rr) or 0, tonumber(h.bn) or 0;
	-- Hat der Spieler die letzte Empfehlung befolgt? Dann ist diese Hand ihr Ergebnis und die Zaehlung laeuft weiter.
	local continued = again;
	if prev and not again then
		if prev.what == "goldroll" and gold < prev.gold then
			chain.paid = chain.paid + 1;
			stats.rerolls = stats.rerolls + 1;
			stats.goldspent = stats.goldspent + (prev.gold - gold);
			continued = true;
		elseif prev.what == "reroll" and rr < prev.rr then
			stats.rerolls = stats.rerolls + 1;
			continued = true;
		elseif prev.what == "banish" and bn < prev.bn then
			stats.banished = stats.banished + 1;
			continued = true;
		end
	end
	prev = nil;
	if not continued then
		chain = { paid = 0 }; -- neue Kartenauswahl
	end

	pcall(WatchKeys); -- vor den Texten: Sie nennen Y beim Wuerfeln nur, wenn es geht
	local what, i, why, short = Decide(h, nil, chain);
	if not what then
		return nil;
	end
	local c = i and h.cards[i];
	local label = CardName(c);
	local enter = Opt("enter");
	local r = { what = what, i = i, label = label, short = short, gold = gold, rr = rr, bn = bn, nextShow = now, stop = now + FOCUS_TIME };
	why = why or "";
	if what == "pick" then
		r.text = "Karte " .. i .. " (" .. label .. ") – " .. (enter and ((KeyOn() and "Y, " or "") .. "Enter oder " .. i .. " drücken") or ((KeyOn() and "Y oder " or "") .. "Taste " .. i .. " drücken"));
		if not again then CountPick(label); end
	elseif what == "banish" then
		r.text = "Karte " .. i .. " (" .. label .. ") verbannen – " .. (enter and "B drücken" or "Maus auf die Karte, dann B drücken");
		if not again then stats.advBanish = stats.advBanish + 1; end
	elseif what == "reroll" then
		r.button = "AZSCardsReroll";
		r.mark = "AutoPick: neu würfeln mit " .. RollKey();
		r.text = "neu würfeln – " .. RollKey() .. " drücken";
		why = why .. ", noch " .. rr .. " frei";
		if not again then stats.advReroll = stats.advReroll + 1; end
	elseif what == "goldroll" then
		r.cost = tonumber(h.rc) or 0;
		r.button = "AZSCardsReroll";
		r.mark = "AutoPick: für " .. r.cost .. " Gold neu würfeln mit " .. RollKey();
		r.text = "für " .. r.cost .. " Gold neu würfeln – " .. RollKey() .. " drücken";
		if not again then stats.advReroll = stats.advReroll + 1; end
	else
		r.button = "AZSCardsSkip";
		r.mark = "AutoPick: überspringen mit X";
		r.text = "überspringen – X drücken";
		why = why .. ", +" .. (tonumber(h.sk) or 0) .. " Gold";
		if not again then stats.advSkip = stats.advSkip + 1; end
	end
	if why ~= "" then
		r.text = r.text .. " (" .. why .. ")";
	end
	-- Warten noch gespeicherte Stufenaufstiege? Das hilft bei der Frage, ob sich ein bezahlter Wurf lohnt. Nur lesen.
	if h.kind == "spell" and type(AZS_GetStoredLevels) == "function" then
		local ok, n = pcall(AZS_GetStoredLevels);
		n = ok and tonumber(n) or 0;
		if n == 1 then
			r.text = r.text .. " · 1 Stufenaufstieg ist noch gespeichert";
		elseif n > 1 then
			r.text = r.text .. " · " .. n .. " Stufenaufstiege sind noch gespeichert";
		end
	end
	Present(r);
	r.nextShow = now + FOCUS_STEP;
	-- eine Zeile je Hand; ohne Markierung immer, damit die Empfehlung nicht verloren geht
	if (Opt("chat") or not r.marked) and r.text ~= said then
		said = r.text;
		Say(r.text);
	end
	if not again and what == "pick" and h.kind == "jewel" and c.mode == "amulet" and WornAmulet() then
		Say("Das ersetzt dein Amulett. Das Spiel fragt danach: Enter ersetzt, Esc behält.");
	end
	if what == "pick" and enter and Opt("chat") and not toldEnter then
		toldEnter = true;
		Say("Enter nimmt die Karte, die das Spiel gerade umrahmt. Maus und Pfeiltasten verschieben den Rahmen. Die Zahl nimmt immer genau diese Karte.");
	end
	if what == "pick" and Opt("chat") and not toldKey and KeyOn() then
		toldKey = true;
		Say("Y nimmt immer die empfohlene Karte, egal wo die Maus steht, und würfelt, wenn AutoPick das empfiehlt. Einmal kurz drücken. Ohne offene Karten öffnet Y die Tasche.");
	end
	return r;
end

local f = CreateFrame("Frame");
f.wait = false;
f:Hide();
f:SetScript("OnUpdate", function(self)
	-- Die Hand erst hier festhalten (Cards.lua setzt AZS_CARDS im selben Ereignis), damit sie sicher die neue ist.
	if self.wait then
		self.wait = false;
		hand = AZS_CARDS;
		if not (type(hand) == "table" and (hand.kind == "spell" or hand.kind == "jewel") and type(hand.cards) == "table") then
			hand = nil;
			self:Hide();
			return;
		end
		local lvl = tonumber(hand.lvl);
		if hand.kind == "spell" and lvl then
			if lvl < lastLvl then
				ResetStats(); -- neuer Lauf
			end
			lastLvl = lvl;
		end
		-- Das Spiel stellt seinen Rahmen auf Karte 1, wenn die bisher umrahmte Karte in dieser Auswahl fehlt.
		if gameFocus > #hand.cards then
			gameFocus = 1;
		end
	end
	if not Opt("on") or not hand or AZS_CARDS ~= hand then
		rec, hand = nil, nil;
		pcall(HideMarks);
		self:Hide();
		return;
	end
	local now = GetTime();
	if not rec then
		if now < showAt then
			return;
		end
		-- Ein Fehler in der Bewertung darf sich nicht bei jedem Bild wiederholen: einmal melden, Auswahl in Ruhe lassen.
		local ok, r = pcall(Advise, hand, now, again);
		again = false;
		if not ok then
			local msg = tostring(r);
			if msg ~= lastError then
				lastError = msg;
				Say("Fehler bei der Bewertung. Für diese Auswahl gibt es keine Empfehlung. (" .. msg .. ")");
			end
			rec, hand = nil, nil;
			pcall(HideMarks);
			self:Hide();
			return;
		end
		rec = r;
		if not rec then
			self:Hide();
		end
		return;
	end
	-- Die Karten erscheinen nach und nach: Markierung und Auswahl ein paar Mal setzen, dann in Ruhe lassen.
	if now <= rec.stop and now >= rec.nextShow then
		rec.nextShow = now + FOCUS_STEP;
		Present(rec);
	else
		pcall(RefreshMark, rec);
	end
	pcall(KeyWatch, now);
	pcall(UpdateWarn, hand);
end);

local function OnCards()
	local follows = rec ~= nil or hand ~= nil; -- eine Auswahl war gerade noch offen
	if rec then
		prev = { what = rec.what, gold = rec.gold, rr = rec.rr, bn = rec.bn };
	end
	rec, hand, said = nil, nil, nil;
	keyFailed, misses = false, 0;
	KeyReset(true);
	keyFrom = GetTime() + KEY_GUARD;
	pcall(HideMarks);
	if not Opt("on") then
		prev = nil;
		return;
	end
	again = false;
	local delay = tonumber(Opt("delay")) or 0;
	if follows and delay < MIN_FOLLOW then
		delay = MIN_FOLLOW;
	end
	showAt = GetTime() + delay;
	f.wait = true;
	f:Show();
end

-- Einstellung geaendert: die offene Hand gleich neu bewerten (die Zaehlung der bezahlten Wuerfe bleibt)
local function Reconsider()
	if rec then
		rec = nil;
		again = true;
		showAt = 0;
	end
	KeyReset(false);
	pcall(HideMarks);
	f.wait = true;
	f:Show();
end

-- Lauf zu Ende: Markierung weg, Zaehlung von vorn
local function OnEnd()
	rec, hand, prev = nil, nil, nil;
	KeyReset(true);
	chain = { paid = 0 };
	pcall(HideMarks);
	f:Hide();
end

-- ---------------------------------------------------------------------------
-- Befehle
-- ---------------------------------------------------------------------------
local ToggleWindow; -- wird weiter unten gefuellt

local function OnOff(v)
	return v and "|cff40ff40an|r" or "|cffff6060aus|r";
end

-- "Dragon's Breath" -> dragons_breath
local function SpellKey(text)
	local key = Lower(Trim(text or ""));
	key = string.gsub(key, "'", "");
	key = string.gsub(key, "[%s%-]+", "_");
	return key;
end

-- zum Vergleichen: klein, ohne Apostroph, Leerzeichen statt Unterstrich und Bindestrich
local function Plain(text)
	local t = Lower(text or "");
	t = string.gsub(t, "'", "");
	t = string.gsub(t, "[%s%-_]+", " ");
	return Trim(t);
end

-- Die Zauber der eigenen Klasse, wie das Spiel sie fuehrt (key und englischer Name), oder nil.
local function GameSpells()
	local all = type(AZS_GEN) == "table" and AZS_GEN.spells;
	local list = type(all) == "table" and all[Class()];
	if type(list) == "table" and #list > 0 then
		return list;
	end
	return nil;
end

local function LocalName(e)
	local loc = type(AZS_L) == "table" and AZS_L[e.name];
	return type(loc) == "string" and loc or e.name;
end

-- Macht aus einer Eingabe den Schluessel des Zaubers. Erlaubt sind der Schluessel ("demo_shout"), der englische
-- Name ("Demoralizing Shout") und der Name in der Sprache des Spiels. Ein eindeutiger Teil des Namens reicht.
-- Rueckgabe: Schluessel, oder nil und eine Liste der aehnlichsten gueltigen Namen.
-- Kennt AutoPick die Zauberliste des Spiels nicht (alte Spielversion), gilt die Eingabe wie bisher.
local function ResolveSpell(text)
	local key = SpellKey(text);
	local list = GameSpells();
	if not list or key == "" then
		return key;
	end
	local want = Plain(text);
	for _, e in ipairs(list) do
		if type(e) == "table" and type(e.key) == "string" then
			if e.key == key or Plain(e.key) == want or Plain(e.name) == want or Plain(LocalName(e)) == want then
				return e.key;
			end
		end
	end
	-- schon bekannte Schluessel gelten weiter (Profil, eigene Regeln, Sprintkarten)
	local cu = Custom();
	if Profile().spells[key] or Profile().banish[key] or cu.prio[key] ~= nil or cu.banish[key] ~= nil or cu.max[key] ~= nil
		or string.sub(key, 1, 5) == "dash_" then
		return key;
	end
	-- ein Teil des Namens: gilt, wenn er genau einen Zauber trifft
	local hits = {};
	for _, e in ipairs(list) do
		if type(e) == "table" and type(e.key) == "string" then
			if string.find(Plain(e.key), want, 1, true) or string.find(Plain(e.name), want, 1, true)
				or string.find(Plain(LocalName(e)), want, 1, true) then
				table.insert(hits, e);
			end
		end
	end
	if #hits == 1 then
		return hits[1].key;
	end
	-- nichts Eindeutiges: die aehnlichsten Namen nennen (gleiche Woerter, gleicher Anfang)
	local scored = {};
	for _, e in ipairs(#hits > 1 and hits or list) do
		if type(e) == "table" and type(e.key) == "string" then
			local score = 0;
			local names = Plain(e.key) .. " " .. Plain(e.name) .. " " .. Plain(LocalName(e));
			for word in string.gmatch(want, "%S+") do
				if string.len(word) >= 3 and string.find(names, word, 1, true) then
					score = score + 10;
				end
			end
			for n = math.min(4, string.len(want)), 2, -1 do
				if string.find(" " .. names, " " .. string.sub(want, 1, n), 1, true) then
					score = score + n;
					break;
				end
			end
			if #hits > 1 then
				score = score + 100;
			end
			table.insert(scored, { e = e, score = score });
		end
	end
	table.sort(scored, function(a, b)
		if a.score ~= b.score then return a.score > b.score; end
		return a.e.key < b.e.key;
	end);
	-- nichts aehnlich: dann alle gueltigen Schluessel der Klasse nennen
	local names = {};
	local all = scored[1] ~= nil and scored[1].score <= 0;
	for n, x in ipairs(scored) do
		if all then
			table.insert(names, x.e.key);
		else
			if n > 6 or x.score <= 0 then
				break;
			end
			local loc = LocalName(x.e);
			table.insert(names, x.e.key .. (Plain(loc) ~= Plain(x.e.key) and (" (" .. loc .. ")") or ""));
		end
	end
	return nil, names, all;
end

-- Meldung, wenn ein Zaubername nicht passt
local function SayNoSpell(text, names, all)
	Say("Diesen Zauber gibt es für deine Klasse nicht: " .. Trim(text or "") .. ".");
	if names and #names > 0 then
		if all then
			Say("  Diese Zauber hat deine Klasse: " .. table.concat(names, ", "));
		else
			Say("  Meintest du: " .. table.concat(names, ", ") .. "?");
		end
	end
end

local SWITCHES = {
	verbannen = { "banish", "Verbannen empfehlen" },
	["würfeln"] = { "reroll", "Kostenloses Würfeln empfehlen" },
	wuerfeln  = { "reroll", "Kostenloses Würfeln empfehlen" },
	skip      = { "skip", "Überspringen empfehlen" },
	["goldwürfeln"] = { "goldroll", "Würfeln für Gold empfehlen" },
	goldwuerfeln = { "goldroll", "Würfeln für Gold empfehlen" },
	["plätze"] = { "slots", "Plätze für Kernzauber freihalten" },
	plaetze   = { "slots", "Plätze für Kernzauber freihalten" },
	rahmen    = { "enter", "Rahmen auf die Empfehlung stellen" },
	enter     = { "enter", "Rahmen auf die Empfehlung stellen" }, -- der alte Name geht weiter
	chat      = { "chat", "Meldungen im Chat" },
};

local ABOUT = "AutoPick empfiehlt, du bestätigst mit einer Taste. Das Spiel nimmt Kartenwahl nur von echten Eingaben an.";

local function Help()
	Say(ABOUT);
	Say("Tasten im Spiel: 1 bis 4 oder Enter = Karte nehmen, B = verbannen, R = neu würfeln, X = überspringen");
	Say("Dazu mit AutoPick: Y = die Empfehlung annehmen (einstellen mit /autopick taste)");
	Say("Befehle:");
	Say("  /autopick                            – Einstellfenster öffnen oder schließen");
	Say("  /autopick an | aus | status | liste | stats | hilfe");
	Say("  /autopick prio <zauber> <zahl|weg>   – Priorität setzen (100 = am wichtigsten, 0 = nie). Der Name geht deutsch oder englisch.");
	Say("  /autopick bann <zauber> [weg]        – Zauber zum Verbannen vorschlagen (oder nicht mehr)");
	Say("  /autopick max <zauber> <rang|weg>    – nur bis zu diesem Rang aufwerten (0 = kein Limit)");
	Say("  /autopick schmuck <name> | schmuck weg <name> – eigenen Schmuckwunsch (vor der Wunschliste)");
	Say("  /autopick verbannen|würfeln|goldwürfeln|skip|plätze|rahmen|chat an|aus");
	Say("  /autopick taste y|enter – zweite Taste zum Bestätigen (Enter und die Zahl gehen immer)");
	Say("  /autopick fokus schaden|schutz|beides – wonach Schmuck bewertet wird");
	Say("  /autopick goldmax <1-5>              – bezahlte Würfe je Kartenauswahl");
	Say("  /autopick goldreserve <gold>         – so viel Gold bleibt immer übrig");
	Say("  /autopick werte                      – zeigt, wie die offenen Schmuckkarten bewertet werden,");
	Say("                                         und welche Schmucktexte AutoPick nicht versteht (werte leeren löscht die Liste)");
	Say("  /autopick wartezeit <sekunden>       – Zeit, bis die Empfehlung erscheint (0 bis 10)");
	Say("  /autopick reset                      – eigene Regeln dieser Klasse löschen");
end

local function Status()
	Say("Version " .. VERSION .. " | " .. OnOff(Opt("on")) .. " | Profil: " .. Profile().name);
	Say("  " .. ABOUT);
	Say("  verbannen " .. OnOff(Opt("banish")) .. " · würfeln " .. OnOff(Opt("reroll")) .. " · skip " .. OnOff(Opt("skip"))
		.. " · plätze " .. OnOff(Opt("slots")) .. " · rahmen " .. OnOff(Opt("enter")) .. " · chat " .. OnOff(Opt("chat"))
		.. " · wartezeit " .. Opt("delay") .. " s");
	Say("  goldwürfeln " .. OnOff(Opt("goldroll")) .. " (höchstens " .. Opt("goldmax") .. " je Auswahl, Reserve "
		.. Opt("goldkeep") .. " Gold) · Schmuck nach: " .. FOCUS[Focus()][4]);
	Say("  bestätigen mit: " .. ConfirmLine());
end

local function List()
	local keys, seen = {}, {};
	local function add(key)
		if not seen[key] then
			seen[key] = true;
			table.insert(keys, key);
		end
	end
	for key in pairs(Profile().spells) do add(key); end
	for key in pairs(Custom().prio) do add(key); end
	table.sort(keys, function(a, b)
		if Prio(a) ~= Prio(b) then return Prio(a) > Prio(b); end
		return a < b;
	end);
	local parts = {};
	for _, key in ipairs(keys) do
		if Prio(key) > 0 and not Banned(key) then
			local max = MaxRank(key);
			table.insert(parts, key .. " " .. Prio(key) .. (Custom().prio[key] ~= nil and "*" or "")
				.. (max and (" (max. Rang " .. max .. ")") or ""));
		end
	end
	Say("Profil: " .. Profile().name .. "   (* = von dir geändert)");
	Say("  Zauber: " .. (#parts > 0 and table.concat(parts, ", ") or "–"));
	local bans = {};
	seen = {};
	local function ban(key)
		if not seen[key] and Banned(key) then
			seen[key] = true;
			table.insert(bans, key);
		end
	end
	for key in pairs(Profile().banish) do ban(key); end
	for key in pairs(Custom().banish) do ban(key); end
	table.sort(bans);
	Say("  Verbannen: " .. (#bans > 0 and table.concat(bans, ", ") or "–"));
	local wishes = {};
	for _, w in ipairs(Custom().jewels) do table.insert(wishes, w .. "*"); end
	for _, words in ipairs(Profile().jewels) do table.insert(wishes, words[1]); end
	Say("  Schmuck: " .. (#wishes > 0 and table.concat(wishes, ", ") or "–"));
end

local function Stats()
	Say("Dieser Lauf, empfohlen: " .. stats.hands .. " Karten, " .. stats.advBanish .. "-mal verbannen, "
		.. stats.advReroll .. "-mal neu würfeln, " .. stats.advSkip .. "-mal überspringen");
	Say("  Davon erkennbar befolgt: " .. stats.banished .. " verbannt, " .. stats.rerolls .. " neu gewürfelt ("
		.. stats.goldspent .. " Gold dafür ausgegeben)");
	local parts = {};
	for _, name in ipairs(stats.order) do
		table.insert(parts, name .. " x" .. stats.picks[name]);
	end
	if #parts > 0 then
		Say("  " .. table.concat(parts, ", "));
	end
end

SLASH_AZSAUTOPICK1 = "/autopick";
SLASH_AZSAUTOPICK2 = "/ap";
SlashCmdList["AZSAUTOPICK"] = function(msg)
	local cmd, rest = string.match(msg or "", "^%s*(%S*)%s*(.-)%s*$");
	cmd = Lower(cmd or "");
	rest = rest or "";

	if cmd == "" or cmd == "fenster" or cmd == "ui" then
		ToggleWindow();
	elseif cmd == "an" or cmd == "on" then
		DB().on = true;
		Say(OnOff(true));
	elseif cmd == "aus" or cmd == "off" then
		DB().on = false;
		Say(OnOff(false));
	elseif cmd == "vorschlag" then
		Say("Diesen Schalter gibt es nicht mehr. " .. ABOUT);
	elseif cmd == "status" then
		Status();
	elseif cmd == "hilfe" or cmd == "help" or cmd == "?" then
		Help();
	elseif cmd == "liste" or cmd == "list" then
		List();
	elseif cmd == "stats" then
		Stats();
	elseif cmd == "reset" then
		Custom(); -- sorgt dafuer, dass die Tabelle da ist
		DB().custom[Class()] = nil;
		Say("Eigene Regeln für diese Klasse gelöscht. Es gilt wieder: " .. Profile().name);
	elseif SWITCHES[cmd] then
		local key, label = SWITCHES[cmd][1], SWITCHES[cmd][2];
		local v = Lower(rest);
		if v == "an" or v == "on" then
			DB()[key] = true;
		elseif v == "aus" or v == "off" then
			DB()[key] = false;
		else
			DB()[key] = not Opt(key);
		end
		Say(label .. ": " .. OnOff(Opt(key)));
	elseif cmd == "wartezeit" then
		local n = tonumber((string.gsub(rest, ",", ".")));
		if not n then
			Say("Die Empfehlung erscheint nach " .. Opt("delay") .. " s   (ändern: /autopick wartezeit 1)");
		else
			n = math.max(0, math.min(10, n));
			DB().delay = n;
			Say("Die Empfehlung erscheint nach " .. n .. " s");
		end
	elseif cmd == "taste" or cmd == "tasten" then
		local v = Lower(rest);
		if v == "y" or v == "enter" then
			SetConfirm(v);
		elseif v ~= "" then
			Say("So geht es: /autopick taste y   oder   enter");
		end
		Say("Bestätigen mit: " .. ConfirmLine());
	elseif cmd == "fokus" or cmd == "focus" then
		local v = Lower(rest);
		if FOCUS[v] then
			DB().focus = v;
		elseif v ~= "" then
			Say("So geht es: /autopick fokus schaden   oder   schutz   oder   beides");
		end
		Say("Schmuck wird bewertet nach: " .. FOCUS[Focus()][4]);
	elseif cmd == "goldmax" then
		local n = tonumber(rest);
		if n then
			DB().goldmax = math.max(1, math.min(5, math.floor(n)));
		end
		Say("Bezahlte Würfe je Kartenauswahl: höchstens " .. Opt("goldmax") .. "   (ändern: /autopick goldmax 2)");
	elseif cmd == "goldreserve" then
		local n = tonumber(rest);
		if n then
			DB().goldkeep = math.max(0, math.floor(n));
		end
		Say("Gold-Reserve: " .. Opt("goldkeep") .. " Gold bleiben immer übrig   (ändern: /autopick goldreserve 200)");
	elseif cmd == "werte" and Lower(rest) == "leeren" then
		DB().unknown = {};
		Say("Die Liste der nicht erkannten Schmucktexte ist leer.");
	elseif cmd == "werte" then
		local h = AZS_CARDS;
		if not (type(h) == "table" and h.kind == "jewel" and type(h.cards) == "table" and #h.cards > 0) then
			Say("Gerade ist keine Schmuckauswahl offen. Bei offener Auswahl zeigt /autopick werte, wie jede Karte bewertet wird.");
		else
			Say("So bewertet AutoPick diese Karten (Schmuck nach: " .. FOCUS[Focus()][4] .. "):");
			for i, c in ipairs(h.cards) do
				local v, known = JewelValue(c);
				local _, fits, why = JewelScore(c);
				local read = known and string.format("Schaden %d, Schutz %d, Sonstiges %d", Round(v.off), Round(v.def), Round(v.util))
					or "Werte nicht erkannt";
				Say("  " .. i .. ". " .. (c.name or "?") .. ": " .. read .. (fits and "" or ", unpassend")
					.. " (" .. (why or "") .. ")  |cff808080" .. (c.effect or "") .. "|r");
			end
		end
		-- Texte, die AutoPick bisher nicht verstanden hat (Zahlen stehen als N)
		local unknown = DB().unknown;
		if type(unknown) == "table" and #unknown > 0 then
			Say("Nicht erkannte Schmucktexte (" .. #unknown .. "). Diese Karten bewertet AutoPick nur nach Seltenheit:");
			for _, t in ipairs(unknown) do
				Say("  |cff808080" .. tostring(t) .. "|r");
			end
			Say("  Liste löschen: /autopick werte leeren");
		else
			Say("Bisher hat AutoPick jeden Schmucktext verstanden.");
		end
	elseif cmd == "prio" then
		local name, value = string.match(rest, "^(.-)%s+(%S+)$");
		local n = tonumber(value or "");
		if name and name ~= "" and (n or value == "weg") then
			local key, names, all = ResolveSpell(name);
			if not key then
				SayNoSpell(name, names, all);
			elseif n then
				n = math.max(0, math.min(999, math.floor(n)));
				Custom().prio[key] = n;
				Say(key .. ": Priorität " .. n);
			else
				Custom().prio[key] = nil;
				Say(key .. ": wieder wie im Profil (" .. Prio(key) .. ")");
			end
		else
			Say("So geht es: /autopick prio pyroblast 100   oder   /autopick prio pyroblast weg");
		end
	elseif cmd == "bann" then
		local name, off = string.match(rest, "^(.-)%s+(weg)$");
		if not name then
			name = rest;
		end
		if name == "" then
			Say("So geht es: /autopick bann ice_block   oder   /autopick bann ice_block weg");
		else
			local key, names, all = ResolveSpell(name);
			if not key then
				SayNoSpell(name, names, all);
			else
				Custom().banish[key] = not off;
				Say(key .. (off and ": Verbannen wird nicht mehr empfohlen" or ": Verbannen wird empfohlen, solange Ladungen da sind"));
			end
		end
	elseif cmd == "max" then
		local name, value = string.match(rest, "^(.-)%s+(%S+)$");
		local n = tonumber(value or "");
		if name and name ~= "" and (n or value == "weg") then
			local key, names, all = ResolveSpell(name);
			if not key then
				SayNoSpell(name, names, all);
			elseif n then
				n = math.max(0, math.floor(n));
				Custom().max[key] = n;
				Say(key .. (n > 0 and (": wird nur bis Rang " .. n .. " aufgewertet") or ": kein Rang-Limit"));
			else
				Custom().max[key] = nil;
				Say(key .. ": Rang-Limit wieder wie im Profil");
			end
		else
			Say("So geht es: /autopick max blade_flurry 1   oder   /autopick max blade_flurry weg");
		end
	elseif cmd == "schmuck" then
		local off = string.match(rest, "^weg%s+(.+)$");
		local list = Custom().jewels;
		if off then
			off = Lower(off);
			for j = #list, 1, -1 do
				if list[j] == off then
					table.remove(list, j);
				end
			end
			Say("Schmuckwunsch entfernt: " .. off);
		elseif rest ~= "" then
			table.insert(list, Lower(rest));
			Say("Schmuckwunsch " .. #list .. ": " .. Lower(rest) .. "   (ein Teil des Namens reicht)");
		else
			Say("So geht es: /autopick schmuck schwarzfaust   oder   /autopick schmuck weg schwarzfaust");
		end
	else
		Say("Unbekannt: " .. cmd);
		Help();
	end
	Reconsider(); -- eine offene Hand gleich mit den neuen Einstellungen bewerten
end;

-- ---------------------------------------------------------------------------
-- Einstellfenster (/autopick)
-- ---------------------------------------------------------------------------
local window;

local function BuildWindow()
	local WHITE = "Interface\\Buttons\\WHITE8X8";
	local W, PAD, ROWS, ROW_H = 480, 16, 8, 22;
	local INNER = W - 2 * PAD;
	local ui = { switches = {}, rows = {}, offset = 0, keys = {} };

	local function Tex(parent, layer, r, g, b, a)
		local t = parent:CreateTexture(nil, layer or "BACKGROUND");
		t:SetTexture(WHITE);
		t:SetVertexColor(r, g, b, a or 1);
		return t;
	end

	local function Text(parent, font, r, g, b)
		local fs = parent:CreateFontString(nil, "ARTWORK", font or "GameFontHighlightSmall");
		if r then
			fs:SetTextColor(r, g, b);
		end
		return fs;
	end

	local function Btn(parent, label, w, h, onClick)
		local b = CreateFrame("Button", nil, parent);
		b:SetWidth(w);
		b:SetHeight(h);
		b.color = { 0.20, 0.24, 0.32 };
		b.bg = Tex(b, "BACKGROUND", 0.20, 0.24, 0.32);
		b.bg:SetAllPoints(b);
		b.label = Text(b, "GameFontHighlightSmall");
		b.label:SetPoint("CENTER", b, "CENTER", 0, 0);
		b.label:SetText(label);
		b.Paint = function(r, g, bl)
			b.color = { r, g, bl };
			b.bg:SetVertexColor(r, g, bl);
		end;
		b:SetScript("OnEnter", function()
			b.bg:SetVertexColor(b.color[1] + 0.10, b.color[2] + 0.10, b.color[3] + 0.10);
		end);
		b:SetScript("OnLeave", function()
			b.bg:SetVertexColor(b.color[1], b.color[2], b.color[3]);
		end);
		b:SetScript("OnClick", onClick);
		return b;
	end

	local function Edit(parent, w, onEnter)
		local e = CreateFrame("EditBox", nil, parent);
		e:SetWidth(w);
		e:SetHeight(22);
		e:SetAutoFocus(false);
		e:SetMaxLetters(40);
		e:SetFontObject(GameFontHighlightSmall);
		e:SetTextInsets(6, 6, 0, 0);
		local bg = Tex(e, "BACKGROUND", 0.05, 0.06, 0.09);
		bg:SetAllPoints(e);
		e:SetScript("OnEscapePressed", function(self) self:ClearFocus(); end);
		e:SetScript("OnEnterPressed", function(self)
			onEnter();
			self:ClearFocus();
		end);
		return e;
	end

	local function Header(parent, label, y)
		local fs = Text(parent, "GameFontNormalSmall", 0.53, 0.58, 0.67);
		fs:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD, y);
		fs:SetText(label);
		local line = Tex(parent, "ARTWORK", 0.17, 0.20, 0.28);
		line:SetHeight(1);
		line:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD, y - 15);
		line:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -PAD, y - 15);
		return fs;
	end

	-- Fenster
	local win = CreateFrame("Frame", "AZSAutoPickWindow", UIParent);
	win:SetWidth(W);
	win:SetPoint("CENTER", UIParent, "CENTER", 0, 20);
	win:SetFrameStrata("DIALOG");
	win:EnableMouse(true);
	win:SetMovable(true);
	win:RegisterForDrag("LeftButton");
	win:SetScript("OnDragStart", function(self) self:StartMoving(); end);
	win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); end);
	win:Hide();
	if UISpecialFrames then
		table.insert(UISpecialFrames, "AZSAutoPickWindow"); -- Esc schliesst
	end
	win:SetBackdrop({
		bgFile = WHITE,
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16, tile = true, tileSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	});
	win:SetBackdropColor(0.07, 0.08, 0.11, 0.97);
	win:SetBackdropBorderColor(0.35, 0.40, 0.52, 1);

	local title = Text(win, "GameFontNormalLarge", 0.41, 0.80, 0.94);
	title:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, -14);
	title:SetText("AutoPick");
	local sub = Text(win, "GameFontHighlightSmall", 0.75, 0.78, 0.84);
	sub:SetPoint("LEFT", title, "RIGHT", 10, -1);
	local close = Btn(win, "X", 22, 20, function() win:Hide(); end);
	close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -PAD + 4, -12);

	ui.about = Text(win, "GameFontHighlightSmall", 0.75, 0.78, 0.84);
	ui.about:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, -38);
	ui.about:SetWidth(INNER);
	ui.about:SetJustifyH("LEFT");
	ui.about:SetText(ABOUT);

	local y = -72;

	-- Schalter
	Header(win, "SCHALTER", y);
	y = y - 22;
	local SW = {
		{ "on", "AutoPick an" },
		{ "enter", "Rahmen auf die Empfehlung stellen" },
		{ "banish", "Verbannen empfehlen" },
		{ "reroll", "Kostenlos würfeln empfehlen" },
		{ "goldroll", "Würfeln für Gold empfehlen" },
		{ "skip", "Überspringen empfehlen" },
		{ "slots", "Plätze für Kernzauber freihalten" },
		{ "chat", "Meldungen im Chat" },
	};
	local function Switch(opt, label, col, row)
		local b = CreateFrame("Button", nil, win);
		b:SetWidth(INNER / 2 - 4);
		b:SetHeight(20);
		b:SetPoint("TOPLEFT", win, "TOPLEFT", PAD + col * (INNER / 2), y - row * 23);
		b.box = Tex(b, "BACKGROUND", 0.05, 0.06, 0.09);
		b.box:SetWidth(16);
		b.box:SetHeight(16);
		b.box:SetPoint("LEFT", b, "LEFT", 0, 0);
		b.fill = Tex(b, "ARTWORK", 0.21, 0.77, 0.44);
		b.fill:SetWidth(10);
		b.fill:SetHeight(10);
		b.fill:SetPoint("CENTER", b.box, "CENTER", 0, 0);
		b.label = Text(b, "GameFontHighlightSmall");
		b.label:SetPoint("LEFT", b.box, "RIGHT", 7, 0);
		b.label:SetText(label);
		b:SetScript("OnClick", function()
			DB()[opt] = not Opt(opt);
			ui.Refresh();
		end);
		ui.switches[opt] = b;
	end
	for i, s in ipairs(SW) do
		Switch(s[1], s[2], (i - 1) % 2, math.floor((i - 1) / 2));
	end
	-- Zahlenfelder mit - und +
	ui.steppers = {};
	local function Stepper(label, col, row, opt, step, lo, hi, fmt)
		local l = Text(win, "GameFontHighlightSmall");
		l:SetPoint("TOPLEFT", win, "TOPLEFT", PAD + col * (INNER / 2), y - row * 23 - 3);
		l:SetWidth(116);
		l:SetJustifyH("LEFT");
		l:SetText(label);
		local function Change(d)
			DB()[opt] = math.max(lo, math.min(hi, Opt(opt) + d));
			ui.Refresh();
		end
		local s = { opt = opt, fmt = fmt };
		s.minus = Btn(win, "-", 20, 18, function() Change(-step); end);
		s.minus:SetPoint("LEFT", l, "RIGHT", 4, 0);
		s.text = Text(win, "GameFontHighlightSmall");
		s.text:SetWidth(46);
		s.text:SetPoint("LEFT", s.minus, "RIGHT", 2, 0);
		s.plus = Btn(win, "+", 20, 18, function() Change(step); end);
		s.plus:SetPoint("LEFT", s.text, "RIGHT", 2, 0);
		table.insert(ui.steppers, s);
		return s;
	end
	local d = Stepper("Anzeige nach", 0, 4, "delay", 0.5, 0, 10, "%.1f s");
	ui.delayMinus, ui.delayText, ui.delayPlus = d.minus, d.text, d.plus;
	ui.goldKeep = Stepper("Gold behalten", 1, 4, "goldkeep", 50, 0, 100000, "%d");
	ui.goldMax = Stepper("Gold-Würfe je Hand", 0, 5, "goldmax", 1, 1, 5, "%d");
	-- wonach Schmuck bewertet wird: ein Klick schaltet weiter
	local fl = Text(win, "GameFontHighlightSmall");
	fl:SetPoint("TOPLEFT", win, "TOPLEFT", PAD + INNER / 2, y - 5 * 23 - 3);
	fl:SetText("Schmuck nach");
	local NEXT_FOCUS = { beides = "schaden", schaden = "schutz", schutz = "beides" };
	ui.focus = Btn(win, "", 130, 18, function()
		DB().focus = NEXT_FOCUS[Focus()];
		ui.Refresh();
	end);
	ui.focus:SetPoint("LEFT", fl, "RIGHT", 8, 0);
	-- zweite Taste zum Bestaetigen: ein Klick schaltet weiter
	local cl = Text(win, "GameFontHighlightSmall");
	cl:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, y - 6 * 23 - 3);
	cl:SetText("Bestätigen mit");
	ui.confirm = Btn(win, "", 200, 18, function()
		SetConfirm(Confirm() == "y" and "enter" or "y");
		ui.Refresh();
	end);
	ui.confirm:SetPoint("LEFT", cl, "RIGHT", 8, 0);
	y = y - 7 * 23 - 8;

	-- Zauber
	Header(win, "ZAUBER  ·  hohe Zahl = lieber, ab " .. CORE .. " Kernzauber, 0 = nie", y);
	y = y - 22;
	local function ChangePrio(key, step)
		local n = math.max(0, math.min(200, Prio(key) + step));
		if n == (Profile().spells[key] or 0) then
			Custom().prio[key] = nil;
		else
			Custom().prio[key] = n;
		end
		ui.Refresh();
	end
	local function ToggleBan(key)
		local v = not Banned(key);
		if v == (Profile().banish[key] and true or false) then
			Custom().banish[key] = nil;
		else
			Custom().banish[key] = v;
		end
		ui.Refresh();
	end
	for i = 1, ROWS do
		local r = CreateFrame("Frame", nil, win);
		r:SetWidth(INNER);
		r:SetHeight(ROW_H);
		r:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, y - (i - 1) * ROW_H);
		if i % 2 == 0 then
			local stripe = Tex(r, "BACKGROUND", 1, 1, 1, 0.03);
			stripe:SetAllPoints(r);
		end
		r.name = Text(r, "GameFontHighlightSmall");
		r.name:SetPoint("LEFT", r, "LEFT", 6, 0);
		r.name:SetWidth(210);
		r.name:SetJustifyH("LEFT");
		r.ban = Btn(r, "verbannen", 84, 18, function() if r.key then ToggleBan(r.key); end end);
		r.ban:SetPoint("RIGHT", r, "RIGHT", -4, 0);
		r.plus = Btn(r, "+", 20, 18, function() if r.key then ChangePrio(r.key, 5); end end);
		r.plus:SetPoint("RIGHT", r.ban, "LEFT", -12, 0);
		r.prio = Text(r, "GameFontNormalSmall");
		r.prio:SetWidth(40);
		r.prio:SetPoint("RIGHT", r.plus, "LEFT", -2, 0);
		r.minus = Btn(r, "-", 20, 18, function() if r.key then ChangePrio(r.key, -5); end end);
		r.minus:SetPoint("RIGHT", r.prio, "LEFT", -2, 0);
		ui.rows[i] = r;
	end
	y = y - ROWS * ROW_H - 4;
	ui.more = Text(win, "GameFontDisableSmall");
	ui.more:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, y);
	y = y - 18;
	local function AddSpell()
		local typed = ui.spellBox:GetText() or "";
		local key, names, all = ResolveSpell(typed);
		if not key then
			SayNoSpell(typed, names, all); -- der Text bleibt im Feld stehen
		elseif key ~= "" then
			if Prio(key) <= 0 then
				Custom().prio[key] = 50;
			end
			ui.spellBox:SetText("");
			ui.jump = key;
			ui.Refresh();
		end
	end
	ui.spellBox = Edit(win, INNER - 190, AddSpell);
	ui.spellBox:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, y);
	ui.spellAdd = Btn(win, "Zauber hinzufügen (Prio 50)", 182, 22, AddSpell);
	ui.spellAdd:SetPoint("LEFT", ui.spellBox, "RIGHT", 8, 0);
	y = y - 34;

	win:EnableMouseWheel(true);
	win:SetScript("OnMouseWheel", function(_, delta)
		ui.offset = ui.offset - delta;
		ui.Refresh();
	end);

	-- Schmuck
	Header(win, "SCHMUCK  ·  eigene Wünsche kommen vor der Wunschliste des Profils", y);
	y = y - 22;
	ui.wishes = Text(win, "GameFontHighlightSmall");
	ui.wishes:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, y);
	ui.wishes:SetWidth(INNER);
	ui.wishes:SetJustifyH("LEFT");
	y = y - 32;
	local function AddWish()
		local w = Lower(ui.wishBox:GetText() or "");
		w = string.gsub(w, "^%s+", "");
		w = string.gsub(w, "%s+$", "");
		if w ~= "" then
			table.insert(Custom().jewels, w);
			ui.wishBox:SetText("");
			ui.Refresh();
		end
	end
	ui.wishBox = Edit(win, INNER - 250, AddWish);
	ui.wishBox:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, y);
	ui.wishAdd = Btn(win, "Wunsch hinzufügen", 124, 22, AddWish);
	ui.wishAdd:SetPoint("LEFT", ui.wishBox, "RIGHT", 8, 0);
	ui.wishDel = Btn(win, "Letzten entfernen", 110, 22, function()
		local list = Custom().jewels;
		if #list > 0 then
			table.remove(list, #list);
			ui.Refresh();
		end
	end);
	ui.wishDel:SetPoint("LEFT", ui.wishAdd, "RIGHT", 8, 0);
	y = y - 36;

	-- unten
	ui.reset = Btn(win, "Eigene Regeln dieser Klasse löschen", 230, 24, function()
		Custom(); -- sorgt dafuer, dass die Tabelle da ist
		DB().custom[Class()] = nil;
		ui.offset = 0;
		ui.Refresh();
	end);
	ui.reset.Paint(0.42, 0.18, 0.18);
	ui.reset:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, y);
	ui.done = Btn(win, "Schließen", 110, 24, function() win:Hide(); end);
	ui.done:SetPoint("TOPRIGHT", win, "TOPRIGHT", -PAD, y);
	y = y - 24 - PAD;
	win:SetHeight(-y);

	-- alles neu zeichnen
	ui.Refresh = function()
		Reconsider(); -- eine offene Hand gleich mit den neuen Einstellungen bewerten
		sub:SetText(Profile().name);
		for opt, b in pairs(ui.switches) do
			if Opt(opt) then b.fill:Show(); else b.fill:Hide(); end
		end
		for _, s in ipairs(ui.steppers) do
			s.text:SetText(string.format(s.fmt, Opt(s.opt)));
		end
		ui.focus.label:SetText(FOCUS[Focus()][4]);
		ui.confirm.label:SetText(ConfirmName());

		local keys, seen = {}, {};
		local function add(key)
			if not seen[key] then
				seen[key] = true;
				table.insert(keys, key);
			end
		end
		for key in pairs(Profile().spells) do add(key); end
		for key in pairs(Custom().prio) do add(key); end
		for key in pairs(Profile().banish) do add(key); end
		for key in pairs(Custom().banish) do add(key); end
		table.sort(keys, function(a, b)
			if Banned(a) ~= Banned(b) then return Banned(b); end
			if Prio(a) ~= Prio(b) then return Prio(a) > Prio(b); end
			return a < b;
		end);
		ui.keys = keys;
		if ui.jump then
			for i, key in ipairs(keys) do
				if key == ui.jump then
					ui.offset = i - 1;
				end
			end
			ui.jump = nil;
		end
		ui.offset = math.max(0, math.min(ui.offset, math.max(0, #keys - ROWS)));
		for i, r in ipairs(ui.rows) do
			local key = keys[ui.offset + i];
			r.key = key;
			if key then
				local banned = Banned(key);
				local own = Custom().prio[key] ~= nil or Custom().banish[key] ~= nil;
				local max = MaxRank(key);
				r.name:SetText(key .. (own and " *" or "") .. (max and ("  (max. Rang " .. max .. ")") or ""));
				r.prio:SetText(Prio(key));
				if banned then
					r.name:SetTextColor(0.90, 0.45, 0.45);
					r.ban.label:SetText("verbannt");
					r.ban.Paint(0.42, 0.18, 0.18);
				else
					r.name:SetTextColor(1, 1, 1);
					r.ban.label:SetText("verbannen");
					r.ban.Paint(0.20, 0.24, 0.32);
				end
				r:Show();
			else
				r:Hide();
			end
		end
		if #keys > ROWS then
			ui.more:SetText("Zauber " .. (ui.offset + 1) .. " bis " .. (ui.offset + ROWS) .. " von " .. #keys
				.. "  ·  Mausrad zum Blättern  ·  * = von dir geändert");
		else
			ui.more:SetText(#keys .. " Zauber  ·  * = von dir geändert");
		end

		local own = Custom().jewels;
		local prof = {};
		for _, words in ipairs(Profile().jewels) do
			table.insert(prof, words[1]);
		end
		ui.wishes:SetText("|cff69ccf0Eigene:|r " .. (#own > 0 and table.concat(own, ", ") or "keine")
			.. "\n|cff8792a8Profil:|r " .. (#prof > 0 and table.concat(prof, ", ") or "–"));
	end;

	win:SetScript("OnShow", function() ui.Refresh(); end);
	win.ui = ui;
	return win;
end

ToggleWindow = function()
	if not window then
		local ok, result = pcall(BuildWindow);
		if not ok then
			Say("Das Fenster ließ sich nicht aufbauen (" .. tostring(result) .. "). Die Chatbefehle gehen weiter: /autopick hilfe");
			return;
		end
		window = result;
	end
	if window:IsShown() then
		window:Hide();
	else
		window.ui.Refresh();
		window:Show();
	end
end;

-- Erst jetzt beim Spiel anmelden: Die Befehle oben gibt es dann auf jeden Fall.
if type(AZS) == "table" and type(AZS.On) == "function" then
	AZS.On("AZSCARDS", OnCards);
	AZS.On("AZSEND", OnEnd);
else
	Say("Das Addon AzerothSurvivors wurde nicht gefunden. AutoPick zeigt keine Empfehlungen. Die Einstellungen gehen weiter: /autopick");
end

-- fuer Tests ausserhalb des Spiels
AZS_AUTOPICK_TEST = {
	Decide = Decide, frame = f, Window = function() return window; end,
	-- aktuelle Empfehlung: Aktion, Kartennummer (0 = keine), Text der Markierung, Chat-Zeile, Markierung sichtbar
	Rec = function()
		if not rec then
			return nil;
		end
		return rec.what, rec.i or 0, rec.mark, rec.text, rec.marked;
	end,
	Marks = function() return mark, hint, buttonMark; end,
	Warn = function() return warn; end,
	Paid = function() return chain.paid; end,
	Stats = function() return stats; end,
	Value = function(c)
		local v, known = JewelValue(c);
		return v.off, v.def, v.util, known;
	end,
	Key = JewelKey,
	Focus = function() return gameFocus; end,
	KeyState = function() return armed, again, keyFailed end,
	Version = VERSION,
};
