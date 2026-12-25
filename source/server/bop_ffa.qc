// ==========================================
// BOT OPS: PORTABLE (BO:P) - FFA BOTS & RULES
// ==========================================

float bop_bots_spawned;
.float bop_kills;
.float bop_deaths;
.float bop_is_bot;
.float bop_next_fire;
.float bop_next_move;

void() BOP_BotThink;
void() BOP_BotRespawn;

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

void() BOP_BotDie =
{
    local float limit;
    local entity killer;
    local string msg;
    limit = BOP_GetScoreLimit();
    killer = self.enemy;

    self.bop_deaths = self.bop_deaths + 1;
    self.deadflag = DEAD_DEAD;
    self.takedamage = DAMAGE_NO;
    self.solid = SOLID_NOT;

    if (killer != world && killer != self)
    {
        killer.bop_kills = killer.bop_kills + 1;
        msg = strcat(killer.netname, " eliminated ");
        msg = strcat(msg, self.netname);
        msg = strcat(msg, " (");
        msg = strcat(msg, ftos(killer.bop_kills));
        msg = strcat(msg, "/");
        msg = strcat(msg, ftos(limit));
        msg = strcat(msg, ")\n");
        bprint(PRINT_HIGH, msg);

        if (killer.bop_kills >= limit)
        {
            msg = strcat("\n=== ", killer.netname);
            msg = strcat(msg, " WINS THE FFA MATCH! ===\n");
            bprint(PRINT_HIGH, msg);
            localcmd("restart\n");
            return;
        }
    }

    self.think = BOP_BotRespawn;
    self.nextthink = time + 2.5;
};

void(entity targ, entity attacker, float dmg) BOP_ApplyDamage =
{
    local entity oself;
    if (targ == world || targ.health <= 0)
        return;

    targ.enemy = attacker;
    targ.health = targ.health - dmg;

    if (targ.health <= 0)
    {
        targ.health = 0;
        if (targ.th_die)
        {
            oself = self;
            self = targ;
            self.th_die();
            self = oself;
        }
    }
};

void() BOP_BotThink =
{
    local entity head, best_target;
    local float best_dist, dist, diff, spread_amt, fire_delay;
    local vector aim_vec, spread;

    if (self.health <= 0)
        return;

    diff = cvar("bop_diff");
    if (diff == 0)      { spread_amt = 0.24; fire_delay = 0.45; }
    else if (diff == 1) { spread_amt = 0.15; fire_delay = 0.28; }
    else if (diff == 2) { spread_amt = 0.08; fire_delay = 0.18; }
    else                { spread_amt = 0.03; fire_delay = 0.12; }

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
            sound(self, CHAN_WEAPON, "sounds/weapons/colt/shoot.wav", 1, ATTN_NORM);

            if (trace_ent != world && trace_ent.takedamage)
                BOP_ApplyDamage(trace_ent, self, 22);

            self.bop_next_fire = time + fire_delay + (random() * 0.12);
        }
    }
    else if (time >= self.bop_next_move)
    {
        self.angles_y = random() * 360;
        self.bop_next_move = time + 1.5 + random() * 2.0;
    }

    walkmove(self.angles_y, 14);
    self.nextthink = time + 0.05;
};

void() BOP_SpawnBots =
{
    local float i, total;
    local entity bot, spot;

    if (bop_bots_spawned)
        return;

    bop_bots_spawned = TRUE;
    precache_model("models/ai/zfull.mdl");
    precache_sound("sounds/weapons/colt/shoot.wav");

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

        setmodel(bot, "models/ai/zfull.mdl");
        setsize(bot, '-16 -16 -24', '16 16 32');
        setorigin(bot, spot.origin + '0 0 16');

        bot.think = BOP_BotThink;
        bot.nextthink = time + 1.0 + (i * 0.2);
    }
};
