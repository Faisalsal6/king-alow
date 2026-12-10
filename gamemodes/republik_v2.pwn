#include <a_samp>

/*
 * REPUBLIK ROLEPLAY V2
 * Build gate: compile and regression checks must pass before deployment.
 * Clean-room foundation: account authentication, character creation,
 * persistent character data, spawn selection and basic RP commands.
 * Reuses the existing SQLite account and character tables. No legacy rows
 * are deleted; new code is isolated in this V2 entrypoint.
 */

#define SERVER_NAME             "REPUBLIK ROLEPLAY"
#define SERVER_VERSION          "2.0.0-foundation"
#define COLOR_WHITE             0xFFFFFFFF
#define COLOR_GREEN             0x55DDAAFF
#define COLOR_RED               0xE85D5DFF
#define COLOR_YELLOW            0xF4D35EFF
#define COLOR_BLUE              0x48A9E6FF

#define DIALOG_ACCOUNT          (2100)
#define DIALOG_REGISTER         (2101)
#define DIALOG_LOGIN            (2102)
#define DIALOG_CHARACTER_NAME   (2103)
#define DIALOG_CHARACTER_AGE    (2104)
#define DIALOG_CHARACTER_GENDER (2105)
#define DIALOG_SPAWN            (2106)

#define SPAWN_LS_X              (1685.0)
#define SPAWN_LS_Y              (-2240.0)
#define SPAWN_LS_Z              (13.5)
#define SPAWN_LS_A              (180.0)

new DB:gDatabase = DB:0;
new bool:gAuthenticated[MAX_PLAYERS];
new bool:gHasCharacter[MAX_PLAYERS];
new bool:gDialogVisible[MAX_PLAYERS];
new gDialogTimer[MAX_PLAYERS];
new gLoginAttempts[MAX_PLAYERS];
new gCharacterAge[MAX_PLAYERS];
new gCash[MAX_PLAYERS];
new gBank[MAX_PLAYERS];
new gCharacterGender[MAX_PLAYERS];
new gCharacterSkin[MAX_PLAYERS];
new gCharacterName[MAX_PLAYERS][25];
new gSpawnChoice[MAX_PLAYERS];

forward DelayedAccountDialog(playerid);

stock bool:IsValidAccountName(const name[])
{
    new length = strlen(name);
    if (length < 3 || length > MAX_PLAYER_NAME) return false;
    for (new i = 0; i < length; i++)
    {
        if ((name[i] >= 'a' && name[i] <= 'z') ||
            (name[i] >= 'A' && name[i] <= 'Z') ||
            (name[i] >= '0' && name[i] <= '9') || name[i] == '_') continue;
        return false;
    }
    return true;
}

stock bool:IsValidCharacterName(const name[])
{
    new length = strlen(name), letters;
    if (length < 3 || length > 24) return false;
    for (new i = 0; i < length; i++)
    {
        if ((name[i] >= 'a' && name[i] <= 'z') ||
            (name[i] >= 'A' && name[i] <= 'Z'))
        {
            letters++;
            continue;
        }
        if (name[i] == ' ' && i > 0 && name[i - 1] != ' ') continue;
        return false;
    }
    return letters >= 3 && name[length - 1] != ' ';
}

stock ParsePositiveAmount(const value[])
{
    new length = strlen(value), amount;
    if (length < 1 || length > 10) return -1;
    for (new i = 0; i < length; i++)
    {
        if (value[i] < '0' || value[i] > '9') return -1;
        amount = (amount * 10) + (value[i] - '0');
        if (amount > 1000000000) return -1;
    }
    return amount > 0 ? amount : -1;
}

stock bool:DatabaseReady()
{
    return gDatabase != DB:0;
}

stock bool:ExecuteDDL(query[])
{
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return false;
    db_free_result(result);
    return true;
}

stock ShowAccountDialog(playerid)
{
    if (!IsPlayerConnected(playerid) || gAuthenticated[playerid] || gDialogVisible[playerid]) return 0;
    if (!DatabaseReady())
    {
        SendClientMessage(playerid, COLOR_RED, "[DATABASE] Database belum siap. Login ditahan demi keamanan.");
        return 0;
    }

    new name[MAX_PLAYER_NAME + 1], query[160];
    GetPlayerName(playerid, name, sizeof name);
    if (!IsValidAccountName(name))
    {
        SendClientMessage(playerid, COLOR_RED, "Nickname hanya boleh berisi huruf, angka, dan underscore (3-24 karakter).");
        Kick(playerid);
        return 0;
    }

    format(query, sizeof query, "SELECT id FROM accounts WHERE name='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "[DATABASE] Gagal memeriksa akun. Silakan coba kembali.");
        return 0;
    }

    new bool:accountExists = db_num_rows(result) > 0;
    db_free_result(result);

    new title[96], body[256];
    format(title, sizeof title, "{48A9E6}%s {FFFFFF}| {F4D35E}AKUN", SERVER_NAME);
    if (accountExists)
    {
        format(body, sizeof body, "Selamat datang kembali, {48A9E6}%s{FFFFFF}.\nMasukkan password akun untuk melanjutkan.", name);
        gDialogVisible[playerid] = true;
        return ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD, title, body, "LOGIN", "KELUAR");
    }

    format(body, sizeof body, "Halo, {48A9E6}%s{FFFFFF}!\nAkun belum terdaftar.\n\nBuat password baru (8-64 karakter).", name);
    new shown = ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD, title, body, "DAFTAR", "KELUAR");
    gDialogVisible[playerid] = (shown != 0);
    return shown;
}

stock ScheduleAccountDialog(playerid, delay = 1200)
{
    if (!IsPlayerConnected(playerid) || gAuthenticated[playerid] || gDialogVisible[playerid]) return 0;
    if (gDialogTimer[playerid]) KillTimer(gDialogTimer[playerid]);
    gDialogTimer[playerid] = SetTimerEx("DelayedAccountDialog", delay, false, "i", playerid);
    return gDialogTimer[playerid] != 0;
}

public DelayedAccountDialog(playerid)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS) return 0;
    gDialogTimer[playerid] = 0;
    if (!IsPlayerConnected(playerid) || gAuthenticated[playerid]) return 0;
    return ShowAccountDialog(playerid);
}

stock ShowCharacterNameDialog(playerid)
{
    gDialogVisible[playerid] = true;
    return ShowPlayerDialog(playerid, DIALOG_CHARACTER_NAME, DIALOG_STYLE_INPUT,
        "{48A9E6}REPUBLIK ROLEPLAY {FFFFFF}| IDENTITAS",
        "Masukkan nama karakter roleplay.\nContoh: Budi Santoso\n\n3-24 huruf, gunakan spasi antar nama.",
        "LANJUT", "KELUAR");
}

stock ShowSpawnDialog(playerid)
{
    gDialogVisible[playerid] = true;
    return ShowPlayerDialog(playerid, DIALOG_SPAWN, DIALOG_STYLE_LIST,
        "{48A9E6}REPUBLIK ROLEPLAY {FFFFFF}| LOKASI AWAL",
        "Bandara Los Santos\nBalai Kota Los Santos",
        "PILIH", "KELUAR");
}

stock LoadCharacter(playerid)
{
    new account[MAX_PLAYER_NAME + 1], query[192], field[32];
    GetPlayerName(playerid, account, sizeof account);
    format(query, sizeof query, "SELECT fullname,age,gender,skin FROM rp_characters WHERE account='%s' LIMIT 1", account);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    if (!db_num_rows(result))
    {
        db_free_result(result);
        gHasCharacter[playerid] = false;
        return 1;
    }

    db_get_field_assoc(result, "fullname", gCharacterName[playerid], 25);
    gCharacterAge[playerid] = db_get_field_assoc_int(result, "age");
    gCharacterGender[playerid] = db_get_field_assoc_int(result, "gender");
    gCharacterSkin[playerid] = db_get_field_assoc_int(result, "skin");
    db_free_result(result);

    if (gCharacterAge[playerid] < 18 || gCharacterAge[playerid] > 70) gCharacterAge[playerid] = 18;
    if (gCharacterGender[playerid] < 0 || gCharacterGender[playerid] > 1) gCharacterGender[playerid] = 0;
    if (gCharacterSkin[playerid] < 0 || gCharacterSkin[playerid] > 311)
        gCharacterSkin[playerid] = (gCharacterGender[playerid] == 0) ? 60 : 41;
    #pragma unused field
    gHasCharacter[playerid] = true;
    return 1;
}

stock bool:LoadPlayerEconomy(playerid)
{
    new account[MAX_PLAYER_NAME + 1], query[160];
    GetPlayerName(playerid, account, sizeof account);
    format(query, sizeof query, "SELECT cash,bank FROM accounts WHERE name='%s' LIMIT 1", account);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return false;
    if (!db_num_rows(result))
    {
        db_free_result(result);
        return false;
    }
    gCash[playerid] = db_get_field_assoc_int(result, "cash");
    gBank[playerid] = db_get_field_assoc_int(result, "bank");
    db_free_result(result);
    if (gCash[playerid] < 0 || gBank[playerid] < 0)
    {
        gCash[playerid] = 500;
        gBank[playerid] = 5000;
    }
    return true;
}

stock bool:SavePlayerEconomy(playerid)
{
    new account[MAX_PLAYER_NAME + 1], query[192];
    GetPlayerName(playerid, account, sizeof account);
    format(query, sizeof query, "UPDATE accounts SET cash=%d,bank=%d WHERE name='%s'",
        gCash[playerid], gBank[playerid], account);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return false;
    db_free_result(result);
    return true;
}

stock SaveCharacter(playerid)
{
    if (!IsPlayerConnected(playerid) || !gAuthenticated[playerid] || !gHasCharacter[playerid] || !DatabaseReady()) return 0;

    new account[MAX_PLAYER_NAME + 1], query[512];
    new Float:x, Float:y, Float:z, Float:angle, interior, world;
    GetPlayerName(playerid, account, sizeof account);
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, angle);
    interior = GetPlayerInterior(playerid);
    world = GetPlayerVirtualWorld(playerid);

    format(query, sizeof query,
        "UPDATE rp_characters SET fullname='%s',age=%d,gender=%d,skin=%d WHERE account='%s'",
        gCharacterName[playerid], gCharacterAge[playerid], gCharacterGender[playerid],
        gCharacterSkin[playerid], account);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);

    format(query, sizeof query,
        "INSERT OR REPLACE INTO rp_spawn_state (account,x,y,z,a,interior,world) VALUES ('%s',%f,%f,%f,%f,%d,%d)",
        account, x, y, z, angle, interior, world);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    return 1;
}

stock EnterCity(playerid, spawnChoice)
{
    if (!IsPlayerConnected(playerid) || !gAuthenticated[playerid] || !gHasCharacter[playerid]) return 0;

    new Float:x = SPAWN_LS_X, Float:y = SPAWN_LS_Y, Float:z = SPAWN_LS_Z, Float:a = SPAWN_LS_A;
    if (spawnChoice == 1)
    {
        x = 1481.0;
        y = -1771.0;
        z = 18.8;
        a = 0.0;
    }

    new account[MAX_PLAYER_NAME + 1], query[160];
    GetPlayerName(playerid, account, sizeof account);
    format(query, sizeof query, "SELECT x,y,z,a,interior,world FROM rp_spawn_state WHERE account='%s' LIMIT 1", account);
    new DBResult:result = db_query(gDatabase, query);
    new savedInterior, savedWorld;
    if (result != DBResult:0)
    {
        if (db_num_rows(result))
        {
            new Float:savedX = db_get_field_assoc_float(result, "x");
            new Float:savedY = db_get_field_assoc_float(result, "y");
            new Float:savedZ = db_get_field_assoc_float(result, "z");
            new Float:savedA = db_get_field_assoc_float(result, "a");
            savedInterior = db_get_field_assoc_int(result, "interior");
            savedWorld = db_get_field_assoc_int(result, "world");
            if (savedX >= -3000.0 && savedX <= 3000.0 &&
                savedY >= -3000.0 && savedY <= 3000.0 &&
                savedZ >= -100.0 && savedZ <= 2000.0 &&
                savedA >= 0.0 && savedA <= 360.0 &&
                savedInterior >= 0 && savedInterior <= 255 &&
                savedWorld >= 0)
            {
                x = savedX;
                y = savedY;
                z = savedZ;
                a = savedA;
            }
            else
            {
                savedInterior = 0;
                savedWorld = 0;
            }
        }
        db_free_result(result);
    }

    SetSpawnInfo(playerid, NO_TEAM, gCharacterSkin[playerid], x, y, z, a, 0, 0, 0, 0, 0, 0);
    TogglePlayerSpectating(playerid, false);
    SpawnPlayer(playerid);
    SetPlayerInterior(playerid, savedInterior);
    SetPlayerVirtualWorld(playerid, savedWorld);
    SetPlayerScore(playerid, 1);
    SendClientMessage(playerid, COLOR_GREEN, "Kamu berhasil masuk ke kota. Selamat bermain di REPUBLIK ROLEPLAY!");
    return 1;
}

stock CompleteAuthentication(playerid)
{
    if (!IsPlayerConnected(playerid)) return 0;
    gAuthenticated[playerid] = true;
    gDialogVisible[playerid] = false;
    if (gDialogTimer[playerid]) KillTimer(gDialogTimer[playerid]);
    gDialogTimer[playerid] = 0;

    if (!LoadCharacter(playerid) || !LoadPlayerEconomy(playerid))
    {
        gAuthenticated[playerid] = false;
        SendClientMessage(playerid, COLOR_RED, "Data karakter gagal dibaca. Login dibatalkan.");
        Kick(playerid);
        return 0;
    }

    if (gHasCharacter[playerid])
    {
        SendClientMessage(playerid, COLOR_GREEN, "Autentikasi berhasil. Data karakter ditemukan.");
        ShowSpawnDialog(playerid);
    }
    else
    {
        SendClientMessage(playerid, COLOR_YELLOW, "Akun aktif. Mari buat karakter pertamamu.");
        ShowCharacterNameDialog(playerid);
    }
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText("REPUBLIK ROLEPLAY " SERVER_VERSION);
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(true);
    UsePlayerPedAnims();
    AddPlayerClass(60, SPAWN_LS_X, SPAWN_LS_Y, SPAWN_LS_Z, SPAWN_LS_A, 0, 0, 0, 0, 0, 0);

    gDatabase = db_open("republic.db");
    if (gDatabase == DB:0)
    {
        print("[RP-V2] FATAL: tidak dapat membuka republic.db");
        SendRconCommand("exit");
        return 1;
    }

    if (!ExecuteDDL("CREATE TABLE IF NOT EXISTS accounts (id INTEGER PRIMARY KEY AUTOINCREMENT,name TEXT NOT NULL UNIQUE,password TEXT NOT NULL,cash INTEGER NOT NULL DEFAULT 500,bank INTEGER NOT NULL DEFAULT 5000,level INTEGER NOT NULL DEFAULT 1,job INTEGER NOT NULL DEFAULT 0)"))
    {
        print("[RP-V2] FATAL: gagal membuat tabel accounts");
        SendRconCommand("exit");
        return 1;
    }
    if (!ExecuteDDL("CREATE TABLE IF NOT EXISTS rp_spawn_state (account TEXT PRIMARY KEY,x REAL NOT NULL,y REAL NOT NULL,z REAL NOT NULL,a REAL NOT NULL,interior INTEGER NOT NULL DEFAULT 0,world INTEGER NOT NULL DEFAULT 0)"))
    {
        print("[RP-V2] FATAL: gagal membuat tabel rp_spawn_state");
        SendRconCommand("exit");
        return 1;
    }
    if (!ExecuteDDL("CREATE TABLE IF NOT EXISTS rp_characters (account TEXT PRIMARY KEY,fullname TEXT NOT NULL,age INTEGER NOT NULL,gender INTEGER NOT NULL,skin INTEGER NOT NULL DEFAULT 60)"))
    {
        print("[RP-V2] FATAL: gagal membuat tabel characters");
        SendRconCommand("exit");
        return 1;
    }
    print("[RP-V2] Database republic.db siap. Akun dan karakter legacy dipertahankan.");
    print("[RP-V2] Foundation akun, karakter, dan spawn berhasil dimuat.");
    return 1;
}

public OnGameModeExit()
{
    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (IsPlayerConnected(playerid) && gAuthenticated[playerid] && gHasCharacter[playerid])
            SaveCharacter(playerid);
        if (gDialogTimer[playerid]) KillTimer(gDialogTimer[playerid]);
    }
    if (gDatabase != DB:0) db_close(gDatabase);
    gDatabase = DB:0;
    return 1;
}

public OnPlayerConnect(playerid)
{
    gAuthenticated[playerid] = false;
    gHasCharacter[playerid] = false;
    gDialogVisible[playerid] = false;
    gDialogTimer[playerid] = 0;
    gLoginAttempts[playerid] = 0;
    gCharacterAge[playerid] = 18;
    gCash[playerid] = 500;
    gBank[playerid] = 5000;
    gCharacterGender[playerid] = 0;
    gCharacterSkin[playerid] = 60;
    gCharacterName[playerid][0] = EOS;

    TogglePlayerSpectating(playerid, true);
    SendClientMessage(playerid, COLOR_BLUE, "Menghubungkan ke REPUBLIK ROLEPLAY...");
    ScheduleAccountDialog(playerid, 1800);
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    #pragma unused classid
    if (!gAuthenticated[playerid] && !gDialogVisible[playerid]) ScheduleAccountDialog(playerid, 800);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    if (gAuthenticated[playerid] && gHasCharacter[playerid]) SaveCharacter(playerid);
    if (gDialogTimer[playerid]) KillTimer(gDialogTimer[playerid]);
    gDialogTimer[playerid] = 0;
    gAuthenticated[playerid] = false;
    gHasCharacter[playerid] = false;
    gDialogVisible[playerid] = false;
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid == DIALOG_REGISTER)
    {
        gDialogVisible[playerid] = false;
        if (!response) return Kick(playerid), 1;
        new length = strlen(inputtext);
        if (length < 8 || length > 64)
        {
            SendClientMessage(playerid, COLOR_RED, "Password harus terdiri dari 8-64 karakter.");
            return ShowAccountDialog(playerid), 1;
        }

        new account[MAX_PLAYER_NAME + 1], hash[65], query[256];
        GetPlayerName(playerid, account, sizeof account);
        SHA256_PassHash(inputtext, account, hash, sizeof hash);
        format(query, sizeof query, "INSERT INTO accounts (name,password) VALUES ('%s','%s')", account, hash);
        new DBResult:result = db_query(gDatabase, query);
        if (result == DBResult:0)
        {
            SendClientMessage(playerid, COLOR_RED, "Pendaftaran gagal disimpan. Silakan hubungi admin.");
            return ShowAccountDialog(playerid), 1;
        }
        db_free_result(result);
        SendClientMessage(playerid, COLOR_GREEN, "Akun berhasil dibuat dan tersimpan.");
        return CompleteAuthentication(playerid);
    }

    if (dialogid == DIALOG_LOGIN)
    {
        gDialogVisible[playerid] = false;
        if (!response) return Kick(playerid), 1;
        new account[MAX_PLAYER_NAME + 1], hash[65], stored[65], query[192];
        GetPlayerName(playerid, account, sizeof account);
        SHA256_PassHash(inputtext, account, hash, sizeof hash);
        format(query, sizeof query, "SELECT password FROM accounts WHERE name='%s' LIMIT 1", account);
        new DBResult:result = db_query(gDatabase, query);
        if (result == DBResult:0)
        {
            SendClientMessage(playerid, COLOR_RED, "Database gagal memverifikasi login. Silakan coba lagi.");
            return ShowAccountDialog(playerid), 1;
        }
        stored[0] = EOS;
        if (db_num_rows(result)) db_get_field_assoc(result, "password", stored, sizeof stored);
        db_free_result(result);

        if (!strcmp(hash, stored, false))
        {
            gLoginAttempts[playerid] = 0;
            SendClientMessage(playerid, COLOR_GREEN, "Password benar. Login berhasil.");
            return CompleteAuthentication(playerid);
        }

        gLoginAttempts[playerid]++;
        if (gLoginAttempts[playerid] >= 5)
        {
            SendClientMessage(playerid, COLOR_RED, "Lima kali percobaan gagal. Koneksi dihentikan untuk keamanan akun.");
            return Kick(playerid), 1;
        }
        SendClientMessage(playerid, COLOR_RED, "Password salah. Silakan coba kembali.");
        return ShowAccountDialog(playerid), 1;
    }

    if (dialogid == DIALOG_CHARACTER_NAME)
    {
        gDialogVisible[playerid] = false;
        if (!response) return Kick(playerid), 1;
        if (!IsValidCharacterName(inputtext))
        {
            SendClientMessage(playerid, COLOR_RED, "Nama karakter tidak valid. Gunakan 3-24 huruf dan spasi.");
            return ShowCharacterNameDialog(playerid), 1;
        }
        format(gCharacterName[playerid], 25, "%s", inputtext);
        gDialogVisible[playerid] = true;
        return ShowPlayerDialog(playerid, DIALOG_CHARACTER_AGE, DIALOG_STYLE_INPUT,
            "{48A9E6}REPUBLIK ROLEPLAY {FFFFFF}| UMUR",
            "Masukkan umur karakter (18-70).", "LANJUT", "KEMBALI");
    }

    if (dialogid == DIALOG_CHARACTER_AGE)
    {
        gDialogVisible[playerid] = false;
        if (!response) return ShowCharacterNameDialog(playerid), 1;
        new age = strval(inputtext);
        if (age < 18 || age > 70)
        {
            SendClientMessage(playerid, COLOR_RED, "Umur karakter harus 18 sampai 70 tahun.");
            gDialogVisible[playerid] = true;
            return ShowPlayerDialog(playerid, DIALOG_CHARACTER_AGE, DIALOG_STYLE_INPUT,
                "{48A9E6}REPUBLIK ROLEPLAY {FFFFFF}| UMUR", "Umur tidak valid. Masukkan angka 18-70.", "LANJUT", "KEMBALI"), 1;
        }
        gCharacterAge[playerid] = age;
        gDialogVisible[playerid] = true;
        return ShowPlayerDialog(playerid, DIALOG_CHARACTER_GENDER, DIALOG_STYLE_LIST,
            "{48A9E6}REPUBLIK ROLEPLAY {FFFFFF}| JENIS KELAMIN",
            "Laki-laki\nPerempuan", "PILIH", "KEMBALI");
    }

    if (dialogid == DIALOG_CHARACTER_GENDER)
    {
        gDialogVisible[playerid] = false;
        if (!response) return ShowCharacterNameDialog(playerid), 1;
        gCharacterGender[playerid] = (listitem == 1) ? 1 : 0;
        gCharacterSkin[playerid] = (gCharacterGender[playerid] == 0) ? 60 : 41;

        new account[MAX_PLAYER_NAME + 1], query[384];
        GetPlayerName(playerid, account, sizeof account);
        format(query, sizeof query,
            "INSERT INTO rp_characters (account,fullname,age,gender,skin) VALUES ('%s','%s',%d,%d,%d)",
            account, gCharacterName[playerid], gCharacterAge[playerid],
            gCharacterGender[playerid], gCharacterSkin[playerid]);
        new DBResult:result = db_query(gDatabase, query);
        if (result == DBResult:0)
        {
            SendClientMessage(playerid, COLOR_RED, "Karakter gagal disimpan. Data akun tetap aman; hubungi admin.");
            Kick(playerid);
            return 1;
        }
        db_free_result(result);
        gHasCharacter[playerid] = true;
        SendClientMessage(playerid, COLOR_GREEN, "Karakter berhasil dibuat dan disimpan.");
        return ShowSpawnDialog(playerid);
    }

    if (dialogid == DIALOG_SPAWN)
    {
        gDialogVisible[playerid] = false;
        if (!response) return ShowSpawnDialog(playerid), 1;
        if (listitem < 0 || listitem > 1) return ShowSpawnDialog(playerid), 1;
        gSpawnChoice[playerid] = listitem;
        return EnterCity(playerid, listitem);
    }
    return 0;
}

public OnPlayerSpawn(playerid)
{
    if (!gAuthenticated[playerid] || !gHasCharacter[playerid])
    {
        TogglePlayerSpectating(playerid, true);
        return 1;
    }
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 0.0);
    SetPlayerSkin(playerid, gCharacterSkin[playerid]);
    SetPlayerScore(playerid, 1);
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    #pragma unused killerid, reason
    if (gAuthenticated[playerid] && gHasCharacter[playerid])
        SetSpawnInfo(playerid, NO_TEAM, gCharacterSkin[playerid], 1177.0, -1323.0, 14.0, 270.0, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!gAuthenticated[playerid] || !gHasCharacter[playerid]) return SendClientMessage(playerid, COLOR_RED, "Kamu harus login dan memiliki karakter terlebih dahulu."), 1;

    if (!strcmp(cmdtext, "/help", true))
    {
        SendClientMessage(playerid, COLOR_BLUE, "===== REPUBLIK ROLEPLAY | BANTUAN =====");
        SendClientMessage(playerid, COLOR_WHITE, "/stats /cash /bank /deposit /withdraw /spawn /help /logout");
        SendClientMessage(playerid, COLOR_WHITE, "Fitur kota, pekerjaan, ekonomi, kendaraan, dan fraksi akan dibangun bertahap.");
        return 1;
    }
    if (!strcmp(cmdtext, "/stats", true))
    {
        new message[144];
        format(message, sizeof message, "Karakter: %s | Umur: %d | Cash: $%d | Bank: $%d",
            gCharacterName[playerid], gCharacterAge[playerid], gCash[playerid], gBank[playerid]);
        SendClientMessage(playerid, COLOR_GREEN, message);
        return 1;
    }
    if (!strcmp(cmdtext, "/cash", true))
    {
        new message[96];
        format(message, sizeof message, "Uang tunai kamu: $%d", gCash[playerid]);
        SendClientMessage(playerid, COLOR_GREEN, message);
        return 1;
    }
    if (!strcmp(cmdtext, "/bank", true))
    {
        new message[96];
        format(message, sizeof message, "Saldo rekening kamu: $%d", gBank[playerid]);
        SendClientMessage(playerid, COLOR_GREEN, message);
        return 1;
    }
    if (!strcmp(cmdtext, "/deposit", true) || !strcmp(cmdtext, "/withdraw", true) ||
        !strcmp(cmdtext, "/deposit ", true, 9) || !strcmp(cmdtext, "/withdraw ", true, 10))
    {
        new bool:isDeposit = !strcmp(cmdtext, "/deposit ", true, 9);
        new amount = ParsePositiveAmount(cmdtext[isDeposit ? 9 : 10]);
        if (amount < 1)
        {
            SendClientMessage(playerid, COLOR_YELLOW, isDeposit ? "Gunakan: /deposit [jumlah]" : "Gunakan: /withdraw [jumlah]");
            return 1;
        }
        if (isDeposit)
        {
            if (gCash[playerid] < amount)
            {
                SendClientMessage(playerid, COLOR_RED, "Uang tunai tidak mencukupi.");
                return 1;
            }
            if (gBank[playerid] > 1000000000 - amount)
            {
                SendClientMessage(playerid, COLOR_RED, "Saldo bank mencapai batas maksimum transaksi.");
                return 1;
            }
            gCash[playerid] -= amount;
            gBank[playerid] += amount;
        }
        else
        {
            if (gBank[playerid] < amount)
            {
                SendClientMessage(playerid, COLOR_RED, "Saldo bank tidak mencukupi.");
                return 1;
            }
            if (gCash[playerid] > 1000000000 - amount)
            {
                SendClientMessage(playerid, COLOR_RED, "Uang tunai mencapai batas maksimum transaksi.");
                return 1;
            }
            gBank[playerid] -= amount;
            gCash[playerid] += amount;
        }
        if (!SavePlayerEconomy(playerid))
        {
            if (isDeposit) { gCash[playerid] += amount; gBank[playerid] -= amount; }
            else { gBank[playerid] += amount; gCash[playerid] -= amount; }
            SendClientMessage(playerid, COLOR_RED, "Transaksi gagal disimpan. Saldo dikembalikan.");
            return 1;
        }
        SendClientMessage(playerid, COLOR_GREEN, isDeposit ? "Setoran berhasil disimpan." : "Penarikan berhasil disimpan.");
        return 1;
    }
    if (!strcmp(cmdtext, "/spawn", true)) return ShowSpawnDialog(playerid);
    if (!strcmp(cmdtext, "/logout", true))
    {
        SaveCharacter(playerid);
        gAuthenticated[playerid] = false;
        gHasCharacter[playerid] = false;
        gDialogVisible[playerid] = false;
        TogglePlayerSpectating(playerid, true);
        SendClientMessage(playerid, COLOR_YELLOW, "Kamu telah logout. Login kembali untuk bermain.");
        return ShowAccountDialog(playerid);
    }
    return 0;
}
