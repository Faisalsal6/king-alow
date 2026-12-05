#include <a_samp>
#define DIALOG_REGISTER 1000
#define DIALOG_LOGIN 1001
#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x33CC66FF
#define COLOR_RED 0xE74C3CFF
#define COLOR_YELLOW 0xF1C40FFF

new DB:gDatabase;
new bool:gLoggedIn[MAX_PLAYERS];
new gCash[MAX_PLAYERS], gBank[MAX_PLAYERS], gLevel[MAX_PLAYERS], gJob[MAX_PLAYERS];
new gFaction[MAX_PLAYERS], bool:gOnDuty[MAX_PLAYERS];
new gLastPayday[MAX_PLAYERS];

stock SafeName(playerid, dest[], size)
{
    GetPlayerName(playerid, dest, size);
    for (new i = 0; dest[i] != '\0'; i++)
    {
        if (!((dest[i] >= 'a' && dest[i] <= 'z') || (dest[i] >= 'A' && dest[i] <= 'Z') ||
            (dest[i] >= '0' && dest[i] <= '9') || dest[i] == '_')) dest[i] = '_';
    }
    return 1;
}

stock SaveAccount(playerid)
{
    if (!gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "UPDATE accounts SET cash=%d, bank=%d, level=%d, job=%d WHERE name='%s'",
        gCash[playerid], gBank[playerid], gLevel[playerid], gJob[playerid], name);
    new DBResult:result = db_query(gDatabase, query);
    db_free_result(result);
    new factionQuery[160];
    format(factionQuery, sizeof factionQuery,
        "UPDATE rp_profiles SET faction=%d WHERE name='%s'", gFaction[playerid], name);
    new DBResult:factionResult = db_query(gDatabase, factionQuery);
    db_free_result(factionResult);
    return 1;
}

stock LoadFaction(playerid)
{
    new name[MAX_PLAYER_NAME + 1], query[160];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT faction FROM rp_profiles WHERE name='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (db_num_rows(result) > 0)
        db_get_field_assoc_int(result, "faction", gFaction[playerid]);
    db_free_result(result);
    return 1;
}

stock ShowAccountDialog(playerid)
{
    new name[MAX_PLAYER_NAME + 1], query[192];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT password FROM accounts WHERE name='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (db_num_rows(result) > 0)
        ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD, "REPUBLIK ROLEPLAY - Login",
            "Akun ditemukan. Masukkan password:", "Login", "Keluar");
    else
        ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD, "REPUBLIK ROLEPLAY - Registrasi",
            "Buat password akun (minimal 6 karakter):", "Daftar", "Keluar");
    db_free_result(result);
    return 1;
}

stock LoadAccount(playerid)
{
    new name[MAX_PLAYER_NAME + 1], query[192];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT cash, bank, level, job FROM accounts WHERE name='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (db_num_rows(result) > 0)
    {
        db_get_field_assoc_int(result, "cash", gCash[playerid]);
        db_get_field_assoc_int(result, "bank", gBank[playerid]);
        db_get_field_assoc_int(result, "level", gLevel[playerid]);
        db_get_field_assoc_int(result, "job", gJob[playerid]);
    }
    db_free_result(result);
    return 1;
}

stock SpawnCitizen(playerid)
{
    SetSpawnInfo(playerid, 0, 60, 1685.0, -2240.0, 13.5, 180.0, 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText("REPUBLIK ROLEPLAY | Indonesia");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(1);
    SetWorldTime(12);
    SetWeather(10);
    UsePlayerPedAnims();

    gDatabase = db_open("republic.db");
    if (gDatabase == DB:0)
    {
        print("[DATABASE] Gagal membuka republic.db!");
        SendRconCommand("exit");
        return 1;
    }
    new DBResult:result = db_query(gDatabase,
        "CREATE TABLE IF NOT EXISTS accounts (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, password TEXT NOT NULL, cash INTEGER NOT NULL DEFAULT 500, bank INTEGER NOT NULL DEFAULT 5000, level INTEGER NOT NULL DEFAULT 1, job INTEGER NOT NULL DEFAULT 0)");
    db_free_result(result);
    result = db_query(gDatabase,
        "CREATE TABLE IF NOT EXISTS rp_profiles (name TEXT PRIMARY KEY, faction INTEGER NOT NULL DEFAULT 0)");
    db_free_result(result);
    result = db_query(gDatabase,
        "CREATE TABLE IF NOT EXISTS houses (id INTEGER PRIMARY KEY, price INTEGER NOT NULL, owner TEXT NOT NULL DEFAULT '')");
    db_free_result(result);
    result = db_query(gDatabase,
        "CREATE TABLE IF NOT EXISTS businesses (id INTEGER PRIMARY KEY, price INTEGER NOT NULL, owner TEXT NOT NULL DEFAULT '')");
    db_free_result(result);
    print("[REPUBLIK ROLEPLAY] Gamemode aktif. SQLite, profil, properti siap.");
    return 1;
}

public OnGameModeExit()
{
    for (new i = 0; i < MAX_PLAYERS; i++) SaveAccount(i);
    if (gDatabase != DB:0) db_close(gDatabase);
    return 1;
}

public OnPlayerConnect(playerid)
{
    gLoggedIn[playerid] = false;
    gCash[playerid] = 500;
    gBank[playerid] = 5000;
    gLevel[playerid] = 1;
    gJob[playerid] = 0;
    gFaction[playerid] = 0;
    gOnDuty[playerid] = false;
    gLastPayday[playerid] = 0;
    new name[MAX_PLAYER_NAME + 1];
    GetPlayerName(playerid, name, sizeof name);
    for (new i = 0; name[i] != '\0'; i++)
    {
        if (!((name[i] >= 'a' && name[i] <= 'z') || (name[i] >= 'A' && name[i] <= 'Z') ||
            (name[i] >= '0' && name[i] <= '9') || name[i] == '_'))
        {
            SendClientMessage(playerid, COLOR_RED, "Nickname hanya boleh huruf, angka, dan underscore (_)."); 
            Kick(playerid);
            return 1;
        }
    }
    SendClientMessage(playerid, COLOR_GREEN, "Selamat datang di REPUBLIK ROLEPLAY - Roleplay Indonesia!");
    ShowAccountDialog(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    SaveAccount(playerid);
    gLoggedIn[playerid] = false;
    return 1;
}

public OnPlayerSpawn(playerid)
{
    if (!gLoggedIn[playerid]) return 1;
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, gCash[playerid]);
    SetPlayerScore(playerid, gLevel[playerid]);
    SetPlayerColor(playerid, COLOR_WHITE);
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused listitem
    if (!response)
    {
        if (dialogid == DIALOG_REGISTER || dialogid == DIALOG_LOGIN) Kick(playerid);
        return 1;
    }
    if (dialogid == DIALOG_REGISTER)
    {
        if (strlen(inputtext) < 6)
        {
            ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD, "REPUBLIK ROLEPLAY - Registrasi",
                "Password minimal 6 karakter. Coba lagi:", "Daftar", "Keluar");
            return 1;
        }
        new name[MAX_PLAYER_NAME + 1], hash[65], query[256];
        SafeName(playerid, name, sizeof name);
        SHA256_PassHash(inputtext, name, hash, sizeof hash);
        format(query, sizeof query, "INSERT INTO accounts (name,password,cash,bank,level,job) VALUES ('%s','%s',500,5000,1,0)", name, hash);
        new DBResult:result = db_query(gDatabase, query);
        db_free_result(result);
        new profileQuery[160];
        format(profileQuery, sizeof profileQuery, "INSERT OR IGNORE INTO rp_profiles (name,faction) VALUES ('%s',0)", name);
        new DBResult:profileResult = db_query(gDatabase, profileQuery);
        db_free_result(profileResult);
        gLoggedIn[playerid] = true;
        LoadAccount(playerid);
        LoadFaction(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Registrasi berhasil. Selamat bermain!");
        SpawnCitizen(playerid);
        return 1;
    }
    if (dialogid == DIALOG_LOGIN)
    {
        new name[MAX_PLAYER_NAME + 1], hash[65], stored[65], query[192];
        SafeName(playerid, name, sizeof name);
        SHA256_PassHash(inputtext, name, hash, sizeof hash);
        format(query, sizeof query, "SELECT password FROM accounts WHERE name='%s' LIMIT 1", name);
        new DBResult:result = db_query(gDatabase, query);
        if (db_num_rows(result) > 0) db_get_field_assoc(result, "password", stored, sizeof stored);
        db_free_result(result);
        if (!strcmp(hash, stored, false))
        {
            new profileQuery[160];
            format(profileQuery, sizeof profileQuery, "INSERT OR IGNORE INTO rp_profiles (name,faction) VALUES ('%s',0)", name);
            new DBResult:profileResult = db_query(gDatabase, profileQuery);
            db_free_result(profileResult);
            gLoggedIn[playerid] = true;
            LoadAccount(playerid);
            LoadFaction(playerid);
            SendClientMessage(playerid, COLOR_GREEN, "Login berhasil. Selamat bermain!");
            SpawnCitizen(playerid);
        }
        else
            ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD, "REPUBLIK ROLEPLAY - Login",
                "Password salah. Masukkan kembali:", "Login", "Keluar");
        return 1;
    }
    return 0;
}

public OnPlayerText(playerid, text[])
{
    #pragma unused text
    if (!gLoggedIn[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Login terlebih dahulu untuk menggunakan chat.");
        return 0;
    }
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!gLoggedIn[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Login terlebih dahulu.");
        return 1;
    }
    if (!strcmp(cmdtext, "/bank", true))
    {
        new msg[96];
        format(msg, sizeof msg, "Saldo bank kamu: $%d | Uang tunai: $%d", gBank[playerid], gCash[playerid]);
        SendClientMessage(playerid, COLOR_GREEN, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/deposit", true))
    {
        if (gCash[playerid] < 100) return SendClientMessage(playerid, COLOR_RED, "Minimal deposit $100."), 1;
        gCash[playerid] -= 100; gBank[playerid] += 100;
        ResetPlayerMoney(playerid); GivePlayerMoney(playerid, gCash[playerid]);
        SaveAccount(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Berhasil deposit $100 ke rekening bank.");
        return 1;
    }
    if (!strcmp(cmdtext, "/withdraw", true))
    {
        if (gBank[playerid] < 100) return SendClientMessage(playerid, COLOR_RED, "Saldo bank tidak cukup."), 1;
        gBank[playerid] -= 100; gCash[playerid] += 100;
        ResetPlayerMoney(playerid); GivePlayerMoney(playerid, gCash[playerid]);
        SaveAccount(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Berhasil menarik $100 dari bank.");
        return 1;
    }
    if (!strcmp(cmdtext, "/applypolice", true))
    {
        if (gFaction[playerid] != 0) return SendClientMessage(playerid, COLOR_RED, "Kamu sudah terdaftar dalam fraksi."), 1;
        gFaction[playerid] = 1; SaveAccount(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Pendaftaran Polisi diterima (mode pengembangan).");
        return 1;
    }
    if (!strcmp(cmdtext, "/applyems", true))
    {
        if (gFaction[playerid] != 0) return SendClientMessage(playerid, COLOR_RED, "Kamu sudah terdaftar dalam fraksi."), 1;
        gFaction[playerid] = 2; SaveAccount(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Pendaftaran EMS diterima (mode pengembangan).");
        return 1;
    }
    if (!strcmp(cmdtext, "/applymechanic", true))
    {
        if (gFaction[playerid] != 0) return SendClientMessage(playerid, COLOR_RED, "Kamu sudah terdaftar dalam fraksi."), 1;
        gFaction[playerid] = 3; SaveAccount(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Pendaftaran Mekanik diterima (mode pengembangan).");
        return 1;
    }
    if (!strcmp(cmdtext, "/duty", true))
    {
        if (gFaction[playerid] == 0) return SendClientMessage(playerid, COLOR_RED, "Kamu belum bergabung dengan fraksi."), 1;
        gOnDuty[playerid] = !gOnDuty[playerid];
        SendClientMessage(playerid, COLOR_GREEN, gOnDuty[playerid] ? ("Kamu sekarang bertugas.") : ("Kamu selesai bertugas."));
        return 1;
    }
    if (!strcmp(cmdtext, "/faction", true))
    {
        new msg[96];
        format(msg, sizeof msg, "Fraksi kamu: %s | Status: %s",
            gFaction[playerid] == 1 ? ("Polisi") : (gFaction[playerid] == 2 ? ("EMS") : (gFaction[playerid] == 3 ? ("Mekanik") : ("Warga"))),
            gOnDuty[playerid] ? ("On Duty") : ("Off Duty"));
        SendClientMessage(playerid, COLOR_GREEN, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/houseinfo", true))
    {
        SendClientMessage(playerid, COLOR_YELLOW, "Properti: sistem rumah sedang tahap awal. Lokasi pengembangan: Los Santos.");
        SendClientMessage(playerid, COLOR_WHITE, "Database tabel houses sudah disiapkan untuk fitur kepemilikan berikutnya.");
        return 1;
    }
    if (!strcmp(cmdtext, "/businessinfo", true))
    {
        SendClientMessage(playerid, COLOR_YELLOW, "Bisnis: sistem bisnis sedang tahap awal.");
        SendClientMessage(playerid, COLOR_WHITE, "Database tabel businesses sudah disiapkan untuk fitur kepemilikan berikutnya.");
        return 1;
    }
    if (!strcmp(cmdtext, "/help", true))
    {
        SendClientMessage(playerid, COLOR_YELLOW, "=== BANTUAN REPUBLIK ROLEPLAY ===");
        SendClientMessage(playerid, COLOR_WHITE, "/stats /kerja /ambilgaji /bank /deposit /withdraw");
        SendClientMessage(playerid, COLOR_WHITE, "/applypolice /applyems /applymechanic /duty /faction");
        SendClientMessage(playerid, COLOR_WHITE, "/houseinfo /businessinfo");
        return 1;
    }
    if (!strcmp(cmdtext, "/stats", true))
    {
        new msg[144];
        format(msg, sizeof msg, "Level: %d | Cash: $%d | Bank: $%d | Job: %s",
            gLevel[playerid], gCash[playerid], gBank[playerid], gJob[playerid] == 1 ? ("Pekerja umum") : ("Belum ada"));
        SendClientMessage(playerid, COLOR_GREEN, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/kerja", true))
    {
        if (gJob[playerid] == 0) gJob[playerid] = 1;
        SendClientMessage(playerid, COLOR_GREEN, "Pekerjaan aktif: Pekerja umum. Gunakan /ambilgaji.");
        SaveAccount(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/ambilgaji", true))
    {
        if (gJob[playerid] == 0)
        {
            SendClientMessage(playerid, COLOR_RED, "Kamu belum bekerja. Gunakan /kerja.");
            return 1;
        }
        gCash[playerid] += 250;
        GivePlayerMoney(playerid, 250);
        SendClientMessage(playerid, COLOR_GREEN, "Gaji $250 diterima!");
        SaveAccount(playerid);
        return 1;
    }
    return 0;
}
