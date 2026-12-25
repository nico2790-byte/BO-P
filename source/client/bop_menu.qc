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

    if (bop_map_idx == 0)
        mapcmd = "map ndu\n";
    else
        mapcmd = "map warehouse\n";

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

    // Navigate Up / Down (Keyboard arrows + Switch D-Pad)
    if (scanx == K_UPARROW || scanx == K_JOY_UP)
    {
        bop_cursor = bop_cursor - 1;
        if (bop_cursor < 0) bop_cursor = max_rows - 1;
        return TRUE;
    }
    if (scanx == K_DOWNARROW || scanx == K_JOY_DOWN)
    {
        bop_cursor = bop_cursor + 1;
        if (bop_cursor >= max_rows) bop_cursor = 0;
        return TRUE;
    }

    // Back button (B / Escape)
    if (scanx == K_ESCAPE || scanx == K_JOY1)
    {
        if (bop_menu_page > 0)
        {
            bop_menu_page = 0;
            bop_cursor = 0;
        }
        return TRUE;
    }

    // Select / Cycle Option (Enter / A button)
    if (scanx == K_ENTER || scanx == K_JOY2)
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
            if (bop_cursor == 0) bop_map_idx = (bop_map_idx + 1) % 2;
            else if (bop_cursor == 1) bop_score_idx = (bop_score_idx + 1) & 3;
            else { bop_menu_page = 0; bop_cursor = 0; }
        }
        return TRUE;
    }

    return FALSE;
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

    if (bop_map_idx == 0)
        mapcmd = "map ndu\n";
    else
        mapcmd = "map warehouse\n";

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

    // Navigate Up / Down (Keyboard arrows + Switch D-Pad)
    if (scanx == K_UPARROW || scanx == K_JOY_UP)
    {
        bop_cursor = bop_cursor - 1;
        if (bop_cursor < 0) bop_cursor = max_rows - 1;
        return TRUE;
    }
    if (scanx == K_DOWNARROW || scanx == K_JOY_DOWN)
    {
        bop_cursor = bop_cursor + 1;
        if (bop_cursor >= max_rows) bop_cursor = 0;
        return TRUE;
    }

    // Back button (B / Escape)
    if (scanx == K_ESCAPE || scanx == K_JOY1)
    {
        if (bop_menu_page > 0)
        {
            bop_menu_page = 0;
            bop_cursor = 0;
        }
        return TRUE;
    }

    // Select / Cycle Option (Enter / A button)
    if (scanx == K_ENTER || scanx == K_JOY2)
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
            if (bop_cursor == 0) bop_map_idx = (bop_map_idx + 1) % 2;
            else if (bop_cursor == 1) bop_score_idx = (bop_score_idx + 1) & 3;
            else { bop_menu_page = 0; bop_cursor = 0; }
        }
        return TRUE;
    }

    return FALSE;
};
