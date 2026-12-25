// ==========================================
// BOT OPS: PORTABLE (BO:P) - FFA BOTS & RULES
// ==========================================

float bop_bots_spawned;
.float bop_kills;
.float bop_deaths;
.float bop_is_bot;
.float bop_next_fire;
.float bop_next_move;

// Forward declarations
void() BOP_BotThink;
void() BOP_BotRespawn;

// Get bot count & score limit from your BO1 lobby menu cvars
float() BOP_GetBotCount =
{
    local float count;
    count = cvar("bop_bots");
    if (count < 1)
        count = 6;
    return count;
};

float() BOP_GetScoreLimit =
{
    local float limit;
    limit = cvar("bop_scorelimit");
    if (limit < 5)
        limit = 30;
    return limit;
};

// Pick a spawn point around the map
entity() BOP_GetSpawnPoint =
{
    local entity spot, best;
    local float count, pick;

    count = 0;
    spot = find(world, classname, "spawn_zombie");
    while (spot)
    {
        count = count + 1;
        spot = find(spot, classname, "spawn_zombie");
    }

    if (count == 0)
        return find(world, classname, "info_player_start");

    pick = floor(random() * count);
    best = find(world, classname, "spawn_zombie");
    while (pick > 0 && best != world)
    {
        best = find(best, classname, "spawn_zombie");
        pick = pick - 1;
    }

    if (best == world)
        best = find(world, classname, "info_player_start");

    return best;
};

// Give a BO1-style bot name
string(float idx) BOP_GetBotName =
{
    if (idx == 1) return "[BOT] Mason";
    if (idx == 2) return "[BOT] Woods";
    if (idx == 3) return "[BOT] Hudson";
    if (idx == 4) return "[BOT] Reznov";
    if (idx == 5) return "[BOT] Weaver";
    if (idx == 6) return "[BOT] Bowman";
    if (idx == 7) return "[BOT] Kravchenko";
    if (idx == 8) return "[BOT] Dragovich";
    if (idx == 9) return "[BOT] Steiner";
    if (idx == 10) return "[BOT] Menendez";
    return "[BOT] Harper";
};

// Respawn a bot after being eliminated
void() BOP_BotRespawn =
{
    local entity spot;
    spot = BOP_GetSpawnPoint();

    self.health = 100;
    self.max_health = 100;
    self.deadflag = DEAD_NO;
    self.takedamage = DAMAGE_AIM;
    self.solid = SOLID_SLIDEBOX;
    self.movetype = MOVETYPE_STEP;

    setorigin(self, spot.origin + '0 0 16');
    self.angles = spot.angles;
    self.think = BOP_BotThink;
    self.nextthink = time + 0.1;
};

// Bot death & FFA kill tracking
void() BOP_BotDie =
{
    local float limit;
    limit = BOP_GetScoreLimit();

    self.bop_deaths = self.bop_deaths + 1;
    self.deadflag = DEAD_DEAD;
    self.takedamage = DAMAGE_NO;
    self.solid = SOLID_NOT;

    if (enemy != world && enemy != self)
    {
        enemy.bop_kills = enemy.bop_kills + 1;
        bprint(PRINT_HIGH, strcat(enemy.netname, " eliminated ", self.netname, " (", ftos(enemy.bop_kills), "/", ftos(limit), ")\n"));

        if (enemy.bop_kills >= limit)
        {
            bprint(PRINT_HIGH, strcat("\n=== ", enemy.netname, " WINS THE FFA MATCH! ===\n"));
            localcmd("restart\n");
            return;
        }
    }

    self.think = BOP_BotRespawn;
    self.nextthink = time + 2.5;
};

// Bot AI loop: scan for targets, aim based on difficulty, shoot, and roam
void() BOP_BotThink =
{
    local entity head, best_target;
    local float best_dist, dist, diff, spread_amt, fire_delay;
    local vector aim_vec, spread;

    if (self.health <= 0)
        return;

    diff = cvar("bop_diff"); // 0=Recruit, 1=Regular, 2=Hardened, 3=Veteran
    if (diff == 0)      { spread_amt = 0.24; fire_delay = 0.45; }
    else if (diff == 1) { spread_amt = 0.15; fire_delay = 0.28; }
    else if (diff == 2) { spread_amt = 0.08; fire_delay = 0.18; }
    else                { spread_amt = 0.03; fire_delay = 0.12; }

    // 1. Scan for nearest visible target (you or other bots)
    best_target = world;
    best_dist = 1600;
    head = findradius(self.origin, 1600);
    while (head)
    {
        if (head != self && head.health > 0 && (head.flags & FL_CLIENT || head.bop_is_bot))
        {
            traceline(self.origin + '0 0 24', head.origin + '0 0 24', TRUE, self);
            if (trace_fraction == 1.0)
            {
                dist = vlen(head.origin - self.origin);
                if (dist < best_dist)
                {
                    best_dist = dist;
                    best_target = head;
                }
            }
        }
        head = head.chain;
    }

    // 2. Combat: Face target and shoot
    if (best_target != world)
    {
        aim_vec = normalize(best_target.origin - self.origin);
        self.angles = vectoangles(aim_vec);
        self.angles_x = 0;

        if (time >= self.bop_next_fire)
        {
            spread_x = (random() - 0.5) * spread_amt;
            spread_y = (random() - 0.5) * spread_amt;
            spread_z = (random() - 0.5) * (spread_amt * 0.5);

            traceline(self.origin + '0 0 24', self.origin + '0 0 24' + (aim_vec + spread) * 1600, FALSE, self);
            sound(self, CHAN_WEAPON, "weapons/m16/shoot.wav", 1, ATTN_NORM);

            if (trace_ent != world && trace_ent.takedamage)
                T_Damage(trace_ent, self, self, 22);

            self.bop_next_fire = time + fire_delay + (random() * 0.12);
        }
    }
    // 3. Roam around the map
    else if (time >= self.bop_next_move)
    {
        self.angles_y = random() * 360;
        self.bop_next_move = time + 1.5 + random() * 2.0;
    }

    walkmove(self.angles_y, 14);
    self.nextthink = time + 0.05;
};

// Spawn the chosen number of bots into the match
void() BOP_SpawnBots =
{
    local float i, total;
    local entity bot, spot;

    if (bop_bots_spawned)
        return;

    bop_bots_spawned = TRUE;
    total = BOP_GetBotCount();

    for (i = 1; i <= total; i = i + 1)
    {
        spot = BOP_GetSpawnPoint();
        bot = spawn();
        bot.classname = "bop_bot";
        bot.bop_is_bot = TRUE;
        bot.netname = BOP_GetBotName(i);
        bot.health = 100;
        bot.max_health = 100;
        bot.solid = SOLID_SLIDEBOX;
        bot.movetype = MOVETYPE_STEP;
        bot.takedamage = DAMAGE_AIM;
        bot.th_die = BOP_BotDie;

        setmodel(bot, "progs/player.mdl");
        setsize(bot, '-16 -16 -24', '16 16 32');
        setorigin(bot, spot.origin + '0 0 16');

        bot.think = BOP_BotThink;
        bot.nextthink = time + 1.0 + (i * 0.2);
    }
};
