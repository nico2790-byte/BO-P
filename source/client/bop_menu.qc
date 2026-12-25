// ==========================================
// BOT OPS: PORTABLE - BO1 COMBAT TRAINING MENU
// ==========================================

var float bop_menu_active = TRUE;
var float bop_menu_page = 0;   // 0=Main, 1=Create-a-Class, 2=Bot Settings, 3=Map Settings
var float bop_cursor = 0;

// Menu State Values
var float bop_class_primary = 0;   // 0=Commando, 1=MP5K, 2=L96A1, 3=AK-47
var float bop_class_secondary = 0; // 0=Python, 1=CZ75, 2=M1911
var float bop_class_perk = 0;      // 0=Sleight of Hand, 1=Lightweight, 2=Steady Aim

var float bop_bot_count = 6;       // 2 to 11 bots
var float bop_bot_diff = 1;        // 0=Recruit, 1=Regular, 2=Hardened, 3=Veteran

var float bop_map_idx = 0;         // 0..6 (7 maps total)
var float bop_score_idx = 1;       // 0=15, 1=30, 2=50, 3=100

string(float idx) BOP_GetPrimaryName =
{
    if (idx == 0) return "COMMANDO (ASSAULT)";
    if (idx == 1) return "MP5K (SMG)";
    if (idx == 2) return "L96A1 (SNIPER)";
    return "AK-47 (ASSAULT)";
};

string(float idx) BOP_GetSecondaryName =
{
    if (idx == 0) return "PYTHON REVOLVER";
    if (idx == 1) return "CZ75 AUTO";
    return "M1911 PISTOL";
};

string(float idx) BOP_GetPerkName =
{
    if (idx == 0) return "SLEIGHT OF HAND (FAST RELOAD)";
    if (idx == 1) return "LIGHTWEIGHT (FAST SPRINT)";
    return "STEADY AIM (TIGHT HIPFIRE)";
};

string(float idx) BOP_GetDiffName =
{
    if (idx == 0) return "RECRUIT";
    if (idx == 1) return "REGULAR";
    if (idx == 2) return "HARDENED";
    return "VETERAN";
};

string(float idx) BOP_GetMapName =
{
    if (idx == 0) return "NACHT DER UNTOTEN (ndu)";
    if (idx == 1) return "WAREHOUSE (warehouse)";
    if (idx == 2) return "NUKETOWN (bop_nuketown)";
    if (idx == 3) return "SUMMIT (bop_summit)";
    if (idx == 4) return "DUST 2 (bop_dust2)";
    if (idx == 5) return "HIJACKED (bop_hijacked)";
    return "SHIPMENT (bop_shipment)";
};

float(float idx) BOP_GetScoreVal =
{
    if (idx == 0) return 15;
    if (idx == 1) return 30;
    if (idx == 2) return 50;
    return 100;
};

// Helper to draw a single selectable menu row
void(vector pos, string label, float row_idx) BOP_DrawRow =
{
    local vector col;
    local string prefix;

    if (bop_cursor == row_idx)
    {
        col = '1 0.75 0.15'; // BO1 Gold highlight
        prefix = "> ";
        drawfill(pos - '6 2 0', [360, 14], '1 0.75 0.15', 0.18, 0);
    }
    else
    {
        col = '0.9 0.9 0.9';
        prefix = "  ";
    }

    drawstring(pos, strcat(prefix, label), '9 9 0', col, 1, 0);
};

// Main Render Function (Call inside CSQC_UpdateView)
void(float w, float h) BOP_RenderMenu =
{
    local vector base;
    if (!bop_menu_active)
        return;

    // Dark tactical backdrop
    drawfill([0, 0], [w, h], '0.03 0.03 0.04', 0.88, 0);
    base = [w * 0.12, h * 0.18];

    // Header
    drawstring(base, "BOT OPS: PORTABLE // COMBAT TRAINING", '12 12 0', '1 0.75 0.15', 1, 0);
    drawstring(base + '0 18 0', "FREE-FOR-ALL LOBBY", '8 8 0', '0.6 0.6 0.65', 1, 0);

    if (bop_menu_page == 0) // MAIN LOBBY MENU
    {
        BOP_DrawRow(base + '0 45 0', "START MATCH", 0);
        BOP_DrawRow(base + '0 65 0', "CREATE-A-CLASS", 1);
        BOP_DrawRow(base + '0 85 0', strcat("BOT SETTINGS (", ftos(bop_bot_count), " BOTS - ", BOP_GetDiffName(bop_bot_diff), ")"), 2);
        BOP_DrawRow(base + '0 105 0', strcat("MAP SETTINGS (", BOP_GetMapName(bop_map_idx), ")"), 3);
    }
    else if (bop_menu_page == 1) // CREATE-A-CLASS
    {
        drawstring(base + '0 32 0', "[ CREATE-A-CLASS ]", '9 9 0', '1 0.75 0.15', 1, 0);
        BOP_DrawRow(base + '0 52 0', strcat("PRIMARY:   ", BOP_GetPrimaryName(bop_class_primary)), 0);
        BOP_DrawRow(base + '0 72 0', strcat("SECONDARY: ", BOP_GetSecondaryName(bop_class_secondary)), 1);
        BOP_DrawRow(base + '0 92 0', strcat("PERK:      ", BOP_GetPerkName(bop_class_perk)), 2);
        BOP_DrawRow(base + '0 120 0', "< BACK TO LOBBY", 3);
    }
    else if (bop_menu_page == 2) // BOT SETTINGS
    {
        drawstring(base + '0 32 0', "[ BOT SETTINGS ]", '9 9 0', '1 0.75 0.15', 1, 0);
        BOP_DrawRow(base + '0 52 0', strcat("ENEMY BOTS: ", ftos(bop_bot_count)), 0);
        BOP_DrawRow(base + '0 72 0', strcat("DIFFICULTY: ", BOP_GetDiffName(bop_bot_diff)), 1);
        BOP_DrawRow(base + '0 100 0', "< BACK TO LOBBY", 2);
    }
    else if (bop_menu_page == 3) // MAP & RULES SETTINGS
    {
        drawstring(base + '0 32 0', "[ MAP SETTINGS ]", '9 9 0', '1 0.75 0.15', 1, 0);
        BOP_DrawRow(base + '0 52 0', strcat("MAP:         ", BOP_GetMapName(bop_map_idx)), 0);
        BOP_DrawRow(base + '0 72 0', strcat("SCORE LIMIT: ", ftos(BOP_GetScoreVal(bop_score_idx)), " KILLS"), 1);
        BOP_DrawRow(base + '0 100 0', "< BACK TO LOBBY", 2);
    }

    drawstring([base_x, h * 0.85], "[UP/DOWN] NAVIGATE   [A] SELECT / CYCLE   [B] BACK", '8 8 0', '0.7 0.7 0.7', 1, 0);
};

void() BOP_LaunchMatch =
{
    local string mapcmd;

    // Push all menu settings into server cvars
    localcmd(strcat("seta bop_primary ", ftos(bop_class_primary), "\n"));
    localcmd(strcat("seta bop_secondary ", ftos(bop_class_secondary), "\n"));
    localcmd(strcat("seta bop_perk ", ftos(bop_class_perk), "\n"));
    localcmd(strcat("seta bop_bots ", ftos(bop_bot_count), "\n"));
    localcmd(strcat("seta bop_diff ", ftos(bop_bot_diff), "\n"));
    localcmd(strcat("seta bop_scorelimit ", ftos(BOP_GetScoreVal(bop_score_idx)), "\n"));

    bop_menu_active = FALSE;

    if (bop_map_idx == 0) mapcmd = "map ndu\n";
    else if (bop_map_idx == 1) mapcmd = "map warehouse\n";
    else if (bop_map_idx == 2) mapcmd = "map bop_nuketown\n";
    else if (bop_map_idx == 3) mapcmd = "map bop_summit\n";
    else if (bop_map_idx == 4) mapcmd = "map bop_dust2\n";
    else if (bop_map_idx == 5) mapcmd = "map bop_hijacked\n";
    else mapcmd = "map bop_shipment\n";

    localcmd(mapcmd);
};

// Call inside CSQC_InputEvent when bop_menu_active == TRUE
float(float evtype, float scanx, float chary, float devid) BOP_MenuInput =
{
    local float max_rows;
    if (!bop_menu_active || evtype != IE_KEYDOWN)
        return FALSE;

    if (bop_menu_page == 0 || bop_menu_page == 1)
        max_rows = 4;
    else
        max_rows = 3;

    // Navigate Up / Down (Keyboard arrows + Switch D-Pad & Left Stick)
    if (scanx == K_UPARROW || scanx == K_GP_DPAD_UP || scanx == K_GP_LTHUMB_UP)
    {
        bop_cursor = bop_cursor - 1;
        if (bop_cursor < 0) bop_cursor = max_rows - 1;
        return TRUE;
    }
    if (scanx == K_DOWNARROW || scanx == K_GP_DPAD_DOWN || scanx == K_GP_LTHUMB_DOWN)
    {
        bop_cursor = bop_cursor + 1;
        if (bop_cursor >= max_rows) bop_cursor = 0;
        return TRUE;
    }

    // Back button (B / Escape)
    if (scanx == K_ESCAPE || scanx == K_GP_B)
    {
        if (bop_menu_page > 0)
        {
            bop_menu_page = 0;
            bop_cursor = 0;
        }
        return TRUE;
    }

    // Select / Cycle Option (Enter / A button)
    if (scanx == K_ENTER || scanx == K_GP_A)
    {
        if (bop_menu_page == 0)
        {
            if (bop_cursor == 0) BOP_LaunchMatch();
            else { bop_menu_page = bop_cursor; bop_cursor = 0; }
        }
        else if (bop_menu_page == 1) // Create-a-Class
        {
            if (bop_cursor == 0) bop_class_primary = (bop_class_primary + 1) & 3;
            else if (bop_cursor == 1) bop_class_secondary = (bop_class_secondary + 1) % 3;
            else if (bop_cursor == 2) bop_class_perk = (bop_class_perk + 1) % 3;
            else { bop_menu_page = 0; bop_cursor = 0; }
        }
        else if (bop_menu_page == 2) // Bot Settings
        {
            if (bop_cursor == 0) { bop_bot_count = bop_bot_count + 1; if (bop_bot_count > 11) bop_bot_count = 2; }
            else if (bop_cursor == 1) bop_bot_diff = (bop_bot_diff + 1) & 3;
            else { bop_menu_page = 0; bop_cursor = 0; }
        }
        else if (bop_menu_page == 3) // Map Settings
        {
            if (bop_cursor == 0) bop_map_idx = (bop_map_idx + 1) % 7;
            else if (bop_cursor == 1) bop_score_idx = (bop_score_idx + 1) & 3;
            else { bop_menu_page = 0; bop_cursor = 0; }
        }
        return TRUE;
    }

    return FALSE;
};
