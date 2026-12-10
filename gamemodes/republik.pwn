// OWNER transfer: Faisal288 -> Azamzuki; activate through the guarded safe-restart workflow.
#include <a_samp>
// Draft 1 PlayerTextDraw layout deployment trigger.

#if defined SAMPCTL_CI
#pragma warning disable 239
#endif

#if !defined IsValidVehicle
native IsValidVehicle(vehicleid);
#endif

main()
{
    print("[REPUBLIK ROLEPLAY] Gamemode entry point aktif.");
    return 1;
}

#define DIALOG_REGISTER 1000
#define DIALOG_LOGIN 1001
#define DIALOG_JOB 1002
#define DIALOG_REGISTER_CONFIRM 1003
#define DIALOG_CHAR_NAME 1004
#define DIALOG_CHAR_AGE 1005
#define DIALOG_CHAR_GENDER 1006
#define DIALOG_SPAWN_SELECT 1007
#define DIALOG_OWNER_PANEL 1008
#define DIALOG_OWNER_OVERVIEW 1009
#define DIALOG_OWNER_PLAYERS 1010
#define DIALOG_OWNER_ANNOUNCE 1011
#define DIALOG_OWNER_ADMIN 1012
#define DIALOG_OWNER_TARGET 1013
#define DIALOG_OWNER_ACTIONS 1014
#define DIALOG_OWNER_TIME 1015
#define DIALOG_OWNER_WEATHER 1016
#define DIALOG_OWNER_FACTION 1017
#define DIALOG_OWNER_ASSET_TARGET 1018
#define DIALOG_OWNER_ASSET_ACTION 1019
#define DIALOG_OWNER_ECONOMY 1020
#define DIALOG_OWNER_AUDIT 1021
#define DIALOG_OWNER_SECURITY 1022
#define DIALOG_FACTION_APPS 1023
#define DIALOG_VEHICLE_DEALER 1024
#define DIALOG_INVENTORY 1025
#define DIALOG_PLAYER_INVENTORY 1026
#define DIALOG_SERVICE_HISTORY 1027
#define DIALOG_PLAYER_STATS 1028
#define DIALOG_GARAGE 1029
#define DIALOG_OWNER_ASSET_VEHICLE 1030
#define DIALOG_OWNER_ASSET_HOUSE 1031
#define DIALOG_OWNER_ASSET_BUSINESS 1032
#define DIALOG_PLAYER_PROFILE 1033
#define DIALOG_CITIZEN_SHOP 1034
#define DIALOG_MAIN_MENU 1035
#define DIALOG_TUTORIAL 1036
#define DIALOG_BANK_OVERVIEW 1037
#define DIALOG_HELP 1038
#define DIALOG_ADMIN_INFO 1039
#define DIALOG_NOTIFICATION_HISTORY 1040
#define DIALOG_QUICK_PANEL 1041
#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x33CC66FF
#define COLOR_RED 0xE74C3CFF
#define COLOR_YELLOW 0xF1C40FFF
#define COLOR_BLUE 0x3498DBFF


new DB:gDatabase;
new PlayerText:gPlayerHUD[MAX_PLAYERS], PlayerText:gIdentityHUD[MAX_PLAYERS];
new PlayerText:gRPMenuTD[MAX_PLAYERS][13];
new bool:gRPMenuOpen[MAX_PLAYERS], gRPMenuMode[MAX_PLAYERS];
new PlayerText:gRPInfoTD[MAX_PLAYERS][4];
new bool:gRPInfoOpen[MAX_PLAYERS];
new PlayerText:gMoneyRowHUD[MAX_PLAYERS][3];
new PlayerText:gLogoHUD[MAX_PLAYERS], PlayerText:gLogoSubHUD[MAX_PLAYERS], PlayerText:gNeedsHUD[MAX_PLAYERS];
new PlayerText:gQuickHelpHUD[MAX_PLAYERS], PlayerText:gServerInfoHUD[MAX_PLAYERS];
new PlayerText:gToastHUD[MAX_PLAYERS];
new gCityGPSMode[MAX_PLAYERS]; // 0=off, 1=bandara, 2=kerja, 3=rumah, 4=bisnis, 5=lokasi kota
new bool:gHUDVisible[MAX_PLAYERS];
new gConnectedPlayerCount;
new gHUDLayout[MAX_PLAYERS]; // 0=PC widescreen, 1=Android compact
new gToastTimer[MAX_PLAYERS];
new gToastColor[MAX_PLAYERS];
new gToastBuffer[MAX_PLAYERS][1024];
new gNotificationHistory[MAX_PLAYERS][5][160];
new gNotificationHistoryCount[MAX_PLAYERS], gNotificationHistoryNext[MAX_PLAYERS];
new PlayerText:gLoginPanel[MAX_PLAYERS], PlayerText:gLoginInfoPanel[MAX_PLAYERS];
new PlayerText:gLoginAccent[MAX_PLAYERS];
new PlayerText:gLoginTitle[MAX_PLAYERS], PlayerText:gLoginSubtitle[MAX_PLAYERS], PlayerText:gLoginHint[MAX_PLAYERS];
new PlayerText:gLoginStatus[MAX_PLAYERS];
new PlayerText:gNeedRowHUD[MAX_PLAYERS][4];
new PlayerText:gProfileLabelHUD[MAX_PLAYERS][7], PlayerText:gProfileValueHUD[MAX_PLAYERS][7];
new PlayerText:gProfileFooterHUD[MAX_PLAYERS], PlayerText:gServerMessageHUD[MAX_PLAYERS][3];

new PlayerText:gNeedBarBGHUD[MAX_PLAYERS][4], PlayerText:gNeedBarFillHUD[MAX_PLAYERS][4], PlayerText:gNeedPercentHUD[MAX_PLAYERS][4];
new PlayerText:gNeedsPanelBG[MAX_PLAYERS];
new gHunger[MAX_PLAYERS], gThirst[MAX_PLAYERS], gStamina[MAX_PLAYERS];
new gHungerClock[MAX_PLAYERS], gThirstClock[MAX_PLAYERS], gNeedsSaveClock[MAX_PLAYERS];
new gCriticalNeedsClock[MAX_PLAYERS];
new gNeedsTimer;
new gAutoSaveTimer;
new gAccountDialogWatchdogTimer;
forward AccountDialogWatchdog();
new bool:gLoggedIn[MAX_PLAYERS], bool:gOnDuty[MAX_PLAYERS], bool:gAccountDialogShown[MAX_PLAYERS];
new gAccountDialogTimer[MAX_PLAYERS], gAccountDialogRetries[MAX_PLAYERS];
new gSpawnTimer[MAX_PLAYERS], gSpawnAttempts[MAX_PLAYERS];
new bool:gSpawnPending[MAX_PLAYERS], bool:gSpawnConfirmed[MAX_PLAYERS], bool:gSpawnShowTutorial[MAX_PLAYERS];
new Float:gPendingSpawnX[MAX_PLAYERS], Float:gPendingSpawnY[MAX_PLAYERS], Float:gPendingSpawnZ[MAX_PLAYERS], Float:gPendingSpawnAngle[MAX_PLAYERS];
new gPendingSpawnInterior[MAX_PLAYERS], gPendingSpawnWorld[MAX_PLAYERS];
new gLoginAttempts[MAX_PLAYERS];
new gPendingPassword[MAX_PLAYERS][129];
new gCharacterName[MAX_PLAYERS][25], gCharacterAge[MAX_PLAYERS], gCharacterGender[MAX_PLAYERS], gCharacterSkin[MAX_PLAYERS];
new bool:gCharacterReady[MAX_PLAYERS];
new bool:gHasLastLocation[MAX_PLAYERS];
new Float:gLastPosX[MAX_PLAYERS], Float:gLastPosY[MAX_PLAYERS], Float:gLastPosZ[MAX_PLAYERS], Float:gLastPosA[MAX_PLAYERS];
new gLastInterior[MAX_PLAYERS], gLastWorld[MAX_PLAYERS];
new gLastHealthPercent[MAX_PLAYERS];
new gCash[MAX_PLAYERS], gBank[MAX_PLAYERS], gLevel[MAX_PLAYERS], gJob[MAX_PLAYERS], gAdminLevel[MAX_PLAYERS];
new gFaction[MAX_PLAYERS], gFactionRank[MAX_PLAYERS], gLastPayday[MAX_PLAYERS], gJailMinutes[MAX_PLAYERS], gJailTimer[MAX_PLAYERS];
new bool:gCuffed[MAX_PLAYERS];
new gFactionVehicle[MAX_PLAYERS];
new gVehicle[MAX_PLAYERS], gOwnedVehicleModel[MAX_PLAYERS], gHouse[MAX_PLAYERS], gBusiness[MAX_PLAYERS];
new Float:gVehicleX[MAX_PLAYERS], Float:gVehicleY[MAX_PLAYERS], Float:gVehicleZ[MAX_PLAYERS], Float:gVehicleAngle[MAX_PLAYERS];
new Float:gVehicleFuel[MAX_PLAYERS], Float:gVehicleStoredHealth[MAX_PLAYERS];
new gVehicleColor1[MAX_PLAYERS], gVehicleColor2[MAX_PLAYERS], gVehicleSaveClock[MAX_PLAYERS];
new bool:gVehicleLocked[MAX_PLAYERS], bool:gVehicleEngineOn[MAX_PLAYERS];
new gVehicleTimer;
new gLastBizPay[MAX_PLAYERS];
new gJobStage[MAX_PLAYERS], gJobVehicle[MAX_PLAYERS];
new bool:gInsideHouse[MAX_PLAYERS];
new gInsideHouseId[MAX_PLAYERS];
new gOwnerTarget[MAX_PLAYERS];
new gOwnerAssetTarget[MAX_PLAYERS];
new gOwnerAssetHouseOptions[MAX_PLAYERS][3], gOwnerAssetBusinessOptions[MAX_PLAYERS][2];
new gAuditReady;
new gServerWorldTime = 12, gServerWeather = 10;
new gInventory[MAX_PLAYERS][4];
new gVehicleTrunk[MAX_PLAYERS][4];
new gDrivingLicense[MAX_PLAYERS];
new gEmergencyCallTime[MAX_PLAYERS];
new gEmergencyTicket[MAX_PLAYERS];
new gEmergencyGPSCaller[MAX_PLAYERS];
new bool:gEmergencyCallActive[MAX_PLAYERS];
new gEmergencyAssignedTo[MAX_PLAYERS];
new gEmergencyCallType[MAX_PLAYERS];
new gEmergencyCallDescription[MAX_PLAYERS][128];
new Float:gEmergencyCallX[MAX_PLAYERS], Float:gEmergencyCallY[MAX_PLAYERS], Float:gEmergencyCallZ[MAX_PLAYERS];
new gLicenseTestStage[MAX_PLAYERS], gLicenseVehicle[MAX_PLAYERS];
new Float:gLicenseRouteX[MAX_PLAYERS][4], Float:gLicenseRouteY[MAX_PLAYERS][4], Float:gLicenseRouteZ[MAX_PLAYERS][4];
new bool:gBusinessLocationConfigured[3], bool:gBusinessLocationLabelCreated[3];
new Float:gBusinessLocationX[3], Float:gBusinessLocationY[3], Float:gBusinessLocationZ[3];
new gBusinessLocationInterior[3], gBusinessLocationWorld[3];
new Text3D:gBusinessLocationLabel[3];


stock AuditLog(actorid, targetid, const action[], const details[])
{
    if (!gAuditReady || gDatabase == DB:0) return 0;
    new actor[MAX_PLAYER_NAME + 1], target[MAX_PLAYER_NAME + 1], safeDetails[160], query[512];
    if (actorid >= 0 && IsPlayerConnected(actorid)) SafeName(actorid, actor, sizeof actor);
    else format(actor, sizeof actor, "SERVER");
    if (targetid >= 0 && IsPlayerConnected(targetid)) SafeName(targetid, target, sizeof target);
    else format(target, sizeof target, "-");
    format(safeDetails, sizeof safeDetails, "%s", details);
    for (new i; safeDetails[i] != '\0'; i++)
        if (safeDetails[i] == '\'' || safeDetails[i] == ';') safeDetails[i] = '_';
    format(query, sizeof query, "INSERT INTO server_audit (event_time,actor,target,action,details) VALUES (datetime('now','localtime'),'%s','%s','%s','%s')", actor, target, action, safeDetails);
    new DBResult:auditResult = db_query(gDatabase, query);
    if (auditResult == DBResult:0) return 0;
    db_free_result(auditResult);
    return 1;
}

stock RefreshBusinessLocation(businessid)
{
    if (businessid < 1 || businessid > 2 || !gBusinessLocationConfigured[businessid]) return 0;
    if (gBusinessLocationLabelCreated[businessid])
        Delete3DTextLabel(gBusinessLocationLabel[businessid]);
    new labelText[96];
    format(labelText, sizeof labelText, "{49D8BA}REPUBLIK ROLEPLAY\n{E8C477}BISNIS #%d\n{FFFFFF}/businessinfo | /buyfrombiz", businessid);
    gBusinessLocationLabel[businessid] = Create3DTextLabel(labelText, 0xFFFFFFFF,
        gBusinessLocationX[businessid], gBusinessLocationY[businessid], gBusinessLocationZ[businessid] + 0.7,
        18.0, gBusinessLocationWorld[businessid], 1);
    gBusinessLocationLabelCreated[businessid] = true;
    return 1;
}

stock LoadBusinessLocations()
{
    if (gDatabase == DB:0) return 0;
    new DBResult:locations = db_query(gDatabase,
        "SELECT business_id,x,y,z,interior,world,configured FROM rp_business_locations ORDER BY business_id");
    if (locations == DBResult:0) return 0;
    while (db_num_rows(locations))
    {
        new businessid = db_get_field_assoc_int(locations, "business_id");
        if (businessid >= 1 && businessid <= 2 && db_get_field_assoc_int(locations, "configured") == 1)
        {
            gBusinessLocationX[businessid] = db_get_field_assoc_float(locations, "x");
            gBusinessLocationY[businessid] = db_get_field_assoc_float(locations, "y");
            gBusinessLocationZ[businessid] = db_get_field_assoc_float(locations, "z");
            gBusinessLocationInterior[businessid] = db_get_field_assoc_int(locations, "interior");
            gBusinessLocationWorld[businessid] = db_get_field_assoc_int(locations, "world");
            gBusinessLocationConfigured[businessid] = true;
            RefreshBusinessLocation(businessid);
        }
        if (!db_next_row(locations)) break;
    }
    db_free_result(locations);
    return 1;
}

stock LoadWorldSettings()
{
    if (gDatabase == DB:0) return 0;
    new DBResult:settings = db_query(gDatabase, "SELECT world_time,weather FROM server_settings WHERE id=1 LIMIT 1");
    if (settings == DBResult:0) return 0;
    if (db_num_rows(settings))
    {
        gServerWorldTime = db_get_field_assoc_int(settings, "world_time");
        gServerWeather = db_get_field_assoc_int(settings, "weather");
    }
    db_free_result(settings);
    if (gServerWorldTime < 0 || gServerWorldTime > 23) gServerWorldTime = 12;
    if (gServerWeather < 0 || gServerWeather > 255) gServerWeather = 10;
    SetWorldTime(gServerWorldTime);
    SetWeather(gServerWeather);
    return 1;
}

stock SaveWorldSettings()
{
    if (gDatabase == DB:0) return 0;
    new query[160];
    format(query, sizeof query, "UPDATE server_settings SET world_time=%d,weather=%d WHERE id=1",
        gServerWorldTime, gServerWeather);
    new DBResult:settings = db_query(gDatabase, query);
    if (settings == DBResult:0) return 0;
    db_free_result(settings);
    return 1;
}

stock IsOwner(playerid)
{
    new ownerName[MAX_PLAYER_NAME + 1];
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gAdminLevel[playerid] < 5) return 0;
    GetPlayerName(playerid, ownerName, sizeof ownerName);
    return !strcmp(ownerName, "Azamzuki", true);
}

stock ShowOwnerSecurityDashboard(playerid)
{
    if (!IsOwner(playerid))
    {
        AuditLog(playerid, -1, "OWNER_SECURITY_ACCESS_DENIED", "Percobaan membuka dashboard keamanan tanpa hak OWNER.");
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KEAMANAN SERVER] {FFFFFF}Akses ditolak. Dashboard ini hanya tersedia untuk OWNER terverifikasi."), 0;
    }

    new failedLogins, deniedOwner, protectedAttempts, adminActions;
    new securityText[640], query[1024];

    if (gDatabase == DB:0 || !gAuditReady)
    {
        format(securityText, sizeof securityText, "STATUS AUDIT: TIDAK TERSEDIA\n\nDatabase audit belum aktif. Periksa koneksi database server.");
    }
    else
    {
        format(query, sizeof query, "SELECT (SELECT COUNT(*) FROM server_audit WHERE action='ACCOUNT_LOGIN_FAILED' AND event_time >= datetime('now','localtime','-1 day')) AS failed_logins, ");
        strcat(query, "(SELECT COUNT(*) FROM server_audit WHERE action IN ('OWNER_ACCESS_DENIED','OWNER_SECURITY_ACCESS_DENIED') AND event_time >= datetime('now','localtime','-1 day')) AS denied_owner, ");
        strcat(query, "(SELECT COUNT(*) FROM server_audit WHERE action='OWNER_PROTECTION_BLOCK' AND event_time >= datetime('now','localtime','-1 day')) AS protected_attempts, ");
        strcat(query, "(SELECT COUNT(*) FROM server_audit WHERE action IN ('ADMIN_ANNOUNCE','ADMIN_SET_LEVEL','ADMIN_GOTO','ADMIN_GETHERE','ADMIN_FREEZE','ADMIN_UNFREEZE','ADMIN_SET_PLAYER_LEVEL','ADMIN_SET_BANK','ADMIN_KICK','ADMIN_SET_CASH','ADMIN_SET_FACTION','RCON_MAKEADMIN','OWNER_SET_ADMIN') AND event_time >= datetime('now','localtime','-1 day')) AS admin_actions");
        new DBResult:securityRows = db_query(gDatabase, query);
        if (securityRows == DBResult:0)
        {
            format(securityText, sizeof securityText, "STATUS AUDIT: TIDAK TERSEDIA\n\nQuery dashboard keamanan gagal. Periksa database server.");
        }
        else
        {
            if (db_num_rows(securityRows))
            {
                failedLogins = db_get_field_assoc_int(securityRows, "failed_logins");
                deniedOwner = db_get_field_assoc_int(securityRows, "denied_owner");
                protectedAttempts = db_get_field_assoc_int(securityRows, "protected_attempts");
                adminActions = db_get_field_assoc_int(securityRows, "admin_actions");
                format(securityText, sizeof securityText,
                    "DASHBOARD KEAMANAN  |  24 JAM TERAKHIR\n\nLogin gagal: %d\nPercobaan akses OWNER tanpa izin: %d\nPercobaan mengubah perlindungan OWNER: %d\nAktivitas admin: %d\n\nBuka Riwayat Audit OWNER untuk melihat waktu, pelaku, target, dan detail setiap aktivitas.",
                    failedLogins, deniedOwner, protectedAttempts, adminActions);
            }
            else
            {
                format(securityText, sizeof securityText, "Data dashboard keamanan belum dapat dibaca. Periksa tabel server_audit pada republic.db.");
            }
            db_free_result(securityRows);
        }
    }

    AuditLog(playerid, -1, "OWNER_OPEN_SECURITY_DASHBOARD", "OWNER membuka dashboard keamanan.");
    ShowRPInfoPanel(playerid, "PUSAT KEAMANAN SERVER", securityText);
    return 1;
}

stock ShowOwnerPanel(playerid)
{
    if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KENDALI OWNER] {FFFFFF}Akses ditolak. Panel ini hanya tersedia untuk akun Owner terverifikasi."), 0;
    ShowPlayerDialog(playerid, DIALOG_OWNER_PANEL, DIALOG_STYLE_LIST,
        "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}DASHBOARD OWNER",
        "{49D8BA}01  {FFFFFF}IKHTISAR SERVER\n{49D8BA}02  {FFFFFF}MONITOR WARGA ONLINE\n{49D8BA}03  {FFFFFF}DATA WARGA\n{49D8BA}04  {FFFFFF}SIARAN KOTA\n{49D8BA}05  {FFFFFF}AKSES ADMIN\n{49D8BA}06  {FFFFFF}WAKTU DUNIA\n{49D8BA}07  {FFFFFF}CUACA KOTA\n{49D8BA}08  {FFFFFF}ORGANISASI\n{49D8BA}09  {FFFFFF}ASET WARGA\n{49D8BA}10  {FFFFFF}EKONOMI KOTA\n{E8C477}11  AUDIT OWNER\n{49D8BA}12  {FFFFFF}KEAMANAN SERVER\n{F05A5A}13  KELUAR DARI PANEL",
        "PILIH", "TUTUP");
    return 1;
}

stock ParseInts(const cmdtext[], &first, &second)
{
    new i, token[24], count;
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0') i++;
    while (cmdtext[i] == ' ') i++;
    while (cmdtext[i] != '\0' && count < 2)
    {
        new j;
        while (cmdtext[i] != ' ' && cmdtext[i] != '\0' && j < sizeof token - 1)
            token[j++] = cmdtext[i++];
        token[j] = '\0';
        if (j > 0)
        {
            if (count == 0) first = strval(token);
            else second = strval(token);
            count++;
        }
        while (cmdtext[i] == ' ') i++;
    }
    return count;
}

// Parse satu angka setelah nama command. Nilai default dipakai jika argumen kosong.
stock ParseCommandInteger(const cmdtext[], defaultValue)
{
    new i, j, token[24];
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0') i++;
    while (cmdtext[i] == ' ') i++;
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0' && j < sizeof token - 1)
        token[j++] = cmdtext[i++];
    token[j] = '\0';
    if (j == 0) return defaultValue;
    return strval(token);
}

stock ParseThreeInts(const cmdtext[], &first, &second, &third)
{
    new i, token[24], count;
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0') i++;
    while (cmdtext[i] == ' ') i++;
    while (cmdtext[i] != '\0' && count < 3)
    {
        new j;
        while (cmdtext[i] != ' ' && cmdtext[i] != '\0' && j < sizeof token - 1)
            token[j++] = cmdtext[i++];
        token[j] = '\0';
        if (j > 0)
        {
            if (count == 0) first = strval(token);
            else if (count == 1) second = strval(token);
            else third = strval(token);
            count++;
        }
        while (cmdtext[i] == ' ') i++;
    }
    return count;
}

stock IsValidPassword(const password[])
{
    new hasLetter, hasDigit, length = strlen(password);
    if (length < 8 || length > 64) return 0;
    for (new i; i < length; i++)
    {
        if (password[i] == ' ') return 0;
        if ((password[i] >= 'a' && password[i] <= 'z') || (password[i] >= 'A' && password[i] <= 'Z')) hasLetter = 1;
        if (password[i] >= '0' && password[i] <= '9') hasDigit = 1;
    }
    return (hasLetter && hasDigit);
}

stock SafeName(playerid, dest[], size)
{
    GetPlayerName(playerid, dest, size);
    for (new i = 0; dest[i] != '\0'; i++)
        if (!((dest[i] >= 'a' && dest[i] <= 'z') || (dest[i] >= 'A' && dest[i] <= 'Z') ||
            (dest[i] >= '0' && dest[i] <= '9') || dest[i] == '_')) dest[i] = '_';
    return 1;
}


stock GetLoginSecurityState(const name[], &attempts)
{
    attempts = 0;
    if (gDatabase == DB:0) return -1;
    new query[256];
    format(query, sizeof query,
        "SELECT failed_attempts, CASE WHEN lockout_until > datetime('now','localtime') THEN 1 ELSE 0 END AS is_locked FROM rp_login_security WHERE name='%s' LIMIT 1",
        name);
    new DBResult:loginRows = db_query(gDatabase, query);
    if (loginRows == DBResult:0) return -1;
    new bool:locked;
    if (db_num_rows(loginRows))
    {
        attempts = db_get_field_assoc_int(loginRows, "failed_attempts");
        locked = (db_get_field_assoc_int(loginRows, "is_locked") == 1);
    }
    db_free_result(loginRows);
    return locked ? 1 : 0;
}

stock RecordLoginFailure(const name[], &attempts)
{
    if (gDatabase == DB:0) return 0;
    new query[512];
    format(query, sizeof query,
        "INSERT OR IGNORE INTO rp_login_security (name,failed_attempts,lockout_until,updated_at) VALUES ('%s',0,'',datetime('now','localtime'))",
        name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);

    format(query, sizeof query,
        "UPDATE rp_login_security SET failed_attempts=CASE WHEN lockout_until<>'' AND lockout_until<=datetime('now','localtime') THEN 1 ELSE failed_attempts+1 END, lockout_until=CASE WHEN lockout_until<>'' AND lockout_until<=datetime('now','localtime') THEN '' WHEN failed_attempts+1>=5 THEN datetime('now','localtime','+15 minutes') ELSE lockout_until END, updated_at=datetime('now','localtime') WHERE name='%s'",
        name);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);

    format(query, sizeof query, "SELECT failed_attempts FROM rp_login_security WHERE name='%s' LIMIT 1", name);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    if (!db_num_rows(result))
    {
        db_free_result(result);
        return 0;
    }
    attempts = db_get_field_assoc_int(result, "failed_attempts");
    db_free_result(result);
    return 1;
}

stock ClearLoginFailures(const name[])
{
    if (gDatabase == DB:0) return 0;
    new query[192];
    format(query, sizeof query, "DELETE FROM rp_login_security WHERE name='%s'", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    return 1;
}

stock SQLSafeText(const source[], dest[], size)
{
    new output;
    for (new i; source[i] != '\0' && output < size - 1; i++)
    {
        if (source[i] == 39)
        {
            if (output + 2 >= size) break;
            dest[output++] = 39;
            dest[output++] = 39;
        }
        else if (source[i] == ';' || source[i] == '\n' || source[i] == '\r')
            dest[output++] = ' ';
        else
            dest[output++] = source[i];
    }
    dest[output] = '\0';
    return output;
}

stock SaveEmergencyCall(playerid)
{
    if (gDatabase == DB:0 || !gEmergencyCallActive[playerid]) return 0;
    new name[MAX_PLAYER_NAME + 1], safeDescription[256], query[768], DBResult:r;
    SafeName(playerid, name, sizeof name);
    SQLSafeText(gEmergencyCallDescription[playerid], safeDescription, sizeof safeDescription);
    if (gEmergencyTicket[playerid] <= 0)
    {
        format(query, sizeof query,
            "INSERT INTO rp_emergency_calls (caller,call_type,description,x,y,z,status,responder,created_at,updated_at) VALUES ('%s',%d,'%s',%f,%f,%f,1,'',datetime('now','localtime'),datetime('now','localtime'))",
            name, gEmergencyCallType[playerid], safeDescription, gEmergencyCallX[playerid], gEmergencyCallY[playerid], gEmergencyCallZ[playerid]);
        r = db_query(gDatabase, query);
        if (r == DBResult:0) return 0;
        db_free_result(r);

        // changes() memastikan INSERT benar-benar menambahkan satu baris.
        // last_insert_rowid() saja tidak cukup karena dapat berisi tiket lama
        // apabila perintah INSERT sebelumnya gagal.
        r = db_query(gDatabase, "SELECT changes() AS affected,last_insert_rowid() AS ticket");
        if (r == DBResult:0) return 0;
        new affected, insertedTicket;
        if (db_num_rows(r))
        {
            affected = db_get_field_assoc_int(r, "affected");
            insertedTicket = db_get_field_assoc_int(r, "ticket");
        }
        db_free_result(r);
        if (affected != 1 || insertedTicket <= 0) return 0;
        gEmergencyTicket[playerid] = insertedTicket;
    }
    return gEmergencyTicket[playerid] > 0;
}

stock GetActiveEmergencyTicket(playerid)
{
    if (gDatabase == DB:0 || !IsPlayerConnected(playerid)) return -1;
    new name[MAX_PLAYER_NAME + 1], query[256], ticket;
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query,
        "SELECT ticket FROM rp_emergency_calls WHERE caller='%s' AND status=1 ORDER BY ticket DESC LIMIT 1", name);
    new DBResult:r = db_query(gDatabase, query);
    if (r == DBResult:0) return -1;
    if (db_num_rows(r)) ticket = db_get_field_assoc_int(r, "ticket");
    db_free_result(r);
    return ticket;
}

stock LoadEmergencyCall(playerid)
{
    if (gDatabase == DB:0 || !IsPlayerConnected(playerid)) return 0;
    new name[MAX_PLAYER_NAME + 1], query[320], responderName[MAX_PLAYER_NAME + 1];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT ticket,call_type,description,x,y,z,responder FROM rp_emergency_calls WHERE caller='%s' AND status=1 ORDER BY ticket DESC LIMIT 1", name);
    new DBResult:r = db_query(gDatabase, query);
    if (r == DBResult:0) return 0;
    if (!db_num_rows(r))
    {
        db_free_result(r);
        return 0;
    }
    gEmergencyTicket[playerid] = db_get_field_assoc_int(r, "ticket");
    gEmergencyCallType[playerid] = db_get_field_assoc_int(r, "call_type");
    db_get_field_assoc(r, "description", gEmergencyCallDescription[playerid], sizeof gEmergencyCallDescription[]);
    gEmergencyCallX[playerid] = db_get_field_assoc_float(r, "x");
    gEmergencyCallY[playerid] = db_get_field_assoc_float(r, "y");
    gEmergencyCallZ[playerid] = db_get_field_assoc_float(r, "z");
    db_get_field_assoc(r, "responder", responderName, sizeof responderName);
    db_free_result(r);
    gEmergencyCallActive[playerid] = true;
    gEmergencyAssignedTo[playerid] = INVALID_PLAYER_ID;
    gEmergencyGPSCaller[playerid] = INVALID_PLAYER_ID;
    if (strlen(responderName))
    {
        for (new officer = 0; officer < MAX_PLAYERS; officer++)
        {
            if (!IsPlayerConnected(officer) || !gLoggedIn[officer] || !gCharacterReady[officer]) continue;
            new officerName[MAX_PLAYER_NAME + 1];
            SafeName(officer, officerName, sizeof officerName);
            if (!strcmp(officerName, responderName, true) &&
                ((gEmergencyCallType[playerid] == 911 && gFaction[officer] == 1) ||
                 (gEmergencyCallType[playerid] == 112 && gFaction[officer] == 2)) && gOnDuty[officer])
            {
                gEmergencyAssignedTo[playerid] = officer;
                gEmergencyGPSCaller[officer] = playerid;
                SetPlayerMapIcon(officer, 50, gEmergencyCallX[playerid], gEmergencyCallY[playerid], gEmergencyCallZ[playerid], 0, 0xFF3333FF);
                RP_SendClientMessage(officer, COLOR_GREEN, "Pelapor laporan yang kamu tangani telah kembali online. GPS laporan dipulihkan.");
                break;
            }
        }
        if (gEmergencyAssignedTo[playerid] == INVALID_PLAYER_ID)
        {
            new bool:responderReset = false;
            format(query, sizeof query, "UPDATE rp_emergency_calls SET responder='',updated_at=datetime('now','localtime') WHERE ticket=%d AND status=1", gEmergencyTicket[playerid]);
            r = db_query(gDatabase, query);
            if (r != DBResult:0)
            {
                db_free_result(r);
                r = db_query(gDatabase, "SELECT changes() AS affected");
                if (r != DBResult:0)
                {
                    if (db_num_rows(r) && db_get_field_assoc_int(r, "affected") == 1)
                        responderReset = true;
                    db_free_result(r);
                }
            }
            if (!responderReset)
            {
                print("[EMERGENCY][WARNING] Gagal menyinkronkan petugas laporan aktif setelah pelapor login kembali.");
                RP_SendClientMessage(playerid, COLOR_YELLOW, "Laporan darurat dipulihkan, tetapi status petugas belum tersinkron. Hubungi admin sebelum laporan diproses.");
                return 1;
            }
        }
    }
    RP_SendClientMessage(playerid, COLOR_YELLOW, "Laporan darurat aktif dari sesi sebelumnya berhasil dipulihkan.");
    if (gEmergencyAssignedTo[playerid] != INVALID_PLAYER_ID)
        RP_SendClientMessage(playerid, COLOR_GREEN, "Petugas yang sebelumnya menangani laporanmu sudah terhubung kembali.");
    else
        RP_SendClientMessage(playerid, COLOR_YELLOW, "Laporanmu menunggu petugas untuk mengambilnya.");
    return 1;
}


stock CountUnassignedEmergencyCalls()
{
    if (gDatabase == DB:0) return 0;
    new count, DBResult:r = db_query(gDatabase, "SELECT COUNT(*) AS total FROM rp_emergency_calls WHERE status=1 AND responder=''");
    if (r == DBResult:0) return 0;
    if (db_num_rows(r)) count = db_get_field_assoc_int(r, "total");
    db_free_result(r);
    return count;
}

forward HidePlayerToast(playerid);
public HidePlayerToast(playerid)
{
    if (!IsPlayerConnected(playerid)) return 0;
    gToastBuffer[playerid][0] = '\0';
    PlayerTextDrawHide(playerid, gToastHUD[playerid]);
    gToastTimer[playerid] = 0;
    return 1;
}

stock SaveNotificationHistory(playerid, const message[])
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new owner[MAX_PLAYER_NAME + 1], safeMessage[160], query[512];
    SafeName(playerid, owner, sizeof owner);
    // Escape apostrof sesuai aturan SQLite agar isi notifikasi tetap utuh,
    // sekaligus menormalkan pemisah/baris baru sebelum disimpan.
    SQLSafeText(message, safeMessage, sizeof safeMessage);
    format(query, sizeof query,
        "INSERT INTO rp_notification_history (owner,message) VALUES ('%s','%s')",
        owner, safeMessage);
    new DBResult:insertResult = db_query(gDatabase, query);
    if (insertResult == DBResult:0) return 0;
    db_free_result(insertResult);
    format(query, sizeof query,
        "DELETE FROM rp_notification_history WHERE owner='%s' AND id NOT IN (SELECT id FROM rp_notification_history WHERE owner='%s' ORDER BY id DESC LIMIT 5)",
        owner, owner);
    new DBResult:trimResult = db_query(gDatabase, query);
    if (trimResult == DBResult:0) return 0;
    db_free_result(trimResult);
    return 1;
}

stock IsSAMPColorHexDigit(ch)
{
    return ((ch >= '0' && ch <= '9') || (ch >= 'A' && ch <= 'F') || (ch >= 'a' && ch <= 'f'));
}

stock IsSAMPColorTag(const source[], index)
{
    if (source[index] != '{') return 0;
    for (new offset = 1; offset <= 6; offset++)
    {
        if (source[index + offset] == '\0' || !IsSAMPColorHexDigit(source[index + offset])) return 0;
    }
    return source[index + 7] == '}';
}

// PlayerTextDraw Android tidak konsisten memproses inline {RRGGBB}.
// Bersihkan markup untuk HUD/notifikasi; warna dialog native tetap dipertahankan.
stock StripSAMPColorTags(const source[], dest[], size)
{
    new output;
    for (new i; source[i] != '\0' && output < size - 1;)
    {
        if (IsSAMPColorTag(source, i))
        {
            i += 8;
            continue;
        }
        dest[output++] = source[i++];
    }
    dest[output] = '\0';
    return output;
}

stock RP_SendClientMessage(playerid, color, const message[])
{
    if (!IsPlayerConnected(playerid)) return 0;
    new cleanMessage[768];
    StripSAMPColorTags(message, cleanMessage, sizeof cleanMessage);

    // Arsipkan teks bersih agar kode warna tidak bocor ke HUD atau riwayat.
    format(gNotificationHistory[playerid][gNotificationHistoryNext[playerid]], 160, "%s", cleanMessage);
    gNotificationHistoryNext[playerid] = (gNotificationHistoryNext[playerid] + 1) % 5;
    if (gNotificationHistoryCount[playerid] < 5) gNotificationHistoryCount[playerid]++;
    SaveNotificationHistory(playerid, cleanMessage);

    // Tampilkan notifikasi terbaru saja agar panel tetap ringkas di layar HP.
    format(gToastBuffer[playerid], sizeof gToastBuffer[], "NOTIFIKASI KOTA\n%s", cleanMessage);
    gToastColor[playerid] = color;
    PlayerTextDrawColor(playerid, gToastHUD[playerid], gToastColor[playerid]);
    PlayerTextDrawSetString(playerid, gToastHUD[playerid], gToastBuffer[playerid]);
    if (gHUDVisible[playerid])
        PlayerTextDrawShow(playerid, gToastHUD[playerid]);
    else
        PlayerTextDrawHide(playerid, gToastHUD[playerid]);

    if (gToastTimer[playerid]) KillTimer(gToastTimer[playerid]);
    // Durasi lebih ringkas agar notifikasi tidak terlalu lama menutupi area permainan.
    new toastDuration = 5000 + (strlen(cleanMessage) * 24);
    if (toastDuration > 9500) toastDuration = 9500;
    gToastTimer[playerid] = SetTimerEx("HidePlayerToast", toastDuration, false, "i", playerid);
    return 1;
}

stock RP_SendClientMessageToAll(color, const message[])
{
    for (new i; i < MAX_PLAYERS; i++)
        if (IsPlayerConnected(i)) RP_SendClientMessage(i, color, message);
    return 1;
}

stock DestroyRPInfoPanel(playerid)
{
    if (!gRPInfoOpen[playerid]) return 0;
    for (new index; index < 4; index++)
        PlayerTextDrawDestroy(playerid, gRPInfoTD[playerid][index]);
    gRPInfoOpen[playerid] = false;
    CancelSelectTextDraw(playerid);
    return 1;
}

stock ShowRPInfoPanel(playerid, const title[], const body[])
{
    new titleText[64], bodyText[1024];
    format(titleText, sizeof(titleText), "%s", title);
    format(bodyText, sizeof(bodyText), "%s", body);

    if (!IsPlayerConnected(playerid)) return 0;
    if (gRPMenuOpen[playerid]) DestroyRPTextMenu(playerid);
    if (gRPInfoOpen[playerid]) DestroyRPInfoPanel(playerid);

    gRPInfoTD[playerid][0] = CreatePlayerTextDraw(playerid, 76.0, 66.0, " ");
    PlayerTextDrawFont(playerid, gRPInfoTD[playerid][0], 1);
    PlayerTextDrawUseBox(playerid, gRPInfoTD[playerid][0], 1);
    PlayerTextDrawBoxColor(playerid, gRPInfoTD[playerid][0], 0x091827F7);
    PlayerTextDrawTextSize(playerid, gRPInfoTD[playerid][0], 564.0, 430.0);
    PlayerTextDrawSetSelectable(playerid, gRPInfoTD[playerid][0], false);
    PlayerTextDrawShow(playerid, gRPInfoTD[playerid][0]);

    gRPInfoTD[playerid][1] = CreatePlayerTextDraw(playerid, 320.0, 82.0, titleText);
    PlayerTextDrawFont(playerid, gRPInfoTD[playerid][1], 2);
    PlayerTextDrawLetterSize(playerid, gRPInfoTD[playerid][1], 0.19, 0.88);
    PlayerTextDrawAlignment(playerid, gRPInfoTD[playerid][1], 2);
    PlayerTextDrawColor(playerid, gRPInfoTD[playerid][1], 0xF0C879FF);
    PlayerTextDrawSetOutline(playerid, gRPInfoTD[playerid][1], 1);
    PlayerTextDrawSetSelectable(playerid, gRPInfoTD[playerid][1], false);
    PlayerTextDrawShow(playerid, gRPInfoTD[playerid][1]);

    gRPInfoTD[playerid][2] = CreatePlayerTextDraw(playerid, 96.0, 112.0, bodyText);
    PlayerTextDrawFont(playerid, gRPInfoTD[playerid][2], 1);
    PlayerTextDrawLetterSize(playerid, gRPInfoTD[playerid][2], 0.15, 0.72);
    PlayerTextDrawColor(playerid, gRPInfoTD[playerid][2], 0xF2F7FBFF);
    PlayerTextDrawSetOutline(playerid, gRPInfoTD[playerid][2], 1);
    PlayerTextDrawSetShadow(playerid, gRPInfoTD[playerid][2], 0);
    PlayerTextDrawTextSize(playerid, gRPInfoTD[playerid][2], 540.0, 382.0);
    PlayerTextDrawSetSelectable(playerid, gRPInfoTD[playerid][2], false);
    PlayerTextDrawShow(playerid, gRPInfoTD[playerid][2]);

    gRPInfoTD[playerid][3] = CreatePlayerTextDraw(playerid, 320.0, 407.0, "TUTUP  |  KLIK DI SINI");
    PlayerTextDrawFont(playerid, gRPInfoTD[playerid][3], 1);
    PlayerTextDrawLetterSize(playerid, gRPInfoTD[playerid][3], 0.15, 0.72);
    PlayerTextDrawAlignment(playerid, gRPInfoTD[playerid][3], 2);
    PlayerTextDrawColor(playerid, gRPInfoTD[playerid][3], 0x62DDD1FF);
    PlayerTextDrawSetOutline(playerid, gRPInfoTD[playerid][3], 1);
    PlayerTextDrawTextSize(playerid, gRPInfoTD[playerid][3], 440.0, 430.0);
    PlayerTextDrawSetSelectable(playerid, gRPInfoTD[playerid][3], true);
    PlayerTextDrawShow(playerid, gRPInfoTD[playerid][3]);

    gRPInfoOpen[playerid] = true;
    SelectTextDraw(playerid, 0x49D8BAFF);
    return 1;
}

stock ShowNotificationHistory(playerid)
{
    new historyText[1024], rowText[224], owner[MAX_PLAYER_NAME + 1], query[256], rowCount;
    format(historyText, sizeof historyText, "{49D8BA}5 PEMBERITAHUAN TERAKHIR\n{B8C9DC}Urut terbaru - terlama\n\n");
    if (gDatabase != DB:0)
    {
        SafeName(playerid, owner, sizeof owner);
        format(query, sizeof query,
            "SELECT message,datetime(created_at,'localtime') FROM rp_notification_history WHERE owner='%s' ORDER BY id DESC LIMIT 5",
            owner);
        new DBResult:history = db_query(gDatabase, query);
        if (history != DBResult:0)
        {
            if (db_num_rows(history))
            {
                do
                {
                    new savedMessage[160], savedAt[24];
                    db_get_field(history, 0, savedMessage, sizeof savedMessage);
                    db_get_field(history, 1, savedAt, sizeof savedAt);
                    new cleanSavedMessage[160];
                    StripSAMPColorTags(savedMessage, cleanSavedMessage, sizeof cleanSavedMessage);
                    rowCount++;
                    format(rowText, sizeof rowText, "{E8C477}%d. {B8C9DC}%s\n{FFFFFF}%s\n\n",
                        rowCount, savedAt, cleanSavedMessage);
                    if (strlen(historyText) + strlen(rowText) < sizeof historyText)
                        strcat(historyText, rowText);
                }
                while (db_next_row(history) && rowCount < 5);
            }
            db_free_result(history);
        }
    }
    if (!rowCount)
    {
        if (gNotificationHistoryCount[playerid] == 0)
            format(historyText, sizeof historyText, "{B8C9DC}Belum ada pemberitahuan tersimpan.");
        else
        {
            format(historyText, sizeof historyText, "{49D8BA}5 PEMBERITAHUAN TERAKHIR\n{B8C9DC}Riwayat sesi saat ini\n\n");
            for (new offset; offset < gNotificationHistoryCount[playerid]; offset++)
            {
                new index = (gNotificationHistoryNext[playerid] - 1 - offset + 5) % 5;
                format(rowText, sizeof rowText, "{E8C477}%d. {FFFFFF}%s\n\n",
                    offset + 1, gNotificationHistory[playerid][index]);
                if (strlen(historyText) + strlen(rowText) < sizeof historyText)
                    strcat(historyText, rowText);
            }
        }
    }
    ShowRPInfoPanel(playerid, "RIWAYAT NOTIFIKASI", historyText);
    return 1;
}
stock CreateHUDBox(playerid, Float:x, Float:y, Float:right, Float:bottom, color)
{
    new PlayerText:td = CreatePlayerTextDraw(playerid, x, y, " ");
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.0, 0.0);
    PlayerTextDrawUseBox(playerid, td, 1);
    PlayerTextDrawBoxColor(playerid, td, color);
    PlayerTextDrawTextSize(playerid, td, right, bottom);
    PlayerTextDrawSetOutline(playerid, td, 0);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawHide(playerid, td);
    return _:td;
}

stock CreateHUDText(playerid, Float:x, Float:y, const value[], Float:letterX, Float:letterY, alignment, color, font)
{
    new textValue[256];
    format(textValue, sizeof textValue, "%s", value);
    new PlayerText:td = CreatePlayerTextDraw(playerid, x, y, textValue);
    PlayerTextDrawFont(playerid, td, font);
    PlayerTextDrawLetterSize(playerid, td, letterX, letterY);
    PlayerTextDrawAlignment(playerid, td, alignment);
    PlayerTextDrawColor(playerid, td, color);
    PlayerTextDrawSetOutline(playerid, td, 1);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawHide(playerid, td);
    return _:td;
}

stock CreatePlayerHUD(playerid)
{
    // Layout PC mempertahankan koordinat Draft 1; Android memakai kolom kompak.
    new Float:left = gHUDLayout[playerid] ? 400.0 : 15.0;
    new Float:right = gHUDLayout[playerid] ? 632.0 : 179.0;
    new Float:center = gHUDLayout[playerid] ? 516.0 : 97.0;
    new Float:headerY = 18.0;
    new Float:bodyY = 42.0;
    new Float:bodyBottom = gHUDLayout[playerid] ? 137.0 : 129.0;
    new Float:rowStart = 46.0;
    new Float:rowStep = gHUDLayout[playerid] ? 12.5 : 11.5;
    new Float:footerY = gHUDLayout[playerid] ? 140.0 : 132.0;
    new Float:serverY = gHUDLayout[playerid] ? 150.0 : 151.0;
    new Float:serverBottom = gHUDLayout[playerid] ? 220.0 : 213.0;
    new Float:needsY = gHUDLayout[playerid] ? 264.0 : 224.0;
    new Float:needsLeft = gHUDLayout[playerid] ? 185.0 : 15.0;
    new Float:needsRight = gHUDLayout[playerid] ? 450.0 : 177.0;

    gPlayerHUD[playerid] = PlayerText:CreateHUDBox(playerid, left, headerY, right, headerY + (gHUDLayout[playerid] ? 22.0 : 16.0), 0x176B83F5);
    gLogoHUD[playerid] = PlayerText:CreateHUDText(playerid, center, headerY + 2.0, "REPUBLIK ROLEPLAY", gHUDLayout[playerid] ? 0.20 : 0.16, gHUDLayout[playerid] ? 0.85 : 0.66, 2, 0xFFFFFFFF, 2);
    gLogoSubHUD[playerid] = PlayerText:CreateHUDText(playerid, center, headerY + 13.0, "IDENTITAS WARGA", gHUDLayout[playerid] ? 0.12 : 0.10, gHUDLayout[playerid] ? 0.55 : 0.43, 2, 0xD9ECFFFF, 1);
    gIdentityHUD[playerid] = PlayerText:CreateHUDBox(playerid, left, bodyY, right, bodyBottom, 0x091827F5);

    new const labels[7][] = {"NAMA", "LEVEL", "PEKERJAAN", "UANG", "BANK", "PING", "STATUS"};
    for (new row; row < 7; row++)
    {
        new Float:y = rowStart + (float(row) * rowStep);
        gProfileLabelHUD[playerid][row] = PlayerText:CreateHUDText(playerid, left + 8.0, y, labels[row], gHUDLayout[playerid] ? 0.13 : 0.11, gHUDLayout[playerid] ? 0.58 : 0.48, 1, 0xAFC4D8FF, 1);
        gProfileValueHUD[playerid][row] = PlayerText:CreateHUDText(playerid, right - 8.0, y, "-", gHUDLayout[playerid] ? 0.13 : 0.11, gHUDLayout[playerid] ? 0.58 : 0.48, 3, 0xFFFFFFFF, 1);
    }

    gProfileFooterHUD[playerid] = PlayerText:CreateHUDBox(playerid, left, footerY, right, footerY + (gHUDLayout[playerid] ? 14.0 : 10.0), 0x123248F5);
    gNeedsHUD[playerid] = PlayerText:CreateHUDText(playerid, center, footerY + 3.0,
        "REPUBLIK ROLEPLAY  //  HUD WARGA", gHUDLayout[playerid] ? 0.105 : 0.09, gHUDLayout[playerid] ? 0.48 : 0.40, 2, 0xF0C879FF, 1);

    // Informasi server: jumlah warga online dan ping pemain selalu aktual.
    gServerInfoHUD[playerid] = PlayerText:CreateHUDBox(playerid, left, serverY, right, gHUDLayout[playerid] ? serverBottom : (serverY + 62.0), 0x071522F2);
    gServerMessageHUD[playerid][0] = PlayerText:CreateHUDText(playerid, center, serverY + 3.0, "STATUS KOTA", gHUDLayout[playerid] ? 0.16 : 0.14, gHUDLayout[playerid] ? 0.70 : 0.60, 2, 0x42D8C2FF, 2);
    gServerMessageHUD[playerid][1] = PlayerText:CreateHUDText(playerid, center, serverY + 17.0, "WARGA ONLINE: 0", gHUDLayout[playerid] ? 0.12 : 0.10, gHUDLayout[playerid] ? 0.52 : 0.44, 2, 0xFFFFFFFF, 1);
    gServerMessageHUD[playerid][2] = PlayerText:CreateHUDText(playerid, center, serverY + 31.0, "KONEKSI: -- ms", gHUDLayout[playerid] ? 0.11 : 0.09, gHUDLayout[playerid] ? 0.48 : 0.40, 2, 0xAFC4D8FF, 1);

    // Latar panel status Android; PC memakai empat kartu status Draft 1.
    gNeedsPanelBG[playerid] = PlayerText:CreateHUDBox(playerid, needsLeft, needsY, needsRight, needsY + (gHUDLayout[playerid] ? 75.0 : 33.0), 0x091827F5);

    new const needLabels[4][] = {"LAP", "HAUS", "HP", "ST"};
    for (new row; row < 4; row++)
    {
        if (gHUDLayout[playerid])
        {
            new Float:needRowY = 284.0 + (float(row) * 14.0);
            gNeedRowHUD[playerid][row] = PlayerText:CreateHUDText(playerid, 197.0, needRowY, needLabels[row], 0.13, 0.58, 1, 0xAFC4D8FF, 1);
            gNeedPercentHUD[playerid][row] = PlayerText:CreateHUDText(playerid, 440.0, needRowY, "100%", 0.13, 0.58, 3, 0xFFFFFFFF, 1);
            gNeedBarBGHUD[playerid][row] = PlayerText:CreateHUDBox(playerid, 270.0, needRowY + 6.0, 390.0, needRowY + 11.0, 0x123248F5);
            gNeedBarFillHUD[playerid][row] = PlayerText:CreateHUDBox(playerid, 270.0, needRowY + 6.0, 272.0, needRowY + 11.0, 0x42D8C2FF);
        }
        else
        {
            new Float:needLeft = 15.0 + (float(row) * 42.0);
            new Float:needCenter = needLeft + 18.0;
            gNeedBarBGHUD[playerid][row] = PlayerText:CreateHUDBox(playerid, needLeft, needsY, needLeft + 36.0, needsY + 33.0, 0x123248F5);
            gNeedRowHUD[playerid][row] = PlayerText:CreateHUDText(playerid, needCenter, needsY + 3.0, needLabels[row], 0.11, 0.48, 2, 0xAFC4D8FF, 1);
            gNeedPercentHUD[playerid][row] = PlayerText:CreateHUDText(playerid, needCenter, needsY + 18.0, "100%", 0.11, 0.48, 2, 0xFFFFFFFF, 1);
            gNeedBarFillHUD[playerid][row] = PlayerText:CreateHUDBox(playerid, needLeft + 2.0, needsY + 29.0, needLeft + 34.0, needsY + 31.0, 0x42D8C2FF);
        }
    }

    // Array lama tetap dibuat agar kompatibel dengan jalur cleanup yang sudah ada.
    for (new row; row < 3; row++)
        gMoneyRowHUD[playerid][row] = PlayerText:CreateHUDText(playerid, 1.0, 1.0, " ", 0.0, 0.0, 1, 0xFFFFFFFF, 1);

    new Float:toastX = gHUDLayout[playerid] ? 15.0 : 15.0;
    new Float:toastY = gHUDLayout[playerid] ? 135.0 : 270.0;
    new Float:toastRight = gHUDLayout[playerid] ? 370.0 : 179.0;
    gToastHUD[playerid] = CreatePlayerTextDraw(playerid, toastX, toastY, "NOTIFIKASI KOTA");
    PlayerTextDrawFont(playerid, gToastHUD[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gToastHUD[playerid], 0.13, 0.66);
    PlayerTextDrawColor(playerid, gToastHUD[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, gToastHUD[playerid], 1);
    PlayerTextDrawSetShadow(playerid, gToastHUD[playerid], 0);
    PlayerTextDrawUseBox(playerid, gToastHUD[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gToastHUD[playerid], 0x081A2BF7);
    PlayerTextDrawTextSize(playerid, gToastHUD[playerid], toastRight, gHUDLayout[playerid] ? 250.0 : 310.0);
    PlayerTextDrawHide(playerid, gToastHUD[playerid]);

    gQuickHelpHUD[playerid] = PlayerText:CreateHUDText(playerid, 520.0, 419.0,
        "MENU /menu   |   PROFIL /stats", 0.11, 0.56, 3, 0xFFFFFFFF, 1);
    PlayerTextDrawUseBox(playerid, gQuickHelpHUD[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gQuickHelpHUD[playerid], 0x071321E8);
    PlayerTextDrawTextSize(playerid, gQuickHelpHUD[playerid], 520.0, 20.0);
    return 1;
}

stock ApplyPlayerHUDLayout(playerid)
{
    HideCorePlayerHUD(playerid);
    PlayerTextDrawDestroy(playerid, gPlayerHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gIdentityHUD[playerid]);
    for (new row; row < 3; row++) PlayerTextDrawDestroy(playerid, gMoneyRowHUD[playerid][row]);
    PlayerTextDrawDestroy(playerid, gLogoHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gLogoSubHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gServerInfoHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gNeedsHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gNeedsPanelBG[playerid]);
    PlayerTextDrawDestroy(playerid, gProfileFooterHUD[playerid]);
    for (new row; row < 7; row++)
    {
        PlayerTextDrawDestroy(playerid, gProfileLabelHUD[playerid][row]);
        PlayerTextDrawDestroy(playerid, gProfileValueHUD[playerid][row]);
    }
    for (new row; row < 3; row++) PlayerTextDrawDestroy(playerid, gServerMessageHUD[playerid][row]);
    for (new row; row < 4; row++)
    {
        PlayerTextDrawDestroy(playerid, gNeedBarBGHUD[playerid][row]);
        PlayerTextDrawDestroy(playerid, gNeedBarFillHUD[playerid][row]);
        PlayerTextDrawDestroy(playerid, gNeedPercentHUD[playerid][row]);
        PlayerTextDrawDestroy(playerid, gNeedRowHUD[playerid][row]);
    }
    PlayerTextDrawDestroy(playerid, gToastHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gQuickHelpHUD[playerid]);
    CreatePlayerHUD(playerid);
    if (gHUDVisible[playerid] && gLoggedIn[playerid]) UpdatePlayerHUD(playerid);
    return 1;
}

stock HideCorePlayerHUD(playerid)
{
    PlayerTextDrawHide(playerid, gPlayerHUD[playerid]);
    PlayerTextDrawHide(playerid, gIdentityHUD[playerid]);
    for (new row; row < 3; row++) PlayerTextDrawHide(playerid, gMoneyRowHUD[playerid][row]);
    PlayerTextDrawHide(playerid, gLogoHUD[playerid]);
    PlayerTextDrawHide(playerid, gLogoSubHUD[playerid]);
    PlayerTextDrawHide(playerid, gServerInfoHUD[playerid]);
    PlayerTextDrawHide(playerid, gNeedsHUD[playerid]);
    PlayerTextDrawHide(playerid, gNeedsPanelBG[playerid]);
    PlayerTextDrawHide(playerid, gProfileFooterHUD[playerid]);
    for (new row; row < 7; row++)
    {
        PlayerTextDrawHide(playerid, gProfileLabelHUD[playerid][row]);
        PlayerTextDrawHide(playerid, gProfileValueHUD[playerid][row]);
    }
    for (new row; row < 3; row++) PlayerTextDrawHide(playerid, gServerMessageHUD[playerid][row]);
    PlayerTextDrawHide(playerid, gQuickHelpHUD[playerid]);
    for (new row; row < 4; row++)
    {
        PlayerTextDrawHide(playerid, gNeedBarBGHUD[playerid][row]);
        PlayerTextDrawHide(playerid, gNeedBarFillHUD[playerid][row]);
        PlayerTextDrawHide(playerid, gNeedPercentHUD[playerid][row]);
        PlayerTextDrawHide(playerid, gNeedRowHUD[playerid][row]);
    }
    PlayerTextDrawHide(playerid, gToastHUD[playerid]);
    return 1;
}

stock UpdatePlayerHUD(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid]) return 0;
    new values[7][64], jobName[32], name[MAX_PLAYER_NAME + 1], Float:health;
    GetPlayerHealth(playerid, health);
    new healthPercent = floatround(health);
    if (healthPercent < 0) healthPercent = 0;
    if (healthPercent > 100) healthPercent = 100;
    gLastHealthPercent[playerid] = healthPercent;

    if (gFaction[playerid] == 1) format(jobName, sizeof jobName, "Kepolisian");
    else if (gFaction[playerid] == 2) format(jobName, sizeof jobName, "EMS");
    else if (gFaction[playerid] == 3) format(jobName, sizeof jobName, "Mekanik");
    else
    {
        switch (gJob[playerid])
        {
            case 1: format(jobName, sizeof jobName, "Kurir");
            case 2: format(jobName, sizeof jobName, "Supir Bus");
            case 3: format(jobName, sizeof jobName, "Pekerja Umum");
            default: format(jobName, sizeof jobName, "Warga Sipil");
        }
    }

    if (gCharacterReady[playerid] && strlen(gCharacterName[playerid]))
        format(values[0], sizeof values[], "%s", gCharacterName[playerid]);
    else
    {
        GetPlayerName(playerid, name, sizeof name);
        format(values[0], sizeof values[], "%s", name);
    }
    format(values[1], sizeof values[], "%d", gLevel[playerid]);
    format(values[2], sizeof values[], "%s", jobName);
    format(values[3], sizeof values[], "$%d", gCash[playerid]);
    format(values[4], sizeof values[], "$%d", gBank[playerid]);
    format(values[5], sizeof values[], "%d ms", GetPlayerPing(playerid));
    format(values[6], sizeof values[], "Online");

    new needValue[4];
    needValue[0] = gHunger[playerid];
    needValue[1] = gThirst[playerid];
    needValue[2] = healthPercent;
    needValue[3] = gStamina[playerid];
    for (new row; row < 7; row++)
        PlayerTextDrawSetString(playerid, gProfileValueHUD[playerid][row], values[row]);
    for (new row; row < 4; row++)
    {
        if (needValue[row] < 0) needValue[row] = 0;
        if (needValue[row] > 100) needValue[row] = 100;
        new percentText[8];
        format(percentText, sizeof percentText, "%d%%", needValue[row]);
        PlayerTextDrawSetString(playerid, gNeedPercentHUD[playerid][row], percentText);
        new barColor;
        if (needValue[row] <= 20) barColor = 0xF05A5AFF;
        else if (needValue[row] <= 45) barColor = 0xE8C477FF;
        else
        {
            switch (row)
            {
                case 0: barColor = 0xF5A623FF;
                case 1: barColor = 0x35BDEBFF;
                case 2: barColor = 0x49D8BAFF;
                default: barColor = 0xB8E35AFF;
            }
        }
        PlayerTextDrawBoxColor(playerid, gNeedBarFillHUD[playerid][row], barColor);
        if (gHUDLayout[playerid])
        {
            new Float:needRowY = 284.0 + (float(row) * 14.0);
            new Float:barRight = 270.0 + (1.18 * float(needValue[row]));
            if (barRight < 272.0) barRight = 272.0;
            if (barRight > 390.0) barRight = 390.0;
            PlayerTextDrawTextSize(playerid, gNeedBarFillHUD[playerid][row], barRight, needRowY + 11.0);
        }
        else
        {
            new Float:left = 468.0 + (float(row) * 42.0);
            new Float:fillRight = left + 2.0 + (0.30 * float(needValue[row]));
            if (fillRight > left + 34.0) fillRight = left + 34.0;
            PlayerTextDrawTextSize(playerid, gNeedBarFillHUD[playerid][row], fillRight, 255.0);
        }
    }

    new serverLine[96], pingLine[64];
    format(serverLine, sizeof serverLine, "Warga online: %d / %d", gConnectedPlayerCount, MAX_PLAYERS);
    format(pingLine, sizeof pingLine, "Ping koneksi: %d ms", GetPlayerPing(playerid));
    PlayerTextDrawSetString(playerid, gServerMessageHUD[playerid][1], serverLine);
    PlayerTextDrawSetString(playerid, gServerMessageHUD[playerid][2], pingLine);

    if (gHUDVisible[playerid])
    {
        PlayerTextDrawShow(playerid, gPlayerHUD[playerid]);
        PlayerTextDrawShow(playerid, gIdentityHUD[playerid]);
        PlayerTextDrawShow(playerid, gLogoHUD[playerid]);
        PlayerTextDrawShow(playerid, gLogoSubHUD[playerid]);
        PlayerTextDrawShow(playerid, gServerInfoHUD[playerid]);
        PlayerTextDrawShow(playerid, gNeedsHUD[playerid]);
        if (gHUDLayout[playerid]) PlayerTextDrawShow(playerid, gNeedsPanelBG[playerid]);
        PlayerTextDrawShow(playerid, gProfileFooterHUD[playerid]);
        for (new row; row < 7; row++)
        {
            PlayerTextDrawShow(playerid, gProfileLabelHUD[playerid][row]);
            PlayerTextDrawShow(playerid, gProfileValueHUD[playerid][row]);
        }
        for (new row; row < 3; row++) PlayerTextDrawShow(playerid, gServerMessageHUD[playerid][row]);
        if (!gHUDLayout[playerid]) PlayerTextDrawShow(playerid, gQuickHelpHUD[playerid]);
        if (gToastTimer[playerid] && gToastBuffer[playerid][0] != '\0')
        {
            PlayerTextDrawSetString(playerid, gToastHUD[playerid], gToastBuffer[playerid]);
            PlayerTextDrawColor(playerid, gToastHUD[playerid], gToastColor[playerid]);
            PlayerTextDrawShow(playerid, gToastHUD[playerid]);
        }
        for (new row; row < 4; row++)
        {
            PlayerTextDrawShow(playerid, gNeedBarBGHUD[playerid][row]);
            PlayerTextDrawShow(playerid, gNeedBarFillHUD[playerid][row]);
            PlayerTextDrawShow(playerid, gNeedPercentHUD[playerid][row]);
            PlayerTextDrawShow(playerid, gNeedRowHUD[playerid][row]);
        }
    }
    else HideCorePlayerHUD(playerid);
    return 1;
}
stock SyncMoney(playerid)
{
    ResetPlayerMoney(playerid);
    UpdatePlayerHUD(playerid);
    return 1;
}

stock SaveNeeds(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query,
        "INSERT OR REPLACE INTO rp_needs (name,hunger,thirst,stamina) VALUES ('%s',%d,%d,%d)",
        name, gHunger[playerid], gThirst[playerid], gStamina[playerid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    new DBResult:verify = db_query(gDatabase, "SELECT changes() AS affected");
    if (verify == DBResult:0 || !db_num_rows(verify) ||
        db_get_field_assoc_int(verify, "affected") != 1)
    {
        if (verify != DBResult:0) db_free_result(verify);
        return 0;
    }
    db_free_result(verify);
    return 1;
}

stock LoadNeeds(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query,
        "INSERT OR IGNORE INTO rp_needs (name,hunger,thirst,stamina) VALUES ('%s',100,100,100)", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    format(query, sizeof query, "SELECT hunger,thirst,stamina FROM rp_needs WHERE name='%s' LIMIT 1", name);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    if (db_num_rows(result))
    {
        gHunger[playerid] = db_get_field_assoc_int(result, "hunger");
        gThirst[playerid] = db_get_field_assoc_int(result, "thirst");
        gStamina[playerid] = db_get_field_assoc_int(result, "stamina");
        if (gHunger[playerid] < 0) gHunger[playerid] = 0;
        if (gHunger[playerid] > 100) gHunger[playerid] = 100;
        if (gThirst[playerid] < 0) gThirst[playerid] = 0;
        if (gThirst[playerid] > 100) gThirst[playerid] = 100;
        if (gStamina[playerid] < 0) gStamina[playerid] = 0;
        if (gStamina[playerid] > 100) gStamina[playerid] = 100;
    }
    db_free_result(result);
    gHungerClock[playerid] = 0;
    gThirstClock[playerid] = 0;
    gNeedsSaveClock[playerid] = 0;
    gCriticalNeedsClock[playerid] = 0;
    UpdatePlayerHUD(playerid);
    return 1;
}


stock InventoryTotal(playerid)
{
    return gInventory[playerid][1] + gInventory[playerid][2] + gInventory[playerid][3];
}

stock SaveInventoryItem(playerid, itemid)
{
    if (itemid < 1 || itemid > 3 || !IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    if (gInventory[playerid][itemid] <= 0)
        format(query, sizeof query, "DELETE FROM rp_inventory WHERE owner='%s' AND item_id=%d", name, itemid);
    else
        format(query, sizeof query, "INSERT OR REPLACE INTO rp_inventory (owner,item_id,quantity) VALUES ('%s',%d,%d)",
            name, itemid, gInventory[playerid][itemid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    if (gInventory[playerid][itemid] > 0)
    {
        new DBResult:verify = db_query(gDatabase, "SELECT changes() AS affected");
        if (verify == DBResult:0 || !db_num_rows(verify) ||
            db_get_field_assoc_int(verify, "affected") != 1)
        {
            if (verify != DBResult:0) db_free_result(verify);
            return 0;
        }
        db_free_result(verify);
    }
    return 1;
}

stock LoadInventory(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[192], remaining = 30;
    SafeName(playerid, name, sizeof name);
    for (new itemid = 1; itemid <= 3; itemid++)
    {
        gInventory[playerid][itemid] = 0;
        format(query, sizeof query, "SELECT quantity FROM rp_inventory WHERE owner='%s' AND item_id=%d LIMIT 1", name, itemid);
        new DBResult:result = db_query(gDatabase, query);
        if (result == DBResult:0) return 0;
        if (db_num_rows(result))
            gInventory[playerid][itemid] = db_get_field_assoc_int(result, "quantity");
        db_free_result(result);
        if (gInventory[playerid][itemid] < 0) gInventory[playerid][itemid] = 0;
        if (gInventory[playerid][itemid] > remaining) gInventory[playerid][itemid] = remaining;
        remaining -= gInventory[playerid][itemid];
        // Rapikan data lama agar kapasitas tetap konsisten setelah login.
        if (!SaveInventoryItem(playerid, itemid))
        {
            printf("[RP-INVENTORY] Gagal menyimpan normalisasi item %d untuk playerid=%d.", itemid, playerid);
            return 0;
        }
    }
    return 1;
}

stock ShowInventory(playerid)
{
    new text[256], title[96];
    format(title, sizeof title, "{49D8BA}INVENTARIS WARGA {E8C477}| {FFFFFF}%d/30 SLOT", InventoryTotal(playerid));
    // TABLIST hanya boleh berisi header dan baris data yang dipisahkan newline.
    // Teks petunjuk/kapasitas tambahan di sini akan dianggap sebagai baris tabel rusak.
    format(text, sizeof text,
        "{49D8BA}PERLENGKAPAN\t{E8C477}STOK\t{70C8F0}AKSI\n{FFFFFF}ROTI\t%d\t{72E0B0}GUNAKAN\n{FFFFFF}AIR MINERAL\t%d\t{72E0B0}GUNAKAN\n{FFFFFF}KOTAK P3K\t%d\t{72E0B0}GUNAKAN",
        gInventory[playerid][1], gInventory[playerid][2], gInventory[playerid][3]);
    ShowPlayerDialog(playerid, DIALOG_PLAYER_INVENTORY, DIALOG_STYLE_TABLIST_HEADERS,
        title, text, "GUNAKAN", "TUTUP");
    return 1;
}

stock VehicleTrunkTotal(playerid)
{
    return gVehicleTrunk[playerid][1] + gVehicleTrunk[playerid][2] + gVehicleTrunk[playerid][3];
}

stock SaveVehicleTrunkItem(playerid, itemid)
{
    if (itemid < 1 || itemid > 3 || !IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    if (gVehicleTrunk[playerid][itemid] <= 0)
        format(query, sizeof query, "DELETE FROM rp_vehicle_trunk WHERE owner='%s' AND item_id=%d", name, itemid);
    else
        format(query, sizeof query, "INSERT OR REPLACE INTO rp_vehicle_trunk (owner,item_id,quantity) VALUES ('%s',%d,%d)",
            name, itemid, gVehicleTrunk[playerid][itemid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    if (gVehicleTrunk[playerid][itemid] > 0)
    {
        new DBResult:verify = db_query(gDatabase, "SELECT changes() AS affected");
        if (verify == DBResult:0 || !db_num_rows(verify) ||
            db_get_field_assoc_int(verify, "affected") != 1)
        {
            if (verify != DBResult:0) db_free_result(verify);
            return 0;
        }
        db_free_result(verify);
    }
    return 1;
}

stock LoadVehicleTrunk(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[192], remaining = 50;
    SafeName(playerid, name, sizeof name);
    for (new itemid = 1; itemid <= 3; itemid++)
    {
        gVehicleTrunk[playerid][itemid] = 0;
        format(query, sizeof query, "SELECT quantity FROM rp_vehicle_trunk WHERE owner='%s' AND item_id=%d LIMIT 1", name, itemid);
        new DBResult:result = db_query(gDatabase, query);
        if (result == DBResult:0) return 0;
        if (db_num_rows(result)) gVehicleTrunk[playerid][itemid] = db_get_field_assoc_int(result, "quantity");
        db_free_result(result);
        if (gVehicleTrunk[playerid][itemid] < 0) gVehicleTrunk[playerid][itemid] = 0;
        if (gVehicleTrunk[playerid][itemid] > remaining) gVehicleTrunk[playerid][itemid] = remaining;
        remaining -= gVehicleTrunk[playerid][itemid];
        // Bersihkan data lama yang melebihi kapasitas total bagasi.
        if (!SaveVehicleTrunkItem(playerid, itemid))
        {
            printf("[RP-VEHICLE-TRUNK] Gagal menyimpan normalisasi item %d untuk playerid=%d.", itemid, playerid);
            return 0;
        }
    }
    return 1;
}

stock IsNearOwnVehicleForTrunk(playerid)
{
    if (gOwnedVehicleModel[playerid] <= 0) return 0;
    if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return 0;
    // Bagasi hanya dapat diakses saat kendaraan benar-benar dipanggil ke dunia.
    if (gVehicle[playerid] == INVALID_VEHICLE_ID || !IsValidVehicle(gVehicle[playerid])) return -2;
    if (gVehicleLocked[playerid]) return -1;

    new Float:carX, Float:carY, Float:carZ;
    GetVehiclePos(gVehicle[playerid], carX, carY, carZ);
    if (!IsPlayerInRangeOfPoint(playerid, 5.0, carX, carY, carZ)) return 0;
    return 1;
}

stock ShowVehicleTrunk(playerid)
{
    new text[384];
    format(text, sizeof text,
        "{49D8BA}RUANG PENYIMPANAN KENDARAAN\n{FFFFFF}Kapasitas terpakai: {E8C477}%d / 50 SLOT\n\n{49D8BA}ISI BAGASI\n{FFFFFF}ROTI                         {E8C477}%d\n{FFFFFF}AIR MINERAL          {70C8F0}%d\n{FFFFFF}KOTAK P3K               {72E0B0}%d\n\n{49D8BA}KELOLA BARANG\n{FFFFFF}Simpan: {E8C477}/putitem ID JUMLAH\n{FFFFFF}Ambil:  {E8C477}/takeitem ID JUMLAH\n\n{B8C9DC}KODE ITEM: 1 Roti  |  2 Air  |  3 Kotak P3K\n{B8C9DC}Gunakan perintah saat berada dekat kendaraan.",
        VehicleTrunkTotal(playerid), gVehicleTrunk[playerid][1], gVehicleTrunk[playerid][2], gVehicleTrunk[playerid][3]);
    ShowRPInfoPanel(playerid, "BAGASI KENDARAAN", text);
    return 1;
}

stock CommitAdminAccountChange(playerid, oldCash, oldBank, oldLevel, oldFaction, bool:oldOnDuty)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;

    new DBResult:result = db_query(gDatabase, "BEGIN IMMEDIATE");
    if (result == DBResult:0) return 0;
    db_free_result(result);

    if (!SaveAccount(playerid))
    {
        result = db_query(gDatabase, "ROLLBACK");
        if (result != DBResult:0) db_free_result(result);
        gCash[playerid] = oldCash;
        gBank[playerid] = oldBank;
        gLevel[playerid] = oldLevel;
        gFaction[playerid] = oldFaction;
        gOnDuty[playerid] = oldOnDuty;
        SetPlayerScore(playerid, oldLevel);
        SyncMoney(playerid);
        return 0;
    }

    result = db_query(gDatabase, "COMMIT");
    if (result == DBResult:0)
    {
        result = db_query(gDatabase, "ROLLBACK");
        if (result != DBResult:0) db_free_result(result);
        gCash[playerid] = oldCash;
        gBank[playerid] = oldBank;
        gLevel[playerid] = oldLevel;
        gFaction[playerid] = oldFaction;
        gOnDuty[playerid] = oldOnDuty;
        SetPlayerScore(playerid, oldLevel);
        SyncMoney(playerid);
        return 0;
    }
    db_free_result(result);
    SyncMoney(playerid);
    return 1;
}

stock SaveAccount(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "UPDATE accounts SET cash=%d,bank=%d,level=%d,job=%d WHERE name='%s'",
        gCash[playerid], gBank[playerid], gLevel[playerid], gJob[playerid], name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    new DBResult:accountVerify = db_query(gDatabase, "SELECT changes() AS affected");
    if (accountVerify == DBResult:0 || !db_num_rows(accountVerify) ||
        db_get_field_assoc_int(accountVerify, "affected") != 1)
    {
        if (accountVerify != DBResult:0) db_free_result(accountVerify);
        return 0;
    }
    db_free_result(accountVerify);
    UpdatePlayerHUD(playerid);
    format(query, sizeof query, "UPDATE rp_profiles SET faction=%d,jail=%d WHERE name='%s'",
        gFaction[playerid], gJailMinutes[playerid], name);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    new DBResult:profileVerify = db_query(gDatabase, "SELECT changes() AS affected");
    if (profileVerify == DBResult:0 || !db_num_rows(profileVerify) ||
        db_get_field_assoc_int(profileVerify, "affected") != 1)
    {
        if (profileVerify != DBResult:0) db_free_result(profileVerify);
        return 0;
    }
    db_free_result(profileVerify);
    if (!SaveNeeds(playerid)) return 0;
    return 1;
}

// Simpan perubahan saldo dan pulihkan nilai lama jika salah satu penulisan gagal.
// Ini adalah kompensasi, bukan transaksi SQLite atomik.
stock CommitMoneyChange(playerid, oldCash, oldBank)
{
    if (gDatabase == DB:0)
    {
        gCash[playerid] = oldCash;
        gBank[playerid] = oldBank;
        SyncMoney(playerid);
        return 0;
    }

    // Deposit/withdraw writes the full account inside one SQLite transaction.
    new DBResult:moneyResult = db_query(gDatabase, "BEGIN IMMEDIATE");
    if (moneyResult == DBResult:0)
    {
        gCash[playerid] = oldCash;
        gBank[playerid] = oldBank;
        SyncMoney(playerid);
        return 0;
    }
    db_free_result(moneyResult);

    if (!SaveAccount(playerid))
    {
        moneyResult = db_query(gDatabase, "ROLLBACK");
        if (moneyResult != DBResult:0) db_free_result(moneyResult);
        gCash[playerid] = oldCash;
        gBank[playerid] = oldBank;
        SyncMoney(playerid);
        return 0;
    }

    moneyResult = db_query(gDatabase, "COMMIT");
    if (moneyResult == DBResult:0)
    {
        moneyResult = db_query(gDatabase, "ROLLBACK");
        if (moneyResult != DBResult:0) db_free_result(moneyResult);
        gCash[playerid] = oldCash;
        gBank[playerid] = oldBank;
        SyncMoney(playerid);
        return 0;
    }
    db_free_result(moneyResult);
    SyncMoney(playerid);
    return 1;
}

stock TransferCashSafely(playerid, targetid, amount)
{
    if (!IsPlayerConnected(playerid) || !IsPlayerConnected(targetid) ||
        !gLoggedIn[playerid] || !gLoggedIn[targetid] || amount < 1 || gDatabase == DB:0) return 0;

    new senderCash = gCash[playerid];
    new receiverCash = gCash[targetid];
    if (senderCash < amount || receiverCash > 100000000 - amount) return 0;

    // Kedua akun disimpan dalam satu transaksi SQLite agar transfer tidak
    // pernah tersimpan hanya pada salah satu sisi.
    new DBResult:transactionResult = db_query(gDatabase, "BEGIN IMMEDIATE");
    if (transactionResult == DBResult:0) return 0;
    db_free_result(transactionResult);

    gCash[playerid] -= amount;
    gCash[targetid] += amount;
    if (!SaveAccount(playerid) || !SaveAccount(targetid))
    {
        gCash[playerid] = senderCash;
        gCash[targetid] = receiverCash;
        transactionResult = db_query(gDatabase, "ROLLBACK");
        if (transactionResult != DBResult:0) db_free_result(transactionResult);
        SyncMoney(playerid);
        SyncMoney(targetid);
        SaveAccount(playerid);
        SaveAccount(targetid);
        return 0;
    }

    transactionResult = db_query(gDatabase, "COMMIT");
    if (transactionResult == DBResult:0)
    {
        transactionResult = db_query(gDatabase, "ROLLBACK");
        if (transactionResult != DBResult:0) db_free_result(transactionResult);
        gCash[playerid] = senderCash;
        gCash[targetid] = receiverCash;
        SyncMoney(playerid);
        SyncMoney(targetid);
        SaveAccount(playerid);
        SaveAccount(targetid);
        return 0;
    }
    db_free_result(transactionResult);
    SyncMoney(playerid);
    SyncMoney(targetid);
    return 1;
}

stock LoadAdminLevel(playerid)
{
    if (gDatabase == DB:0 || !IsPlayerConnected(playerid) || !gLoggedIn[playerid]) return 0;
    new name[MAX_PLAYER_NAME + 1], query[192];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT level FROM admin_levels WHERE name='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    gAdminLevel[playerid] = 0;
    if (db_num_rows(result)) gAdminLevel[playerid] = db_get_field_assoc_int(result, "level");
    db_free_result(result);

    // OWNER tetap ditentukan oleh akun SA-MP yang sudah lolos autentikasi.
    // Level 5 tidak disimpan sebagai hak sementara di tabel admin_levels.
    if (!strcmp(name, "Faisal288", true)) gAdminLevel[playerid] = 0;
    else if (!strcmp(name, "Azamzuki", true)) gAdminLevel[playerid] = 5;
    return 1;
}

stock LoadVehicleData(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    gVehicleFuel[playerid] = 100.0;
    gVehicleStoredHealth[playerid] = 1000.0;
    gVehicleX[playerid] = 1680.0;
    gVehicleY[playerid] = -2245.0;
    gVehicleZ[playerid] = 13.3;
    gVehicleAngle[playerid] = 90.0;
    gVehicleColor1[playerid] = 1;
    gVehicleColor2[playerid] = 1;
    gVehicleLocked[playerid] = false;
    gVehicleEngineOn[playerid] = false;
    gVehicleSaveClock[playerid] = 0;
    if (gOwnedVehicleModel[playerid] <= 0) return 1;

    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT model,x,y,z,angle,color1,color2,fuel,health,locked FROM rp_owned_vehicles WHERE owner='%s' LIMIT 1", name);
    new DBResult:vehicleResult = db_query(gDatabase, query);
    if (vehicleResult == DBResult:0) return 0;
    if (db_num_rows(vehicleResult))
    {
        gOwnedVehicleModel[playerid] = db_get_field_assoc_int(vehicleResult, "model");
        gVehicleX[playerid] = db_get_field_assoc_float(vehicleResult, "x");
        gVehicleY[playerid] = db_get_field_assoc_float(vehicleResult, "y");
        gVehicleZ[playerid] = db_get_field_assoc_float(vehicleResult, "z");
        gVehicleAngle[playerid] = db_get_field_assoc_float(vehicleResult, "angle");
        gVehicleColor1[playerid] = db_get_field_assoc_int(vehicleResult, "color1");
        gVehicleColor2[playerid] = db_get_field_assoc_int(vehicleResult, "color2");
        gVehicleFuel[playerid] = db_get_field_assoc_float(vehicleResult, "fuel");
        gVehicleStoredHealth[playerid] = db_get_field_assoc_float(vehicleResult, "health");
        gVehicleLocked[playerid] = db_get_field_assoc_int(vehicleResult, "locked") != 0;
    }
    db_free_result(vehicleResult);

    // Tolak model kendaraan yang tidak termasuk katalog resmi server.
    // Ini melindungi CreateVehicle dari model rusak akibat database lama atau edit manual.
    if (gOwnedVehicleModel[playerid] != 411 && gOwnedVehicleModel[playerid] != 560 &&
        gOwnedVehicleModel[playerid] != 429 && gOwnedVehicleModel[playerid] != 562 &&
        gOwnedVehicleModel[playerid] != 405 && gOwnedVehicleModel[playerid] != 426 &&
        gOwnedVehicleModel[playerid] != 415 && gOwnedVehicleModel[playerid] != 559)
    {
        if (gOwnedVehicleModel[playerid] > 0)
        {
            new invalidModel = gOwnedVehicleModel[playerid];
            new DBResult:cleanupResult = db_query(gDatabase, "BEGIN IMMEDIATE");
            if (cleanupResult == DBResult:0) return 0;
            db_free_result(cleanupResult);

            format(query, sizeof query, "DELETE FROM rp_owned_vehicles WHERE owner='%s'", name);
            cleanupResult = db_query(gDatabase, query);
            if (cleanupResult == DBResult:0)
            {
                cleanupResult = db_query(gDatabase, "ROLLBACK");
                if (cleanupResult != DBResult:0) db_free_result(cleanupResult);
                return 0;
            }
            db_free_result(cleanupResult);

            format(query, sizeof query, "UPDATE rp_assets SET vehicle_model=0 WHERE name='%s'", name);
            cleanupResult = db_query(gDatabase, query);
            if (cleanupResult == DBResult:0)
            {
                cleanupResult = db_query(gDatabase, "ROLLBACK");
                if (cleanupResult != DBResult:0) db_free_result(cleanupResult);
                return 0;
            }
            db_free_result(cleanupResult);

            cleanupResult = db_query(gDatabase, "COMMIT");
            if (cleanupResult == DBResult:0)
            {
                cleanupResult = db_query(gDatabase, "ROLLBACK");
                if (cleanupResult != DBResult:0) db_free_result(cleanupResult);
                return 0;
            }
            db_free_result(cleanupResult);
            gOwnedVehicleModel[playerid] = 0;
            format(query, sizeof query, "Model kendaraan tidak dikenal (%d) dihapus dari data akun.", invalidModel);
            AuditLog(-1, playerid, "INVALID_VEHICLE_MODEL_CLEANED", query);
            RP_SendClientMessage(playerid, COLOR_RED, "Data kendaraan tidak valid ditemukan dan diamankan. Hubungi OWNER jika kendaraanmu hilang.");
        }
        return 1;
    }

    if (gOwnedVehicleModel[playerid] > 0)
    {
        if (gVehicleX[playerid] < -3000.0 || gVehicleX[playerid] > 3000.0 ||
            gVehicleY[playerid] < -3000.0 || gVehicleY[playerid] > 3000.0 ||
            gVehicleZ[playerid] < -100.0 || gVehicleZ[playerid] > 1000.0)
        {
            gVehicleX[playerid] = 1680.0;
            gVehicleY[playerid] = -2245.0;
            gVehicleZ[playerid] = 13.3;
            gVehicleAngle[playerid] = 90.0;
        }
        // Validasi sudut parkir agar data rusak tidak membuat kendaraan muncul dengan rotasi abnormal.
        if (gVehicleAngle[playerid] < 0.0 || gVehicleAngle[playerid] > 360.0)
            gVehicleAngle[playerid] = 90.0;
        if (gVehicleFuel[playerid] < 0.0) gVehicleFuel[playerid] = 0.0;
        if (gVehicleFuel[playerid] > 100.0) gVehicleFuel[playerid] = 100.0;
        if (gVehicleStoredHealth[playerid] < 250.0) gVehicleStoredHealth[playerid] = 250.0;
        if (gVehicleStoredHealth[playerid] > 1000.0) gVehicleStoredHealth[playerid] = 1000.0;
        if (gVehicleColor1[playerid] < 0 || gVehicleColor1[playerid] > 255) gVehicleColor1[playerid] = 1;
        if (gVehicleColor2[playerid] < 0 || gVehicleColor2[playerid] > 255) gVehicleColor2[playerid] = 1;
        // Jangan lanjutkan pemuatan kendaraan jika hasil sanitasi gagal disimpan.
        // Ini mencegah data rusak lama terus dipakai ulang pada login berikutnya.
        if (!SaveVehicleData(playerid)) return 0;
    }
    return 1;
}

stock ReportVehicleSaveFailure(playerid, const context[])
{
    new name[MAX_PLAYER_NAME + 1];
    SafeName(playerid, name, sizeof name);
    printf("[RP-VEHICLE-SAVE] GAGAL menyimpan kendaraan %s pada proses %s.", name, context);
    return 1;
}

stock SaveVehicleData(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0 || gOwnedVehicleModel[playerid] <= 0) return 0;
    if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
    {
        GetVehiclePos(gVehicle[playerid], gVehicleX[playerid], gVehicleY[playerid], gVehicleZ[playerid]);
        GetVehicleZAngle(gVehicle[playerid], gVehicleAngle[playerid]);
        GetVehicleHealth(gVehicle[playerid], gVehicleStoredHealth[playerid]);
        if (gVehicleStoredHealth[playerid] < 250.0) gVehicleStoredHealth[playerid] = 250.0;
        if (gVehicleStoredHealth[playerid] > 1000.0) gVehicleStoredHealth[playerid] = 1000.0;
    }
    new name[MAX_PLAYER_NAME + 1], query[512];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query,
        "INSERT OR REPLACE INTO rp_owned_vehicles (owner,model,x,y,z,angle,color1,color2,fuel,health,locked) VALUES ('%s',%d,%f,%f,%f,%f,%d,%d,%f,%f,%d)",
        name, gOwnedVehicleModel[playerid], gVehicleX[playerid], gVehicleY[playerid], gVehicleZ[playerid],
        gVehicleAngle[playerid], gVehicleColor1[playerid], gVehicleColor2[playerid],
        gVehicleFuel[playerid], gVehicleStoredHealth[playerid], gVehicleLocked[playerid] ? 1 : 0);
    new DBResult:saveResult = db_query(gDatabase, query);
    if (saveResult == DBResult:0) return 0;
    db_free_result(saveResult);
    return 1;
}

stock ApplyOwnedVehicleLock(playerid)
{
    if (gVehicle[playerid] == INVALID_VEHICLE_ID || !IsValidVehicle(gVehicle[playerid])) return 0;
    for (new target; target < MAX_PLAYERS; target++)
    {
        if (!IsPlayerConnected(target)) continue;
        SetVehicleParamsForPlayer(gVehicle[playerid], target, 0,
            (gVehicleLocked[playerid] && target != playerid) ? 1 : 0);
    }
    return 1;
}

stock ApplyVehicleLocksToPlayer(targetid)
{
    if (!IsPlayerConnected(targetid)) return 0;
    for (new owner; owner < MAX_PLAYERS; owner++)
    {
        if (owner == targetid || !IsPlayerConnected(owner)) continue;
        if (gVehicle[owner] == INVALID_VEHICLE_ID || !IsValidVehicle(gVehicle[owner])) continue;
        SetVehicleParamsForPlayer(gVehicle[owner], targetid, 0, gVehicleLocked[owner] ? 1 : 0);
    }
    return 1;
}

stock SetOwnedVehicleEngine(playerid, bool:enabled)
{
    if (gVehicle[playerid] == INVALID_VEHICLE_ID || !IsValidVehicle(gVehicle[playerid])) return 0;
    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(gVehicle[playerid], engine, lights, alarm, doors, bonnet, boot, objective);
    gVehicleEngineOn[playerid] = enabled;
    SetVehicleParamsEx(gVehicle[playerid], enabled ? 1 : 0, lights, alarm, doors, bonnet, boot, objective);
    return 1;
}

stock SpawnOwnedVehicle(playerid)
{
    if (gOwnedVehicleModel[playerid] <= 0) return 0;
    if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid])) return 0;
    gVehicle[playerid] = CreateVehicle(gOwnedVehicleModel[playerid], gVehicleX[playerid], gVehicleY[playerid],
        gVehicleZ[playerid], gVehicleAngle[playerid], gVehicleColor1[playerid], gVehicleColor2[playerid], -1);
    if (gVehicle[playerid] == INVALID_VEHICLE_ID) return 0;
    SetVehicleHealth(gVehicle[playerid], gVehicleStoredHealth[playerid]);
    gVehicleEngineOn[playerid] = false;
    SetOwnedVehicleEngine(playerid, false);
    ApplyOwnedVehicleLock(playerid);
    return 1;
}

stock IsNearFuelStation(playerid)
{
    if (IsPlayerInRangeOfPoint(playerid, 12.0, 1940.8, -1772.8, 13.4)) return 1;
    if (IsPlayerInRangeOfPoint(playerid, 12.0, 1004.0, -939.3, 42.2)) return 1;
    if (IsPlayerInRangeOfPoint(playerid, 12.0, 655.3, -565.8, 16.3)) return 1;
    if (IsPlayerInRangeOfPoint(playerid, 12.0, -1675.8, 412.3, 7.2)) return 1;
    return 0;
}

stock GetVehiclePurchasePrice(model)
{
    switch (model)
    {
        case 411: return 10000;
        case 560: return 15000;
        case 429: return 18000;
        case 562: return 20000;
        case 405: return 12000;
        case 426: return 14000;
        case 415: return 22000;
        case 559: return 24000;
    }
    return 0;
}

stock GetVehicleDisplayName(model, vehicleName[], size)
{
    switch (model)
    {
        case 411: format(vehicleName, size, "Infernus");
        case 560: format(vehicleName, size, "Sultan");
        case 429: format(vehicleName, size, "Banshee");
        case 562: format(vehicleName, size, "Elegy");
        case 405: format(vehicleName, size, "Sentinel");
        case 426: format(vehicleName, size, "Premier");
        case 415: format(vehicleName, size, "Cheetah");
        case 559: format(vehicleName, size, "Jester");
        default: format(vehicleName, size, "Kendaraan");
    }
    return 1;
}

forward VehicleTick();
public VehicleTick()
{
    for (new playerid; playerid < MAX_PLAYERS; playerid++)
    {
        if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid]) continue;
        if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
        {
            if (GetPlayerState(playerid) == PLAYER_STATE_DRIVER &&
                GetPlayerVehicleID(playerid) == gVehicle[playerid] && gVehicleEngineOn[playerid])
            {
                new Float:health;
                GetVehicleHealth(gVehicle[playerid], health);
                if (health <= 250.0)
                {
                    SetOwnedVehicleEngine(playerid, false);
                    if (!SaveVehicleData(playerid)) ReportVehicleSaveFailure(playerid, "mesin rusak");
                    RP_SendClientMessage(playerid, COLOR_RED, "Mesin mati otomatis: kondisi kendaraan terlalu rusak. Hubungi mekanik.");
                    AuditLog(playerid, playerid, "VEHICLE_ENGINE_DAMAGE_SHUTDOWN", "Mesin otomatis mati karena kondisi kendaraan kritis.");
                }
                else if (gVehicleFuel[playerid] > 0.0)
                {
                    gVehicleFuel[playerid] -= 0.25;
                    if (gVehicleFuel[playerid] <= 0.0)
                    {
                        gVehicleFuel[playerid] = 0.0;
                        SetOwnedVehicleEngine(playerid, false);
                        if (!SaveVehicleData(playerid)) ReportVehicleSaveFailure(playerid, "BBM habis");
                        RP_SendClientMessage(playerid, COLOR_RED, "Bahan bakar habis. Mesin kendaraan dimatikan.");
                        AuditLog(playerid, playerid, "VEHICLE_FUEL_EMPTY", "Mesin otomatis mati karena bahan bakar habis.");
                    }
                }
            }
            gVehicleSaveClock[playerid]++;
            if (gVehicleSaveClock[playerid] >= 6)
            {
                gVehicleSaveClock[playerid] = 0;
                if (!SaveVehicleData(playerid)) ReportVehicleSaveFailure(playerid, "penyimpanan berkala");
            }
        }
    }
    return 1;
}

stock LoadAccount(playerid)
{
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT cash,bank,level,job FROM accounts WHERE name='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    if (!db_num_rows(result))
    {
        db_free_result(result);
        printf("[RP-LOAD] Akun %s tidak ditemukan saat memuat data.", name);
        return 0;
    }
    gCash[playerid] = db_get_field_assoc_int(result, "cash");
    gBank[playerid] = db_get_field_assoc_int(result, "bank");
    gLevel[playerid] = db_get_field_assoc_int(result, "level");
    gJob[playerid] = db_get_field_assoc_int(result, "job");
    db_free_result(result);
    // Tolak data ekonomi/progres yang rusak; jangan tampilkan nilai fallback atau menimpanya.
    if (gCash[playerid] < 0 || gCash[playerid] > 100000000 ||
        gBank[playerid] < 0 || gBank[playerid] > 100000000 ||
        gLevel[playerid] < 1 || gLevel[playerid] > 1000 ||
        gJob[playerid] < 0 || gJob[playerid] > 3)
    {
        printf("[RP-LOAD] Data akun di luar batas untuk %s; login dihentikan demi keamanan.", name);
        return 0;
    }
    format(query, sizeof query, "SELECT faction,jail FROM rp_profiles WHERE name='%s' LIMIT 1", name);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    if (!db_num_rows(result))
    {
        db_free_result(result);
        printf("[RP-LOAD] Profil akun %s tidak ditemukan.", name);
        return 0;
    }
    gFaction[playerid] = db_get_field_assoc_int(result, "faction");
    gJailMinutes[playerid] = db_get_field_assoc_int(result, "jail");
    db_free_result(result);
    if (gFaction[playerid] < 0 || gFaction[playerid] > 3 ||
        gJailMinutes[playerid] < 0 || gJailMinutes[playerid] > 43200)
    {
        printf("[RP-LOAD] Data fraksi/hukuman tidak valid untuk %s; login dihentikan.", name);
        return 0;
    }
    // Sinkronkan deadline hukuman agar waktu tetap berjalan saat pemain offline.
    format(query, sizeof query, "SELECT CAST((strftime('%%s',release_at)-strftime('%%s','now','localtime')+59)/60 AS INTEGER) AS remaining FROM rp_jail_state WHERE name='%s' LIMIT 1", name);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    if (db_num_rows(result))
    {
        gJailMinutes[playerid] = db_get_field_assoc_int(result, "remaining");
        if (gJailMinutes[playerid] < 0) gJailMinutes[playerid] = 0;
    }
    else if (gJailMinutes[playerid] > 0)
    {
        format(query, sizeof query, "INSERT OR REPLACE INTO rp_jail_state (name,release_at) VALUES ('%s',datetime('now','localtime','+%d minutes'))", name, gJailMinutes[playerid]);
        new DBResult:migrateResult = db_query(gDatabase, query);
        if (migrateResult == DBResult:0) { db_free_result(result); return 0; }
        db_free_result(migrateResult);
    }
    db_free_result(result);
    if (gJailMinutes[playerid] <= 0)
    {
        format(query, sizeof query, "DELETE FROM rp_jail_state WHERE name='%s'", name);
        new DBResult:clearJailResult = db_query(gDatabase, query);
        if (clearJailResult == DBResult:0) return 0;
        db_free_result(clearJailResult);
        // Tandai perkara terakhir selesai jika waktu hukuman habis saat pemain offline.
        format(query, sizeof query, "UPDATE rp_criminal_records SET status=0,released_by='AUTO',released_at=CURRENT_TIMESTAMP WHERE suspect='%s' AND status=1", name);
        new DBResult:expiredRecordResult = db_query(gDatabase, query);
        if (expiredRecordResult == DBResult:0) return 0;
        db_free_result(expiredRecordResult);
        format(query, sizeof query, "UPDATE rp_profiles SET jail=0 WHERE name='%s'", name);
        new DBResult:expiredProfileResult = db_query(gDatabase, query);
        if (expiredProfileResult == DBResult:0) return 0;
        db_free_result(expiredProfileResult);
    }
    gFactionRank[playerid] = 0;
    if (gFaction[playerid] >= 1 && gFaction[playerid] <= 3)
    {
        format(query, sizeof query, "SELECT rank FROM rp_faction_ranks WHERE name='%s' AND faction=%d LIMIT 1", name, gFaction[playerid]);
        result = db_query(gDatabase, query);
        if (result == DBResult:0) return 0;
        if (db_num_rows(result)) gFactionRank[playerid] = db_get_field_assoc_int(result, "rank");
        db_free_result(result);
        if (gFactionRank[playerid] < 1 || gFactionRank[playerid] > 5) gFactionRank[playerid] = 1;
        format(query, sizeof query, "INSERT OR IGNORE INTO rp_faction_ranks (name,faction,rank) VALUES ('%s',%d,1)", name, gFaction[playerid]);
        result = db_query(gDatabase, query);
        if (result == DBResult:0) return 0;
        db_free_result(result);
    }
    format(query, sizeof query, "SELECT house_id,business_id,vehicle_model FROM rp_assets WHERE name='%s' LIMIT 1", name);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    if (db_num_rows(result))
    {
        gHouse[playerid] = db_get_field_assoc_int(result, "house_id");
        gBusiness[playerid] = db_get_field_assoc_int(result, "business_id");
        gOwnedVehicleModel[playerid] = db_get_field_assoc_int(result, "vehicle_model");
    }
    db_free_result(result);
    if (!LoadVehicleData(playerid)) return 0;
    if (!LoadNeeds(playerid)) return 0;
    // Preferensi layout HUD disimpan berdasarkan nama akun, bukan slot playerid.
    format(query, sizeof query, "SELECT layout FROM rp_hud_settings WHERE name='%s' LIMIT 1", name);
    result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    gHUDLayout[playerid] = 0;
    if (db_num_rows(result))
    {
        new savedLayout = db_get_field_assoc_int(result, "layout");
        if (savedLayout < 0 || savedLayout > 1)
        {
            db_free_result(result);
            printf("[RP-LOAD] Preferensi HUD tidak valid untuk %s; login dihentikan.", name);
            return 0;
        }
        gHUDLayout[playerid] = savedLayout;
    }
    db_free_result(result);
    ApplyPlayerHUDLayout(playerid);
    return 1;
}

stock SaveAssets(playerid)
{
    // Jangan menulis aset sebelum pemain berhasil login dan database siap.
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "INSERT OR REPLACE INTO rp_assets (name,house_id,business_id,vehicle_model) VALUES ('%s',%d,%d,%d)",
        name, gHouse[playerid], gBusiness[playerid], gOwnedVehicleModel[playerid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    new DBResult:verify = db_query(gDatabase, "SELECT changes() AS affected");
    if (verify == DBResult:0 || !db_num_rows(verify) ||
        db_get_field_assoc_int(verify, "affected") != 1)
    {
        if (verify != DBResult:0) db_free_result(verify);
        return 0;
    }
    db_free_result(verify);
    return 1;
}

stock CreateLoginBrand(playerid)
{
    // Panel utama dibuat lebih ringkas agar area login tidak menutupi layar.
    gLoginPanel[playerid] = CreatePlayerTextDraw(playerid, 156.0, 62.0, " ");
    PlayerTextDrawFont(playerid, gLoginPanel[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gLoginPanel[playerid], 0.0, 0.0);
    PlayerTextDrawTextSize(playerid, gLoginPanel[playerid], 484.0, 232.0);
    PlayerTextDrawUseBox(playerid, gLoginPanel[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gLoginPanel[playerid], 0x071523FA);
    PlayerTextDrawColor(playerid, gLoginPanel[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, gLoginPanel[playerid], 0);
    PlayerTextDrawSetOutline(playerid, gLoginPanel[playerid], 0);
    PlayerTextDrawHide(playerid, gLoginPanel[playerid]);

    // Aksen vertikal teal memberi identitas visual pada panel login.
    gLoginAccent[playerid] = CreatePlayerTextDraw(playerid, 156.0, 62.0, " ");
    PlayerTextDrawFont(playerid, gLoginAccent[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gLoginAccent[playerid], 0.0, 0.0);
    PlayerTextDrawTextSize(playerid, gLoginAccent[playerid], 163.0, 232.0);
    PlayerTextDrawUseBox(playerid, gLoginAccent[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gLoginAccent[playerid], 0x42D8C2FF);
    PlayerTextDrawColor(playerid, gLoginAccent[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, gLoginAccent[playerid], 0);
    PlayerTextDrawSetOutline(playerid, gLoginAccent[playerid], 0);
    PlayerTextDrawHide(playerid, gLoginAccent[playerid]);

    // Kotak informasi kecil dengan aksen hijau mint.
    gLoginInfoPanel[playerid] = CreatePlayerTextDraw(playerid, 185.0, 143.0, " ");
    PlayerTextDrawFont(playerid, gLoginInfoPanel[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gLoginInfoPanel[playerid], 0.0, 0.0);
    PlayerTextDrawTextSize(playerid, gLoginInfoPanel[playerid], 455.0, 212.0);
    PlayerTextDrawUseBox(playerid, gLoginInfoPanel[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gLoginInfoPanel[playerid], 0x102B40F7);
    PlayerTextDrawColor(playerid, gLoginInfoPanel[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, gLoginInfoPanel[playerid], 0);
    PlayerTextDrawSetOutline(playerid, gLoginInfoPanel[playerid], 0);
    PlayerTextDrawHide(playerid, gLoginInfoPanel[playerid]);

    gLoginTitle[playerid] = CreatePlayerTextDraw(playerid, 320.0, 79.0, "REPUBLIK ROLEPLAY");
    PlayerTextDrawFont(playerid, gLoginTitle[playerid], 2);
    PlayerTextDrawLetterSize(playerid, gLoginTitle[playerid], 0.48, 2.05);
    PlayerTextDrawAlignment(playerid, gLoginTitle[playerid], 2);
    PlayerTextDrawColor(playerid, gLoginTitle[playerid], 0xF0C879FF);
    PlayerTextDrawSetOutline(playerid, gLoginTitle[playerid], 1);
    PlayerTextDrawSetShadow(playerid, gLoginTitle[playerid], 0);
    PlayerTextDrawHide(playerid, gLoginTitle[playerid]);

    gLoginSubtitle[playerid] = CreatePlayerTextDraw(playerid, 320.0, 112.0, "SERVER ROLEPLAY PC & ANDROID");
    PlayerTextDrawFont(playerid, gLoginSubtitle[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gLoginSubtitle[playerid], 0.17, 0.78);
    PlayerTextDrawAlignment(playerid, gLoginSubtitle[playerid], 2);
    PlayerTextDrawColor(playerid, gLoginSubtitle[playerid], 0x6BE2D5FF);
    PlayerTextDrawSetOutline(playerid, gLoginSubtitle[playerid], 1);
    PlayerTextDrawSetShadow(playerid, gLoginSubtitle[playerid], 0);
    PlayerTextDrawHide(playerid, gLoginSubtitle[playerid]);

    gLoginHint[playerid] = CreatePlayerTextDraw(playerid, 320.0, 153.0, "INFO KOTA  |  BONUS WARGA  |  ACARA HARI INI");
    PlayerTextDrawFont(playerid, gLoginHint[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gLoginHint[playerid], 0.15, 0.72);
    PlayerTextDrawAlignment(playerid, gLoginHint[playerid], 2);
    PlayerTextDrawColor(playerid, gLoginHint[playerid], 0xEDF5FAFF);
    PlayerTextDrawSetOutline(playerid, gLoginHint[playerid], 1);
    PlayerTextDrawSetShadow(playerid, gLoginHint[playerid], 0);
    PlayerTextDrawHide(playerid, gLoginHint[playerid]);
    gLoginStatus[playerid] = CreatePlayerTextDraw(playerid, 320.0, 184.0, "STATUS SERVER  |  WARGA 0/1000");
    PlayerTextDrawFont(playerid, gLoginStatus[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gLoginStatus[playerid], 0.14, 0.68);
    PlayerTextDrawAlignment(playerid, gLoginStatus[playerid], 2);
    PlayerTextDrawColor(playerid, gLoginStatus[playerid], 0x6BE2D5FF);
    PlayerTextDrawSetOutline(playerid, gLoginStatus[playerid], 1);
    PlayerTextDrawSetShadow(playerid, gLoginStatus[playerid], 0);
    PlayerTextDrawHide(playerid, gLoginStatus[playerid]);
    return 1;
}

stock ShowLoginBrand(playerid)
{
    new onlineCount, statusText[64];
    for (new i; i < MAX_PLAYERS; i++)
        if (IsPlayerConnected(i) && gLoggedIn[i]) onlineCount++;
    format(statusText, sizeof statusText, "STATUS SERVER  |  ONLINE %d DARI %d WARGA", onlineCount, MAX_PLAYERS);
    PlayerTextDrawSetString(playerid, gLoginStatus[playerid], statusText);
    PlayerTextDrawShow(playerid, gLoginPanel[playerid]);
    PlayerTextDrawShow(playerid, gLoginAccent[playerid]);
    PlayerTextDrawShow(playerid, gLoginInfoPanel[playerid]);
    PlayerTextDrawShow(playerid, gLoginTitle[playerid]);
    PlayerTextDrawShow(playerid, gLoginSubtitle[playerid]);
    PlayerTextDrawShow(playerid, gLoginHint[playerid]);
    PlayerTextDrawShow(playerid, gLoginStatus[playerid]);
    return 1;
}

stock HideLoginBrand(playerid)
{
    PlayerTextDrawHide(playerid, gLoginPanel[playerid]);
    PlayerTextDrawHide(playerid, gLoginAccent[playerid]);
    PlayerTextDrawHide(playerid, gLoginInfoPanel[playerid]);
    PlayerTextDrawHide(playerid, gLoginTitle[playerid]);
    PlayerTextDrawHide(playerid, gLoginSubtitle[playerid]);
    PlayerTextDrawHide(playerid, gLoginHint[playerid]);
    PlayerTextDrawHide(playerid, gLoginStatus[playerid]);
    return 1;
}

stock LoadLastLocation(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[192];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT x,y,z,a,interior,world FROM rp_spawn_state WHERE account='%s' LIMIT 1", name);
    new DBResult:r = db_query(gDatabase, query);
    gHasLastLocation[playerid] = false;
    if (r == DBResult:0) return 0;
    if (db_num_rows(r))
    {
        gLastPosX[playerid] = db_get_field_assoc_float(r, "x");
        gLastPosY[playerid] = db_get_field_assoc_float(r, "y");
        gLastPosZ[playerid] = db_get_field_assoc_float(r, "z");
        gLastPosA[playerid] = db_get_field_assoc_float(r, "a");
        gLastInterior[playerid] = db_get_field_assoc_int(r, "interior");
        gLastWorld[playerid] = db_get_field_assoc_int(r, "world");
        // Tolak data lokasi rusak agar pemain tidak dikirim ke koordinat di luar dunia.
        if ((gLastPosX[playerid] != 0.0 || gLastPosY[playerid] != 0.0) &&
            gLastPosX[playerid] >= -6000.0 && gLastPosX[playerid] <= 6000.0 &&
            gLastPosY[playerid] >= -6000.0 && gLastPosY[playerid] <= 6000.0 &&
            gLastPosZ[playerid] >= -100.0 && gLastPosZ[playerid] <= 2000.0 &&
            gLastPosA[playerid] >= 0.0 && gLastPosA[playerid] <= 360.0 &&
            gLastInterior[playerid] >= 0 && gLastInterior[playerid] <= 255 &&
            gLastWorld[playerid] >= 0)
        {
            gHasLastLocation[playerid] = true;
        }
        else
        {
            gHasLastLocation[playerid] = false;
            printf("[RP-SPAWN] Lokasi tersimpan tidak valid; pemain akan memilih lokasi spawn aman. playerid=%d", playerid);
        }
    }
    db_free_result(r);
    return gHasLastLocation[playerid];
}

stock SetCityGPSPoint(playerid, Float:x, Float:y, Float:z, const locationName[])
{
    // San Andreas berada dalam batas koordinat sekitar +/-3000 pada sumbu X/Y.
    // Titik di luar batas atau dengan elevasi yang tidak masuk akal ditolak.
    if (x < -3000.0 || x > 3000.0 || y < -3000.0 || y > 3000.0 ||
        z < -1000.0 || z > 2000.0)
    {
        printf("[RP-GPS] Titik GPS ditolak karena koordinat di luar batas dunia: %s (%.2f, %.2f, %.2f).",
            locationName, x, y, z);
        RP_SendClientMessage(playerid, COLOR_RED,
            "{E8C477}[GPS KOTA] {FFFFFF}Koordinat tujuan tidak valid. Penanda tidak dipasang.");
        return 0;
    }

    SetPlayerMapIcon(playerid, 51, x, y, z, 0, 0x49D8BAFF);
    gCityGPSMode[playerid] = 5;
    new message[144];
    format(message, sizeof message, "{49D8BA}[GPS KOTA] {FFFFFF}Penanda %s dipasang di peta.", locationName);
    RP_SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock GetHouseExterior(houseid, &Float:x, &Float:y, &Float:z, &Float:a)
{
    switch (houseid)
    {
        case 1: { x = 2495.3; y = -1685.4; z = 13.5; a = 180.0; }
        case 2: { x = 2468.4; y = -1646.2; z = 13.5; a = 90.0; }
        case 3: { x = 2412.7; y = -1646.0; z = 13.5; a = 90.0; }
        default: return 0;
    }
    return 1;
}

stock GetHouseInterior(houseid, &interior, &Float:x, &Float:y, &Float:z, &Float:a)
{
    switch (houseid)
    {
        case 1: { interior = 3; x = 2496.05; y = -1693.93; z = 1014.74; a = 0.0; }
        case 2: { interior = 7; x = 225.63; y = 1022.48; z = 1084.07; a = 0.0; }
        case 3: { interior = 5; x = 2233.69; y = -1112.81; z = 1050.88; a = 0.0; }
        default: return 0;
    }
    return 1;
}

stock GetHouseOwner(houseid, owner[], size)
{
    if (gDatabase == DB:0 || houseid < 1 || houseid > 3) return 0;
    new query[128];
    format(query, sizeof query, "SELECT owner FROM houses WHERE id=%d LIMIT 1", houseid);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    new found = 0;
    owner[0] = '\0';
    if (db_num_rows(result))
    {
        db_get_field_assoc(result, "owner", owner, size);
        found = 1;
    }
    db_free_result(result);
    return found;
}

stock IsHouseOwner(playerid, houseid)
{
    new owner[MAX_PLAYER_NAME + 1], playerName[MAX_PLAYER_NAME + 1];
    if (!GetHouseOwner(houseid, owner, sizeof owner) || !strlen(owner)) return 0;
    SafeName(playerid, playerName, sizeof playerName);
    return !strcmp(owner, playerName, false);
}

stock IsHouseKey(playerid, houseid, const owner[])
{
    if (!strlen(owner) || !IsPlayerConnected(playerid) || gDatabase == DB:0 ||
        houseid < 1 || houseid > 3) return 0;
    new guest[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, guest, sizeof guest);
    format(query, sizeof query,
        "SELECT 1 FROM rp_house_keys WHERE house_id=%d AND owner='%s' AND guest='%s' LIMIT 1",
        houseid, owner, guest);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    new hasKey = db_num_rows(result) > 0;
    db_free_result(result);
    return hasKey;
}

stock FindNearbyHouse(playerid, Float:range)
{
    new foundHouse, Float:bestDistance = range;
    for (new houseid = 1; houseid <= 3; houseid++)
    {
        new Float:x, Float:y, Float:z, Float:a;
        if (!GetHouseExterior(houseid, x, y, z, a)) continue;
        new Float:distance = GetPlayerDistanceFromPoint(playerid, x, y, z);
        if (distance <= bestDistance)
        {
            bestDistance = distance;
            foundHouse = houseid;
        }
    }
    return foundHouse;
}

stock SaveLastLocation(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid] || gJailMinutes[playerid] > 0)
        return 0;
    new name[MAX_PLAYER_NAME + 1], query[384], interior, world;
    new Float:x, Float:y, Float:z, Float:a;
    if (gInsideHouse[playerid] && gInsideHouseId[playerid] >= 1 && gInsideHouseId[playerid] <= 3)
    {
        GetHouseExterior(gInsideHouseId[playerid], x, y, z, a);
        x += 1.2;
        interior = 0;
        world = 0;
    }
    else
    {
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        interior = GetPlayerInterior(playerid);
        world = GetPlayerVirtualWorld(playerid);
    }
    if (gDatabase == DB:0 || x < -6000.0 || x > 6000.0 ||
        y < -6000.0 || y > 6000.0 || z < -100.0 || z > 2000.0 ||
        a < 0.0 || a > 360.0 || interior < 0 || interior > 255 || world < 0)
    {
        printf("[RP-SPAWN] Lokasi pemain tidak disimpan karena koordinat atau dimensi tidak valid. playerid=%d", playerid);
        return 0;
    }
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query,
        "INSERT OR REPLACE INTO rp_spawn_state (account,x,y,z,a,interior,world) VALUES ('%s',%f,%f,%f,%f,%d,%d)",
        name, x, y, z, a, interior, world);
    new DBResult:r = db_query(gDatabase, query);
    if (r == DBResult:0) return 0;
    db_free_result(r);
    return 1;
}

forward DelayedCharacterSpawn(playerid);

stock ArmCharacterSpawnTimer(playerid, delay)
{
    if (!IsPlayerConnected(playerid) || !gSpawnPending[playerid]) return 0;
    if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
    new callbackName[32];
    format(callbackName, sizeof callbackName, "DelayedCharacterSpawn");
    gSpawnTimer[playerid] = SetTimerEx(callbackName, delay, false, "i", playerid);
    return (gSpawnTimer[playerid] != 0);
}

stock BeginCharacterSpawn(playerid, Float:x, Float:y, Float:z, Float:angle, interior, world)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid]) return 0;
    if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
    gSpawnTimer[playerid] = 0;
    gPendingSpawnX[playerid] = x;
    gPendingSpawnY[playerid] = y;
    gPendingSpawnZ[playerid] = z;
    gPendingSpawnAngle[playerid] = angle;
    gPendingSpawnInterior[playerid] = interior;
    gPendingSpawnWorld[playerid] = world;
    gSpawnAttempts[playerid] = 0;
    gSpawnConfirmed[playerid] = false;
    gSpawnPending[playerid] = true;
    TogglePlayerSpectating(playerid, false);
    if (!ArmCharacterSpawnTimer(playerid, 900))
    {
        gSpawnPending[playerid] = false;
        RP_SendClientMessage(playerid, COLOR_RED, "Timer spawn gagal dibuat. Ketik /spawn untuk mencoba kembali.");
        return 0;
    }
    RP_SendClientMessage(playerid, COLOR_YELLOW, "Login selesai. Menyiapkan lokasi spawn kota...");
    return 1;
}

public DelayedCharacterSpawn(playerid)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS) return 0;
    gSpawnTimer[playerid] = 0;
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid] ||
        !gSpawnPending[playerid]) return 0;
    if (gSpawnAttempts[playerid] >= 5)
    {
        gSpawnPending[playerid] = false;
        printf("[RP-SPAWN][ERROR] Spawn belum terkonfirmasi setelah 5 percobaan; playerid=%d", playerid);
        RP_SendClientMessage(playerid, COLOR_RED, "Spawn kota belum berhasil. Ketik /spawn untuk mencoba lagi atau hubungi admin.");
        return 0;
    }
    gSpawnAttempts[playerid]++;
    if (GetPlayerState(playerid) == PLAYER_STATE_SPECTATING)
        TogglePlayerSpectating(playerid, false);
    SetPlayerInterior(playerid, gPendingSpawnInterior[playerid]);
    SetPlayerVirtualWorld(playerid, gPendingSpawnWorld[playerid]);
    SetSpawnInfo(playerid, 0, gCharacterSkin[playerid],
        gPendingSpawnX[playerid], gPendingSpawnY[playerid], gPendingSpawnZ[playerid],
        gPendingSpawnAngle[playerid], 0, 0, 0, 0, 0, 0);
    new stateBeforeSpawn = GetPlayerState(playerid);
    new spawnResult = SpawnPlayer(playerid);
    new stateAfterSpawn = GetPlayerState(playerid);
    printf("[RP-SPAWN] playerid=%d attempt=%d result=%d confirmed=%d state_before=%d state_after=%d interior=%d world=%d",
        playerid, gSpawnAttempts[playerid], spawnResult, gSpawnConfirmed[playerid],
        stateBeforeSpawn, stateAfterSpawn, gPendingSpawnInterior[playerid], gPendingSpawnWorld[playerid]);
    if (gSpawnConfirmed[playerid])
    {
        SetPlayerInterior(playerid, gPendingSpawnInterior[playerid]);
        SetPlayerVirtualWorld(playerid, gPendingSpawnWorld[playerid]);
        SetPlayerPos(playerid, gPendingSpawnX[playerid], gPendingSpawnY[playerid], gPendingSpawnZ[playerid]);
        SetPlayerFacingAngle(playerid, gPendingSpawnAngle[playerid]);
        return spawnResult;
    }
    if (!ArmCharacterSpawnTimer(playerid, 1500))
    {
        gSpawnPending[playerid] = false;
        RP_SendClientMessage(playerid, COLOR_RED, "Percobaan spawn tertunda gagal dijadwalkan. Ketik /spawn untuk mencoba kembali.");
        return 0;
    }
    return spawnResult;
}

stock SpawnAtAirport(playerid)
{
    return BeginCharacterSpawn(playerid, 1685.0, -2240.0, 13.5, 180.0, 0, 0);
}

stock SpawnAtLastLocation(playerid)
{
    return BeginCharacterSpawn(playerid, gLastPosX[playerid], gLastPosY[playerid],
        gLastPosZ[playerid], gLastPosA[playerid], gLastInterior[playerid], gLastWorld[playerid]);
}

stock ShowSpawnSelection(playerid)
{
    if (gJailMinutes[playerid] > 0)
    {
        SpawnCitizen(playerid);
        return 1;
    }
    LoadLastLocation(playerid);
    if (gHasLastLocation[playerid])
    {
        ShowPlayerDialog(playerid, DIALOG_SPAWN_SELECT, DIALOG_STYLE_LIST,
            "{49D8BA}REPUBLIK ROLEPLAY {49D8BA}| {FFFFFF}GERBANG KOTA",
            "{49D8BA}01  |  BANDARA LOS SANTOS\n{E8C477}02  |  LOKASI TERAKHIR",
            "MASUK KOTA", "KEMBALI");
    }
    else
    {
        ShowPlayerDialog(playerid, DIALOG_SPAWN_SELECT, DIALOG_STYLE_LIST,
            "{49D8BA}REPUBLIK ROLEPLAY {49D8BA}| {FFFFFF}GERBANG KOTA",
            "{49D8BA}01  |  BANDARA LOS SANTOS",
            "MASUK KOTA", "KEMBALI");
    }
    return 1;
}

stock DestroyRPTextMenu(playerid)
{
    if (!gRPMenuOpen[playerid]) return 0;
    PlayerTextDrawDestroy(playerid, gRPMenuTD[playerid][0]);
    PlayerTextDrawDestroy(playerid, gRPMenuTD[playerid][1]);
    new itemCount = gRPMenuMode[playerid] ? 9 : 10;
    for (new item; item < itemCount; item++)
        PlayerTextDrawDestroy(playerid, gRPMenuTD[playerid][item + 2]);
    PlayerTextDrawDestroy(playerid, gRPMenuTD[playerid][12]);
    gRPMenuOpen[playerid] = false;
    CancelSelectTextDraw(playerid);
    return 1;
}

stock ShowRPTextMenu(playerid, menumode)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid])
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MENU WARGA] {FFFFFF}Login dan selesaikan karakter terlebih dahulu."), 0;

    if (gRPMenuOpen[playerid]) DestroyRPTextMenu(playerid);
    gRPMenuMode[playerid] = menumode;

    new const mainLabels[10][] = {
        "01  |  PROFIL & STATISTIK", "02  |  INVENTARIS BARANG",
        "03  |  PEKERJAAN & AKTIVITAS", "04  |  KENDARAAN & GARASI",
        "05  |  BANK & KEUANGAN", "06  |  ORGANISASI / FRAKSI",
        "07  |  PANDUAN PEMAIN BARU", "08  |  BANTUAN & PERINTAH",
        "09  |  PUSAT NOTIFIKASI", "10  |  PENGATURAN TAMPILAN HUD"
    };
    new const quickLabels[9][] = {
        "01  |  PROFIL & STATUS WARGA", "02  |  INVENTARIS",
        "03  |  PEKERJAAN", "04  |  KENDARAAN & GARASI",
        "05  |  BANK & KEUANGAN", "06  |  ORGANISASI / FRAKSI",
        "07  |  GPS & LOKASI KOTA", "08  |  NOTIFIKASI",
        "09  |  PUSAT BANTUAN"
    };
    new Float:top = (gHUDLayout[playerid] ? 72.0 : 68.0);
    new Float:left = 146.0;

    gRPMenuTD[playerid][0] = CreatePlayerTextDraw(playerid, left, top, " ");
    PlayerTextDrawFont(playerid, gRPMenuTD[playerid][0], 1);
    PlayerTextDrawLetterSize(playerid, gRPMenuTD[playerid][0], 0.0, 0.0);
    PlayerTextDrawUseBox(playerid, gRPMenuTD[playerid][0], 1);
    PlayerTextDrawBoxColor(playerid, gRPMenuTD[playerid][0], 0x091827F7);
    PlayerTextDrawTextSize(playerid, gRPMenuTD[playerid][0], 494.0, 430.0);
    PlayerTextDrawSetSelectable(playerid, gRPMenuTD[playerid][0], false);
    PlayerTextDrawShow(playerid, gRPMenuTD[playerid][0]);

    gRPMenuTD[playerid][1] = CreatePlayerTextDraw(playerid, 320.0, top + 12.0, "REPUBLIK ROLEPLAY  |  PUSAT KENDALI WARGA");
    PlayerTextDrawFont(playerid, gRPMenuTD[playerid][1], 2);
    PlayerTextDrawLetterSize(playerid, gRPMenuTD[playerid][1], 0.20, 0.90);
    PlayerTextDrawAlignment(playerid, gRPMenuTD[playerid][1], 2);
    PlayerTextDrawColor(playerid, gRPMenuTD[playerid][1], 0xF0C879FF);
    PlayerTextDrawSetOutline(playerid, gRPMenuTD[playerid][1], 1);
    PlayerTextDrawSetSelectable(playerid, gRPMenuTD[playerid][1], false);
    PlayerTextDrawShow(playerid, gRPMenuTD[playerid][1]);

    new itemCount = menumode ? 9 : 10;
    for (new item; item < itemCount; item++)
    {
        new label[64];
        if (menumode) format(label, sizeof label, "%s", quickLabels[item]);
        else format(label, sizeof label, "%s", mainLabels[item]);
        gRPMenuTD[playerid][item + 2] = CreatePlayerTextDraw(playerid, left + 18.0, top + 48.0 + (item * 29.0), label);
        PlayerTextDrawFont(playerid, gRPMenuTD[playerid][item + 2], 1);
        PlayerTextDrawLetterSize(playerid, gRPMenuTD[playerid][item + 2], 0.16, 0.72);
        PlayerTextDrawColor(playerid, gRPMenuTD[playerid][item + 2], 0xEDF5FAFF);
        PlayerTextDrawSetOutline(playerid, gRPMenuTD[playerid][item + 2], 1);
        PlayerTextDrawUseBox(playerid, gRPMenuTD[playerid][item + 2], 1);
        PlayerTextDrawBoxColor(playerid, gRPMenuTD[playerid][item + 2], 0x14344CF5);
        PlayerTextDrawTextSize(playerid, gRPMenuTD[playerid][item + 2], 476.0, top + 69.0 + (item * 29.0));
        PlayerTextDrawSetSelectable(playerid, gRPMenuTD[playerid][item + 2], true);
        PlayerTextDrawShow(playerid, gRPMenuTD[playerid][item + 2]);
    }

    gRPMenuTD[playerid][12] = CreatePlayerTextDraw(playerid, 320.0, 405.0, "KEMBALI KE KOTA  |  TUTUP MENU");
    PlayerTextDrawFont(playerid, gRPMenuTD[playerid][12], 1);
    PlayerTextDrawLetterSize(playerid, gRPMenuTD[playerid][12], 0.14, 0.68);
    PlayerTextDrawAlignment(playerid, gRPMenuTD[playerid][12], 2);
    PlayerTextDrawColor(playerid, gRPMenuTD[playerid][12], 0xF08B8BFF);
    PlayerTextDrawSetOutline(playerid, gRPMenuTD[playerid][12], 1);
    PlayerTextDrawTextSize(playerid, gRPMenuTD[playerid][12], 440.0, 430.0);
    PlayerTextDrawSetSelectable(playerid, gRPMenuTD[playerid][12], true);
    PlayerTextDrawShow(playerid, gRPMenuTD[playerid][12]);

    gRPMenuOpen[playerid] = true;
    SelectTextDraw(playerid, 0x49D8BAFF);
    return 1;
}

stock ShowMainMenu(playerid)
{
    return ShowRPTextMenu(playerid, 0);
}

stock ShowQuickPanel(playerid)
{
    return ShowRPTextMenu(playerid, 1);
}

stock ShowNewPlayerTutorial(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid])
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANDUAN WARGA] {FFFFFF}Login dan selesaikan karakter terlebih dahulu."), 0;

    ShowRPInfoPanel(playerid, "PANDUAN PEMAIN BARU",
        "{E8C477}IDENTITAS\n{FFFFFF}/stats - Profil dan status karakter.\n\n{49D8BA}PEKERJAAN\n{FFFFFF}/kerja - Pilih pekerjaan.\n/ambilgaji - Mulai atau lanjutkan shift.\n\n{70C8F0}KEUANGAN\n{FFFFFF}/bank - Lihat saldo.\n/deposit dan /withdraw - Kelola uang.\n\n{E8C477}FITUR KOTA\n{FFFFFF}/garage - Kendaraan.\n/inv - Inventaris.\n/gps - Lokasi dan layanan.\n\n{49D8BA}BANTUAN\n{FFFFFF}/help - Daftar perintah. Selamat bermain roleplay!");
    return 1;
}

stock ShowCharacterSetup(playerid)
{
    new name[MAX_PLAYER_NAME + 1], query[192];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT fullname,age,gender,skin FROM rp_characters WHERE account='%s' LIMIT 1", name);
    new DBResult:r = db_query(gDatabase, query);
    if (r == DBResult:0)
    {
        RP_SendClientMessage(playerid, COLOR_RED, "Database gagal membaca identitas karakter. Login dibatalkan demi keamanan data.");
        Kick(playerid);
        return 0;
    }
    if (db_num_rows(r))
    {
        db_get_field_assoc(r, "fullname", gCharacterName[playerid], 25);
        gCharacterAge[playerid] = db_get_field_assoc_int(r, "age");
        gCharacterGender[playerid] = db_get_field_assoc_int(r, "gender");
        gCharacterSkin[playerid] = db_get_field_assoc_int(r, "skin");
        if (gCharacterSkin[playerid] < 0 || gCharacterSkin[playerid] > 311) gCharacterSkin[playerid] = (gCharacterGender[playerid] == 0) ? 60 : 41;
        gCharacterReady[playerid] = true;
        db_free_result(r);
        RP_SendClientMessage(playerid, COLOR_GREEN, "Data karakter ditemukan. Pilih lokasi untuk memulai.");
        ShowSpawnSelection(playerid);
        return 1;
    }
    db_free_result(r);
    gCharacterReady[playerid] = false;
    ShowPlayerDialog(playerid, DIALOG_CHAR_NAME, DIALOG_STYLE_INPUT,
        "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}KREASI KARAKTER",
        "{49D8BA}IDENTITAS WARGA  |  01/03\n\n{FFFFFF}Masukkan nama lengkap karakter sesuai identitas roleplay.\n\n{E8C477}CONTOH NAMA\n{FFFFFF}Budi Santoso\n\n{49D8BA}KETENTUAN\n{FFFFFF}3-24 karakter, hanya huruf dan spasi.",
        "LANJUT", "KELUAR");
    return 1;
}

stock ShowAccountDialog(playerid)
{
    if (!IsPlayerConnected(playerid) || gLoggedIn[playerid] || gAccountDialogShown[playerid]) return 0;
    if (gAccountDialogTimer[playerid]) KillTimer(gAccountDialogTimer[playerid]);
    gAccountDialogTimer[playerid] = 0;
    if (gDatabase == DB:0)
    {
        printf("[RP-LOGIN-DEBUG] Dialog ditunda: database belum siap, playerid=%d", playerid);
        RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Hubungi administrator.");
        return 0;
    }
    new name[MAX_PLAYER_NAME + 1], query[192];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT password FROM accounts WHERE name='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        printf("[RP-LOGIN-DEBUG] Query akun gagal, playerid=%d nickname=%s", playerid, name);
        RP_SendClientMessage(playerid, COLOR_RED, "Database gagal membaca akun. Coba masuk kembali beberapa saat lagi.");
        return 0;
    }
    new dialogResult;
    printf("[RP-LOGIN-DEBUG] Database siap playerid=%d account_exists=%d", playerid, db_num_rows(result) > 0);
    if (db_num_rows(result))
    {
        new loginText[224];
        format(loginText, sizeof loginText,
            "SELAMAT DATANG, %s\n\n{49D8BA}AKUN TERDAFTAR\n{FFFFFF}Masukkan password untuk masuk ke kota.\n\n{E8C477}KEAMANAN AKUN\n{FFFFFF}Jangan bagikan password kepada siapa pun.",
            name);
        dialogResult = ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}MASUK KE KOTA", loginText, "MASUK", "KELUAR");
    }
    else
    {
        new registerText[256];
        format(registerText, sizeof registerText,
            "SELAMAT DATANG, %s\n\nBuat akun untuk memulai perjalananmu.\n\n{49D8BA}SYARAT PASSWORD\n{FFFFFF}- 8 sampai 64 karakter\n- Minimal 1 huruf dan 1 angka\n- Tanpa spasi\n\n{E8C477}JAGA AKUNMU\n{FFFFFF}Gunakan password pribadi.",
            name);
        dialogResult = ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PENDAFTARAN AKUN", registerText, "LANJUT", "KELUAR");
    }
    db_free_result(result);
    if (dialogResult)
    {
        gAccountDialogShown[playerid] = true;
        gAccountDialogRetries[playerid] = 0;
        ShowLoginBrand(playerid);
        RP_SendClientMessage(playerid, COLOR_GREEN, "Dialog akun berhasil ditampilkan.");
    }
    else
    {
        printf("[RP-LOGIN-DEBUG] ShowPlayerDialog mengembalikan 0, playerid=%d", playerid);
        RP_SendClientMessage(playerid, COLOR_RED, "Dialog akun gagal ditampilkan. Hubungi admin.");
    }
    return dialogResult;
}

stock ScheduleAccountDialog(playerid, delay)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS || !IsPlayerConnected(playerid) ||
        gLoggedIn[playerid] || gAccountDialogShown[playerid]) return 0;

    if (gAccountDialogTimer[playerid]) KillTimer(gAccountDialogTimer[playerid]);
    gAccountDialogTimer[playerid] = SetTimerEx("DelayedAccountDialog", delay, false, "i", playerid);

    if (!gAccountDialogTimer[playerid])
    {
        printf("[RP-LOGIN-ERROR] Timer dialog gagal dibuat; mencoba menampilkan dialog langsung. playerid=%d", playerid);
        return ShowAccountDialog(playerid);
    }
    printf("[RP-LOGIN-DEBUG] Timer dialog dijadwalkan playerid=%d delay=%d timer=%d",
        playerid, delay, gAccountDialogTimer[playerid]);
    return 1;
}

forward DelayedAccountDialog(playerid);
public DelayedAccountDialog(playerid)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS) return 0;
    gAccountDialogTimer[playerid] = 0;
    if (!IsPlayerConnected(playerid) || gLoggedIn[playerid] || gAccountDialogShown[playerid]) return 0;

    printf("[RP-LOGIN-DEBUG] Timer dialog aktif playerid=%d connected=%d logged=%d retry=%d database=%d",
        playerid, IsPlayerConnected(playerid), gLoggedIn[playerid], gAccountDialogRetries[playerid], _:gDatabase);

    if (ShowAccountDialog(playerid)) return 1;

    // Coba ulang lebih lama untuk klien lambat atau saat SQLite belum siap.
    // Login tetap dikunci sampai database berhasil memverifikasi akun.
    if (IsPlayerConnected(playerid) && !gLoggedIn[playerid] &&
        !gAccountDialogShown[playerid] && gAccountDialogRetries[playerid] < 10)
    {
        gAccountDialogRetries[playerid]++;
        printf("[RP-LOGIN-WARN] Dialog belum tampil; percobaan ulang %d/10 untuk playerid=%d",
            gAccountDialogRetries[playerid], playerid);
        ScheduleAccountDialog(playerid, 3000);
    }
    else if (IsPlayerConnected(playerid) && !gAccountDialogShown[playerid])
    {
        printf("[RP-LOGIN-ERROR] Dialog akun gagal setelah 11 percobaan. playerid=%d", playerid);
        RP_SendClientMessage(playerid, COLOR_RED, "Dialog akun belum dapat ditampilkan. Ketik /loginulang atau hubungi admin.");
    }
    return 0;
}

public AccountDialogWatchdog()
{
    // Fallback global: tetap mencoba membuka login meskipun callback kelas atau
    // timer per pemain tidak berjalan pada client Android tertentu.
    if (gDatabase == DB:0) return 0;
    new attempted;
    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (!IsPlayerConnected(playerid) || gLoggedIn[playerid] || gAccountDialogShown[playerid]) continue;
        attempted++;
        if (!ShowAccountDialog(playerid))
            printf("[RP-LOGIN-WATCHDOG] Dialog belum tampil; akan dicoba lagi. playerid=%d database=%d",
                playerid, _:gDatabase);
    }
    if (attempted > 0)
        printf("[RP-LOGIN-WATCHDOG] Pemeriksaan akun selesai; pemain menunggu login=%d", attempted);
    return 1;
}

stock SpawnCitizen(playerid)
{
    if (gJailMinutes[playerid] > 0)
        return BeginCharacterSpawn(playerid, 197.6, 173.4, 1003.0, 0.0, 3, 0);
    return BeginCharacterSpawn(playerid, 1685.0, -2240.0, 13.5, 180.0, 0, 0);
}

stock CompleteJailSentence(playerid, officerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new suspectName[MAX_PLAYER_NAME + 1], officerName[MAX_PLAYER_NAME + 1], query[512];
    SafeName(playerid, suspectName, sizeof suspectName);
    if (officerid >= 0 && IsPlayerConnected(officerid)) SafeName(officerid, officerName, sizeof officerName);
    else format(officerName, sizeof officerName, "AUTO");

    // Perubahan status tahanan dan catatan kriminal harus berhasil bersama-sama.
    new DBResult:result = db_query(gDatabase, "BEGIN IMMEDIATE TRANSACTION");
    if (result == DBResult:0) return 0;
    db_free_result(result);

    format(query, sizeof query, "UPDATE rp_criminal_records SET status=0,released_by='%s',released_at=CURRENT_TIMESTAMP WHERE id=(SELECT id FROM rp_criminal_records WHERE suspect='%s' AND status=1 ORDER BY id DESC LIMIT 1)", officerName, suspectName);
    result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        result = db_query(gDatabase, "ROLLBACK");
        if (result != DBResult:0) db_free_result(result);
        return 0;
    }
    db_free_result(result);

    format(query, sizeof query, "DELETE FROM rp_jail_state WHERE name='%s'", suspectName);
    result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        result = db_query(gDatabase, "ROLLBACK");
        if (result != DBResult:0) db_free_result(result);
        return 0;
    }
    db_free_result(result);

    // Profil dan status tahanan harus ikut diperbarui sebelum transaksi dibuka.
    format(query, sizeof query, "UPDATE rp_profiles SET jail=0 WHERE name='%s'", suspectName);
    result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        result = db_query(gDatabase, "ROLLBACK");
        if (result != DBResult:0) db_free_result(result);
        return 0;
    }
    db_free_result(result);

    result = db_query(gDatabase, "COMMIT");
    if (result == DBResult:0)
    {
        result = db_query(gDatabase, "ROLLBACK");
        if (result != DBResult:0) db_free_result(result);
        return 0;
    }
    db_free_result(result);

    gJailMinutes[playerid] = 0;
    if (gJailTimer[playerid]) KillTimer(gJailTimer[playerid]);
    gJailTimer[playerid] = 0;
    gCuffed[playerid] = false;
    TogglePlayerControllable(playerid, 1);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, 1552.0, -1675.0, 16.2);
    if (officerid >= 0 && IsPlayerConnected(officerid))
        AuditLog(officerid, playerid, "PRISON_EARLY_RELEASE", "Petugas membebaskan tahanan sebelum masa hukuman selesai.");
    else
        AuditLog(-1, playerid, "PRISON_SENTENCE_COMPLETED", "Masa hukuman selesai dan tahanan dibebaskan otomatis.");
    if (officerid >= 0 && IsPlayerConnected(officerid)) RP_SendClientMessage(officerid, COLOR_GREEN, "Tahanan berhasil dibebaskan.");
    RP_SendClientMessage(playerid, COLOR_GREEN, "Masa hukuman selesai. Kamu telah dibebaskan.");
    return 1;
}

forward JailTick(playerid);
public JailTick(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gJailMinutes[playerid] <= 0)
    {
        if (gJailTimer[playerid]) KillTimer(gJailTimer[playerid]);
        gJailTimer[playerid] = 0;
        return 0;
    }
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT CAST((strftime('%%s',release_at)-strftime('%%s','now','localtime')+59)/60 AS INTEGER) AS remaining FROM rp_jail_state WHERE name='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    if (db_num_rows(result)) gJailMinutes[playerid] = db_get_field_assoc_int(result, "remaining");
    db_free_result(result);
    if (gJailMinutes[playerid] <= 0)
    {
        CompleteJailSentence(playerid, -1);
        return 1;
    }
    new msg[80];
    format(msg, sizeof msg, "Sisa hukuman: %d menit.", gJailMinutes[playerid]);
    RP_SendClientMessage(playerid, COLOR_YELLOW, msg);
    SaveAccount(playerid);
    return 1;
}

forward NeedsTick();
public NeedsTick()
{
    for (new playerid; playerid < MAX_PLAYERS; playerid++)
    {
        if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid]) continue;
        new oldHunger = gHunger[playerid], oldThirst = gThirst[playerid], oldStamina = gStamina[playerid];
        gHungerClock[playerid]++;
        gThirstClock[playerid]++;
        if (gHungerClock[playerid] >= 60)
        {
            gHungerClock[playerid] = 0;
            if (gHunger[playerid] > 0) gHunger[playerid]--;
        }
        if (gThirstClock[playerid] >= 36)
        {
            gThirstClock[playerid] = 0;
            if (gThirst[playerid] > 0) gThirst[playerid]--;
        }

        new keys, updown, leftright;
        GetPlayerKeys(playerid, keys, updown, leftright);
        if (GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && (keys & KEY_SPRINT) &&
            (updown != 0 || leftright != 0))
        {
            if (gStamina[playerid] > 2) gStamina[playerid] -= 2;
            else gStamina[playerid] = 0;
        }
        else if (gStamina[playerid] < 100)
        {
            gStamina[playerid] += 3;
            if (gStamina[playerid] > 100) gStamina[playerid] = 100;
        }

        if (oldHunger > 20 && gHunger[playerid] <= 20)
            RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[KEBUTUHAN KARAKTER] {FFFFFF}Rasa lapar mulai menurun. Gunakan /makan untuk memulihkan energi.");
        if (oldThirst > 20 && gThirst[playerid] <= 20)
            RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[KEBUTUHAN KARAKTER] {FFFFFF}Rasa haus mulai meningkat. Gunakan /minum untuk mengisi kembali cairan.");
        if (oldHunger > 0 && gHunger[playerid] == 0)
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERINGATAN KESEHATAN] {FFFFFF}Kondisi sangat lapar! Segera cari makanan melalui /makan.");
        if (oldThirst > 0 && gThirst[playerid] == 0)
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERINGATAN KESEHATAN] {FFFFFF}Kondisi sangat haus! Segera gunakan /minum.");

        if (gHunger[playerid] == 0 || gThirst[playerid] == 0)
        {
            gCriticalNeedsClock[playerid]++;
            if (gCriticalNeedsClock[playerid] >= 12)
            {
                gCriticalNeedsClock[playerid] = 0;
                new Float:health;
                GetPlayerHealth(playerid, health);
                if (health > 2.0) SetPlayerHealth(playerid, health - 2.0);
                else SetPlayerHealth(playerid, 0.0);
                UpdatePlayerHUD(playerid);
                AuditLog(-1, playerid, "CRITICAL_NEEDS_DAMAGE", "Darah berkurang 2 kerana lapar atau haus mencapai 0.");
                RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KONDISI KRITIS] {FFFFFF}Tubuh melemah akibat lapar atau haus. Segera pulihkan kebutuhan karaktermu.");
            }
        }
        else gCriticalNeedsClock[playerid] = 0;

        if (oldHunger != gHunger[playerid] || oldThirst != gThirst[playerid] ||
            oldStamina != gStamina[playerid])
        {
            UpdatePlayerHUD(playerid);
            if (oldHunger != gHunger[playerid] || oldThirst != gThirst[playerid])
            {
                SaveNeeds(playerid);
                gNeedsSaveClock[playerid] = 0;
            }
            else
            {
                gNeedsSaveClock[playerid]++;
                if (gNeedsSaveClock[playerid] >= 12)
                {
                    gNeedsSaveClock[playerid] = 0;
                    SaveNeeds(playerid);
                }
            }
        }
    }
    return 1;
}

stock LoadDrivingLicense(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[192];
    SafeName(playerid, name, sizeof name);
    format(query, sizeof query, "SELECT status FROM rp_driving_licenses WHERE owner='%s' LIMIT 1", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    gDrivingLicense[playerid] = 0;
    if (db_num_rows(result)) gDrivingLicense[playerid] = db_get_field_assoc_int(result, "status");
    db_free_result(result);
    if (gDrivingLicense[playerid] != 1) gDrivingLicense[playerid] = 0;
    return 1;
}

stock SaveDrivingLicense(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;
    new name[MAX_PLAYER_NAME + 1], query[256];
    SafeName(playerid, name, sizeof name);
    if (gDrivingLicense[playerid])
        format(query, sizeof query, "INSERT OR REPLACE INTO rp_driving_licenses (owner,status) VALUES ('%s',1)", name);
    else
        format(query, sizeof query, "DELETE FROM rp_driving_licenses WHERE owner='%s'", name);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    if (gDrivingLicense[playerid])
    {
        new DBResult:verify = db_query(gDatabase, "SELECT changes() AS affected");
        if (verify == DBResult:0 || !db_num_rows(verify) ||
            db_get_field_assoc_int(verify, "affected") != 1)
        {
            if (verify != DBResult:0) db_free_result(verify);
            return 0;
        }
        db_free_result(verify);
    }
    return 1;
}

stock CancelDrivingTest(playerid, const reason[])
{
    if (gLicenseTestStage[playerid] <= 0) return 0;
    DisablePlayerCheckpoint(playerid);
    gLicenseTestStage[playerid] = 0;
    if (gLicenseVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gLicenseVehicle[playerid]))
    {
        if (IsPlayerInVehicle(playerid, gLicenseVehicle[playerid])) RemovePlayerFromVehicle(playerid);
        DestroyVehicle(gLicenseVehicle[playerid]);
    }
    gLicenseVehicle[playerid] = INVALID_VEHICLE_ID;
    if (reason[0] != '\0') RP_SendClientMessage(playerid, COLOR_RED, reason);
    AuditLog(playerid, playerid, "DRIVING_TEST_CANCELLED", "Ujian SIM dibatalkan sebelum selesai.");
    return 1;
}

stock SetDrivingTestCheckpoint(playerid)
{
    new stage = gLicenseTestStage[playerid] - 1;
    if (stage < 0 || stage > 3) return 0;
    SetPlayerCheckpoint(playerid, gLicenseRouteX[playerid][stage],
        gLicenseRouteY[playerid][stage], gLicenseRouteZ[playerid][stage], 6.0);
    return 1;
}

stock StartDrivingTest(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid])
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES IDENTITAS] {FFFFFF}Login dan selesaikan pembuatan karakter sebelum menggunakan layanan ini."), 0;
    if (gDrivingLicense[playerid])
        return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[LAYANAN SIM] {FFFFFF}Kamu sudah memiliki SIM kendaraan kelas C."), 0;
    if (gLicenseTestStage[playerid] > 0)
        return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[UJIAN SIM] {FFFFFF}Ujian masih berlangsung. Ikuti checkpoint atau keluar dari kendaraan untuk membatalkan."), 0;
    if (gJailMinutes[playerid] > 0 || GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN SIM] {FFFFFF}Ujian hanya tersedia di dunia utama dan tidak dapat dimulai saat ditahan."), 0;
    if (IsPlayerInAnyVehicle(playerid) || gJobStage[playerid] > 0)
        return RP_SendClientMessage(playerid, COLOR_RED, "Turun dari kendaraan dan selesaikan rute pekerjaan sebelum ujian SIM."), 0;
    if (gCash[playerid] < 750)
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[BIAYA UJIAN SIM] {FFFFFF}Siapkan uang tunai sebesar $750 untuk mengikuti ujian."), 0;

    new Float:x, Float:y, Float:z, Float:a, Float:health;
    GetPlayerHealth(playerid, health);
    if (health <= 0.0)
        return RP_SendClientMessage(playerid, COLOR_RED, "Kamu harus dalam kondisi sadar untuk mengikuti ujian SIM."), 0;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    gLicenseVehicle[playerid] = CreateVehicle(560, x + 3.0, y, z, a, 1, 1, 300);
    if (gLicenseVehicle[playerid] == INVALID_VEHICLE_ID || !IsValidVehicle(gLicenseVehicle[playerid]))
    {
        gLicenseVehicle[playerid] = INVALID_VEHICLE_ID;
        return RP_SendClientMessage(playerid, COLOR_RED, "Kendaraan ujian gagal dibuat. Biaya tidak dipotong."), 0;
    }

    new oldCash = gCash[playerid];
    new DBResult:licenseFeeResult = db_query(gDatabase, "BEGIN IMMEDIATE TRANSACTION");
    if (licenseFeeResult == DBResult:0)
    {
        DestroyVehicle(gLicenseVehicle[playerid]);
        gLicenseVehicle[playerid] = INVALID_VEHICLE_ID;
        return RP_SendClientMessage(playerid, COLOR_RED, "Database sedang sibuk. Biaya ujian tidak dipotong."), 0;
    }
    db_free_result(licenseFeeResult);
    gCash[playerid] -= 750;
    if (!SaveAccount(playerid))
    {
        licenseFeeResult = db_query(gDatabase, "ROLLBACK");
        if (licenseFeeResult != DBResult:0) db_free_result(licenseFeeResult);
        gCash[playerid] = oldCash;
        SyncMoney(playerid);
        DestroyVehicle(gLicenseVehicle[playerid]);
        gLicenseVehicle[playerid] = INVALID_VEHICLE_ID;
        return RP_SendClientMessage(playerid, COLOR_RED, "Biaya ujian gagal disimpan. Uang dikembalikan dan ujian belum dimulai."), 0;
    }
    licenseFeeResult = db_query(gDatabase, "COMMIT");
    if (licenseFeeResult == DBResult:0)
    {
        licenseFeeResult = db_query(gDatabase, "ROLLBACK");
        if (licenseFeeResult != DBResult:0) db_free_result(licenseFeeResult);
        gCash[playerid] = oldCash;
        SyncMoney(playerid);
        DestroyVehicle(gLicenseVehicle[playerid]);
        gLicenseVehicle[playerid] = INVALID_VEHICLE_ID;
        return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi biaya ujian gagal. Uang dikembalikan dan ujian belum dimulai."), 0;
    }
    db_free_result(licenseFeeResult);
    SyncMoney(playerid);
    // Rute pendek mengelilingi titik awal ujian; tidak bergantung pada arah kamera.
    gLicenseRouteX[playerid][0] = x + 45.0;
    gLicenseRouteY[playerid][0] = y;
    gLicenseRouteZ[playerid][0] = z;
    gLicenseRouteX[playerid][1] = x + 45.0;
    gLicenseRouteY[playerid][1] = y + 45.0;
    gLicenseRouteZ[playerid][1] = z;
    gLicenseRouteX[playerid][2] = x;
    gLicenseRouteY[playerid][2] = y + 45.0;
    gLicenseRouteZ[playerid][2] = z;
    gLicenseRouteX[playerid][3] = x - 25.0;
    gLicenseRouteY[playerid][3] = y;
    gLicenseRouteZ[playerid][3] = z;

    gLicenseTestStage[playerid] = 1;
    PutPlayerInVehicle(playerid, gLicenseVehicle[playerid], 0);
    SetDrivingTestCheckpoint(playerid);
    RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[UJIAN SIM DIMULAI] {FFFFFF}Ikuti 4 checkpoint menggunakan mobil ujian. Jangan keluar dari kendaraan.");
    AuditLog(playerid, playerid, "DRIVING_TEST_STARTED", "Pemain membayar $750 dan memulai ujian SIM mobil.");
    return 1;
}

stock GetJobCheckpointPosition(playerid, &Float:x, &Float:y, &Float:z)
{
    if (gJobStage[playerid] < 1 || gJobStage[playerid] > 4) return 0;
    if (gJob[playerid] == 1)
    {
        if (gJobStage[playerid] == 1) { x = 1437.0; y = -1710.0; z = 13.5; }
        else if (gJobStage[playerid] == 2) { x = 1170.0; y = -1323.0; z = 14.1; }
        else if (gJobStage[playerid] == 3) { x = 1834.0; y = -1682.0; z = 13.3; }
        else { x = 2100.0; y = -1800.0; z = 13.5; }
    }
    else if (gJob[playerid] == 2)
    {
        if (gJobStage[playerid] == 1) { x = 1481.0; y = -1740.0; z = 13.5; }
        else if (gJobStage[playerid] == 2) { x = 1172.0; y = -1323.0; z = 14.1; }
        else if (gJobStage[playerid] == 3) { x = 1830.0; y = -1682.0; z = 13.3; }
        else { x = 2100.0; y = -1800.0; z = 13.5; }
    }
    else if (gJob[playerid] == 3)
    {
        if (gJobStage[playerid] == 1) { x = 1685.0; y = -2240.0; z = 13.5; }
        else if (gJobStage[playerid] == 2) { x = 1552.0; y = -1675.0; z = 16.2; }
        else if (gJobStage[playerid] == 3) { x = 1177.0; y = -1323.0; z = 14.1; }
        else { x = 1481.0; y = -1740.0; z = 13.5; }
    }
    else return 0;
    return 1;
}

stock SetJobCheckpoint(playerid)
{
    new Float:x, Float:y, Float:z;
    if (!GetJobCheckpointPosition(playerid, x, y, z)) return 0;
    SetPlayerCheckpoint(playerid, x, y, z, 5.0);
    return 1;
}

stock StartJobRoute(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid])
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PROFIL WARGA] {FFFFFF}Selesaikan login dan pembuatan karakter untuk menggunakan fitur ini."), 0;
    if (gJob[playerid] < 1 || gJob[playerid] > 3)
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KARIER] {FFFFFF}Pilih pekerjaan terlebih dahulu melalui /kerja.");
    if (gJobStage[playerid] > 0)
        return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[STATUS SHIFT] {FFFFFF}Rute kerja masih aktif. Selesaikan checkpoint atau gunakan /batalkerja.");

    if (gJob[playerid] == 2)
    {
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        gJobVehicle[playerid] = CreateVehicle(431, x + 4.0, y, z, a, 1, 1, 600);
        if (gJobVehicle[playerid] == INVALID_VEHICLE_ID)
            return RP_SendClientMessage(playerid, COLOR_RED, "KENDARAAN DINAS | Bus kerja gagal disiapkan. Silakan mulai shift kembali."), 0;
        PutPlayerInVehicle(playerid, gJobVehicle[playerid], 0);
    }

    gJobStage[playerid] = 1;
    SetJobCheckpoint(playerid);
    if (gJob[playerid] == 1)
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[SHIFT KURIR DIMULAI] {FFFFFF}Antarkan 4 paket melalui checkpoint yang telah ditandai.");
    else if (gJob[playerid] == 2)
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[SHIFT SUPIR BUS DIMULAI] {FFFFFF}Gunakan bus dinas dan kunjungi 4 halte yang ditandai.");
    else
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[SHIFT DIMULAI] {FFFFFF}Pekerja Umum: selesaikan 4 titik tugas untuk menuntaskan pekerjaan.");
    AuditLog(playerid, -1, "JOB_ROUTE_START", "Pemain memulai rute pekerjaan.");
    return 1;
}

stock CancelJobRoute(playerid)
{
    if (gJobStage[playerid] == 0)
        return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[STATUS SHIFT] {FFFFFF}Tidak ada rute pekerjaan yang sedang berjalan.");
    DisablePlayerCheckpoint(playerid);
    gJobStage[playerid] = 0;
    if (gCityGPSMode[playerid] == 2)
    {
        RemovePlayerMapIcon(playerid, 51);
        gCityGPSMode[playerid] = 0;
    }
    if (gJobVehicle[playerid])
    {
        if (IsPlayerInVehicle(playerid, gJobVehicle[playerid])) RemovePlayerFromVehicle(playerid);
        DestroyVehicle(gJobVehicle[playerid]);
        gJobVehicle[playerid] = 0;
    }
    AuditLog(playerid, -1, "JOB_ROUTE_CANCEL", "Pemain membatalkan rute pekerjaan.");
    RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[SHIFT DIHENTIKAN] {FFFFFF}Rute pekerjaan dibatalkan. Bonus penyelesaian tidak diberikan.");
    return 1;
}

stock ParsePlayerRemainder(const cmdtext[], &targetid, remainder[], size)
{
    new i, j;
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0') i++;
    while (cmdtext[i] == ' ') i++;
    new token[16];
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0' && j < sizeof token - 1)
        token[j++] = cmdtext[i++];
    token[j] = '\0';
    if (j == 0) return 0;
    targetid = strval(token);
    while (cmdtext[i] == ' ') i++;
    if (cmdtext[i] == '\0') return 1;
    format(remainder, size, "%s", cmdtext[i]);
    return 2;
}

stock ParsePlayerAmountReason(const cmdtext[], &targetid, &amount, reason[], size)
{
    new i, j, token[16];
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0') i++;
    while (cmdtext[i] == ' ') i++;
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0' && j < sizeof token - 1)
        token[j++] = cmdtext[i++];
    token[j] = '\0';
    if (j == 0) return 0;
    targetid = strval(token);
    while (cmdtext[i] == ' ') i++;
    j = 0;
    while (cmdtext[i] != ' ' && cmdtext[i] != '\0' && j < sizeof token - 1)
        token[j++] = cmdtext[i++];
    token[j] = '\0';
    if (j == 0) return 1;
    amount = strval(token);
    while (cmdtext[i] == ' ') i++;
    if (cmdtext[i] == '\0') return 2;
    format(reason, size, "%s", cmdtext[i]);
    return 3;
}

stock GetLastPoliceInsertID()
{
    new DBResult:r = db_query(gDatabase, "SELECT last_insert_rowid() AS id");
    if (r == DBResult:0) return 0;
    new id;
    if (db_num_rows(r)) id = db_get_field_assoc_int(r, "id");
    db_free_result(r);
    return id;
}

stock CreatePoliceCase(officerid, suspectid, const caseType[], const summary[])
{
    if (gDatabase == DB:0 || !IsPlayerConnected(officerid) || !IsPlayerConnected(suspectid)) return 0;
    new officer[MAX_PLAYER_NAME + 1], suspect[MAX_PLAYER_NAME + 1];
    new safeType[32], safeSummary[180], query[512];
    SafeName(officerid, officer, sizeof officer);
    SafeName(suspectid, suspect, sizeof suspect);
    SQLSafeText(caseType, safeType, sizeof safeType);
    SQLSafeText(summary, safeSummary, sizeof safeSummary);
    format(query, sizeof query,
        "INSERT INTO rp_police_cases (suspect,officer,case_type,summary,status) VALUES ('%s','%s','%s','%s',1)",
        suspect, officer, safeType, safeSummary);
    new DBResult:r = db_query(gDatabase, query);
    if (r == DBResult:0) return 0;
    db_free_result(r);
    return GetLastPoliceInsertID();
}

stock ExecuteDatabaseStatement(const statement[])
{
    if (gDatabase == DB:0)
    {
        print("[DATABASE][ERROR] Query tidak dijalankan: handle database tidak valid.");
        return 0;
    }
    new query[512];
    format(query, sizeof query, "%s", statement);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        print("[DATABASE][ERROR] SQLite menolak perintah berikut:");
        print(query);
        print("[DATABASE][ERROR] Periksa file database, izin tulis folder scriptfiles, dan sintaks SQL.");
        return 0;
    }
    db_free_result(result);
    return 1;
}

stock AbortDatabaseStartup()
{
    print("[DATABASE][FATAL] Inisialisasi skema/data awal gagal. Server dihentikan untuk mencegah database parsial.");
    print("[DATABASE][FATAL] Lihat pesan [DATABASE][ERROR] tepat sebelum pesan ini untuk mengetahui query yang gagal.");
    if (gDatabase != DB:0)
    {
        db_close(gDatabase);
        gDatabase = DB:0;
    }
    SendRconCommand("exit");
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText("REPUBLIK ROLEPLAY | Indonesia");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(1);
    AddPlayerClass(0, 1685.0, -2240.0, 13.5, 180.0, 0, 0, 0, 0, 0, 0);
    UsePlayerPedAnims();
    ManualVehicleEngineAndLights();
    gDatabase = db_open("republic.db");
    if (gDatabase == DB:0) { print("[DATABASE] Gagal membuka republic.db"); SendRconCommand("exit"); return 1; }
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS accounts (id INTEGER PRIMARY KEY AUTOINCREMENT,name TEXT NOT NULL UNIQUE,password TEXT NOT NULL,cash INTEGER NOT NULL DEFAULT 500,bank INTEGER NOT NULL DEFAULT 5000,level INTEGER NOT NULL DEFAULT 1,job INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_profiles (name TEXT PRIMARY KEY,faction INTEGER NOT NULL DEFAULT 0,jail INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_hud_settings (name TEXT PRIMARY KEY,layout INTEGER NOT NULL DEFAULT 0 CHECK(layout IN (0,1)))")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_jail_state (name TEXT PRIMARY KEY,release_at TEXT NOT NULL)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_criminal_records (id INTEGER PRIMARY KEY AUTOINCREMENT,suspect TEXT NOT NULL,officer TEXT NOT NULL,minutes INTEGER NOT NULL,reason TEXT NOT NULL,status INTEGER NOT NULL DEFAULT 1,arrested_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,released_by TEXT NOT NULL DEFAULT '',released_at TEXT NOT NULL DEFAULT '')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_police_cases (id INTEGER PRIMARY KEY AUTOINCREMENT,suspect TEXT NOT NULL,officer TEXT NOT NULL,case_type TEXT NOT NULL,summary TEXT NOT NULL,status INTEGER NOT NULL DEFAULT 1,created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,closed_by TEXT NOT NULL DEFAULT '',closed_at TEXT NOT NULL DEFAULT '')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_police_evidence (id INTEGER PRIMARY KEY AUTOINCREMENT,case_id INTEGER NOT NULL,evidence_type TEXT NOT NULL,details TEXT NOT NULL,submitted_by TEXT NOT NULL,submitted_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_police_tickets (id INTEGER PRIMARY KEY AUTOINCREMENT,case_id INTEGER NOT NULL,suspect TEXT NOT NULL,officer TEXT NOT NULL,amount INTEGER NOT NULL,status INTEGER NOT NULL DEFAULT 1,reason TEXT NOT NULL,issued_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,paid_at TEXT NOT NULL DEFAULT '')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_police_warrants (id INTEGER PRIMARY KEY AUTOINCREMENT,case_id INTEGER NOT NULL,suspect TEXT NOT NULL,officer TEXT NOT NULL,reason TEXT NOT NULL,status INTEGER NOT NULL DEFAULT 1,issued_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,executed_at TEXT NOT NULL DEFAULT '')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE INDEX IF NOT EXISTS idx_police_cases_suspect ON rp_police_cases(suspect,id)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE INDEX IF NOT EXISTS idx_police_evidence_case ON rp_police_evidence(case_id,id)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE INDEX IF NOT EXISTS idx_police_tickets_suspect ON rp_police_tickets(suspect,status,id)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE INDEX IF NOT EXISTS idx_police_warrants_suspect ON rp_police_warrants(suspect,status,id)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_faction_ranks (name TEXT PRIMARY KEY,faction INTEGER NOT NULL,rank INTEGER NOT NULL DEFAULT 1,updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_faction_payments (id INTEGER PRIMARY KEY AUTOINCREMENT,name TEXT NOT NULL,faction INTEGER NOT NULL,rank INTEGER NOT NULL,amount INTEGER NOT NULL,paid_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_faction_apps (name TEXT PRIMARY KEY,faction INTEGER NOT NULL,status INTEGER NOT NULL DEFAULT 0,submitted_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_business_income (name TEXT PRIMARY KEY,last_collect INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_needs (name TEXT PRIMARY KEY,hunger INTEGER NOT NULL DEFAULT 100,thirst INTEGER NOT NULL DEFAULT 100,stamina INTEGER NOT NULL DEFAULT 100)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_inventory (owner TEXT NOT NULL,item_id INTEGER NOT NULL,quantity INTEGER NOT NULL DEFAULT 0,PRIMARY KEY(owner,item_id))")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_shop_stock (item_id INTEGER PRIMARY KEY,quantity INTEGER NOT NULL DEFAULT 0,updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_shop_stock (item_id,quantity) VALUES (1,1000)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_shop_stock (item_id,quantity) VALUES (2,1000)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_shop_stock (item_id,quantity) VALUES (3,1000)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_driving_licenses (owner TEXT PRIMARY KEY,status INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_vehicle_trunk (owner TEXT NOT NULL,item_id INTEGER NOT NULL,quantity INTEGER NOT NULL DEFAULT 0,PRIMARY KEY(owner,item_id))")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_characters (account TEXT PRIMARY KEY,fullname TEXT NOT NULL,age INTEGER NOT NULL,gender INTEGER NOT NULL,skin INTEGER NOT NULL DEFAULT 60)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_spawn_state (account TEXT PRIMARY KEY,x REAL NOT NULL,y REAL NOT NULL,z REAL NOT NULL,a REAL NOT NULL,interior INTEGER NOT NULL DEFAULT 0,world INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS houses (id INTEGER PRIMARY KEY,price INTEGER NOT NULL,owner TEXT NOT NULL DEFAULT '')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS businesses (id INTEGER PRIMARY KEY,price INTEGER NOT NULL,owner TEXT NOT NULL DEFAULT '')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_business_locations (business_id INTEGER PRIMARY KEY,x REAL NOT NULL DEFAULT 0,y REAL NOT NULL DEFAULT 0,z REAL NOT NULL DEFAULT 0,interior INTEGER NOT NULL DEFAULT 0,world INTEGER NOT NULL DEFAULT 0,configured INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_locations (business_id) VALUES (1)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_locations (business_id) VALUES (2)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_business_stock (business_id INTEGER NOT NULL,item_id INTEGER NOT NULL,quantity INTEGER NOT NULL DEFAULT 0,updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(business_id,item_id))")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_business_wallet (business_id INTEGER PRIMARY KEY,balance INTEGER NOT NULL DEFAULT 0,updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_wallet (business_id,balance) VALUES (1,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_wallet (business_id,balance) VALUES (2,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_stock (business_id,item_id,quantity) VALUES (1,1,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_stock (business_id,item_id,quantity) VALUES (1,2,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_stock (business_id,item_id,quantity) VALUES (1,3,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_stock (business_id,item_id,quantity) VALUES (2,1,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_stock (business_id,item_id,quantity) VALUES (2,2,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_business_stock (business_id,item_id,quantity) VALUES (2,3,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_assets (name TEXT PRIMARY KEY,house_id INTEGER NOT NULL DEFAULT 0,business_id INTEGER NOT NULL DEFAULT 0,vehicle_model INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_owned_vehicles (owner TEXT PRIMARY KEY,model INTEGER NOT NULL,x REAL NOT NULL,y REAL NOT NULL,z REAL NOT NULL,angle REAL NOT NULL,color1 INTEGER NOT NULL DEFAULT 1,color2 INTEGER NOT NULL DEFAULT 1,fuel REAL NOT NULL DEFAULT 100,health REAL NOT NULL DEFAULT 1000,locked INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_service_history (id INTEGER PRIMARY KEY AUTOINCREMENT,owner TEXT NOT NULL,mechanic TEXT NOT NULL,model INTEGER NOT NULL,cost INTEGER NOT NULL,health_before INTEGER NOT NULL,serviced_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_owned_vehicles (owner,model,x,y,z,angle,color1,color2,fuel,health,locked) SELECT name,vehicle_model,1680.0,-2245.0,13.3,90.0,1,1,100.0,1000.0,0 FROM rp_assets WHERE vehicle_model>0")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_house_locks (house_id INTEGER PRIMARY KEY,locked INTEGER NOT NULL DEFAULT 0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_house_keys (house_id INTEGER NOT NULL,owner TEXT NOT NULL,guest TEXT NOT NULL,granted_at TEXT NOT NULL,PRIMARY KEY(house_id,guest))")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS admin_levels (name TEXT PRIMARY KEY,level INTEGER NOT NULL DEFAULT 0,granted_by TEXT NOT NULL DEFAULT 'RCON')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS server_audit (id INTEGER PRIMARY KEY AUTOINCREMENT,event_time TEXT NOT NULL,actor TEXT NOT NULL,target TEXT NOT NULL,action TEXT NOT NULL,details TEXT NOT NULL)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_login_security (name TEXT PRIMARY KEY,failed_attempts INTEGER NOT NULL DEFAULT 0,lockout_until TEXT NOT NULL DEFAULT '',updated_at TEXT NOT NULL)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_notification_history (id INTEGER PRIMARY KEY AUTOINCREMENT,owner TEXT NOT NULL,message TEXT NOT NULL,created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE INDEX IF NOT EXISTS idx_rp_notification_history_owner_id ON rp_notification_history(owner,id)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS server_settings (id INTEGER PRIMARY KEY,world_time INTEGER NOT NULL DEFAULT 12,weather INTEGER NOT NULL DEFAULT 10)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("CREATE TABLE IF NOT EXISTS rp_emergency_calls (ticket INTEGER PRIMARY KEY AUTOINCREMENT,caller TEXT NOT NULL,call_type INTEGER NOT NULL,description TEXT NOT NULL,x REAL NOT NULL,y REAL NOT NULL,z REAL NOT NULL,status INTEGER NOT NULL DEFAULT 1,responder TEXT NOT NULL DEFAULT '',created_at TEXT NOT NULL,updated_at TEXT NOT NULL,closed_at TEXT NOT NULL DEFAULT '')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("UPDATE rp_emergency_calls SET responder='',updated_at=datetime('now','localtime') WHERE status=1")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO server_settings (id,world_time,weather) VALUES (1,12,10)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO houses (id,price,owner) VALUES (1,25000,'')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO houses (id,price,owner) VALUES (2,40000,'')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO houses (id,price,owner) VALUES (3,65000,'')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_house_locks (house_id,locked) VALUES (1,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_house_locks (house_id,locked) VALUES (2,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO rp_house_locks (house_id,locked) VALUES (3,0)")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO businesses (id,price,owner) VALUES (1,75000,'')")) return AbortDatabaseStartup();
    if (!ExecuteDatabaseStatement("INSERT OR IGNORE INTO businesses (id,price,owner) VALUES (2,120000,'')")) return AbortDatabaseStartup();
    if (!LoadWorldSettings()) return AbortDatabaseStartup();
    if (!LoadBusinessLocations()) return AbortDatabaseStartup();
    gAuditReady = 1;
    gNeedsTimer = SetTimer("NeedsTick", 5000, true);
    gVehicleTimer = SetTimer("VehicleTick", 10000, true);
    gAutoSaveTimer = SetTimer("AutoSavePlayers", 60000, true);
    gAccountDialogWatchdogTimer = SetTimer("AccountDialogWatchdog", 2000, true);
    SetTimer("FactionPayday", 3600000, true);
    print("[REPUBLIK ROLEPLAY] Database dan sistem inti berhasil dimuat.");
    return 1;
}

public OnGameModeExit()
{
    if (gNeedsTimer) KillTimer(gNeedsTimer);
    if (gVehicleTimer) KillTimer(gVehicleTimer);
    if (gAutoSaveTimer) KillTimer(gAutoSaveTimer);
    if (gAccountDialogWatchdogTimer) KillTimer(gAccountDialogWatchdogTimer);
    gNeedsTimer = 0;
    gVehicleTimer = 0;
    gAutoSaveTimer = 0;
    gAccountDialogWatchdogTimer = 0;
    SaveWorldSettings();
    for (new i; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && gLoggedIn[i] && !SavePlayerData(i))
        {
            new failedName[MAX_PLAYER_NAME + 1];
            SafeName(i, failedName, sizeof failedName);
            printf("[RP-SAVE] PERINGATAN: penyimpanan saat gamemode berhenti gagal untuk %s.", failedName);
        }
        if (gVehicle[i] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[i])) DestroyVehicle(gVehicle[i]);
    }
    if (gDatabase != DB:0) db_close(gDatabase);
    return 1;
}

public OnPlayerConnect(playerid)
{
    gConnectedPlayerCount++;
    gLoggedIn[playerid] = false;
    gSpawnTimer[playerid] = 0;
    gSpawnAttempts[playerid] = 0;
    gSpawnPending[playerid] = false;
    gSpawnConfirmed[playerid] = false;
    gSpawnShowTutorial[playerid] = false;
    gLastHealthPercent[playerid] = -1;
    gAccountDialogShown[playerid] = false;
    gAccountDialogTimer[playerid] = 0;
    gAccountDialogRetries[playerid] = 0;
    gLoginAttempts[playerid] = 0;
    gEmergencyCallTime[playerid] = 0;
    gEmergencyTicket[playerid] = 0;
    gEmergencyGPSCaller[playerid] = INVALID_PLAYER_ID;
    gEmergencyCallActive[playerid] = false;
    gEmergencyAssignedTo[playerid] = INVALID_PLAYER_ID;
    gEmergencyCallType[playerid] = 0;
    gEmergencyCallDescription[playerid][0] = '\0';
    gHungerClock[playerid] = 0;
    gThirstClock[playerid] = 0;
    gNeedsSaveClock[playerid] = 0;
    gCriticalNeedsClock[playerid] = 0;
    gToastTimer[playerid] = 0;
    gToastColor[playerid] = COLOR_WHITE;
    gToastBuffer[playerid][0] = '\0';
    gNotificationHistoryCount[playerid] = 0;
    gNotificationHistoryNext[playerid] = 0;
    for (new notificationIndex; notificationIndex < 5; notificationIndex++)
        gNotificationHistory[playerid][notificationIndex][0] = '\0';
    gJobStage[playerid] = 0;
    gJobVehicle[playerid] = 0;
    // Bersihkan slot ikon GPS kustom agar tidak mewarisi penanda dari sesi/slot sebelumnya.
    RemovePlayerMapIcon(playerid, 51);
    gCityGPSMode[playerid] = 0;
    gHUDVisible[playerid] = true;
    gDrivingLicense[playerid] = 0;
    gLicenseTestStage[playerid] = 0;
    gLicenseVehicle[playerid] = INVALID_VEHICLE_ID;
    gInsideHouse[playerid] = false;
    gInsideHouseId[playerid] = 0;
    gPendingPassword[playerid][0] = '\0';
    gHUDLayout[playerid] = 0;
    CreatePlayerHUD(playerid);
    CreateLoginBrand(playerid);
    gCharacterReady[playerid] = false;
    gCharacterName[playerid][0] = '\0';
    gCharacterAge[playerid] = 0;
    gCharacterGender[playerid] = 0;
    gCharacterSkin[playerid] = 60;
    gHunger[playerid] = 100; gThirst[playerid] = 100; gStamina[playerid] = 100;
    for (new itemid = 1; itemid <= 3; itemid++)
    {
        gInventory[playerid][itemid] = 0;
        gVehicleTrunk[playerid][itemid] = 0;
    }
    // HUD bawaan SA-MP tidak menyediakan native hide component pada gamemode standar.
    gCash[playerid] = 500; gBank[playerid] = 5000; gLevel[playerid] = 1; gJob[playerid] = 0; gAdminLevel[playerid] = 0;
    gFaction[playerid] = 0; gFactionRank[playerid] = 0; gOnDuty[playerid] = false; gLastPayday[playerid] = 0;
    gCuffed[playerid] = false; gFactionVehicle[playerid] = INVALID_VEHICLE_ID;
    gJailMinutes[playerid] = 0; gJailTimer[playerid] = 0; gVehicle[playerid] = INVALID_VEHICLE_ID;
    gOwnedVehicleModel[playerid] = 0; gHouse[playerid] = 0; gBusiness[playerid] = 0; gLastBizPay[playerid] = 0;
    gVehicleX[playerid] = 1680.0; gVehicleY[playerid] = -2245.0; gVehicleZ[playerid] = 13.3; gVehicleAngle[playerid] = 90.0;
    gVehicleFuel[playerid] = 100.0; gVehicleStoredHealth[playerid] = 1000.0;
    gVehicleColor1[playerid] = 1; gVehicleColor2[playerid] = 1; gVehicleLocked[playerid] = false;
    gVehicleEngineOn[playerid] = false; gVehicleSaveClock[playerid] = 0;
    ApplyVehicleLocksToPlayer(playerid);
    new name[MAX_PLAYER_NAME + 1]; GetPlayerName(playerid, name, sizeof name);
    for (new i; name[i] != '\0'; i++)
        if (!((name[i] >= 'a' && name[i] <= 'z') || (name[i] >= 'A' && name[i] <= 'Z') ||
            (name[i] >= '0' && name[i] <= '9') || name[i] == '_'))
        { RP_SendClientMessage(playerid, COLOR_RED, "Nickname hanya boleh huruf, angka, dan underscore."); Kick(playerid); return 1; }
    AuditLog(-1, playerid, "PLAYER_CONNECT", "Pemain terhubung ke server.");
    RP_SendClientMessage(playerid, COLOR_GREEN, "Selamat datang di REPUBLIK ROLEPLAY!");
    RP_SendClientMessage(playerid, COLOR_YELLOW, "Memeriksa akun... dialog daftar/login akan segera muncul.");
    // Timer cadangan: beberapa klien Android tidak selalu memicu callback kelas
    // dengan timing yang sama seperti klien PC.
    ScheduleAccountDialog(playerid, 3000);
    printf("[RP-LOGIN-DEBUG] Connect playerid=%d nickname=%s database=%d",
        playerid, name, _:gDatabase);
    return 1;
}

public OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if ((newkeys & KEY_NO) && !(oldkeys & KEY_NO))
    {
        if (gLoggedIn[playerid] && gCharacterReady[playerid])
            ShowInventory(playerid);
    }
    return 1;
}

public OnPlayerStateChange(playerid, newstate, oldstate)
{
    // Mesin kendaraan pribadi otomatis mati saat pengemudi meninggalkan kursi.
    // Mencegah mesin tetap menyala tanpa pengemudi dan menghindari status BBM tidak konsisten.
    if (oldstate == PLAYER_STATE_DRIVER && newstate != PLAYER_STATE_DRIVER &&
        gVehicleEngineOn[playerid] && gVehicle[playerid] != INVALID_VEHICLE_ID &&
        IsValidVehicle(gVehicle[playerid]))
    {
        SetOwnedVehicleEngine(playerid, false);
        if (!SaveVehicleData(playerid)) ReportVehicleSaveFailure(playerid, "pemain turun dari kendaraan");
        RP_SendClientMessage(playerid, COLOR_YELLOW, "Mesin kendaraan pribadi otomatis dimatikan karena kamu turun.");
        AuditLog(playerid, playerid, "VEHICLE_ENGINE_AUTO_OFF", "Mesin mati otomatis saat pengemudi meninggalkan kendaraan.");
    }

    if (gLicenseTestStage[playerid] > 0 && oldstate == PLAYER_STATE_DRIVER && newstate != PLAYER_STATE_DRIVER)
        CancelDrivingTest(playerid, "Ujian SIM gagal karena kamu keluar dari kursi pengemudi.");

    // Kendaraan biasa tidak dapat dikemudikan tanpa SIM; mobil ujian menjadi pengecualian.
    if (newstate == PLAYER_STATE_DRIVER && gLoggedIn[playerid] && gCharacterReady[playerid] &&
        !gDrivingLicense[playerid] && gLicenseTestStage[playerid] <= 0)
    {
        RemovePlayerFromVehicle(playerid);
        RP_SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki SIM mobil. Ikuti ujian dengan /simtest sebelum mengemudi.");
        AuditLog(playerid, -1, "UNLICENSED_DRIVING_BLOCKED", "Pemain tanpa SIM mencoba mengemudikan kendaraan.");
        return 1;
    }

    if (newstate == PLAYER_STATE_DRIVER || newstate == PLAYER_STATE_PASSENGER)
    {
        new vehicleid = GetPlayerVehicleID(playerid);
        for (new owner; owner < MAX_PLAYERS; owner++)
        {
            if (!IsPlayerConnected(owner) || owner == playerid || gVehicle[owner] != vehicleid) continue;

            // Kendaraan pribadi hanya boleh dikemudikan pemiliknya.
            // Penumpang tetap diizinkan jika kendaraan tidak dikunci.
            if (newstate == PLAYER_STATE_DRIVER)
            {
                RemovePlayerFromVehicle(playerid);
                RP_SendClientMessage(playerid, COLOR_RED, "Kendaraan pribadi ini hanya boleh dikemudikan pemiliknya.");
                AuditLog(-1, playerid, "UNAUTHORIZED_PRIVATE_VEHICLE_DRIVE", "Pemain lain mencoba mengemudikan kendaraan pribadi.");
                break;
            }
            if (gVehicleLocked[owner])
            {
                RemovePlayerFromVehicle(playerid);
                RP_SendClientMessage(playerid, COLOR_RED, "Kendaraan ini terkunci dan tidak dapat dimasuki.");
                AuditLog(-1, playerid, "LOCKED_VEHICLE_ENTRY_BLOCKED", "Pemain mencoba memasuki kendaraan pribadi yang terkunci.");
            }
            break;
        }
    }
    return 1;
}

public OnVehicleDeath(vehicleid, killerid)
{
    for (new tester; tester < MAX_PLAYERS; tester++)
    {
        if (IsPlayerConnected(tester) && gLicenseTestStage[tester] > 0 &&
            gLicenseVehicle[tester] == vehicleid)
        {
            gLicenseTestStage[tester] = 0;
            gLicenseVehicle[tester] = INVALID_VEHICLE_ID;
            DisablePlayerCheckpoint(tester);
            RP_SendClientMessage(tester, COLOR_RED, "Ujian SIM gagal karena kendaraan ujian hancur. Biaya ujian tidak dikembalikan.");
            AuditLog(-1, tester, "DRIVING_TEST_VEHICLE_DESTROYED", "Kendaraan ujian SIM hancur.");
            break;
        }
    }
    for (new owner; owner < MAX_PLAYERS; owner++)
    {
        if (!IsPlayerConnected(owner) || !gLoggedIn[owner] ||
            gVehicle[owner] != vehicleid) continue;

        // Simpan titik kendaraan terakhir sebelum kendaraan dihancurkan.
        GetVehiclePos(vehicleid, gVehicleX[owner], gVehicleY[owner], gVehicleZ[owner]);
        GetVehicleZAngle(vehicleid, gVehicleAngle[owner]);
        gVehicleStoredHealth[owner] = 250.0;
        gVehicleEngineOn[owner] = false;
        gVehicle[owner] = INVALID_VEHICLE_ID;

        if (!SaveVehicleData(owner)) ReportVehicleSaveFailure(owner, "kendaraan hancur");

        new deathDetails[96];
        format(deathDetails, sizeof deathDetails, "Kendaraan hancur. Killer ID: %d | Model: %d",
            killerid, gOwnedVehicleModel[owner]);
        AuditLog(killerid, owner, "PERSONAL_VEHICLE_DESTROYED", deathDetails);
        RP_SendClientMessage(owner, COLOR_RED,
            "Kendaraan pribadimu hancur! Data tersimpan. Perbaiki di mekanik sebelum digunakan kembali.");
        break;
    }
    return 1;
}

public OnVehicleStreamIn(vehicleid, forplayerid)
{
    for (new owner; owner < MAX_PLAYERS; owner++)
    {
        if (!IsPlayerConnected(owner) || gVehicle[owner] != vehicleid) continue;
        SetVehicleParamsForPlayer(vehicleid, forplayerid, 0,
            (gVehicleLocked[owner] && owner != forplayerid) ? 1 : 0);
        break;
    }
    return 1;
}

stock MoveInventoryItem(playerid, targetid, itemid, amount)
{
    if (!IsPlayerConnected(playerid) || !IsPlayerConnected(targetid) ||
        !gLoggedIn[playerid] || !gLoggedIn[targetid] ||
        itemid < 1 || itemid > 3 || amount < 1 || gDatabase == DB:0) return 0;

    new sourceBefore = gInventory[playerid][itemid];
    new targetBefore = gInventory[targetid][itemid];
    if (sourceBefore < amount || InventoryTotal(targetid) + amount > 30) return 0;

    new DBResult:moveResult = db_query(gDatabase, "BEGIN IMMEDIATE");
    if (moveResult == DBResult:0) return 0;
    db_free_result(moveResult);

    gInventory[playerid][itemid] -= amount;
    gInventory[targetid][itemid] += amount;

    if (!SaveInventoryItem(playerid, itemid) || !SaveInventoryItem(targetid, itemid))
    {
        moveResult = db_query(gDatabase, "ROLLBACK");
        if (moveResult != DBResult:0) db_free_result(moveResult);
        gInventory[playerid][itemid] = sourceBefore;
        gInventory[targetid][itemid] = targetBefore;
        return 0;
    }

    moveResult = db_query(gDatabase, "COMMIT");
    if (moveResult == DBResult:0)
    {
        moveResult = db_query(gDatabase, "ROLLBACK");
        if (moveResult != DBResult:0) db_free_result(moveResult);
        gInventory[playerid][itemid] = sourceBefore;
        gInventory[targetid][itemid] = targetBefore;
        return 0;
    }
    db_free_result(moveResult);
    return 1;
}

stock MoveInventoryToTrunk(playerid, itemid, amount, bool:toTrunk)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] ||
        itemid < 1 || itemid > 3 || amount < 1 || gDatabase == DB:0) return 0;

    new inventoryBefore = gInventory[playerid][itemid];
    new trunkBefore = gVehicleTrunk[playerid][itemid];

    if (toTrunk)
    {
        if (inventoryBefore < amount || VehicleTrunkTotal(playerid) + amount > 50) return 0;
    }
    else
    {
        if (trunkBefore < amount || InventoryTotal(playerid) + amount > 30) return 0;
    }

    new DBResult:trunkResult = db_query(gDatabase, "BEGIN IMMEDIATE");
    if (trunkResult == DBResult:0) return 0;
    db_free_result(trunkResult);

    if (toTrunk)
    {
        gInventory[playerid][itemid] -= amount;
        gVehicleTrunk[playerid][itemid] += amount;
    }
    else
    {
        gVehicleTrunk[playerid][itemid] -= amount;
        gInventory[playerid][itemid] += amount;
    }

    if (!SaveInventoryItem(playerid, itemid) || !SaveVehicleTrunkItem(playerid, itemid))
    {
        trunkResult = db_query(gDatabase, "ROLLBACK");
        if (trunkResult != DBResult:0) db_free_result(trunkResult);
        gInventory[playerid][itemid] = inventoryBefore;
        gVehicleTrunk[playerid][itemid] = trunkBefore;
        return 0;
    }

    trunkResult = db_query(gDatabase, "COMMIT");
    if (trunkResult == DBResult:0)
    {
        trunkResult = db_query(gDatabase, "ROLLBACK");
        if (trunkResult != DBResult:0) db_free_result(trunkResult);
        gInventory[playerid][itemid] = inventoryBefore;
        gVehicleTrunk[playerid][itemid] = trunkBefore;
        return 0;
    }
    db_free_result(trunkResult);
    return 1;
}

stock SavePlayerData(playerid)
{
    if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || gDatabase == DB:0) return 0;

    new DBResult:saveTransaction = db_query(gDatabase, "BEGIN IMMEDIATE");
    if (saveTransaction == DBResult:0)
    {
        new failedName[MAX_PLAYER_NAME + 1];
        SafeName(playerid, failedName, sizeof failedName);
        printf("[RP-SAVE] GAGAL memulai transaksi penyimpanan pemain %s.", failedName);
        return 0;
    }
    db_free_result(saveTransaction);

    new failed = 0;
    if (!SaveAccount(playerid)) failed++;
    if (!SaveAssets(playerid)) failed++;
    if (!SaveDrivingLicense(playerid)) failed++;

    if (gOwnedVehicleModel[playerid] > 0 && !SaveVehicleData(playerid)) failed++;

    for (new itemid = 1; itemid <= 3; itemid++)
    {
        if (!SaveInventoryItem(playerid, itemid)) failed++;
        if (!SaveVehicleTrunkItem(playerid, itemid)) failed++;
    }

    // Posisi tidak disimpan saat karakter belum siap atau sedang dipenjara.
    if (gCharacterReady[playerid] && gJailMinutes[playerid] <= 0)
    {
        if (!SaveLastLocation(playerid)) failed++;
    }

    if (failed > 0)
    {
        saveTransaction = db_query(gDatabase, "ROLLBACK");
        if (saveTransaction != DBResult:0) db_free_result(saveTransaction);
        new name[MAX_PLAYER_NAME + 1];
        SafeName(playerid, name, sizeof name);
        printf("[RP-SAVE] GAGAL menyimpan %d bagian data pemain %s. Seluruh transaksi dibatalkan.", failed, name);
        return 0;
    }

    saveTransaction = db_query(gDatabase, "COMMIT");
    if (saveTransaction == DBResult:0)
    {
        saveTransaction = db_query(gDatabase, "ROLLBACK");
        if (saveTransaction != DBResult:0) db_free_result(saveTransaction);
        printf("[RP-SAVE] COMMIT gagal untuk pemain ID %d; transaksi dibatalkan.", playerid);
        return 0;
    }
    db_free_result(saveTransaction);
    return 1;
}

forward FactionPayday();
public FactionPayday()
{
    if (gDatabase == DB:0) return 0;
    new paid, query[256], name[MAX_PLAYER_NAME + 1], notice[128];
    for (new playerid; playerid < MAX_PLAYERS; playerid++)
    {
        if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid] || !gCharacterReady[playerid]) continue;
        if (!gOnDuty[playerid] || gFaction[playerid] < 1 || gFaction[playerid] > 3) continue;

        new salary = 500 + (gFactionRank[playerid] * 250);
        new oldBank = gBank[playerid];
        if (salary <= 0 || oldBank > 100000000 - salary)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "Gaji fraksi ditahan karena saldo bank mencapai batas maksimum.");
            continue;
        }

        SafeName(playerid, name, sizeof name);
        new DBResult:payTransaction = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (payTransaction == DBResult:0)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "Gaji fraksi belum diproses karena database sibuk.");
            continue;
        }
        db_free_result(payTransaction);

        gBank[playerid] = oldBank + salary;
        format(query, sizeof query, "INSERT INTO rp_faction_payments (name,faction,rank,amount) VALUES ('%s',%d,%d,%d)",
            name, gFaction[playerid], gFactionRank[playerid], salary);
        payTransaction = db_query(gDatabase, query);
        if (payTransaction == DBResult:0)
        {
            payTransaction = db_query(gDatabase, "ROLLBACK");
            if (payTransaction != DBResult:0) db_free_result(payTransaction);
            gBank[playerid] = oldBank;
            SyncMoney(playerid);
            RP_SendClientMessage(playerid, COLOR_RED, "Gaji fraksi gagal dicatat. Saldo tidak berubah.");
            continue;
        }
        db_free_result(payTransaction);

        if (!SaveAccount(playerid))
        {
            payTransaction = db_query(gDatabase, "ROLLBACK");
            if (payTransaction != DBResult:0) db_free_result(payTransaction);
            gBank[playerid] = oldBank;
            SyncMoney(playerid);
            printf("[FACTION PAYDAY] Gagal menyimpan gaji untuk %s; transaksi dibatalkan.", name);
            RP_SendClientMessage(playerid, COLOR_RED, "Gaji fraksi gagal disimpan. Saldo tidak berubah.");
            continue;
        }

        payTransaction = db_query(gDatabase, "COMMIT");
        if (payTransaction == DBResult:0)
        {
            payTransaction = db_query(gDatabase, "ROLLBACK");
            if (payTransaction != DBResult:0) db_free_result(payTransaction);
            gBank[playerid] = oldBank;
            SyncMoney(playerid);
            RP_SendClientMessage(playerid, COLOR_RED, "Gaji fraksi gagal dikonfirmasi. Saldo tidak berubah.");
            continue;
        }
        db_free_result(payTransaction);
        SyncMoney(playerid);
        format(notice, sizeof notice, "Gaji fraksi $%d masuk ke rekening bank.", salary);
        RP_SendClientMessage(playerid, COLOR_GREEN, notice);
        AuditLog(-1, playerid, "FACTION_PAYDAY", notice);
        paid++;
    }
    printf("[FACTION PAYDAY] Gaji berhasil dibayarkan kepada %d anggota.", paid);
    return 1;
}

forward AutoSavePlayers();
// Lepas satu tiket darurat secara terverifikasi sebelum status lokal diberitahukan.
stock ReleaseTicketsForResponder(const responderName[])
{
    if (gDatabase == DB:0 || !strlen(responderName)) return 0;
    new query[320];
    format(query, sizeof query,
        "UPDATE rp_emergency_calls SET responder='',updated_at=datetime('now','localtime') WHERE status=1 AND responder='%s'",
        responderName);
    new DBResult:releaseResult = db_query(gDatabase, query);
    if (releaseResult == DBResult:0) return 0;
    db_free_result(releaseResult);
    return 1;
}

stock bool:ReleaseEmergencyTicketDB(ticket)
{
    if (gDatabase == DB:0 || ticket <= 0) return false;
    new query[224];
    format(query, sizeof query,
        "UPDATE rp_emergency_calls SET responder='',updated_at=datetime('now','localtime') WHERE ticket=%d AND status=1", ticket);
    new DBResult:releaseResult = db_query(gDatabase, query);
    if (releaseResult == DBResult:0) return false;
    db_free_result(releaseResult);
    new DBResult:changedRows = db_query(gDatabase, "SELECT changes() AS affected");
    if (changedRows == DBResult:0) return false;
    new affected;
    if (db_num_rows(changedRows)) affected = db_get_field_assoc_int(changedRows, "affected");
    db_free_result(changedRows);
    return (affected == 1) ? true : false;
}

public AutoSavePlayers()
{
    if (gDatabase == DB:0) return 0;
    new saved, failed;
    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (!IsPlayerConnected(playerid) || !gLoggedIn[playerid]) continue;
        if (SavePlayerData(playerid)) saved++;
        else failed++;
    }
    if (saved > 0 || failed > 0)
        printf("[RP-SAVE] Autosave selesai: %d pemain tersimpan, %d gagal.", saved, failed);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    if (gRPMenuOpen[playerid]) DestroyRPTextMenu(playerid);
    if (gRPInfoOpen[playerid]) DestroyRPInfoPanel(playerid);
    if (gConnectedPlayerCount > 0) gConnectedPlayerCount--;
    new disconnectStats[512], Float:disconnectPacketLoss;
    GetPlayerNetworkStats(playerid, disconnectStats, sizeof disconnectStats);
    disconnectPacketLoss = NetStats_PacketLossPercent(playerid);
    printf(
        "[RP-NETWORK] Disconnect playerid=%d reason=%d connected_ms=%d packet_loss=%.2f recv=%d sent=%d stats=%s",
        playerid, reason, NetStats_GetConnectedTime(playerid), disconnectPacketLoss,
        NetStats_MessagesReceived(playerid), NetStats_MessagesSent(playerid), disconnectStats
    );
    printf("[RP-LOGIN-DEBUG] Disconnect playerid=%d reason=%d logged=%d character=%d", playerid, reason, gLoggedIn[playerid], gCharacterReady[playerid]);
    if (gCityGPSMode[playerid] > 0) RemovePlayerMapIcon(playerid, 51);
    gCityGPSMode[playerid] = 0;
    gNotificationHistoryCount[playerid] = 0;
    gNotificationHistoryNext[playerid] = 0;
    if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
    gSpawnTimer[playerid] = 0;
    gSpawnPending[playerid] = false;
    gSpawnConfirmed[playerid] = false;
    if (gAccountDialogTimer[playerid]) KillTimer(gAccountDialogTimer[playerid]);
    gAccountDialogTimer[playerid] = 0;
    if (gJailTimer[playerid]) KillTimer(gJailTimer[playerid]);
    gJailTimer[playerid] = 0;
    if (gLicenseTestStage[playerid] > 0)
        CancelDrivingTest(playerid, "");
    if (gEmergencyCallActive[playerid])
    {
        if (gEmergencyAssignedTo[playerid] != INVALID_PLAYER_ID && IsPlayerConnected(gEmergencyAssignedTo[playerid]))
        {
            new responder = gEmergencyAssignedTo[playerid];
            RemovePlayerMapIcon(responder, 50);
            gEmergencyGPSCaller[responder] = INVALID_PLAYER_ID;
            gEmergencyAssignedTo[playerid] = INVALID_PLAYER_ID;
            new bool:ticketReleased = false;
            if (gDatabase != DB:0)
                ticketReleased = ReleaseEmergencyTicketDB(gEmergencyTicket[playerid]);
            if (!ticketReleased)
                printf("[RP-DISPATCH] Gagal memverifikasi pelepasan tiket %d saat pelapor disconnect.", gEmergencyTicket[playerid]);
            if (ticketReleased)
                RP_SendClientMessage(responder, COLOR_YELLOW, "Pelapor terputus. Penugasan dilepas dan laporan menunggu pelapor login kembali.");
            else
                RP_SendClientMessage(responder, COLOR_RED, "Pelapor terputus, tetapi pelepasan tiket belum tersimpan. Hubungi admin untuk sinkronisasi.");
        }
        gEmergencyCallActive[playerid] = false;
        for (new caller = 0; caller < MAX_PLAYERS; caller++)
        {
            if (gEmergencyAssignedTo[caller] == playerid)
            {
                if (IsPlayerConnected(playerid))
                    RemovePlayerMapIcon(playerid, 50);
                gEmergencyGPSCaller[playerid] = INVALID_PLAYER_ID;
                gEmergencyAssignedTo[caller] = INVALID_PLAYER_ID;
            }
        }
    }
    for (new caller = 0; caller < MAX_PLAYERS; caller++)
    {
        if (gEmergencyCallActive[caller] && gEmergencyAssignedTo[caller] == playerid)
        {
            RemovePlayerMapIcon(playerid, 50);
            gEmergencyGPSCaller[playerid] = INVALID_PLAYER_ID;
            gEmergencyAssignedTo[caller] = INVALID_PLAYER_ID;
            new bool:ticketReleased = false;
            if (gDatabase != DB:0)
                ticketReleased = ReleaseEmergencyTicketDB(gEmergencyTicket[caller]);
            if (!ticketReleased)
                printf("[RP-DISPATCH] Gagal memverifikasi pelepasan tiket %d saat petugas disconnect.", gEmergencyTicket[caller]);
            if (IsPlayerConnected(caller))
            {
                if (ticketReleased)
                    RP_SendClientMessage(caller, COLOR_YELLOW, "Petugas terputus. Laporanmu kembali tersedia bagi petugas lain.");
                else
                    RP_SendClientMessage(caller, COLOR_RED, "Petugas terputus, tetapi status laporan belum tersinkron. Admin akan diberi tahu.");
            }
        }
    }
    if (gDatabase != DB:0 && gLoggedIn[playerid])
    {
        new disconnectedResponder[MAX_PLAYER_NAME + 1];
        SafeName(playerid, disconnectedResponder, sizeof disconnectedResponder);
        if (!ReleaseTicketsForResponder(disconnectedResponder))
            printf("[RP-DISPATCH] Gagal melepas penugasan tersisa untuk petugas %s saat disconnect.", disconnectedResponder);
    }
    if (gLoggedIn[playerid])
    {
        AuditLog(-1, playerid, "PLAYER_DISCONNECT", "Pemain keluar dari server.");
        if (!SavePlayerData(playerid))
        {
            new failedName[MAX_PLAYER_NAME + 1];
            SafeName(playerid, failedName, sizeof failedName);
            printf("[RP-SAVE] PERINGATAN: penyimpanan saat disconnect gagal untuk %s. Periksa error database di log.", failedName);
        }
    }
    if (gToastTimer[playerid]) KillTimer(gToastTimer[playerid]);
    gToastTimer[playerid] = 0;
    PlayerTextDrawDestroy(playerid, gToastHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gPlayerHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gIdentityHUD[playerid]);
    for (new moneyRow; moneyRow < 3; moneyRow++) PlayerTextDrawDestroy(playerid, gMoneyRowHUD[playerid][moneyRow]);
    PlayerTextDrawDestroy(playerid, gLoginPanel[playerid]);
    PlayerTextDrawDestroy(playerid, gLoginAccent[playerid]);
    PlayerTextDrawDestroy(playerid, gLoginInfoPanel[playerid]);
    PlayerTextDrawDestroy(playerid, gLoginTitle[playerid]);
    PlayerTextDrawDestroy(playerid, gLoginSubtitle[playerid]);
    PlayerTextDrawDestroy(playerid, gLoginHint[playerid]);
    PlayerTextDrawDestroy(playerid, gLoginStatus[playerid]);
    PlayerTextDrawDestroy(playerid, gLogoHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gLogoSubHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gNeedsHUD[playerid]);
    PlayerTextDrawDestroy(playerid, gQuickHelpHUD[playerid]);
    for (new row; row < 4; row++)
    {
        PlayerTextDrawDestroy(playerid, gNeedBarBGHUD[playerid][row]);
        PlayerTextDrawDestroy(playerid, gNeedBarFillHUD[playerid][row]);
        PlayerTextDrawDestroy(playerid, gNeedPercentHUD[playerid][row]);
        PlayerTextDrawDestroy(playerid, gNeedRowHUD[playerid][row]);
    }
    if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
        DestroyVehicle(gVehicle[playerid]);
    if (gJobVehicle[playerid] && IsValidVehicle(gJobVehicle[playerid]))
        DestroyVehicle(gJobVehicle[playerid]);
    if (gFactionVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gFactionVehicle[playerid]))
        DestroyVehicle(gFactionVehicle[playerid]);
    gVehicle[playerid] = INVALID_VEHICLE_ID;
    gJobVehicle[playerid] = 0;
    gFactionVehicle[playerid] = INVALID_VEHICLE_ID;
    gEmergencyCallActive[playerid] = false;
    gEmergencyAssignedTo[playerid] = INVALID_PLAYER_ID;
    gEmergencyGPSCaller[playerid] = INVALID_PLAYER_ID;
    gPendingPassword[playerid][0] = '\0';
    if (gJailTimer[playerid]) KillTimer(gJailTimer[playerid]);
    gLoggedIn[playerid] = false;
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    #pragma unused classid
    // Utamakan dialog setelah layar pemilihan kelas siap; timer fallback dari
    // OnPlayerConnect tetap menjadi pengaman jika callback ini tidak terpanggil.
    if (!gLoggedIn[playerid] && !gAccountDialogShown[playerid])
    {
        ScheduleAccountDialog(playerid, 1500);
        printf("[RP-LOGIN-DEBUG] RequestClass playerid=%d classid=%d", playerid, classid);
    }
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    if (gLicenseTestStage[playerid] > 0)
        CancelDrivingTest(playerid, "Ujian SIM dibatalkan karena karaktermu tewas.");
    if (gLoggedIn[playerid] && gCharacterReady[playerid])
    {
        new deathDetails[96];
        format(deathDetails, sizeof deathDetails, "Killer ID: %d | Alasan kematian: %d", killerid, reason);
        AuditLog(killerid, playerid, "PLAYER_DEATH", deathDetails);

        // Jika pemain tewas saat mengemudikan kendaraan pribadi, matikan mesin
        // dan simpan posisi serta kondisi kendaraan agar tidak terus berjalan.
        if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
        {
            SetOwnedVehicleEngine(playerid, false);
            if (!SaveVehicleData(playerid)) ReportVehicleSaveFailure(playerid, "pemilik kendaraan tewas");
            AuditLog(playerid, playerid, "VEHICLE_ENGINE_DEATH_SHUTDOWN", "Mesin kendaraan pribadi dimatikan saat pemilik tewas.");
        }
    }
    return 1;
}

public OnPlayerSpawn(playerid)
{
    printf("[RP-SPAWN][CALLBACK] playerid=%d pending=%d logged=%d character=%d state=%d",
        playerid, gSpawnPending[playerid], gLoggedIn[playerid], gCharacterReady[playerid],
        GetPlayerState(playerid));
    if (gSpawnPending[playerid])
    {
        gSpawnConfirmed[playerid] = true;
        gSpawnPending[playerid] = false;
        if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
        gSpawnTimer[playerid] = 0;
    }
    if (!gLoggedIn[playerid] || !gCharacterReady[playerid]) return 1;
    // Pastikan uang bawaan GTA tetap nol; darah karakter dimulai normal.
    SetPlayerHealth(playerid, 100.0);
    gLastHealthPercent[playerid] = -1;
    SyncMoney(playerid);
    UpdatePlayerHUD(playerid);
    SetPlayerScore(playerid, gLevel[playerid]);
    SetPlayerColor(playerid, COLOR_WHITE);
    if (gJailMinutes[playerid] > 0)
    {
        SetPlayerInterior(playerid, 3);
        SetPlayerPos(playerid, 197.6, 173.4, 1003.0);
        if (!gJailTimer[playerid]) gJailTimer[playerid] = SetTimerEx("JailTick", 60000, true, "i", playerid);
    }
    if (gSpawnShowTutorial[playerid])
    {
        gSpawnShowTutorial[playerid] = false;
        ShowNewPlayerTutorial(playerid);
    }
    return 1;
}

public OnPlayerClickTextDraw(playerid, Text:clickedid)
{
    if (gRPInfoOpen[playerid]) DestroyRPInfoPanel(playerid);
    if (gRPMenuOpen[playerid]) DestroyRPTextMenu(playerid);
    return 1;
}

public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if (gRPInfoOpen[playerid] && playertextid == gRPInfoTD[playerid][3])
    {
        DestroyRPInfoPanel(playerid);
        return 1;
    }
    if (!gRPMenuOpen[playerid]) return 0;
    if (playertextid == gRPMenuTD[playerid][12])
    {
        DestroyRPTextMenu(playerid);
        return 1;
    }

    new selected = -1;
    new itemCount = gRPMenuMode[playerid] ? 9 : 10;
    for (new item; item < itemCount; item++)
    {
        if (playertextid == gRPMenuTD[playerid][item + 2])
        {
            selected = item;
            break;
        }
    }
    if (selected < 0) return 0;

    new menuMode = gRPMenuMode[playerid];
    DestroyRPTextMenu(playerid);
    if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MENU WARGA] {FFFFFF}Sesi login tidak aktif."), 1;

    if (menuMode)
    {
        switch (selected)
        {
            case 0: OnPlayerCommandText(playerid, "/stats");
            case 1: OnPlayerCommandText(playerid, "/inv");
            case 2: OnPlayerCommandText(playerid, "/kerja");
            case 3: OnPlayerCommandText(playerid, "/garage");
            case 4: OnPlayerCommandText(playerid, "/bank");
            case 5: OnPlayerCommandText(playerid, "/faction");
            case 6: OnPlayerCommandText(playerid, "/gps");
            case 7: OnPlayerCommandText(playerid, "/notifikasi");
            case 8: OnPlayerCommandText(playerid, "/help");
        }
    }
    else
    {
        switch (selected)
        {
            case 0: OnPlayerCommandText(playerid, "/stats");
            case 1: OnPlayerCommandText(playerid, "/inv");
            case 2: OnPlayerCommandText(playerid, "/kerja");
            case 3: OnPlayerCommandText(playerid, "/garage");
            case 4: OnPlayerCommandText(playerid, "/bank");
            case 5: OnPlayerCommandText(playerid, "/faction");
            case 6: OnPlayerCommandText(playerid, "/tutorial");
            case 7: OnPlayerCommandText(playerid, "/help");
            case 8: OnPlayerCommandText(playerid, "/notifikasi");
            case 9: OnPlayerCommandText(playerid, "/hud");
        }
    }
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    printf("[RP-LOGIN-DEBUG] Dialog response playerid=%d dialogid=%d response=%d input_length=%d", playerid, dialogid, response, strlen(inputtext));
    if (dialogid == DIALOG_QUICK_PANEL)
    {
        if (!response) return 1;
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL CEPAT] {FFFFFF}Sesi login tidak aktif."), 1;
        switch (listitem)
        {
            case 0: OnPlayerCommandText(playerid, "/stats");
            case 1: OnPlayerCommandText(playerid, "/inv");
            case 2: OnPlayerCommandText(playerid, "/kerja");
            case 3: OnPlayerCommandText(playerid, "/garage");
            case 4: OnPlayerCommandText(playerid, "/bank");
            case 5: OnPlayerCommandText(playerid, "/faction");
            case 6: OnPlayerCommandText(playerid, "/gps");
            case 7: OnPlayerCommandText(playerid, "/notifikasi");
            case 8: OnPlayerCommandText(playerid, "/help");
            default: return 1;
        }
        return 1;
    }
    if (dialogid == DIALOG_MAIN_MENU)
    {
        if (!response) return 1;
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MENU WARGA] {FFFFFF}Sesi login tidak aktif. Silakan login kembali."), 1;
        switch (listitem)
        {
            case 0: OnPlayerCommandText(playerid, "/stats");
            case 1: OnPlayerCommandText(playerid, "/inv");
            case 2: OnPlayerCommandText(playerid, "/kerja");
            case 3: OnPlayerCommandText(playerid, "/garage");
            case 4: OnPlayerCommandText(playerid, "/bank");
            case 5: OnPlayerCommandText(playerid, "/faction");
            case 6: OnPlayerCommandText(playerid, "/tutorial");
            case 7: OnPlayerCommandText(playerid, "/help");
            case 8: OnPlayerCommandText(playerid, "/notifikasi");
            case 9: OnPlayerCommandText(playerid, "/hud");
            default: return 1;
        }
        return 1;
    }
    if (dialogid == DIALOG_CITIZEN_SHOP)
    {
        if (!response) return 1;
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Login dan selesaikan karakter terlebih dahulu."), 1;
        if (listitem < 0 || listitem > 2) return 1;
        new buyCommand[32];
        format(buyCommand, sizeof buyCommand, "/buyitem %d 1", listitem + 1);
        OnPlayerCommandText(playerid, buyCommand);
        return 1;
    }
    if (dialogid == DIALOG_PLAYER_INVENTORY)
    {
        if (!response) return 1;
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid]) return 1;
        if (listitem < 0 || listitem > 2) return 1;
        new useCommand[16];
        format(useCommand, sizeof useCommand, "/useitem %d", listitem + 1);
        OnPlayerCommandText(playerid, useCommand);
        return 1;
    }
    if (dialogid == DIALOG_GARAGE)
    {
        if (!response) return 1;
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Login dan selesaikan karakter terlebih dahulu."), 1;

        switch (listitem)
        {
            case 0:
            {
                OnPlayerCommandText(playerid, "/mycar");
            }
            case 1:
            {
                OnPlayerCommandText(playerid, "/parkcar");
            }
            case 2:
            {
                if (gOwnedVehicleModel[playerid] <= 0)
                    return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[GARASI PRIBADI] {FFFFFF}Kamu belum memiliki kendaraan pribadi."), 1;

                new vehicleName[24], garageStatus[16], lockStatus[12], engineStatus[12], statusText[256];
                new Float:vehicleHealth = gVehicleStoredHealth[playerid];
                GetVehicleDisplayName(gOwnedVehicleModel[playerid], vehicleName, sizeof vehicleName);
                if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
                {
                    format(garageStatus, sizeof garageStatus, "DI LUAR");
                    GetVehicleHealth(gVehicle[playerid], vehicleHealth);
                }
                else
                    format(garageStatus, sizeof garageStatus, "TERPARKIR");
                if (gVehicleLocked[playerid]) format(lockStatus, sizeof lockStatus, "TERKUNCI");
                else format(lockStatus, sizeof lockStatus, "TERBUKA");
                if (gVehicleEngineOn[playerid]) format(engineStatus, sizeof engineStatus, "MENYALA");
                else format(engineStatus, sizeof engineStatus, "MATI");
                format(statusText, sizeof statusText,
                    "{49D8BA}RINGKASAN KENDARAAN\n{FFFFFF}Model       : {E8C477}%s\n{FFFFFF}Lokasi     : {E8C477}%s\n{FFFFFF}Bahan bakar: {E8C477}%.1f%%\n{FFFFFF}Kondisi    : {E8C477}%.0f / 1000\n{FFFFFF}Kunci      : {E8C477}%s\n{FFFFFF}Mesin      : {E8C477}%s\n\n{70C8F0}Gunakan menu garasi untuk memanggil atau memarkir kendaraan.",
                    vehicleName, garageStatus, gVehicleFuel[playerid], vehicleHealth, lockStatus, engineStatus);
                ShowRPInfoPanel(playerid, "STATUS KENDARAAN", statusText);
            }
            default: return 1;
        }
        return 1;
    }
    if (dialogid == DIALOG_VEHICLE_DEALER)
    {
        if (!response) return 1;
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Login dan selesaikan karakter terlebih dahulu."), 1;
        if (gJailMinutes[playerid] > 0 || GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "AKSES PEMBELIAN DITOLAK | Pembelian hanya tersedia di luar interior dan saat tidak ditahan."), 1;
        if (gOwnedVehicleModel[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "PEMBELIAN DITOLAK | Kendaraan pribadi sudah terdaftar. Jual kendaraan lama terlebih dahulu dengan /sellcar."), 1;

        new model, price, vehicleName[24], purchaseMessage[160];
        switch (listitem)
        {
            case 0: { model = 411; price = 10000; }
            case 1: { model = 560; price = 15000; }
            case 2: { model = 429; price = 18000; }
            case 3: { model = 562; price = 20000; }
            case 4: { model = 405; price = 12000; }
            case 5: { model = 426; price = 14000; }
            case 6: { model = 415; price = 22000; }
            case 7: { model = 559; price = 24000; }
            default: return 1;
        }
        if (gBank[playerid] < price)
            return RP_SendClientMessage(playerid, COLOR_RED, "SALDO TIDAK MENCUKUPI | Tambahkan saldo rekening bank sebelum membeli kendaraan."), 1;
        if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
            return RP_SendClientMessage(playerid, COLOR_RED, "Kendaraan lama masih aktif. Hubungi administrator."), 1;

        new oldBank = gBank[playerid];
        new oldModel = gOwnedVehicleModel[playerid];
        new Float:oldX = gVehicleX[playerid], Float:oldY = gVehicleY[playerid];
        new Float:oldZ = gVehicleZ[playerid], Float:oldAngle = gVehicleAngle[playerid];
        new Float:oldFuel = gVehicleFuel[playerid], Float:oldStoredHealth = gVehicleStoredHealth[playerid];
        new oldColor1 = gVehicleColor1[playerid], oldColor2 = gVehicleColor2[playerid];
        new bool:oldLocked = gVehicleLocked[playerid];
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Pembelian kendaraan dibatalkan."), 1;
        new DBResult:purchaseResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (purchaseResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database tidak dapat memulai pembelian kendaraan. Coba lagi."), 1;
        db_free_result(purchaseResult);

        gVehicleX[playerid] = 1680.0; gVehicleY[playerid] = -2245.0; gVehicleZ[playerid] = 13.3; gVehicleAngle[playerid] = 90.0;
        gVehicleFuel[playerid] = 100.0; gVehicleStoredHealth[playerid] = 1000.0;
        gVehicleColor1[playerid] = 1; gVehicleColor2[playerid] = 1;
        gVehicleLocked[playerid] = false; gVehicleEngineOn[playerid] = false;
        gOwnedVehicleModel[playerid] = model;
        if (!SpawnOwnedVehicle(playerid))
        {
            purchaseResult = db_query(gDatabase, "ROLLBACK");
            if (purchaseResult != DBResult:0) db_free_result(purchaseResult);
            gOwnedVehicleModel[playerid] = oldModel;
            gVehicleX[playerid] = oldX; gVehicleY[playerid] = oldY; gVehicleZ[playerid] = oldZ; gVehicleAngle[playerid] = oldAngle;
            gVehicleFuel[playerid] = oldFuel; gVehicleStoredHealth[playerid] = oldStoredHealth;
            gVehicleColor1[playerid] = oldColor1; gVehicleColor2[playerid] = oldColor2;
            gVehicleLocked[playerid] = oldLocked;
            return RP_SendClientMessage(playerid, COLOR_RED, "SHOWROOM GAGAL MENYIAPKAN KENDARAAN | Saldo rekening tidak dipotong."), 1;
        }

        gBank[playerid] -= price;
        if (!SaveVehicleData(playerid) || !SaveAssets(playerid) || !SaveAccount(playerid))
        {
            purchaseResult = db_query(gDatabase, "ROLLBACK");
            if (purchaseResult != DBResult:0) db_free_result(purchaseResult);
            if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
                DestroyVehicle(gVehicle[playerid]);
            gVehicle[playerid] = INVALID_VEHICLE_ID;
            gBank[playerid] = oldBank;
            gOwnedVehicleModel[playerid] = oldModel;
            gVehicleX[playerid] = oldX; gVehicleY[playerid] = oldY; gVehicleZ[playerid] = oldZ; gVehicleAngle[playerid] = oldAngle;
            gVehicleFuel[playerid] = oldFuel; gVehicleStoredHealth[playerid] = oldStoredHealth;
            gVehicleColor1[playerid] = oldColor1; gVehicleColor2[playerid] = oldColor2;
            gVehicleLocked[playerid] = oldLocked;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Pembelian gagal disimpan. Transaksi dibatalkan; kendaraan dan saldo dipulihkan."), 1;
        }

        purchaseResult = db_query(gDatabase, "COMMIT");
        if (purchaseResult == DBResult:0)
        {
            purchaseResult = db_query(gDatabase, "ROLLBACK");
            if (purchaseResult != DBResult:0) db_free_result(purchaseResult);
            if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
                DestroyVehicle(gVehicle[playerid]);
            gVehicle[playerid] = INVALID_VEHICLE_ID;
            gBank[playerid] = oldBank;
            gOwnedVehicleModel[playerid] = oldModel;
            gVehicleX[playerid] = oldX; gVehicleY[playerid] = oldY; gVehicleZ[playerid] = oldZ; gVehicleAngle[playerid] = oldAngle;
            gVehicleFuel[playerid] = oldFuel; gVehicleStoredHealth[playerid] = oldStoredHealth;
            gVehicleColor1[playerid] = oldColor1; gVehicleColor2[playerid] = oldColor2;
            gVehicleLocked[playerid] = oldLocked;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Konfirmasi pembelian gagal. Transaksi dibatalkan; kendaraan dan saldo dipulihkan."), 1;
        }
        db_free_result(purchaseResult);

        SyncMoney(playerid);
        PutPlayerInVehicle(playerid, gVehicle[playerid], 0);
        GetVehicleDisplayName(model, vehicleName, sizeof vehicleName);
        format(purchaseMessage, sizeof purchaseMessage, "Kamu membeli %s seharga $%d. Kendaraan tersimpan permanen.", vehicleName, price);
        AuditLog(playerid, playerid, "VEHICLE_PURCHASED", purchaseMessage);
        RP_SendClientMessage(playerid, COLOR_GREEN, purchaseMessage);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_PANEL || dialogid == DIALOG_OWNER_OVERVIEW ||
        dialogid == DIALOG_OWNER_PLAYERS || dialogid == DIALOG_OWNER_ANNOUNCE ||
        dialogid == DIALOG_OWNER_ADMIN || dialogid == DIALOG_OWNER_TARGET ||
        dialogid == DIALOG_OWNER_ACTIONS || dialogid == DIALOG_OWNER_TIME ||
        dialogid == DIALOG_OWNER_WEATHER || dialogid == DIALOG_OWNER_FACTION ||
        dialogid == DIALOG_OWNER_ASSET_TARGET || dialogid == DIALOG_OWNER_ASSET_ACTION ||
        dialogid == DIALOG_OWNER_ASSET_VEHICLE || dialogid == DIALOG_OWNER_ASSET_HOUSE ||
        dialogid == DIALOG_OWNER_ASSET_BUSINESS ||
        dialogid == DIALOG_OWNER_ECONOMY || dialogid == DIALOG_OWNER_AUDIT ||
        dialogid == DIALOG_OWNER_SECURITY || dialogid == DIALOG_FACTION_APPS)
    {
        if (!response) return 1;
    }
    if (!response)
    {
        if (dialogid == DIALOG_REGISTER_CONFIRM)
        {
            gPendingPassword[playerid][0] = '\0';
            ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PENDAFTARAN AKUN",
                "Masukkan password baru (8-64 karakter, huruf dan angka, tanpa spasi).",
                "LANJUT", "KELUAR");
            return 1;
        }
        if (dialogid == DIALOG_CHAR_AGE)
        {
            ShowPlayerDialog(playerid, DIALOG_CHAR_NAME, DIALOG_STYLE_INPUT, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}IDENTITAS KARAKTER",
                "Masukkan nama lengkap karakter IC (3-24 huruf dan spasi).", "LANJUT", "KELUAR");
            return 1;
        }
        if (dialogid == DIALOG_CHAR_GENDER)
        {
            ShowPlayerDialog(playerid, DIALOG_CHAR_AGE, DIALOG_STYLE_INPUT, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}DATA KARAKTER",
                "Masukkan umur karakter (18 sampai 70 tahun).", "LANJUT", "KEMBALI");
            return 1;
        }
        if (dialogid == DIALOG_SPAWN_SELECT)
        {
            RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[PEMILIHAN SPAWN] {FFFFFF}Pemilihan lokasi dibatalkan. Gunakan /spawn untuk membuka pilihan kembali.");
            return 1;
        }
        if (dialogid == DIALOG_CHAR_NAME || dialogid == DIALOG_REGISTER || dialogid == DIALOG_LOGIN) Kick(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_PANEL)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        if (listitem == 0)
        {
            new online, admins, ownerName[MAX_PLAYER_NAME + 1], overview[256], dbStatus[20];
            if (gDatabase != DB:0) format(dbStatus, sizeof dbStatus, "AKTIF");
            else format(dbStatus, sizeof dbStatus, "TIDAK AKTIF");
            for (new i; i < MAX_PLAYERS; i++)
            {
                if (IsPlayerConnected(i))
                {
                    online++;
                    if (gLoggedIn[i] && gAdminLevel[i] > 0) admins++;
                }
            }
            GetPlayerName(playerid, ownerName, sizeof ownerName);
            format(overview, sizeof overview,
                "OWNER: %s\nLevel akses: %d/5\nWaktu dunia: %d:00\nID cuaca: %d\nPemain online: %d/%d\nAdmin online: %d\nDatabase: %s\n\nPanel kontrol REPUBLIK ROLEPLAY.",
                ownerName, gAdminLevel[playerid], gServerWorldTime, gServerWeather, online, MAX_PLAYERS, admins, dbStatus);
            ShowRPInfoPanel(playerid, "RINGKASAN OWNER", overview);
        }
        else if (listitem == 1)
        {
            new list[1024], line[64], playerName[MAX_PLAYER_NAME + 1], count;
            list[0] = '\0';
            for (new i; i < MAX_PLAYERS; i++)
            {
                if (IsPlayerConnected(i))
                {
                    GetPlayerName(i, playerName, sizeof playerName);
                    if (gLoggedIn[i]) format(line, sizeof line, "ID %d | %s\n", i, playerName);
                    else format(line, sizeof line, "ID %d | %s (belum login)\n", i, playerName);
                    if (strlen(list) + strlen(line) < sizeof list - 1) strcat(list, line);
                    count++;
                }
            }
            if (!count) format(list, sizeof list, "Tidak ada pemain online.");
            ShowRPInfoPanel(playerid, "DAFTAR WARGA ONLINE", list);
        }
        else if (listitem == 2)
        {
            ShowPlayerDialog(playerid, DIALOG_OWNER_TARGET, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}KONTROL AKUN WARGA",
                "Masukkan ID pemain online yang ingin dikelola:", "LANJUT", "BATAL");
        }
        else if (listitem == 3)
        {
            ShowPlayerDialog(playerid, DIALOG_OWNER_ANNOUNCE, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}SIARAN KOTA",
                "Masukkan pesan pengumuman untuk seluruh pemain:", "KIRIM", "BATAL");
        }
        else if (listitem == 4)
        {
            ShowPlayerDialog(playerid, DIALOG_OWNER_ADMIN, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}OTORISASI ADMIN",
                "Masukkan ID pemain dan level admin dipisahkan spasi.\nContoh: 3 2\nLevel yang dapat diberikan: 0-4.",
                "SIMPAN", "BATAL");
        }
        else if (listitem == 5)
            ShowPlayerDialog(playerid, DIALOG_OWNER_TIME, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PENGATURAN WAKTU KOTA", "Masukkan jam server (0-23):", "SIMPAN", "BATAL");
        else if (listitem == 6)
            ShowPlayerDialog(playerid, DIALOG_OWNER_WEATHER, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PENGATURAN CUACA KOTA", "Masukkan ID cuaca (0-255):", "SIMPAN", "BATAL");
        else if (listitem == 7)
            ShowPlayerDialog(playerid, DIALOG_OWNER_FACTION, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}KONFIGURASI ORGANISASI", "Masukkan ID pemain dan fraksi (0-3), contoh: 4 2", "SIMPAN", "BATAL");
        else if (listitem == 8)
            ShowPlayerDialog(playerid, DIALOG_OWNER_ASSET_TARGET, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PENGELOLAAN ASET WARGA", "Masukkan ID pemain online:", "LANJUT", "BATAL");
        else if (listitem == 9)
            ShowPlayerDialog(playerid, DIALOG_OWNER_ECONOMY, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PENGATURAN EKONOMI", "Masukkan ID pemain dan jumlah uang tunai baru.\nContoh: 4 50000", "SIMPAN", "BATAL");
        else if (listitem == 10)
        {
            new auditList[4096], row[320], eventTime[32], actor[32], target[32], action[40], details[112], query[128];
            auditList[0] = '\0';
            format(query, sizeof query, "SELECT event_time,actor,target,action,details FROM server_audit ORDER BY id DESC LIMIT 10");
            new DBResult:auditRows = db_query(gDatabase, query);
            if (auditRows == DBResult:0)
                format(auditList, sizeof auditList, "Riwayat audit gagal dibaca. Periksa koneksi database.");
            else
            {
                if (db_num_rows(auditRows))
                {
                    for (new n; n < db_num_rows(auditRows); n++)
                    {
                        db_get_field_assoc(auditRows, "event_time", eventTime, sizeof eventTime);
                        db_get_field_assoc(auditRows, "actor", actor, sizeof actor);
                        db_get_field_assoc(auditRows, "target", target, sizeof target);
                        db_get_field_assoc(auditRows, "action", action, sizeof action);
                        db_get_field_assoc(auditRows, "details", details, sizeof details);
                        format(row, sizeof row, "[%s]\nPelaku: %s | Target: %s\nAksi: %s\nDetail: %s\n\n",
                            eventTime, actor, target, action, details);
                        if (strlen(auditList) + strlen(row) < sizeof auditList - 1) strcat(auditList, row);
                        db_next_row(auditRows);
                    }
                }
                else format(auditList, sizeof auditList, "Belum ada aktivitas tercatat.");
                db_free_result(auditRows);
            }
            ShowPlayerDialog(playerid, DIALOG_OWNER_AUDIT, DIALOG_STYLE_MSGBOX,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}RIWAYAT AUDIT SISTEM", auditList, "KEMBALI", "");
        }
        else if (listitem == 11)
        {
            ShowOwnerSecurityDashboard(playerid);
        }
        return 1;
    }
    if (dialogid == DIALOG_OWNER_OVERVIEW || dialogid == DIALOG_OWNER_PLAYERS ||
        dialogid == DIALOG_OWNER_AUDIT || dialogid == DIALOG_OWNER_SECURITY)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_TIME)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new hour = strval(inputtext);
        if (!strlen(inputtext) || hour < 0 || hour > 23)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "Jam harus antara 0 sampai 23.");
            return ShowOwnerPanel(playerid), 1;
        }
        gServerWorldTime = hour;
        SetWorldTime(gServerWorldTime);
        SaveWorldSettings();
        new timeDetail[64];
        format(timeDetail, sizeof timeDetail, "Waktu server diatur ke jam %d.", hour);
        AuditLog(playerid, -1, "OWNER_SET_TIME", timeDetail);
        RP_SendClientMessageToAll(COLOR_YELLOW, "[SERVER] Waktu dunia diperbarui oleh OWNER.");
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_WEATHER)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new weather = strval(inputtext);
        if (!strlen(inputtext) || weather < 0 || weather > 255)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "ID cuaca harus antara 0 sampai 255.");
            return ShowOwnerPanel(playerid), 1;
        }
        gServerWeather = weather;
        SetWeather(gServerWeather);
        SaveWorldSettings();
        new weatherDetail[64];
        format(weatherDetail, sizeof weatherDetail, "Cuaca server diatur ke ID %d.", weather);
        AuditLog(playerid, -1, "OWNER_SET_WEATHER", weatherDetail);
        RP_SendClientMessageToAll(COLOR_YELLOW, "[SERVER] Cuaca diperbarui oleh OWNER.");
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_FACTION)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new split = strfind(inputtext, " ", true), id = -1, faction = -1;
        if (split == -1)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "Format salah. Contoh: 4 2");
            return ShowOwnerPanel(playerid), 1;
        }
        new idText[12], factionText[12];
        strmid(idText, inputtext, 0, split, sizeof idText);
        strmid(factionText, inputtext, split + 1, strlen(inputtext), sizeof factionText);
        id = strval(idText);
        faction = strval(factionText);
        if (!strlen(idText) || !strlen(factionText) || id < 0 || id >= MAX_PLAYERS ||
            !IsPlayerConnected(id) || !gLoggedIn[id] || faction < 0 || faction > 3)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "ID pemain atau fraksi tidak valid. Fraksi: 0-3.");
            return ShowOwnerPanel(playerid), 1;
        }
        new targetName[MAX_PLAYER_NAME + 1];
        GetPlayerName(id, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
        {
            RP_SendClientMessage(playerid, COLOR_RED, "Fraksi OWNER utama tidak dapat diubah dari menu ini.");
            return ShowOwnerPanel(playerid), 1;
        }
        new oldCash = gCash[id], oldBank = gBank[id], oldLevel = gLevel[id], oldFaction = gFaction[id];
        new bool:oldOnDuty = gOnDuty[id];
        gFaction[id] = faction;
        gOnDuty[id] = false;
        if (!CommitAdminAccountChange(id, oldCash, oldBank, oldLevel, oldFaction, oldOnDuty))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN FRAKSI] {FFFFFF}Perubahan gagal disimpan. Data keanggotaan telah dipulihkan."), ShowOwnerPanel(playerid), 1;
        RP_SendClientMessage(playerid, COLOR_GREEN, "Fraksi pemain berhasil diperbarui.");
        RP_SendClientMessage(id, COLOR_YELLOW, "Fraksimu telah diperbarui oleh OWNER.");
        new factionDetail[64];
        format(factionDetail, sizeof factionDetail, "Fraksi pemain diubah menjadi %d.", faction);
        AuditLog(playerid, id, "OWNER_SET_FACTION", factionDetail);
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_ECONOMY)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new split = strfind(inputtext, " ", true), target = -1, cash = -1;
        if (split == -1) return RP_SendClientMessage(playerid, COLOR_RED, "Format: ID JUMLAH"), ShowOwnerPanel(playerid), 1;
        new idText[12], amountText[20], targetName[MAX_PLAYER_NAME + 1];
        strmid(idText, inputtext, 0, split, sizeof idText);
        strmid(amountText, inputtext, split + 1, strlen(inputtext), sizeof amountText);
        target = strval(idText); cash = strval(amountText);
        if (!strlen(idText) || !strlen(amountText) || target < 0 || target >= MAX_PLAYERS ||
            !IsPlayerConnected(target) || !gLoggedIn[target] || cash < 0 || cash > 100000000)
            return RP_SendClientMessage(playerid, COLOR_RED, "ID atau jumlah tidak valid (0-100.000.000)."), ShowOwnerPanel(playerid), 1;
        GetPlayerName(target, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
            return RP_SendClientMessage(playerid, COLOR_RED, "Saldo OWNER utama dilindungi."), ShowOwnerPanel(playerid), 1;
        new oldCash = gCash[target], oldBank = gBank[target], oldLevel = gLevel[target], oldFaction = gFaction[target];
        new bool:oldOnDuty = gOnDuty[target];
        gCash[target] = cash;
        if (!CommitAdminAccountChange(target, oldCash, oldBank, oldLevel, oldFaction, oldOnDuty))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN KEUANGAN] {FFFFFF}Perubahan uang gagal disimpan. Data pemain telah dipulihkan."), ShowOwnerPanel(playerid), 1;
        RP_SendClientMessage(playerid, COLOR_GREEN, "Uang tunai pemain berhasil diperbarui.");
        RP_SendClientMessage(target, COLOR_YELLOW, "Uang tunai kamu telah diperbarui oleh OWNER.");
        new economyDetail[80];
        format(economyDetail, sizeof economyDetail, "Cash pemain diatur menjadi %d.", cash);
        AuditLog(playerid, target, "OWNER_SET_CASH", economyDetail);
        ShowOwnerPanel(playerid); return 1;
    }
    if (dialogid == DIALOG_OWNER_ASSET_TARGET)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new target = strval(inputtext), targetName[MAX_PLAYER_NAME + 1], title[96];
        if (!strlen(inputtext) || target < 0 || target >= MAX_PLAYERS || !IsPlayerConnected(target) || !gLoggedIn[target])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN WARGA] {FFFFFF}ID pemain tidak valid atau pemain belum menyelesaikan login."), ShowOwnerPanel(playerid), 1;
        GetPlayerName(target, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
            return RP_SendClientMessage(playerid, COLOR_RED, "Aset OWNER utama dilindungi."), ShowOwnerPanel(playerid), 1;
        gOwnerAssetTarget[playerid] = target;
        format(title, sizeof title, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}ASET PEMAIN ID %d", target);
        ShowPlayerDialog(playerid, DIALOG_OWNER_ASSET_ACTION, DIALOG_STYLE_LIST, title,
            "{F05A5A}HAPUS KENDARAAN PRIBADI\n{E8C477}AMBIL KEMBALI RUMAH\n{E8C477}AMBIL KEMBALI BISNIS\n{72E0B0}TAMBAH KENDARAAN PRIBADI\n{72E0B0}TAMBAH RUMAH TERSEDIA\n{72E0B0}TAMBAH BISNIS TERSEDIA", "JALANKAN", "KEMBALI");
        return 1;
    }
    if (dialogid == DIALOG_OWNER_ASSET_ACTION)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new target = gOwnerAssetTarget[playerid], targetName[MAX_PLAYER_NAME + 1], query[256];
        if (target < 0 || target >= MAX_PLAYERS || !IsPlayerConnected(target) || !gLoggedIn[target])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN WARGA] {FFFFFF}Pemain sudah tidak tersedia atau terputus dari server."), ShowOwnerPanel(playerid), 1;
        GetPlayerName(target, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
            return RP_SendClientMessage(playerid, COLOR_RED, "Aset OWNER utama dilindungi."), ShowOwnerPanel(playerid), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Aset tidak diubah."), 1;
        if (listitem < 0 || listitem > 5)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pilihan pengelolaan aset tidak valid."), 1;
        if (listitem == 3)
        {
            if (gOwnedVehicleModel[target] > 0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Pemain sudah memiliki kendaraan pribadi."), ShowOwnerPanel(playerid), 1;
            if (gVehicle[target] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[target]))
                return RP_SendClientMessage(playerid, COLOR_RED, "Kendaraan aktif pemain perlu dibereskan sebelum aset baru ditambahkan."), 1;
            ShowPlayerDialog(playerid, DIALOG_OWNER_ASSET_VEHICLE, DIALOG_STYLE_LIST,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}REGISTRASI KENDARAAN WARGA",
                "{FFFFFF}INFERNUS\n{FFFFFF}SULTAN\n{FFFFFF}BANSHEE\n{FFFFFF}ELEGY\n{FFFFFF}SENTINEL\n{FFFFFF}PREMIER\n{FFFFFF}CHEETAH\n{FFFFFF}JESTER", "TAMBAHKAN", "KEMBALI");
            return 1;
        }
        if (listitem == 4)
        {
            if (gHouse[target] > 0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Pemain sudah memiliki rumah."), ShowOwnerPanel(playerid), 1;
            new houseList[128], houseLine[40], houseOwnerName[MAX_PLAYER_NAME + 1], houseCount;
            houseList[0] = '\0';
            for (new houseId = 1; houseId <= 3; houseId++)
            {
                if (!GetHouseOwner(houseId, houseOwnerName, sizeof houseOwnerName))
                    return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa rumah yang tersedia."), 1;
                if (strlen(houseOwnerName)) continue;
                gOwnerAssetHouseOptions[playerid][houseCount] = houseId;
                new housePrice = houseId == 1 ? 25000 : (houseId == 2 ? 40000 : 65000);
                format(houseLine, sizeof houseLine, "%s{FFFFFF}RUMAH #%d  {E8C477}|  {FFFFFF}$%d",
                    houseCount ? ("\n") : (""), houseId, housePrice);
                if (strlen(houseList) + strlen(houseLine) >= sizeof houseList - 1)
                    return RP_SendClientMessage(playerid, COLOR_RED, "Daftar rumah melebihi kapasitas dialog. Tidak ada aset yang diubah."), 1;
                strcat(houseList, houseLine);
                houseCount++;
            }
            if (!houseCount)
                return RP_SendClientMessage(playerid, COLOR_YELLOW, "Tidak ada rumah kosong untuk ditambahkan."), ShowOwnerPanel(playerid), 1;
            ShowPlayerDialog(playerid, DIALOG_OWNER_ASSET_HOUSE, DIALOG_STYLE_LIST,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}REGISTRASI PROPERTI RUMAH", houseList, "TAMBAHKAN", "KEMBALI");
            return 1;
        }
        if (listitem == 5)
        {
            if (gBusiness[target] > 0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Pemain sudah memiliki bisnis."), ShowOwnerPanel(playerid), 1;
            new businessList[96], businessLine[40], businessOwnerName[MAX_PLAYER_NAME + 1], businessCount;
            businessList[0] = '\0';
            for (new businessId = 1; businessId <= 2; businessId++)
            {
                businessOwnerName[0] = '\0';
                format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", businessId);
                new DBResult:availableBusiness = db_query(gDatabase, query);
                if (availableBusiness == DBResult:0)
                    return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa bisnis yang tersedia."), 1;
                if (db_num_rows(availableBusiness)) db_get_field_assoc(availableBusiness, "owner", businessOwnerName, sizeof businessOwnerName);
                db_free_result(availableBusiness);
                if (strlen(businessOwnerName)) continue;
                gOwnerAssetBusinessOptions[playerid][businessCount] = businessId;
                new businessPrice = businessId == 1 ? 75000 : 120000;
                format(businessLine, sizeof businessLine, "%s{FFFFFF}BISNIS #%d  {E8C477}|  {FFFFFF}$%d",
                    businessCount ? ("\n") : (""), businessId, businessPrice);
                if (strlen(businessList) + strlen(businessLine) >= sizeof businessList - 1)
                    return RP_SendClientMessage(playerid, COLOR_RED, "Daftar bisnis melebihi kapasitas dialog. Tidak ada aset yang diubah."), 1;
                strcat(businessList, businessLine);
                businessCount++;
            }
            if (!businessCount)
                return RP_SendClientMessage(playerid, COLOR_YELLOW, "Tidak ada bisnis kosong untuk ditambahkan."), ShowOwnerPanel(playerid), 1;
            ShowPlayerDialog(playerid, DIALOG_OWNER_ASSET_BUSINESS, DIALOG_STYLE_LIST,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}REGISTRASI ASET BISNIS", businessList, "TAMBAHKAN", "KEMBALI");
            return 1;
        }
        SafeName(target, targetName, sizeof targetName);

        if (listitem == 0)
        {
            new oldModel = gOwnedVehicleModel[target];
            new bool:oldLocked = gVehicleLocked[target];
            new bool:oldEngine = gVehicleEngineOn[target];
            if (oldModel <= 0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Pemain tidak memiliki kendaraan pribadi."), ShowOwnerPanel(playerid), 1;

            new DBResult:removeVehicleResult = db_query(gDatabase, "BEGIN IMMEDIATE");
            if (removeVehicleResult == DBResult:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Database sibuk. Pencabutan kendaraan dibatalkan."), 1;
            db_free_result(removeVehicleResult);
            format(query, sizeof query, "DELETE FROM rp_owned_vehicles WHERE owner='%s'", targetName);
            removeVehicleResult = db_query(gDatabase, query);
            if (removeVehicleResult == DBResult:0)
            {
                removeVehicleResult = db_query(gDatabase, "ROLLBACK");
                if (removeVehicleResult != DBResult:0) db_free_result(removeVehicleResult);
                return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menghapus kendaraan. Kendaraan tetap aktif."), 1;
            }
            db_free_result(removeVehicleResult);

            gOwnedVehicleModel[target] = 0;
            gVehicleLocked[target] = false;
            gVehicleEngineOn[target] = false;
            if (!SaveAssets(target))
            {
                removeVehicleResult = db_query(gDatabase, "ROLLBACK");
                if (removeVehicleResult != DBResult:0) db_free_result(removeVehicleResult);
                gOwnedVehicleModel[target] = oldModel;
                gVehicleLocked[target] = oldLocked;
                gVehicleEngineOn[target] = oldEngine;
                return RP_SendClientMessage(playerid, COLOR_RED, "Pencabutan kendaraan gagal disimpan. Data kendaraan dipulihkan."), 1;
            }
            removeVehicleResult = db_query(gDatabase, "COMMIT");
            if (removeVehicleResult == DBResult:0)
            {
                removeVehicleResult = db_query(gDatabase, "ROLLBACK");
                if (removeVehicleResult != DBResult:0) db_free_result(removeVehicleResult);
                gOwnedVehicleModel[target] = oldModel;
                gVehicleLocked[target] = oldLocked;
                gVehicleEngineOn[target] = oldEngine;
                return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi pencabutan kendaraan gagal. Data dipulihkan."), 1;
            }
            db_free_result(removeVehicleResult);

            if (gVehicle[target] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[target]))
            {
                for (new occupant; occupant < MAX_PLAYERS; occupant++)
                    if (IsPlayerConnected(occupant) && IsPlayerInVehicle(occupant, gVehicle[target]))
                        RemovePlayerFromVehicle(occupant);
                DestroyVehicle(gVehicle[target]);
            }
            gVehicle[target] = INVALID_VEHICLE_ID;
            RP_SendClientMessage(target, COLOR_YELLOW, "Kendaraan pribadi kamu dihapus oleh OWNER.");
        }
        else if (listitem == 1)
        {
            new houseId = gHouse[target], houseOwner[MAX_PLAYER_NAME + 1];
            if (houseId < 1 || houseId > 3)
                return RP_SendClientMessage(playerid, COLOR_RED, "Pemain tidak memiliki rumah yang valid."), ShowOwnerPanel(playerid), 1;
            if (!GetHouseOwner(houseId, houseOwner, sizeof houseOwner) || strcmp(houseOwner, targetName, false))
                return RP_SendClientMessage(playerid, COLOR_RED, "Kepemilikan rumah tidak dapat diverifikasi. Tidak ada perubahan dilakukan."), 1;

            new DBResult:assetResult = db_query(gDatabase, "BEGIN IMMEDIATE");
            if (assetResult == DBResult:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Database sibuk. Pencabutan rumah dibatalkan."), 1;
            db_free_result(assetResult);
            format(query, sizeof query, "UPDATE houses SET owner='' WHERE id=%d AND owner='%s'", houseId, targetName);
            assetResult = db_query(gDatabase, query);
            if (assetResult == DBResult:0)
            {
                assetResult = db_query(gDatabase, "ROLLBACK");
                if (assetResult != DBResult:0) db_free_result(assetResult);
                return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal mencabut kepemilikan rumah."), 1;
            }
            db_free_result(assetResult);
            assetResult = db_query(gDatabase, "SELECT changes() AS affected");
            if (assetResult == DBResult:0 || !db_num_rows(assetResult) || db_get_field_assoc_int(assetResult, "affected") != 1)
            {
                if (assetResult != DBResult:0) db_free_result(assetResult);
                assetResult = db_query(gDatabase, "ROLLBACK");
                if (assetResult != DBResult:0) db_free_result(assetResult);
                return RP_SendClientMessage(playerid, COLOR_RED, "Kepemilikan rumah berubah. Pencabutan dibatalkan."), 1;
            }
            db_free_result(assetResult);
            gHouse[target] = 0;
            if (!SaveAssets(target))
            {
                assetResult = db_query(gDatabase, "ROLLBACK");
                if (assetResult != DBResult:0) db_free_result(assetResult);
                gHouse[target] = houseId;
                return RP_SendClientMessage(playerid, COLOR_RED, "Pencabutan rumah gagal disimpan. Kepemilikan dipulihkan."), 1;
            }
            format(query, sizeof query, "UPDATE rp_house_locks SET locked=0 WHERE house_id=%d", houseId);
            if (!ExecuteDatabaseStatement(query))
            {
                assetResult = db_query(gDatabase, "ROLLBACK");
                if (assetResult != DBResult:0) db_free_result(assetResult);
                gHouse[target] = houseId;
                return RP_SendClientMessage(playerid, COLOR_RED, "Status kunci rumah gagal diperbarui. Pencabutan dibatalkan."), 1;
            }
            format(query, sizeof query, "DELETE FROM rp_house_keys WHERE house_id=%d", houseId);
            if (!ExecuteDatabaseStatement(query))
            {
                assetResult = db_query(gDatabase, "ROLLBACK");
                if (assetResult != DBResult:0) db_free_result(assetResult);
                gHouse[target] = houseId;
                return RP_SendClientMessage(playerid, COLOR_RED, "Kunci rumah gagal dibersihkan. Pencabutan dibatalkan."), 1;
            }
            assetResult = db_query(gDatabase, "COMMIT");
            if (assetResult == DBResult:0)
            {
                assetResult = db_query(gDatabase, "ROLLBACK");
                if (assetResult != DBResult:0) db_free_result(assetResult);
                gHouse[target] = houseId;
                return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi pencabutan rumah gagal. Kepemilikan dipulihkan."), 1;
            }
            db_free_result(assetResult);
            RP_SendClientMessage(target, COLOR_YELLOW, "Rumah kamu diambil kembali oleh OWNER.");
        }
        else if (listitem == 2)
        {
            new businessId = gBusiness[target], businessOwner[MAX_PLAYER_NAME + 1];
            if (businessId < 1 || businessId > 2)
                return RP_SendClientMessage(playerid, COLOR_RED, "Pemain tidak memiliki bisnis yang valid."), ShowOwnerPanel(playerid), 1;
            businessOwner[0] = '\0';
            format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", businessId);
            new DBResult:businessCheck = db_query(gDatabase, query);
            if (businessCheck == DBResult:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kepemilikan bisnis."), 1;
            if (db_num_rows(businessCheck)) db_get_field_assoc(businessCheck, "owner", businessOwner, sizeof businessOwner);
            db_free_result(businessCheck);
            if (strcmp(businessOwner, targetName, false))
                return RP_SendClientMessage(playerid, COLOR_RED, "Kepemilikan bisnis tidak cocok. Tidak ada perubahan dilakukan."), 1;

            new DBResult:bizResult = db_query(gDatabase, "BEGIN IMMEDIATE");
            if (bizResult == DBResult:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Database sibuk. Pencabutan bisnis dibatalkan."), 1;
            db_free_result(bizResult);
            format(query, sizeof query, "UPDATE businesses SET owner='' WHERE id=%d AND owner='%s'", businessId, targetName);
            bizResult = db_query(gDatabase, query);
            if (bizResult == DBResult:0)
            {
                bizResult = db_query(gDatabase, "ROLLBACK");
                if (bizResult != DBResult:0) db_free_result(bizResult);
                return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal mencabut kepemilikan bisnis."), 1;
            }
            db_free_result(bizResult);
            bizResult = db_query(gDatabase, "SELECT changes() AS affected");
            if (bizResult == DBResult:0 || !db_num_rows(bizResult) || db_get_field_assoc_int(bizResult, "affected") != 1)
            {
                if (bizResult != DBResult:0) db_free_result(bizResult);
                bizResult = db_query(gDatabase, "ROLLBACK");
                if (bizResult != DBResult:0) db_free_result(bizResult);
                return RP_SendClientMessage(playerid, COLOR_RED, "Kepemilikan bisnis berubah. Pencabutan dibatalkan."), 1;
            }
            db_free_result(bizResult);
            gBusiness[target] = 0;
            if (!SaveAssets(target))
            {
                bizResult = db_query(gDatabase, "ROLLBACK");
                if (bizResult != DBResult:0) db_free_result(bizResult);
                gBusiness[target] = businessId;
                return RP_SendClientMessage(playerid, COLOR_RED, "Pencabutan bisnis gagal disimpan. Kepemilikan dipulihkan."), 1;
            }
            bizResult = db_query(gDatabase, "COMMIT");
            if (bizResult == DBResult:0)
            {
                bizResult = db_query(gDatabase, "ROLLBACK");
                if (bizResult != DBResult:0) db_free_result(bizResult);
                gBusiness[target] = businessId;
                return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi pencabutan bisnis gagal. Kepemilikan dipulihkan."), 1;
            }
            db_free_result(bizResult);
            RP_SendClientMessage(target, COLOR_YELLOW, "Bisnis kamu diambil kembali oleh OWNER.");
        }
        new assetDetail[96];
        if (listitem == 0) format(assetDetail, sizeof assetDetail, "Kendaraan pribadi pemain dihapus.");
        else if (listitem == 1) format(assetDetail, sizeof assetDetail, "Rumah pemain diambil kembali.");
        else format(assetDetail, sizeof assetDetail, "Bisnis pemain diambil kembali.");
        AuditLog(playerid, target, "OWNER_ASSET_ACTION", assetDetail);
        RP_SendClientMessage(playerid, COLOR_GREEN, "Pengelolaan aset selesai.");
        ShowOwnerPanel(playerid); return 1;
    }

    if (dialogid == DIALOG_OWNER_ASSET_VEHICLE)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        if (!response) return 1;
        new target = gOwnerAssetTarget[playerid], targetName[MAX_PLAYER_NAME + 1];
        if (target < 0 || target >= MAX_PLAYERS || !IsPlayerConnected(target) || !gLoggedIn[target])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN WARGA] {FFFFFF}Pemain sudah tidak tersedia atau terputus dari server."), ShowOwnerPanel(playerid), 1;
        GetPlayerName(target, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
            return RP_SendClientMessage(playerid, COLOR_RED, "Aset OWNER utama dilindungi."), ShowOwnerPanel(playerid), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Kendaraan tidak ditambahkan."), 1;
        if (listitem < 0 || listitem > 7)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pilihan kendaraan tidak valid."), 1;
        if (gOwnedVehicleModel[target] > 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pemain sudah memiliki kendaraan pribadi."), ShowOwnerPanel(playerid), 1;
        if (gVehicle[target] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[target]))
            return RP_SendClientMessage(playerid, COLOR_RED, "Kendaraan aktif pemain perlu dibereskan sebelum aset baru ditambahkan."), 1;

        new model, vehicleName[24], query[192];
        switch (listitem)
        {
            case 0: model = 411;
            case 1: model = 560;
            case 2: model = 429;
            case 3: model = 562;
            case 4: model = 405;
            case 5: model = 426;
            case 6: model = 415;
            case 7: model = 559;
        }
        SafeName(target, targetName, sizeof targetName);

        new oldModel = gOwnedVehicleModel[target];
        new Float:oldX = gVehicleX[target], Float:oldY = gVehicleY[target];
        new Float:oldZ = gVehicleZ[target], Float:oldAngle = gVehicleAngle[target];
        new Float:oldFuel = gVehicleFuel[target], Float:oldHealth = gVehicleStoredHealth[target];
        new oldColor1 = gVehicleColor1[target], oldColor2 = gVehicleColor2[target];
        new bool:oldLocked = gVehicleLocked[target], bool:oldEngine = gVehicleEngineOn[target];

        new DBResult:grantResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (grantResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database tidak dapat memulai penambahan kendaraan. Tidak ada perubahan dilakukan."), 1;
        db_free_result(grantResult);

        gOwnedVehicleModel[target] = model;
        gVehicleX[target] = 1680.0; gVehicleY[target] = -2245.0; gVehicleZ[target] = 13.3; gVehicleAngle[target] = 90.0;
        gVehicleFuel[target] = 100.0; gVehicleStoredHealth[target] = 1000.0;
        gVehicleColor1[target] = 1; gVehicleColor2[target] = 1;
        gVehicleLocked[target] = false; gVehicleEngineOn[target] = false;
        if (!SaveVehicleData(target) || !SaveAssets(target))
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            gOwnedVehicleModel[target] = oldModel;
            gVehicleX[target] = oldX; gVehicleY[target] = oldY; gVehicleZ[target] = oldZ; gVehicleAngle[target] = oldAngle;
            gVehicleFuel[target] = oldFuel; gVehicleStoredHealth[target] = oldHealth;
            gVehicleColor1[target] = oldColor1; gVehicleColor2[target] = oldColor2;
            gVehicleLocked[target] = oldLocked; gVehicleEngineOn[target] = oldEngine;
            return RP_SendClientMessage(playerid, COLOR_RED, "Kendaraan gagal disimpan. Semua perubahan dibatalkan."), 1;
        }

        grantResult = db_query(gDatabase, "COMMIT");
        if (grantResult == DBResult:0)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            gOwnedVehicleModel[target] = oldModel;
            gVehicleX[target] = oldX; gVehicleY[target] = oldY; gVehicleZ[target] = oldZ; gVehicleAngle[target] = oldAngle;
            gVehicleFuel[target] = oldFuel; gVehicleStoredHealth[target] = oldHealth;
            gVehicleColor1[target] = oldColor1; gVehicleColor2[target] = oldColor2;
            gVehicleLocked[target] = oldLocked; gVehicleEngineOn[target] = oldEngine;
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyelesaikan penambahan kendaraan. Semua perubahan dibatalkan."), 1;
        }
        db_free_result(grantResult);

        GetVehicleDisplayName(model, vehicleName, sizeof vehicleName);
        format(query, sizeof query, "OWNER menambahkan kendaraan %s ke akun pemain.", vehicleName);
        AuditLog(playerid, target, "OWNER_ASSET_GRANT", query);
        format(query, sizeof query, "Kendaraan pribadi %s ditambahkan OWNER. Gunakan /mycar untuk memanggilnya.", vehicleName);
        RP_SendClientMessage(target, COLOR_GREEN, query);
        format(query, sizeof query, "Kendaraan %s berhasil ditambahkan ke akun pemain.", vehicleName);
        RP_SendClientMessage(playerid, COLOR_GREEN, query);
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_ASSET_HOUSE)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        if (!response) return 1;
        new target = gOwnerAssetTarget[playerid], houseId, targetName[MAX_PLAYER_NAME + 1];
        if (target < 0 || target >= MAX_PLAYERS || !IsPlayerConnected(target) || !gLoggedIn[target])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN WARGA] {FFFFFF}Pemain sudah tidak tersedia atau terputus dari server."), ShowOwnerPanel(playerid), 1;
        GetPlayerName(target, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
            return RP_SendClientMessage(playerid, COLOR_RED, "Aset OWNER utama dilindungi."), ShowOwnerPanel(playerid), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Rumah tidak ditambahkan."), 1;
        if (gHouse[target] > 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pemain sudah memiliki rumah."), ShowOwnerPanel(playerid), 1;
        if (listitem < 0 || listitem >= 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pilihan rumah tidak valid."), 1;
        houseId = gOwnerAssetHouseOptions[playerid][listitem];
        if (houseId < 1 || houseId > 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pilihan rumah sudah kedaluwarsa. Buka kembali menu aset."), ShowOwnerPanel(playerid), 1;
        SafeName(target, targetName, sizeof targetName);

        new DBResult:grantResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (grantResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database tidak dapat memulai penambahan rumah."), 1;
        db_free_result(grantResult);

        new houseOwnerName[MAX_PLAYER_NAME + 1], query[192];
        format(query, sizeof query, "SELECT id FROM houses WHERE owner='%s' LIMIT 1", targetName);
        grantResult = db_query(gDatabase, query);
        if (grantResult == DBResult:0)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kepemilikan rumah pemain."), 1;
        }
        new bool:targetOwnsHouse = db_num_rows(grantResult) > 0;
        db_free_result(grantResult);
        if (targetOwnsHouse)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database mencatat pemain sudah memiliki rumah. Periksa data aset sebelum menambahkan lagi."), 1;
        }
        if (!GetHouseOwner(houseId, houseOwnerName, sizeof houseOwnerName) || strlen(houseOwnerName))
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Rumah sudah tidak tersedia atau kepemilikannya gagal diperiksa."), ShowOwnerPanel(playerid), 1;
        }
        format(query, sizeof query, "UPDATE houses SET owner='%s' WHERE id=%d AND owner=''", targetName, houseId);
        grantResult = db_query(gDatabase, query);
        if (grantResult == DBResult:0)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyimpan kepemilikan rumah."), 1;
        }
        db_free_result(grantResult);
        grantResult = db_query(gDatabase, "SELECT changes() AS affected");
        if (grantResult == DBResult:0 || !db_num_rows(grantResult) || db_get_field_assoc_int(grantResult, "affected") != 1)
        {
            if (grantResult != DBResult:0) db_free_result(grantResult);
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Rumah sudah berubah kepemilikan. Tidak ada aset yang ditambahkan."), ShowOwnerPanel(playerid), 1;
        }
        db_free_result(grantResult);
        format(query, sizeof query, "UPDATE rp_house_locks SET locked=0 WHERE house_id=%d", houseId);
        if (!ExecuteDatabaseStatement(query))
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Rumah gagal disiapkan. Perubahan dibatalkan."), 1;
        }
        format(query, sizeof query, "DELETE FROM rp_house_keys WHERE house_id=%d", houseId);
        if (!ExecuteDatabaseStatement(query))
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Kunci lama gagal dibersihkan. Perubahan dibatalkan."), 1;
        }

        gHouse[target] = houseId;
        if (!SaveAssets(target))
        {
            gHouse[target] = 0;
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Rumah gagal disimpan ke aset akun. Perubahan dibatalkan."), 1;
        }
        grantResult = db_query(gDatabase, "COMMIT");
        if (grantResult == DBResult:0)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            gHouse[target] = 0;
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyelesaikan penambahan rumah. Perubahan dibatalkan."), 1;
        }
        db_free_result(grantResult);

        format(query, sizeof query, "OWNER menambahkan rumah #%d ke akun pemain.", houseId);
        AuditLog(playerid, target, "OWNER_ASSET_GRANT_HOUSE", query);
        format(query, sizeof query, "Rumah #%d ditambahkan ke akunmu oleh OWNER.", houseId);
        RP_SendClientMessage(target, COLOR_GREEN, query);
        RP_SendClientMessage(playerid, COLOR_GREEN, "Rumah berhasil ditambahkan ke akun pemain.");
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_ASSET_BUSINESS)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        if (!response) return 1;
        new target = gOwnerAssetTarget[playerid], businessId, targetName[MAX_PLAYER_NAME + 1], query[192];
        if (target < 0 || target >= MAX_PLAYERS || !IsPlayerConnected(target) || !gLoggedIn[target])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN WARGA] {FFFFFF}Pemain sudah tidak tersedia atau terputus dari server."), ShowOwnerPanel(playerid), 1;
        GetPlayerName(target, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
            return RP_SendClientMessage(playerid, COLOR_RED, "Aset OWNER utama dilindungi."), ShowOwnerPanel(playerid), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Bisnis tidak ditambahkan."), 1;
        if (gBusiness[target] > 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pemain sudah memiliki bisnis."), ShowOwnerPanel(playerid), 1;
        if (listitem < 0 || listitem >= 2)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pilihan bisnis tidak valid."), 1;
        businessId = gOwnerAssetBusinessOptions[playerid][listitem];
        if (businessId < 1 || businessId > 2)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pilihan bisnis sudah kedaluwarsa. Buka kembali menu aset."), ShowOwnerPanel(playerid), 1;
        SafeName(target, targetName, sizeof targetName);

        new DBResult:grantResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (grantResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database tidak dapat memulai penambahan bisnis."), 1;
        db_free_result(grantResult);

        format(query, sizeof query, "SELECT id FROM businesses WHERE owner='%s' LIMIT 1", targetName);
        grantResult = db_query(gDatabase, query);
        if (grantResult == DBResult:0)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kepemilikan bisnis pemain."), 1;
        }
        new bool:targetOwnsBusiness = db_num_rows(grantResult) > 0;
        db_free_result(grantResult);
        if (targetOwnsBusiness)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database mencatat pemain sudah memiliki bisnis. Periksa data aset sebelum menambahkan lagi."), 1;
        }
        format(query, sizeof query, "UPDATE businesses SET owner='%s' WHERE id=%d AND owner=''", targetName, businessId);
        grantResult = db_query(gDatabase, query);
        if (grantResult == DBResult:0)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyimpan kepemilikan bisnis."), 1;
        }
        db_free_result(grantResult);
        grantResult = db_query(gDatabase, "SELECT changes() AS affected");
        if (grantResult == DBResult:0 || !db_num_rows(grantResult) || db_get_field_assoc_int(grantResult, "affected") != 1)
        {
            if (grantResult != DBResult:0) db_free_result(grantResult);
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Bisnis sudah berubah kepemilikan. Tidak ada aset yang ditambahkan."), ShowOwnerPanel(playerid), 1;
        }
        db_free_result(grantResult);
        gBusiness[target] = businessId;
        if (!SaveAssets(target))
        {
            gBusiness[target] = 0;
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Bisnis gagal disimpan ke aset akun. Perubahan dibatalkan."), 1;
        }
        grantResult = db_query(gDatabase, "COMMIT");
        if (grantResult == DBResult:0)
        {
            grantResult = db_query(gDatabase, "ROLLBACK");
            if (grantResult != DBResult:0) db_free_result(grantResult);
            gBusiness[target] = 0;
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyelesaikan penambahan bisnis. Perubahan dibatalkan."), 1;
        }
        db_free_result(grantResult);

        format(query, sizeof query, "OWNER menambahkan bisnis #%d ke akun pemain.", businessId);
        AuditLog(playerid, target, "OWNER_ASSET_GRANT_BUSINESS", query);
        format(query, sizeof query, "Bisnis #%d ditambahkan ke akunmu oleh OWNER.", businessId);
        RP_SendClientMessage(target, COLOR_GREEN, query);
        RP_SendClientMessage(playerid, COLOR_GREEN, "Bisnis berhasil ditambahkan ke akun pemain.");
        ShowOwnerPanel(playerid);
        return 1;
    }

    if (dialogid == DIALOG_OWNER_TARGET)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new target = strval(inputtext);
        if (!strlen(inputtext) || target < 0 || target >= MAX_PLAYERS ||
            !IsPlayerConnected(target) || !gLoggedIn[target])
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN WARGA] {FFFFFF}ID pemain tidak valid atau pemain belum menyelesaikan login.");
            return ShowOwnerPanel(playerid), 1;
        }
        if (target == playerid)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLINDUNGAN OWNER] {FFFFFF}Akun sendiri tidak dapat dikelola melalui menu ini.");
            return ShowOwnerPanel(playerid), 1;
        }
        gOwnerTarget[playerid] = target;
        new targetName[MAX_PLAYER_NAME + 1], actionTitle[96];
        GetPlayerName(target, targetName, sizeof targetName);
        format(actionTitle, sizeof actionTitle, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}AKSI WARGA ID %d - %s", target, targetName);
        ShowPlayerDialog(playerid, DIALOG_OWNER_ACTIONS, DIALOG_STYLE_LIST, actionTitle,
            "{FFFFFF}01  |  DATANGI LOKASI WARGA\n{FFFFFF}02  |  PINDAHKAN KE LOKASIKU\n{E8C477}03  |  BEKUKAN WARGA\n{72E0B0}04  |  LEPASKAN WARGA\n{F05A5A}05  |  KELUARKAN DARI SERVER",
            "JALANKAN", "KEMBALI");
        return 1;
    }
    if (dialogid == DIALOG_OWNER_ACTIONS)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new target = gOwnerTarget[playerid], targetName[MAX_PLAYER_NAME + 1];
        if (target < 0 || target >= MAX_PLAYERS || !IsPlayerConnected(target) || !gLoggedIn[target])
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN WARGA] {FFFFFF}Pemain sudah tidak tersedia atau terputus dari server.");
            return ShowOwnerPanel(playerid), 1;
        }
        GetPlayerName(target, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLINDUNGAN OWNER] {FFFFFF}Akun Owner utama dilindungi dari tindakan ini.");
            return ShowOwnerPanel(playerid), 1;
        }
        if (listitem == 0)
        {
            new Float:x, Float:y, Float:z;
            GetPlayerPos(target, x, y, z);
            SetPlayerInterior(playerid, GetPlayerInterior(target));
            SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(target));
            SetPlayerPos(playerid, x + 1.0, y, z);
        }
        else if (listitem == 1)
        {
            new Float:x, Float:y, Float:z;
            GetPlayerPos(playerid, x, y, z);
            SetPlayerInterior(target, GetPlayerInterior(playerid));
            SetPlayerVirtualWorld(target, GetPlayerVirtualWorld(playerid));
            SetPlayerPos(target, x + 1.0, y, z);
            RP_SendClientMessage(target, COLOR_YELLOW, "{E8C477}[INFORMASI OWNER] {FFFFFF}Kamu dipindahkan ke lokasi lain oleh Owner.");
        }
        else if (listitem == 2)
        {
            TogglePlayerControllable(target, 0);
            RP_SendClientMessage(target, COLOR_RED, "{E8C477}[INFORMASI OWNER] {FFFFFF}Karakter kamu dibekukan sementara oleh Owner.");
        }
        else if (listitem == 3)
        {
            TogglePlayerControllable(target, 1);
            RP_SendClientMessage(target, COLOR_GREEN, "{49D8BA}[INFORMASI OWNER] {FFFFFF}Karakter kamu telah dibebaskan oleh Owner.");
        }
        else if (listitem == 4)
        {
            RP_SendClientMessage(target, COLOR_RED, "{E8C477}[INFORMASI OWNER] {FFFFFF}Koneksi kamu diakhiri oleh Owner.");
            Kick(target);
        }
        new auditDetail[96];
        if (listitem == 0) format(auditDetail, sizeof auditDetail, "OWNER teleport ke pemain ID %d.", target);
        else if (listitem == 1) format(auditDetail, sizeof auditDetail, "OWNER membawa pemain ID %d.", target);
        else if (listitem == 2) format(auditDetail, sizeof auditDetail, "OWNER membekukan pemain ID %d.", target);
        else if (listitem == 3) format(auditDetail, sizeof auditDetail, "OWNER membebaskan pemain ID %d.", target);
        else format(auditDetail, sizeof auditDetail, "OWNER kick pemain ID %d.", target);
        AuditLog(playerid, target, "OWNER_PLAYER_ACTION", auditDetail);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PUSAT KENDALI OWNER] {FFFFFF}Tindakan berhasil dijalankan.");
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_ANNOUNCE)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        if (!strlen(inputtext) || strlen(inputtext) > 120)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENGUMUMAN KOTA] {FFFFFF}Pesan wajib berisi 1 hingga 120 karakter.");
            return ShowOwnerPanel(playerid), 1;
        }
        new announcement[160];
        format(announcement, sizeof announcement, "[PENGUMUMAN OWNER] %s", inputtext);
        RP_SendClientMessageToAll(COLOR_YELLOW, announcement);
        AuditLog(playerid, -1, "OWNER_ANNOUNCE", inputtext);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PENGUMUMAN KOTA] {FFFFFF}Pengumuman berhasil disiarkan kepada seluruh warga online.");
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_OWNER_ADMIN)
    {
        if (!IsOwner(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "Akses OWNER tidak valid."), 1;
        new split = strfind(inputtext, " ", true), id = -1, level = -1;
        if (split == -1)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}Format tidak sesuai. Contoh penggunaan: ID LEVEL.");
            return ShowOwnerPanel(playerid), 1;
        }
        new idText[12], levelText[12], targetName[MAX_PLAYER_NAME + 1], query[192];
        strmid(idText, inputtext, 0, split, sizeof idText);
        strmid(levelText, inputtext, split + 1, strlen(inputtext), sizeof levelText);
        id = strval(idText);
        level = strval(levelText);
        if (id < 0 || id >= MAX_PLAYERS || !IsPlayerConnected(id) || !gLoggedIn[id] ||
            level < 0 || level > 4 || !strlen(idText) || !strlen(levelText))
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}ID atau level tidak valid. Gunakan level 0 sampai 4.");
            return ShowOwnerPanel(playerid), 1;
        }
        SafeName(id, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLINDUNGAN OWNER] {FFFFFF}Level akun Owner utama tidak dapat diubah melalui menu ini.");
            return ShowOwnerPanel(playerid), 1;
        }
        if (level == 0) format(query, sizeof query, "DELETE FROM admin_levels WHERE name='%s'", targetName);
        else format(query, sizeof query,
            "INSERT OR REPLACE INTO admin_levels (name,level,granted_by) VALUES ('%s',%d,'OWNER')",
            targetName, level);
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}Database belum siap. Tidak ada perubahan level admin."), 1;
        new DBResult:ownerAdminResult = db_query(gDatabase, query);
        if (ownerAdminResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}Perubahan level admin gagal disimpan. Data tetap seperti semula."), ShowOwnerPanel(playerid), 1;
        db_free_result(ownerAdminResult);
        gAdminLevel[id] = level;
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[MANAJEMEN ADMIN] {FFFFFF}Level akses administrasi pemain berhasil diperbarui.");
        RP_SendClientMessage(id, COLOR_YELLOW, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}Level akses akunmu telah diperbarui oleh Owner.");
        new adminDetail[96];
        format(adminDetail, sizeof adminDetail, "Level admin diubah menjadi %d.", level);
        AuditLog(playerid, id, "OWNER_SET_ADMIN", adminDetail);
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (dialogid == DIALOG_SPAWN_SELECT)
    {
        // Jangan spawn otomatis saat pemain menekan tombol batal/keluar.
        if (!response)
        {
            RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[PEMILIHAN SPAWN] {FFFFFF}Pemilihan lokasi dibatalkan. Gunakan /spawn untuk membuka pilihan kembali.");
            return 1;
        }
        gSpawnShowTutorial[playerid] = true;
        if (listitem == 1 && gHasLastLocation[playerid])
            SpawnAtLastLocation(playerid);
        else if (listitem == 0)
            SpawnAtAirport(playerid);
        else
        {
            gSpawnShowTutorial[playerid] = false;
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMILIHAN SPAWN] {FFFFFF}Lokasi tidak valid. Silakan pilih salah satu lokasi yang tersedia.");
            ShowSpawnSelection(playerid);
            return 1;
        }
        if (listitem == 1)
            AuditLog(playerid, playerid, "PLAYER_SPAWN_SELECTED", "Pemain memilih lokasi terakhir.");
        else
            AuditLog(playerid, playerid, "PLAYER_SPAWN_SELECTED", "Pemain memilih Bandara Los Santos.");
        return 1;
    }
    if (dialogid == DIALOG_CHAR_NAME)
    {
        if (!response)
        {
            Kick(playerid);
            return 1;
        }
        new len = strlen(inputtext);
        if (len < 3 || len > 24)
        {
            ShowPlayerDialog(playerid, DIALOG_CHAR_NAME, DIALOG_STYLE_INPUT, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}BUAT IDENTITAS KARAKTER",
                "Nama harus 3-24 karakter. Gunakan huruf dan spasi saja.", "ULANGI", "KELUAR");
            return 1;
        }
        for (new i; i < len; i++)
        {
            if (!((inputtext[i] >= 'a' && inputtext[i] <= 'z') || (inputtext[i] >= 'A' && inputtext[i] <= 'Z') || inputtext[i] == ' '))
            {
                ShowPlayerDialog(playerid, DIALOG_CHAR_NAME, DIALOG_STYLE_INPUT, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}BUAT IDENTITAS KARAKTER",
                    "Nama hanya boleh berisi huruf dan spasi. Jangan gunakan angka atau simbol.", "ULANGI", "KELUAR");
                return 1;
            }
        }
        format(gCharacterName[playerid], sizeof gCharacterName[], "%s", inputtext);
        ShowPlayerDialog(playerid, DIALOG_CHAR_AGE, DIALOG_STYLE_INPUT, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}DETAIL KARAKTER",
            "LANGKAH 2 DARI 3\n\nMasukkan umur karakter (18 sampai 70 tahun).", "LANJUT", "KEMBALI");
        return 1;
    }
    if (dialogid == DIALOG_CHAR_AGE)
    {
        if (!response)
        {
            ShowPlayerDialog(playerid, DIALOG_CHAR_NAME, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}IDENTITAS KARAKTER",
                "Masukkan nama lengkap karakter IC (3-24 huruf dan spasi).", "LANJUT", "KELUAR");
            return 1;
        }
        new age = strval(inputtext), ageLength = strlen(inputtext), ageValid = 1;
        if (ageLength < 2 || ageLength > 2) ageValid = 0;
        for (new i; i < ageLength; i++)
        {
            if (inputtext[i] < '0' || inputtext[i] > '9')
            {
                ageValid = 0;
                break;
            }
        }
        if (!ageValid || age < 18 || age > 70)
        {
            ShowPlayerDialog(playerid, DIALOG_CHAR_AGE, DIALOG_STYLE_INPUT, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}DETAIL KARAKTER",
                "Umur tidak valid. Masukkan angka 18 sampai 70 tahun tanpa huruf atau simbol.", "ULANGI", "KEMBALI");
            return 1;
        }
        gCharacterAge[playerid] = age;
        ShowPlayerDialog(playerid, DIALOG_CHAR_GENDER, DIALOG_STYLE_LIST, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}JENIS KELAMIN KARAKTER",
            "{70C8F0}LAKI-LAKI\n{E8C477}PEREMPUAN", "PILIH", "KEMBALI");
        return 1;
    }
    if (dialogid == DIALOG_CHAR_GENDER)
    {
        if (!gLoggedIn[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[IDENTITAS KARAKTER] {FFFFFF}Sesi login tidak aktif. Silakan login kembali."), 1;
        if (!response)
        {
            ShowPlayerDialog(playerid, DIALOG_CHAR_AGE, DIALOG_STYLE_INPUT,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}DATA KARAKTER",
                "Masukkan umur karakter (18 sampai 70 tahun).", "LANJUT", "KEMBALI");
            return 1;
        }
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[IDENTITAS KARAKTER] {FFFFFF}Database belum tersedia. Identitas belum disimpan; coba kembali."), 1;
        if (listitem < 0 || listitem > 1)
        {
            ShowPlayerDialog(playerid, DIALOG_CHAR_GENDER, DIALOG_STYLE_LIST,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}JENIS KELAMIN KARAKTER",
                "{70C8F0}LAKI-LAKI\n{E8C477}PEREMPUAN", "PILIH", "KEMBALI");
            return 1;
        }
        gCharacterGender[playerid] = listitem;
        new name[MAX_PLAYER_NAME + 1], query[256], skin = (listitem == 0) ? 60 : 41;
        gCharacterSkin[playerid] = skin;
        SafeName(playerid, name, sizeof name);
        format(query, sizeof query, "INSERT OR REPLACE INTO rp_characters (account,fullname,age,gender,skin) VALUES ('%s','%s',%d,%d,%d)",
            name, gCharacterName[playerid], gCharacterAge[playerid], gCharacterGender[playerid], skin);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "Identitas karakter gagal disimpan. Silakan pilih jenis kelamin kembali.");
            ShowPlayerDialog(playerid, DIALOG_CHAR_GENDER, DIALOG_STYLE_LIST,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}JENIS KELAMIN KARAKTER", "{70C8F0}LAKI-LAKI\n{E8C477}PEREMPUAN", "PILIH", "KEMBALI");
            return 1;
        }
        db_free_result(r);
        gCharacterReady[playerid] = true;
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[IDENTITAS KARAKTER] {FFFFFF}Identitas karakter berhasil disimpan ke database.");
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[SELAMAT DATANG] {FFFFFF}Selamat datang di Republik. Mulailah perjalanan roleplay dan bangun ceritamu.");
        ShowSpawnSelection(playerid);
        return 1;
    }
    if (dialogid == DIALOG_JOB)
    {
        if (!response) return 1;
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan login dan karakter terlebih dahulu."), 1;
        if (listitem < 0 || listitem > 2) return 1;
        if (gJobStage[playerid] > 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KARIER] {FFFFFF}Selesaikan atau batalkan shift aktif dengan /batalkerja sebelum mengganti pekerjaan."), 1;
        if (gJailMinutes[playerid] > 0 || gLicenseTestStage[playerid] > 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KARIER] {FFFFFF}Pemilihan pekerjaan tidak tersedia saat ditahan atau mengikuti ujian SIM."), 1;

        new oldJob = gJob[playerid];
        new DBResult:jobTransaction = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (jobTransaction == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KARIER] {FFFFFF}Database sedang sibuk. Pilihan pekerjaan belum diterapkan."), 1;
        db_free_result(jobTransaction);
        gJob[playerid] = listitem + 1;
        if (!SaveAccount(playerid))
        {
            jobTransaction = db_query(gDatabase, "ROLLBACK");
            if (jobTransaction != DBResult:0) db_free_result(jobTransaction);
            gJob[playerid] = oldJob;
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KARIER] {FFFFFF}Penyimpanan pekerjaan gagal. Data sebelumnya telah dipulihkan."), 1;
        }
        jobTransaction = db_query(gDatabase, "COMMIT");
        if (jobTransaction == DBResult:0)
        {
            jobTransaction = db_query(gDatabase, "ROLLBACK");
            if (jobTransaction != DBResult:0) db_free_result(jobTransaction);
            gJob[playerid] = oldJob;
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KARIER] {FFFFFF}Konfirmasi perubahan gagal. Pekerjaan sebelumnya tetap digunakan."), 1;
        }
        db_free_result(jobTransaction);
        if (gJob[playerid] == 1) RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KARIER DIPILIH] {FFFFFF}Kurir. Selesaikan checkpoint untuk menerima upah.");
        else if (gJob[playerid] == 2) RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KARIER DIPILIH] {FFFFFF}Supir Bus. Kendaraan dinas tersedia saat shift dimulai.");
        else RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KARIER DIPILIH] {FFFFFF}Pekerja Umum. Selesaikan checkpoint untuk menerima upah.");
        StartJobRoute(playerid);
        return 1;
    }
    if (dialogid == DIALOG_REGISTER)
    {
        if (!IsValidPassword(inputtext))
        {
            ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PENDAFTARAN AKUN",
                "Password belum memenuhi syarat.\nGunakan 8-64 karakter, minimal satu huruf dan satu angka, tanpa spasi.",
                "COBA LAGI", "KELUAR");
            return 1;
        }
        format(gPendingPassword[playerid], sizeof gPendingPassword[], "%s", inputtext);
        ShowPlayerDialog(playerid, DIALOG_REGISTER_CONFIRM, DIALOG_STYLE_PASSWORD,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}VERIFIKASI PASSWORD",
            "Satu langkah lagi!\nMasukkan ulang password yang sama untuk memastikan tidak salah ketik.",
            "BUAT AKUN", "KEMBALI");
        return 1;
    }
    if (dialogid == DIALOG_REGISTER_CONFIRM)
    {
        if (gDatabase == DB:0)
        {
            gPendingPassword[playerid][0] = '\0';
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[REGISTRASI AKUN] {FFFFFF}Database sedang tidak tersedia. Pendaftaran belum diproses; silakan coba kembali.");
            return 1;
        }
        if (strcmp(gPendingPassword[playerid], inputtext, false))
        {
            gPendingPassword[playerid][0] = '\0';
            ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PENDAFTARAN AKUN",
                "Konfirmasi password tidak cocok. Silakan buat password kembali.",
                "ULANGI", "KELUAR");
            return 1;
        }
        new name[MAX_PLAYER_NAME + 1], hash[65], stored[65], query[256];
        SafeName(playerid, name, sizeof name);
        SHA256_PassHash(gPendingPassword[playerid], name, hash, sizeof hash);
        format(query, sizeof query, "INSERT OR IGNORE INTO accounts (name,password,cash,bank,level,job) VALUES ('%s','%s',500,5000,1,0)", name, hash);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            gPendingPassword[playerid][0] = '\0';
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[REGISTRASI AKUN] {FFFFFF}Akun belum dapat dibuat karena database bermasalah. Silakan coba kembali nanti.");
            Kick(playerid);
            return 1;
        }
        db_free_result(r);
        format(query, sizeof query, "SELECT password FROM accounts WHERE name='%s' LIMIT 1", name);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            gPendingPassword[playerid][0] = '\0';
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[REGISTRASI AKUN] {FFFFFF}Verifikasi akun baru gagal. Proses dihentikan untuk melindungi data.");
            Kick(playerid);
            return 1;
        }
        stored[0] = '\0';
        if (db_num_rows(r)) db_get_field_assoc(r, "password", stored, sizeof stored);
        db_free_result(r);
        if (strcmp(hash, stored, false))
        {
            gPendingPassword[playerid][0] = '\0';
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[REGISTRASI AKUN] {FFFFFF}Akun gagal dibuat atau nickname sudah terdaftar. Periksa nickname dan hubungi admin jika perlu.");
            Kick(playerid);
            return 1;
        }
        format(query, sizeof query, "INSERT OR IGNORE INTO rp_profiles (name,faction,jail) VALUES ('%s',0,0)", name);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            gPendingPassword[playerid][0] = '\0';
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PROFIL AKUN] {FFFFFF}Database belum dapat menyiapkan profil. Hubungi administrator.");
            Kick(playerid);
            return 1;
        }
        db_free_result(r);
        gPendingPassword[playerid][0] = '\0';
        gLoggedIn[playerid] = true;
        if (!LoadAccount(playerid) || !LoadAdminLevel(playerid) || !LoadInventory(playerid) ||
            !LoadVehicleTrunk(playerid) || !LoadDrivingLicense(playerid) || !SaveAssets(playerid))
        {
            gLoggedIn[playerid] = false;
            RP_SendClientMessage(playerid, COLOR_RED, "Data akun gagal dimuat sepenuhnya. Login dibatalkan demi keamanan data.");
            Kick(playerid);
            return 1;
        }
        LoadEmergencyCall(playerid); // Tidak wajib: akun baru biasanya belum memiliki laporan aktif.
        HideLoginBrand(playerid);
        RP_SendClientMessage(playerid, COLOR_GREEN, "Akun REPUBLIK ROLEPLAY berhasil dibuat dan tersimpan!");
        RP_SendClientMessage(playerid, COLOR_YELLOW, "Sekarang buat identitas karakter roleplay kamu.");
        ShowCharacterSetup(playerid);
        return 1;
    }
    if (dialogid == DIALOG_LOGIN)
    {
        printf("[RP-LOGIN-DEBUG] Login handler entered for playerid=%d", playerid);
        new name[MAX_PLAYER_NAME + 1], hash[65], stored[65], query[192];
        stored[0] = '\0';
        if (gDatabase == DB:0)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KEAMANAN AKUN] {FFFFFF}Database tidak tersedia. Login dihentikan sementara.");
            Kick(playerid);
            return 1;
        }
        SafeName(playerid, name, sizeof name);
        new persistentAttempts;
        new lockState = GetLoginSecurityState(name, persistentAttempts);
        if (lockState < 0)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KEAMANAN AKUN] {FFFFFF}Status perlindungan login tidak dapat diperiksa. Login dihentikan sementara.");
            Kick(playerid);
            return 1;
        }
        if (lockState == 1)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLINDUNGAN AKUN] {FFFFFF}Akun dikunci sementara selama 15 menit setelah lima percobaan password gagal. Silakan coba kembali nanti.");
            Kick(playerid);
            return 1;
        }
        SHA256_PassHash(inputtext, name, hash, sizeof hash);
        format(query, sizeof query, "SELECT password FROM accounts WHERE name='%s' LIMIT 1", name);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KEAMANAN AKUN] {FFFFFF}Verifikasi password gagal karena gangguan database. Silakan coba lagi nanti.");
            Kick(playerid);
            return 1;
        }
        if (db_num_rows(r)) db_get_field_assoc(r, "password", stored, sizeof stored);
        db_free_result(r);
        if (stored[0] != '\0' && !strcmp(hash, stored, false))
        {
            printf("[RP-LOGIN-DEBUG] Password valid for playerid=%d; loading account", playerid);
            if (!ClearLoginFailures(name))
            {
                RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KEAMANAN AKUN] {FFFFFF}Riwayat kegagalan login belum dapat direset. Silakan coba kembali nanti.");
                Kick(playerid);
                return 1;
            }
            gLoginAttempts[playerid] = 0;
            format(query, sizeof query, "INSERT OR IGNORE INTO rp_profiles (name,faction,jail) VALUES ('%s',0,0)", name);
            r = db_query(gDatabase, query);
            if (r == DBResult:0)
            {
                RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyiapkan profil akun. Login dibatalkan.");
                Kick(playerid);
                return 1;
            }
            db_free_result(r);
            gLoggedIn[playerid] = true;
            if (!LoadAccount(playerid) || !LoadAdminLevel(playerid) || !LoadInventory(playerid) ||
                !LoadVehicleTrunk(playerid) || !LoadDrivingLicense(playerid))
            {
                gLoggedIn[playerid] = false;
                RP_SendClientMessage(playerid, COLOR_RED, "Data akun gagal dimuat sepenuhnya. Login dibatalkan demi keamanan data.");
                Kick(playerid);
                return 1;
            }
            printf("[RP-LOGIN-DEBUG] Account data loaded for playerid=%d; opening character setup", playerid);
            // Laporan darurat bersifat opsional: akun tanpa laporan aktif tetap boleh login.
            LoadEmergencyCall(playerid);
            AuditLog(playerid, -1, "ACCOUNT_LOGIN_SUCCESS", "Pemain berhasil login.");
            HideLoginBrand(playerid);
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[LOGIN BERHASIL] {FFFFFF}Selamat datang kembali di Republik Roleplay!");
            ShowCharacterSetup(playerid);
        }
        else
        {
            printf("[RP-LOGIN-DEBUG] Password verification failed for playerid=%d", playerid);
            if (!RecordLoginFailure(name, gLoginAttempts[playerid]))
            {
                RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KEAMANAN AKUN] {FFFFFF}Kegagalan login tidak dapat dicatat. Koneksi dihentikan demi keamanan.");
                Kick(playerid);
                return 1;
            }
            new attemptDetail[96], loginMessage[192];
            format(attemptDetail, sizeof attemptDetail, "Password salah. Percobaan ke-%d dari 5. Hitungan tersimpan di database.", gLoginAttempts[playerid]);
            AuditLog(playerid, -1, "ACCOUNT_LOGIN_FAILED", attemptDetail);
            if (gLoginAttempts[playerid] >= 5)
            {
                AuditLog(playerid, -1, "ACCOUNT_LOGIN_LOCKOUT", "Akun/koneksi ditutup setelah 5 password salah.");
                RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLINDUNGAN AKUN] {FFFFFF}Batas percobaan password tercapai. Koneksi akan diputus demi keamanan akun.");
                Kick(playerid);
                return 1;
            }
            format(loginMessage, sizeof loginMessage,
                "PASSWORD TIDAK COCOK\n\nPercobaan %d dari 5. Sisa %d kesempatan.\nPeriksa kembali password akunmu lalu coba lagi.",
                gLoginAttempts[playerid], 5 - gLoginAttempts[playerid]);
            ShowLoginBrand(playerid);
            ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
                "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}AUTENTIKASI AKUN", loginMessage, "MASUK", "KELUAR");
        }
        return 1;
    }
    return 0;
}

stock SendNearbyRPMessage(playerid, color, const message[], Float:range)
{
    if (!IsPlayerConnected(playerid)) return 0;
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    new interior = GetPlayerInterior(playerid);
    new world = GetPlayerVirtualWorld(playerid);
    for (new target; target < MAX_PLAYERS; target++)
    {
        if (!IsPlayerConnected(target) || !gLoggedIn[target] || !gCharacterReady[target]) continue;
        if (GetPlayerInterior(target) != interior || GetPlayerVirtualWorld(target) != world) continue;
        if (IsPlayerInRangeOfPoint(target, range, x, y, z))
            SendClientMessage(target, color, message);
    }
    return 1;
}

public OnPlayerText(playerid, text[])
{
    if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
    {
        RP_SendClientMessage(playerid, COLOR_RED, "Login dan selesaikan karakter terlebih dahulu.");
        return 0;
    }
    if (!strlen(text)) return 0;
    new chatLine[160];
    // Chat IC menampilkan nama karakter roleplay, bukan nickname akun SA-MP.
    format(chatLine, sizeof chatLine, "%s berkata: %s", gCharacterName[playerid], text);
    SendNearbyRPMessage(playerid, COLOR_WHITE, chatLine, 20.0);
    return 0;
}

public OnPlayerUpdate(playerid)
{
    if (!gLoggedIn[playerid] || !gCharacterReady[playerid]) return 1;
    new Float:health;
    GetPlayerHealth(playerid, health);
    new healthPercent = floatround(health);
    if (healthPercent < 0) healthPercent = 0;
    if (healthPercent > 100) healthPercent = 100;
    if (healthPercent != gLastHealthPercent[playerid])
        UpdatePlayerHUD(playerid);
    return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
    if (!gLoggedIn[playerid] || !gCharacterReady[playerid]) return 1;

    if (gLicenseTestStage[playerid] > 0)
    {
        if (gLicenseVehicle[playerid] == INVALID_VEHICLE_ID || !IsValidVehicle(gLicenseVehicle[playerid]) ||
            !IsPlayerInVehicle(playerid, gLicenseVehicle[playerid]) || GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
            return CancelDrivingTest(playerid, "Ujian SIM gagal: kamu harus mengemudikan mobil ujian."), 1;

        new completedStage = gLicenseTestStage[playerid];
        gLicenseTestStage[playerid]++;
        if (gLicenseTestStage[playerid] <= 4)
        {
            SetDrivingTestCheckpoint(playerid);
            new testMessage[96];
            format(testMessage, sizeof testMessage, "Checkpoint ujian SIM %d/4 berhasil. Lanjut ke titik berikutnya.", completedStage);
            RP_SendClientMessage(playerid, COLOR_YELLOW, testMessage);
        }
        else
        {
            new oldLicense = gDrivingLicense[playerid];
            new DBResult:licenseIssueResult = db_query(gDatabase, "BEGIN IMMEDIATE TRANSACTION");
            if (licenseIssueResult == DBResult:0)
            {
                gLicenseTestStage[playerid] = 4;
                SetDrivingTestCheckpoint(playerid);
                return RP_SendClientMessage(playerid, COLOR_RED, "Database sedang sibuk. Penerbitan SIM belum dilakukan; coba checkpoint lagi."), 1;
            }
            db_free_result(licenseIssueResult);
            gDrivingLicense[playerid] = 1;
            if (!SaveDrivingLicense(playerid) || !SaveAccount(playerid))
            {
                licenseIssueResult = db_query(gDatabase, "ROLLBACK");
                if (licenseIssueResult != DBResult:0) db_free_result(licenseIssueResult);
                gDrivingLicense[playerid] = oldLicense;
                gLicenseTestStage[playerid] = 4;
                SetDrivingTestCheckpoint(playerid);
                return RP_SendClientMessage(playerid, COLOR_RED, "SIM gagal disimpan. Transaksi dibatalkan; ulangi checkpoint terakhir untuk mencoba penerbitan."), 1;
            }
            licenseIssueResult = db_query(gDatabase, "COMMIT");
            if (licenseIssueResult == DBResult:0)
            {
                licenseIssueResult = db_query(gDatabase, "ROLLBACK");
                if (licenseIssueResult != DBResult:0) db_free_result(licenseIssueResult);
                gDrivingLicense[playerid] = oldLicense;
                gLicenseTestStage[playerid] = 4;
                SetDrivingTestCheckpoint(playerid);
                return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi penerbitan SIM gagal. Status belum berubah; ulangi checkpoint terakhir."), 1;
            }
            db_free_result(licenseIssueResult);

            DisablePlayerCheckpoint(playerid);
            gLicenseTestStage[playerid] = 0;
            if (gLicenseVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gLicenseVehicle[playerid]))
                DestroyVehicle(gLicenseVehicle[playerid]);
            gLicenseVehicle[playerid] = INVALID_VEHICLE_ID;
            RP_SendClientMessage(playerid, COLOR_GREEN, "SELAMAT! Ujian selesai. SIM mobil kelas C berhasil diterbitkan dan tersimpan permanen.");
            AuditLog(playerid, playerid, "DRIVING_LICENSE_ISSUED", "Pemain lulus ujian dan menerima SIM mobil kelas C.");
        }
        return 1;
    }

    if (gJobStage[playerid] < 1) return 1;
    if (gJob[playerid] == 2 && (!gJobVehicle[playerid] || !IsPlayerInVehicle(playerid, gJobVehicle[playerid])))
    {
        SetJobCheckpoint(playerid);
        RP_SendClientMessage(playerid, COLOR_RED, "Kamu harus berada di dalam bus dinas untuk melewati halte.");
        return 1;
    }

    new reward, bonus, totalReward, msg[144], stop = gJobStage[playerid];
    if (stop < 1 || stop > 4)
        return CancelJobRoute(playerid), 1;

    if (gJob[playerid] == 1) reward = 150;
    else if (gJob[playerid] == 2) reward = 200;
    else if (gJob[playerid] == 3) reward = 125;
    else return CancelJobRoute(playerid), 1;

    if (stop == 4)
    {
        if (gJob[playerid] == 1) bonus = 150;
        else if (gJob[playerid] == 2) bonus = 200;
        else bonus = 100;
    }
    totalReward = reward + bonus;
    if (gCash[playerid] > 100000000 - totalReward)
    {
        SetJobCheckpoint(playerid);
        return RP_SendClientMessage(playerid, COLOR_RED, "Upah ditahan: saldo tunai akan melewati batas maksimum. Kosongkan saldo lalu coba lagi."), 1;
    }

    // Upah dan seluruh data akun disimpan dalam satu transaksi SQLite.
    // Checkpoint hanya berpindah setelah COMMIT berhasil.
    new oldCash = gCash[playerid];
    new DBResult:jobPayResult = db_query(gDatabase, "BEGIN IMMEDIATE");
    if (jobPayResult == DBResult:0)
    {
        SetJobCheckpoint(playerid);
        return RP_SendClientMessage(playerid, COLOR_RED, "Database belum dapat memproses upah. Checkpoint tetap aktif; coba lagi."), 1;
    }
    db_free_result(jobPayResult);

    gCash[playerid] += totalReward;
    if (!SaveAccount(playerid))
    {
        gCash[playerid] = oldCash;
        jobPayResult = db_query(gDatabase, "ROLLBACK");
        if (jobPayResult != DBResult:0) db_free_result(jobPayResult);
        SyncMoney(playerid);
        SaveAccount(playerid);
        SetJobCheckpoint(playerid);
        return RP_SendClientMessage(playerid, COLOR_RED, "Upah gagal disimpan. Saldo dipulihkan dan checkpoint tetap aktif; coba lagi."), 1;
    }

    jobPayResult = db_query(gDatabase, "COMMIT");
    if (jobPayResult == DBResult:0)
    {
        jobPayResult = db_query(gDatabase, "ROLLBACK");
        if (jobPayResult != DBResult:0) db_free_result(jobPayResult);
        gCash[playerid] = oldCash;
        SyncMoney(playerid);
        SaveAccount(playerid);
        SetJobCheckpoint(playerid);
        return RP_SendClientMessage(playerid, COLOR_RED, "Konfirmasi upah gagal. Saldo dipulihkan dan checkpoint tetap aktif."), 1;
    }
    db_free_result(jobPayResult);
    SyncMoney(playerid);

    if (bonus > 0)
        format(msg, sizeof msg, "Checkpoint %d/4 selesai. Upah +$%d dan bonus akhir shift +$%d.", stop, reward, bonus);
    else
        format(msg, sizeof msg, "Checkpoint %d/4 selesai. Upah +$%d.", stop, reward);
    RP_SendClientMessage(playerid, COLOR_GREEN, msg);
    AuditLog(playerid, playerid, "JOB_ROUTE_CHECKPOINT", msg);

    if (stop < 4)
    {
        gJobStage[playerid]++;
        SetJobCheckpoint(playerid);
        if (gCityGPSMode[playerid] == 2)
        {
            new Float:nextGPSX, Float:nextGPSY, Float:nextGPSZ;
            if (GetJobCheckpointPosition(playerid, nextGPSX, nextGPSY, nextGPSZ))
                SetPlayerMapIcon(playerid, 51, nextGPSX, nextGPSY, nextGPSZ, 0, 0x49D8BAFF);
        }
        format(msg, sizeof msg, "Tujuan berikutnya: checkpoint %d/4.", gJobStage[playerid]);
        RP_SendClientMessage(playerid, COLOR_YELLOW, msg);
    }
    else
    {
        DisablePlayerCheckpoint(playerid);
        gJobStage[playerid] = 0;
        if (gCityGPSMode[playerid] == 2)
        {
            RemovePlayerMapIcon(playerid, 51);
            gCityGPSMode[playerid] = 0;
        }
        if (gJobVehicle[playerid])
        {
            if (IsPlayerInVehicle(playerid, gJobVehicle[playerid])) RemovePlayerFromVehicle(playerid);
            if (IsValidVehicle(gJobVehicle[playerid])) DestroyVehicle(gJobVehicle[playerid]);
            gJobVehicle[playerid] = 0;
        }
        format(msg, sizeof msg, "Rute kerja selesai! Bonus penyelesaian +$%d. Total upah $%d sudah masuk.", bonus, totalReward);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, playerid, "JOB_ROUTE_COMPLETE", msg);
    }
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    new id, amount, model, targetName[MAX_PLAYER_NAME + 1], name[MAX_PLAYER_NAME + 1], query[256], msg[160];

    // Pemain dapat meminta dialog login ulang jika dialog awal gagal tampil di klien Android/PC.
    if (!strcmp(cmdtext, "/loginulang", true))
    {
        if (gLoggedIn[playerid])
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "Kamu sudah login."), 1;
        if (gAccountDialogTimer[playerid])
        {
            KillTimer(gAccountDialogTimer[playerid]);
            gAccountDialogTimer[playerid] = 0;
        }
        gAccountDialogShown[playerid] = false;
        gAccountDialogRetries[playerid] = 0;
        if (!ShowAccountDialog(playerid))
        {
            ScheduleAccountDialog(playerid, 2000);
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "Dialog login sedang disiapkan. Tunggu sebentar lalu coba /loginulang lagi."), 1;
        }
        return 1;
    }

    // Perintah RCON ini boleh dijalankan sebelum karakter login.
    if (!strcmp(cmdtext, "/makeadmin", true) || strfind(cmdtext, "/makeadmin ", true) == 0)
    {
        if (!IsPlayerAdmin(playerid)) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI RCON] {FFFFFF}Pengaturan level admin melalui perintah ini hanya tersedia untuk administrator RCON."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || amount < 0 || amount > 5)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MANAJEMEN ADMIN] {FFFFFF}Format: /makeadmin ID LEVEL (0-5)."), 1;
        SafeName(id, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLINDUNGAN OWNER] {FFFFFF}Akun Owner utama dilindungi dan tidak dapat diubah melalui /setadmin."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}Database belum siap. Tidak ada perubahan level admin."), 1;
        if (amount == 0) format(query, sizeof query, "DELETE FROM admin_levels WHERE name='%s'", targetName);
        else format(query, sizeof query, "INSERT OR REPLACE INTO admin_levels (name,level,granted_by) VALUES ('%s',%d,'RCON')", targetName, amount);
        new DBResult:adminResult = db_query(gDatabase, query);
        if (adminResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}Perubahan level admin gagal disimpan. Data tetap seperti semula."), 1;
        db_free_result(adminResult);
        gAdminLevel[id] = amount;
        format(msg, sizeof msg, "Level admin diatur menjadi %d melalui RCON.", amount);
        AuditLog(playerid, id, "RCON_MAKEADMIN", msg);
        format(msg, sizeof msg, "Level admin %s sekarang: %d.", targetName, amount);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        RP_SendClientMessage(id, COLOR_GREEN, "{49D8BA}[MANAJEMEN ADMIN] {FFFFFF}Level akses administrasi akunmu telah diperbarui.");
        return 1;
    }

    // /cc membersihkan chat standar dan panel notifikasi server milik pemain.
    if (!strcmp(cmdtext, "/cc", true))
    {
        for (new line = 0; line < 100; line++)
            SendClientMessage(playerid, COLOR_WHITE, " ");

        if (gToastTimer[playerid])
        {
            KillTimer(gToastTimer[playerid]);
            gToastTimer[playerid] = 0;
        }
        gToastBuffer[playerid][0] = '\0';
        PlayerTextDrawHide(playerid, gToastHUD[playerid]);
        SendClientMessage(playerid, COLOR_GREEN, "Chat dan riwayat notifikasi layar berhasil dibersihkan.");
        return 1;
    }

    if (!gLoggedIn[playerid]) { RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES AKUN] {FFFFFF}Silakan login terlebih dahulu untuk menggunakan layanan ini."); return 1; }
    if (!gCharacterReady[playerid])
        return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[IDENTITAS WARGA] {FFFFFF}Selesaikan pembuatan karakter terlebih dahulu untuk mengakses layanan ini."), 1;

    if (!strcmp(cmdtext, "/panel", true) || !strcmp(cmdtext, "/quick", true))
        return ShowQuickPanel(playerid);

    if (!strcmp(cmdtext, "/menu", true) || !strcmp(cmdtext, "/mainmenu", true))
        return ShowMainMenu(playerid);

    if (strfind(cmdtext, "/me ", true) == 0)
    {
        if (strlen(cmdtext) <= 4) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[ROLEPLAY] {FFFFFF}Format: /me AKSI - jelaskan tindakan karakter kamu."), 1;
        format(msg, sizeof msg, "* %s %s", gCharacterName[playerid], cmdtext[4]);
        SendNearbyRPMessage(playerid, 0x66CCFFFF, msg, 20.0);
        return 1;
    }
    if (strfind(cmdtext, "/do ", true) == 0)
    {
        if (strlen(cmdtext) <= 4) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[ROLEPLAY] {FFFFFF}Format: /do KETERANGAN - jelaskan situasi atau keadaan sekitar."), 1;
        format(msg, sizeof msg, "* %s (( %s ))", cmdtext[4], gCharacterName[playerid]);
        SendNearbyRPMessage(playerid, COLOR_YELLOW, msg, 20.0);
        return 1;
    }
    if (strfind(cmdtext, "/b ", true) == 0)
    {
        if (strlen(cmdtext) <= 3) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[CHAT OOC] {FFFFFF}Format: /b PESAN OOC - komunikasi di luar karakter."), 1;
        GetPlayerName(playerid, targetName, sizeof targetName);
        format(msg, sizeof msg, "(( %s: %s ))", targetName, cmdtext[3]);
        SendNearbyRPMessage(playerid, 0xB8B8B8FF, msg, 20.0);
        return 1;
    }
    if (!strcmp(cmdtext, "/ownerpanel", true) || strfind(cmdtext, "/ownerpanel ", true) == 0)
    {
        if (!IsOwner(playerid))
        {
            AuditLog(playerid, -1, "OWNER_ACCESS_DENIED", "Percobaan membuka OWNER PANEL tanpa hak akses.");
            RP_SendClientMessage(playerid, COLOR_RED, "Akses ditolak. Panel ini khusus OWNER.");
            return 1;
        }
        AuditLog(playerid, -1, "OPEN_OWNER_PANEL", "OWNER membuka panel kontrol.");
        ShowOwnerPanel(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/tutorial", true))
    {
        ShowNewPlayerTutorial(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/spawn", true))
    {
        ShowSpawnSelection(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/sim", true))
    {
        if (gDrivingLicense[playerid])
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[DOKUMEN WARGA] {FFFFFF}SIM aktif | Kelas C (mobil) | Terdaftar permanen.");
        else
            RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[DOKUMEN WARGA] {FFFFFF}Belum memiliki SIM. Gunakan /simtest untuk mengikuti ujian mobil (biaya $750).");
        return 1;
    }
    if (!strcmp(cmdtext, "/simtest", true))
    {
        StartDrivingTest(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/stats", true))
    {
        new statsText[1024], jobName[24], factionName[24], genderName[16];
        new licenseName[16], houseName[16], businessName[16], vehicleName[16];
        switch (gJob[playerid])
        {
            case 1: format(jobName, sizeof jobName, "Kurir");
            case 2: format(jobName, sizeof jobName, "Supir Bus");
            case 3: format(jobName, sizeof jobName, "Pekerja Umum");
            default: format(jobName, sizeof jobName, "Belum ada");
        }
        switch (gFaction[playerid])
        {
            case 1: format(factionName, sizeof factionName, "Kepolisian");
            case 2: format(factionName, sizeof factionName, "EMS");
            case 3: format(factionName, sizeof factionName, "Mekanik");
            default: format(factionName, sizeof factionName, "Warga Sipil");
        }
        if (gCharacterGender[playerid] == 1) format(genderName, sizeof genderName, "Pria");
        else format(genderName, sizeof genderName, "Wanita");
        if (gDrivingLicense[playerid]) format(licenseName, sizeof licenseName, "AKTIF");
        else format(licenseName, sizeof licenseName, "BELUM ADA");
        if (gHouse[playerid] > 0) format(houseName, sizeof houseName, "Dimiliki");
        else format(houseName, sizeof houseName, "Tidak ada");
        if (gBusiness[playerid] > 0) format(businessName, sizeof businessName, "Dimiliki");
        else format(businessName, sizeof businessName, "Tidak ada");
        if (gOwnedVehicleModel[playerid] > 0) format(vehicleName, sizeof vehicleName, "Dimiliki");
        else format(vehicleName, sizeof vehicleName, "Tidak ada");

        format(statsText, sizeof statsText,
            "{49D8BA}PROFIL WARGA  {E8C477}|  {FFFFFF}RINGKASAN AKUN\n{B8C9DC}IDENTITAS\n{FFFFFF}Nama: %s\nUsia: %d tahun  |  Gender: %s\n\n{E8C477}KARIER & ORGANISASI\n{FFFFFF}Level: %d  |  Pekerjaan: %s\nOrganisasi: %s  |  Admin: %d/5\nSIM mobil: %s\n\n{E8C477}KEUANGAN\n{72E0B0}Uang tunai: {FFFFFF}$%d\n{70C8F0}Saldo bank: {FFFFFF}$%d\n\n{E8C477}KONDISI KARAKTER\n{F5A623}Lapar: {FFFFFF}%d/100  |  {35BDEB}Haus: {FFFFFF}%d/100\n{B8E35A}Energi: {FFFFFF}%d/100\n\n{E8C477}ASET PRIBADI\n{FFFFFF}Rumah: %s  |  Usaha: %s\nKendaraan: %s",
            gCharacterName[playerid], gCharacterAge[playerid], genderName,
            gLevel[playerid], jobName, factionName, gAdminLevel[playerid], licenseName,
            gCash[playerid], gBank[playerid], gHunger[playerid], gThirst[playerid], gStamina[playerid],
            houseName, businessName, vehicleName);
        ShowRPInfoPanel(playerid, "RINGKASAN KARAKTER", statsText);
        return 1;
    }

    if (!strcmp(cmdtext, "/hud", true) || strfind(cmdtext, "/hud ", true) == 0)
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENGATURAN HUD] {FFFFFF}Login dan selesaikan karakter terlebih dahulu."), 1;

        if (strfind(cmdtext, "/hud ", true) == 0)
        {
            if (!strcmp(cmdtext[5], "android", true))
            {
                new hudName[MAX_PLAYER_NAME + 1], hudQuery[192];
                SafeName(playerid, hudName, sizeof hudName);
                format(hudQuery, sizeof hudQuery, "INSERT OR REPLACE INTO rp_hud_settings (name,layout) VALUES ('%s',1)", hudName);
                new DBResult:hudSave = db_query(gDatabase, hudQuery);
                if (hudSave == DBResult:0)
                    return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[HUD] {FFFFFF}Gagal menyimpan layout Android. Pengaturan lama dipertahankan."), 1;
                db_free_result(hudSave);
                gHUDLayout[playerid] = 1;
                ApplyPlayerHUDLayout(playerid);
                if (gHUDVisible[playerid]) UpdatePlayerHUD(playerid);
                return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[HUD] {FFFFFF}Layout Android aktif dan tersimpan untuk akun ini."), 1;
            }
            else if (!strcmp(cmdtext[5], "pc", true))
            {
                new hudName[MAX_PLAYER_NAME + 1], hudQuery[192];
                SafeName(playerid, hudName, sizeof hudName);
                format(hudQuery, sizeof hudQuery, "INSERT OR REPLACE INTO rp_hud_settings (name,layout) VALUES ('%s',0)", hudName);
                new DBResult:hudSave = db_query(gDatabase, hudQuery);
                if (hudSave == DBResult:0)
                    return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[HUD] {FFFFFF}Gagal menyimpan layout PC. Pengaturan lama dipertahankan."), 1;
                db_free_result(hudSave);
                gHUDLayout[playerid] = 0;
                ApplyPlayerHUDLayout(playerid);
                if (gHUDVisible[playerid]) UpdatePlayerHUD(playerid);
                return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[HUD] {FFFFFF}Layout PC widescreen aktif dan tersimpan untuk akun ini."), 1;
            }
            else if (!strcmp(cmdtext[5], "on", true)) gHUDVisible[playerid] = true;
            else if (!strcmp(cmdtext[5], "off", true)) gHUDVisible[playerid] = false;
            else if (!strcmp(cmdtext[5], "status", true))
            {
                new hudStatus[192];
                format(hudStatus, sizeof hudStatus,
                    "{49D8BA}[PENGATURAN HUD] {FFFFFF}HUD: %s  |  Layout: %s",
                    gHUDVisible[playerid] ? ("AKTIF") : ("NONAKTIF"),
                    gHUDLayout[playerid] ? ("ANDROID") : ("PC WIDESCREEN"));
                return RP_SendClientMessage(playerid,
                    gHUDVisible[playerid] ? COLOR_GREEN : COLOR_YELLOW, hudStatus), 1;
            }
            else
                return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[PENGATURAN HUD] {FFFFFF}Gunakan /hud, /hud android, /hud pc, /hud on, /hud off, atau /hud status."), 1;
        }
        else gHUDVisible[playerid] = !gHUDVisible[playerid];

        if (gHUDVisible[playerid])
        {
            UpdatePlayerHUD(playerid);
            return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PENGATURAN HUD] {FFFFFF}HUD kustom REPUBLIK aktif. HUD bawaan GTA tetap mengikuti pengaturan game."), 1;
        }
        HideCorePlayerHUD(playerid);
        return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PENGATURAN HUD] {FFFFFF}HUD kustom REPUBLIK disembunyikan. HUD bawaan GTA tidak terpengaruh. Gunakan /hud on untuk menampilkannya kembali."), 1;
    }
    if (!strcmp(cmdtext, "/notifikasi", true) || !strcmp(cmdtext, "/notif", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT NOTIFIKASI] {FFFFFF}Login dan selesaikan karakter terlebih dahulu."), 1;
        return ShowNotificationHistory(playerid);
    }
    if (!strcmp(cmdtext, "/help", true))
    {
        ShowPlayerDialog(playerid, DIALOG_HELP, DIALOG_STYLE_MSGBOX,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PUSAT BANTUAN",
            "{49D8BA}AKUN & KARAKTER\n{FFFFFF}/menu /tutorial /spawn /stats /id ID /lihat ID /sim /simtest\n\n{49D8BA}KARIER & KEUANGAN\n{FFFFFF}/kerja /kerjastatus /berhentikerja /ambilgaji /batalkerja /bank /deposit JUMLAH /withdraw JUMLAH\n\n{49D8BA}ROLEPLAY & KEBUTUHAN\n{FFFFFF}Chat lokal: ketik biasa | /me AKSI | /do KETERANGAN | /b PESAN OOC\n/makan /minum /pay ID JUMLAH\n\n{49D8BA}INVENTARIS & KENDARAAN\n{FFFFFF}/inv /buyitem /useitem /giveitem /trunk /putitem /takeitem\n/dealer /buycar /garage /mycar /parkcar /sellcar /engine /vlock /fuel /refuel\n\n{49D8BA}ORGANISASI & PROPERTI\n{FFFFFF}/faction /factionmembers /factionstatus /applypolice /applyems /applymechanic\n/houseinfo /buyhouse /sellhouse /businessinfo /buybiz /sellbiz\n\n{49D8BA}LAYANAN DARURAT & DISPATCH\n{FFFFFF}/911 DESKRIPSI /112 DESKRIPSI /calls /callinfo /respond /closecall /callstatus /callhistory\n/callgps /stopcallgps /dispatchhistory /dispatchstats\n\n{49D8BA}PETUGAS & ADMINISTRASI\n{FFFFFF}/arrest /release /heal /repair /servicehistory /admin /admins /a PESAN\n/goto /gethere /freeze /unfreeze /setlevel /setbank /setcash /setfaction\n\n{E8C477}Gunakan /menu untuk fitur warga, /hud android atau /hud pc untuk memilih tata letak, /hud on/off/status untuk mengatur dan memeriksa HUD, /notifikasi untuk riwayat 5 pemberitahuan. GPS kota: /gps bandara, /gps rumah, /gps bisnis1/2, /gps kerja, /gps off.",
            "TUTUP", "");
        return 1;
    }
    if (!strcmp(cmdtext, "/gps", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[GPS KOTA] {FFFFFF}Login dan selesaikan karakter terlebih dahulu."), 1;
        ShowPlayerDialog(playerid, DIALOG_HELP, DIALOG_STYLE_MSGBOX,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}GPS & NAVIGASI",
            "{49D8BA}PENANDA LOKASI KOTA\n{FFFFFF}/gps bandara - Bandara Los Santos\n/gps ganton - Ganton\n/gps losantos / sanfierro / lasventuras - Pusat kota\n/gps redcounty / flintcounty / whetstone / bonecounty / tierrarobada - Wilayah\n/gps downtownls / idlewood / eastbeach / vinewood / glenpark / lascolinas / elcorona / littlemexico / commerce / market / mulholland - Distrik Los Santos\n/gps doherty / chinatown / financial / garcia / esplanade - Distrik San Fierro\n/gps strip / blackfield / caligula / comealot - Distrik Las Venturas\n/gps angelpine / bayside / fortcarson / montgomery / dillimore / blueberry - Kota pedesaan\n/gps willowfield / oceandocks / jefferson / temple / rodeo / richman / santamariabeach - Area LS tambahan\n/gps santaflora / caltonheights / juniperhollow / juniperhill / kings / fostervalley / easterbasin / esplanadeeast / oceanflats - Area SF tambahan\n/gps redsandswest / rocaescalante / pricklepine / creek / spinybed / oldventurasstrip / pilgrim - Area LV tambahan\n/gps hospitalallsaints / hospitaljefferson / hospitalsf / hospitallv / hospitalmontgomery / hospitalfortcarson / hospitalangelpine / hospitalelquebrados - Rumah sakit\n/gps policels / policesf / policelv - Kantor polisi utama\n/gps firels / firesf / firelv / fireairport - Pos pemadam kebakaran\n/gps cityhallls / cityhallsf - Balai kota Los Santos dan San Fierro; Las Venturas tidak memiliki City Hall pada peta asli\n/gps courtlv / courtcomelot - Dua gedung pengadilan Las Venturas\n/gps planninglv - Pintu luar City Planning Department LV\n/gps banklv / bankfortcarson / banklasbarrancas / bankpalomino - Bank di Las Venturas dan kota pedesaan (titik bank pedesaan perlu verifikasi)\n/gps bandaralv - Bandara Las Venturas (titik area)\n/gps gerbanglv - Koridor akses gerbang bandara LV (bukan terminal)\n/gps terminallv - Bangunan terminal bandara Las Venturas\n/gps terminalbandarals - Bangunan utama bandara Los Santos\n/gps terminalbandarasf - Bangunan bandara San Fierro\n/gps kotakpossfd1-sf8 / kotakposlvd1-lv5 - Kotak pos model tambahan\n/gps kotakposlvd6-lvd11 - Kotak pos tambahan Prickle Pine Las Venturas\n/gps kotakposbayside1-bayside4 - Kotak pos Bayside\n/gps freightlv - Depot kargo LVA (titik area)\n/gps kotakposlv1 / kotakposlv2 - Kotak pos di area LVA Freight Depot (bukan kantor pos)\n/gps kotakpossf1-sf9 - Kotak pos publik San Fierro\n/gps kotakposlv3 - Kotak pos Blackfield Las Venturas\n/gps kotakposlv4 - Kotak pos Blackfield Chapel Las Venturas\n/gps kotakposls1 / kotakposls2 / kotakposls3 - Kotak pos Pershing Square (bukan kantor pos)\n/gps kotakposls4-ls11 - Kotak pos tambahan area Rodeo Los Santos\n/gps posmerahls1-ls17 / posmerahsf1-sf5 - Kotak pos merah tambahan\n/gps halte1-halte40 - Halte bus publik San Andreas\n/gps marketstation / unitystation - Stasiun kereta Los Santos\n/gps yellowbell / lindenstation / sobell - Stasiun kereta Las Venturas\n/gps rumah - Rumah milikmu\n/gps rumah1/2/3 - Lokasi rumah kota\n/gps bisnis1/2 - Lokasi bisnis yang sudah diatur admin\n/gps kerja - Tujuan shift kerja aktif\n/gps off - Hapus penanda GPS kota\n\n{49D8BA}LAYANAN KHUSUS\n{FFFFFF}/callgps - Arahkan GPS ke laporan darurat yang kamu tangani\n/stopcallgps - Hentikan GPS laporan darurat\n/simtest - Mulai ujian SIM dengan checkpoint rute resmi\n\n{E8C477}GPS KOTA\n{B8C9DC}Penanda distrik adalah titik acuan area, bukan alamat pintu masuk layanan. Koordinat elevasi dan akses jalan tetap perlu verifikasi dalam game.\n/gps off hanya menghapus penanda kota (ikon 51); checkpoint kerja dan penanda dispatch darurat (ikon 50) tidak dihentikan.",
            "MENGERTI", "");
        return 1;
    }
    if (strfind(cmdtext, "/gps ", true) == 0)
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[GPS KOTA] {FFFFFF}Login dan selesaikan karakter terlebih dahulu."), 1;
        if (!strcmp(cmdtext[5], "off", true))
        {
            new Float:jobOffX, Float:jobOffY, Float:jobOffZ;
            // Jika GPS kota sedang menimpa ikon tujuan shift, kembalikan ikon ke checkpoint aktif.
            if (gJobStage[playerid] > 0 && gCityGPSMode[playerid] != 2 &&
                GetJobCheckpointPosition(playerid, jobOffX, jobOffY, jobOffZ))
            {
                SetPlayerMapIcon(playerid, 51, jobOffX, jobOffY, jobOffZ, 0, 0x49D8BAFF);
                gCityGPSMode[playerid] = 2;
                return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS KOTA] {FFFFFF}Penanda kota dihapus. GPS checkpoint shift aktif dipulihkan."), 1;
            }
            // Jika ikon sudah menunjuk ke checkpoint pekerjaan, jangan menghapusnya.
            if (gCityGPSMode[playerid] == 2 &&
                GetJobCheckpointPosition(playerid, jobOffX, jobOffY, jobOffZ))
                return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS KOTA] {FFFFFF}GPS checkpoint shift aktif tetap ditampilkan."), 1;
            if (gCityGPSMode[playerid] > 0) RemovePlayerMapIcon(playerid, 51);
            gCityGPSMode[playerid] = 0;
            return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS KOTA] {FFFFFF}Penanda lokasi kota dihapus."), 1;
        }
        if (!strcmp(cmdtext[5], "ganton", true))
        {
            // Titik Ganton diverifikasi dari peta koordinat San Andreas (CIT Tools).
            SetPlayerMapIcon(playerid, 51, 2495.0, -1687.5, 13.5, 0, 0xE8C477FF);
            gCityGPSMode[playerid] = 5;
            return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS KOTA] {FFFFFF}Penanda Ganton dipasang di peta."), 1;
        }
        if (!strcmp(cmdtext[5], "losantos", true))
            return SetCityGPSPoint(playerid, 1520.0, -1830.0, 20.0, "Los Santos (pusat wilayah)");
        if (!strcmp(cmdtext[5], "sanfierro", true))
            return SetCityGPSPoint(playerid, -2105.0, 270.0, 20.0, "San Fierro (pusat wilayah)");
        if (!strcmp(cmdtext[5], "lasventuras", true))
            return SetCityGPSPoint(playerid, 1933.0, 1795.0, 20.0, "Las Venturas (pusat wilayah)");
        if (!strcmp(cmdtext[5], "redcounty", true))
            return SetCityGPSPoint(playerid, 890.0, -85.0, 20.0, "Red County");
        if (!strcmp(cmdtext[5], "flintcounty", true))
            return SetCityGPSPoint(playerid, -585.0, -1830.0, 20.0, "Flint County");
        if (!strcmp(cmdtext[5], "whetstone", true))
            return SetCityGPSPoint(playerid, -2100.0, -2000.0, 20.0, "Whetstone");
        if (!strcmp(cmdtext[5], "bonecounty", true))
            return SetCityGPSPoint(playerid, 195.0, 1795.0, 20.0, "Bone County");
        if (!strcmp(cmdtext[5], "tierrarobada", true))
            return SetCityGPSPoint(playerid, -1735.0, 2325.0, 20.0, "Tierra Robada");
        if (!strcmp(cmdtext[5], "downtownls", true))
            return SetCityGPSPoint(playerid, 1594.3, -1360.8, 20.0, "Downtown Los Santos");
        if (!strcmp(cmdtext[5], "idlewood", true))
            return SetCityGPSPoint(playerid, 2017.5, -1651.2, 20.0, "Idlewood");
        if (!strcmp(cmdtext[5], "eastbeach", true))
            return SetCityGPSPoint(playerid, 2796.0, -1486.4, 20.0, "East Beach");
        if (!strcmp(cmdtext[5], "vinewood", true))
            return SetCityGPSPoint(playerid, 1250.0, -900.0, 20.0, "Vinewood");
        if (!strcmp(cmdtext[5], "doherty", true))
            return SetCityGPSPoint(playerid, -2032.4, -29.4, 20.0, "Doherty");
        if (!strcmp(cmdtext[5], "chinatown", true))
            return SetCityGPSPoint(playerid, -2176.3, 661.2, 20.0, "Chinatown");
        if (!strcmp(cmdtext[5], "strip", true))
            return SetCityGPSPoint(playerid, 2100.0, 1950.0, 20.0, "The Strip");
        if (!strcmp(cmdtext[5], "angelpine", true))
            return SetCityGPSPoint(playerid, -2144.5, -2398.1, 20.0, "Angel Pine");
        if (!strcmp(cmdtext[5], "bayside", true))
            return SetCityGPSPoint(playerid, -2547.1, 2448.9, 20.0, "Bayside");
        if (!strcmp(cmdtext[5], "fortcarson", true))
            return SetCityGPSPoint(playerid, -126.2, 1023.4, 20.0, "Fort Carson");
        if (!strcmp(cmdtext[5], "glenpark", true))
            return SetCityGPSPoint(playerid, 1934.7, -1211.5, 20.0, "Glen Park");
        if (!strcmp(cmdtext[5], "lascolinas", true))
            return SetCityGPSPoint(playerid, 2476.8, -1037.7, 20.0, "Las Colinas");
        if (!strcmp(cmdtext[5], "elcorona", true))
            return SetCityGPSPoint(playerid, 1831.6, -2010.7, 20.0, "El Corona");
        if (!strcmp(cmdtext[5], "littlemexico", true))
            return SetCityGPSPoint(playerid, 1757.3, -1709.9, 20.0, "Little Mexico");
        if (!strcmp(cmdtext[5], "commerce", true))
            return SetCityGPSPoint(playerid, 1568.3, -1613.6, 20.0, "Commerce");
        if (!strcmp(cmdtext[5], "market", true))
            return SetCityGPSPoint(playerid, 1079.1, -1354.2, 20.0, "Market");
        if (!strcmp(cmdtext[5], "mulholland", true))
            return SetCityGPSPoint(playerid, 1177.7, -622.8, 20.0, "Mulholland");
        if (!strcmp(cmdtext[5], "financial", true))
            return SetCityGPSPoint(playerid, -1786.5, 960.3, 20.0, "Financial District");
        if (!strcmp(cmdtext[5], "garcia", true))
            return SetCityGPSPoint(playerid, -2292.1, 21.4, 20.0, "Garcia");
        if (!strcmp(cmdtext[5], "esplanade", true))
            return SetCityGPSPoint(playerid, -2028.0, 1433.0, 20.0, "Esplanade North");
        if (!strcmp(cmdtext[5], "blackfield", true))
            return SetCityGPSPoint(playerid, 1080.8, 1464.7, 20.0, "Blackfield");
        if (!strcmp(cmdtext[5], "caligula", true))
            return SetCityGPSPoint(playerid, 2262.3, 1663.2, 20.0, "Caligula's Palace");
        if (!strcmp(cmdtext[5], "comealot", true))
            return SetCityGPSPoint(playerid, 2355.2, 1073.2, 20.0, "Come-A-Lot");
        if (!strcmp(cmdtext[5], "montgomery", true))
            return SetCityGPSPoint(playerid, 1351.0, 306.4, 20.0, "Montgomery");
        if (!strcmp(cmdtext[5], "dillimore", true))
            return SetCityGPSPoint(playerid, 720.9, -539.8, 20.0, "Dillimore");
        if (!strcmp(cmdtext[5], "blueberry", true))
            return SetCityGPSPoint(playerid, 184.6, -126.0, 20.0, "Blueberry");
        // Rumah sakit: koordinat fasilitas terdokumentasi pada peta GTA SA.
        if (!strcmp(cmdtext[5], "hospitalallsaints", true))
            return SetCityGPSPoint(playerid, 1173.2, -1324.4, 15.4, "All Saints General Hospital");
        if (!strcmp(cmdtext[5], "hospitaljefferson", true))
            return SetCityGPSPoint(playerid, 2033.5, -1404.7, 17.8, "County General Hospital");
        if (!strcmp(cmdtext[5], "hospitalsf", true))
            return SetCityGPSPoint(playerid, -2653.4, 610.2, 14.75, "San Fierro Medical Center");
        if (!strcmp(cmdtext[5], "hospitallv", true))
            return SetCityGPSPoint(playerid, 1581.2, 1776.4, 10.9, "Las Venturas Hospital");
        if (!strcmp(cmdtext[5], "hospitalmontgomery", true))
            return SetCityGPSPoint(playerid, 1254.6, 327.7, 20.25, "Crippen Memorial Hospital");
        if (!strcmp(cmdtext[5], "hospitalfortcarson", true))
            return SetCityGPSPoint(playerid, -126.2, 1023.4, 20.0, "Fort Carson Medical Center (titik area)");
        if (!strcmp(cmdtext[5], "hospitalangelpine", true))
            return SetCityGPSPoint(playerid, -2153.0, -2549.0, 31.0, "Angel Pine Medical Center");
        if (!strcmp(cmdtext[5], "hospitalelquebrados", true))
            return SetCityGPSPoint(playerid, -1466.0, 2639.0, 56.0, "El Quebrados Medical Center (titik area)");
        // Kantor polisi utama; SF memakai posisi model gedung copshop_sfe, LV titik bangunan.
        if (!strcmp(cmdtext[5], "policels", true))
            return SetCityGPSPoint(playerid, 1577.0, -1670.0, 13.5, "Los Santos Police Headquarters");
        if (!strcmp(cmdtext[5], "policesf", true))
            return SetCityGPSPoint(playerid, -1636.3, 682.77, 27.45, "San Fierro Police Headquarters (titik bangunan)");
        if (!strcmp(cmdtext[5], "policelv", true))
            // Titik di ramp akses depan kantor polisi (objek game 7010 vgnpolicecpark).
            return SetCityGPSPoint(playerid, 2343.70, 2432.09, 11.39, "Las Venturas Police Headquarters (akses ramp)");
        // Posisi pemadam berbasis lokasi stasiun; titik LS/LV masih level area.
        if (!strcmp(cmdtext[5], "firels", true))
            return SetCityGPSPoint(playerid, 1700.0, -1666.0, 19.2, "Los Santos Fire Station (titik area)");
        if (!strcmp(cmdtext[5], "firesf", true))
            return SetCityGPSPoint(playerid, -2037.54, 79.93, 34.11, "San Fierro Fire Station (titik bangunan)");
        if (!strcmp(cmdtext[5], "firelv", true))
            return SetCityGPSPoint(playerid, 1755.43, 2107.43, 12.95, "Las Venturas Fire Station (titik bangunan)");
        if (!strcmp(cmdtext[5], "fireairport", true))
            return SetCityGPSPoint(playerid, -1464.0, -393.0, 20.0, "Easter Bay Airport Fire Station (titik area)");

        // Titik acuan area tambahan, bukan pintu masuk fasilitas.
        if (!strcmp(cmdtext[5], "willowfield", true))
            return SetCityGPSPoint(playerid, 2340.0, -2020.0, 13.5, "Willowfield");
        if (!strcmp(cmdtext[5], "oceandocks", true))
            return SetCityGPSPoint(playerid, 2500.0, -2200.0, 13.5, "Ocean Docks");
        if (!strcmp(cmdtext[5], "jefferson", true))
            return SetCityGPSPoint(playerid, 2180.0, -1300.0, 20.0, "Jefferson");
        if (!strcmp(cmdtext[5], "temple", true))
            return SetCityGPSPoint(playerid, 1000.0, -1100.0, 30.0, "Temple");
        if (!strcmp(cmdtext[5], "rodeo", true))
            return SetCityGPSPoint(playerid, 450.0, -1400.0, 20.0, "Rodeo");
        if (!strcmp(cmdtext[5], "richman", true))
            return SetCityGPSPoint(playerid, 700.0, -1000.0, 30.0, "Richman");
        if (!strcmp(cmdtext[5], "santamariabeach", true))
            return SetCityGPSPoint(playerid, 400.0, -1900.0, 7.0, "Santa Maria Beach");
        if (!strcmp(cmdtext[5], "santaflora", true))
            return SetCityGPSPoint(playerid, -2650.0, 600.0, 14.75, "Santa Flora");
        if (!strcmp(cmdtext[5], "caltonheights", true))
            return SetCityGPSPoint(playerid, -2128.0, 1050.0, 77.0, "Calton Heights");
        if (!strcmp(cmdtext[5], "juniperhollow", true))
            return SetCityGPSPoint(playerid, -2400.0, 1160.0, 20.0, "Juniper Hollow");
        if (!strcmp(cmdtext[5], "juniperhill", true))
            return SetCityGPSPoint(playerid, -2400.0, 770.0, 20.0, "Juniper Hill");
        if (!strcmp(cmdtext[5], "kings", true))
            return SetCityGPSPoint(playerid, -2200.0, 500.0, 20.0, "King's");
        if (!strcmp(cmdtext[5], "fostervalley", true))
            return SetCityGPSPoint(playerid, -2000.0, -800.0, 20.0, "Foster Valley");
        if (!strcmp(cmdtext[5], "easterbasin", true))
            return SetCityGPSPoint(playerid, -1600.0, 200.0, 4.0, "Easter Basin");
        if (!strcmp(cmdtext[5], "esplanadeeast", true))
            return SetCityGPSPoint(playerid, -1500.0, 1100.0, 20.0, "Esplanade East");
        if (!strcmp(cmdtext[5], "oceanflats", true))
            return SetCityGPSPoint(playerid, -2600.0, -200.0, 4.0, "Ocean Flats");
        if (!strcmp(cmdtext[5], "redsandswest", true))
            return SetCityGPSPoint(playerid, 1700.0, 1900.0, 20.0, "Redsands West");
        if (!strcmp(cmdtext[5], "rocaescalante", true))
            return SetCityGPSPoint(playerid, 2500.0, 2200.0, 20.0, "Roca Escalante");
        if (!strcmp(cmdtext[5], "pricklepine", true))
            return SetCityGPSPoint(playerid, 1000.0, 2200.0, 20.0, "Prickle Pine");
        if (!strcmp(cmdtext[5], "creek", true))
            return SetCityGPSPoint(playerid, 2800.0, 2300.0, 20.0, "Creek");
        if (!strcmp(cmdtext[5], "spinybed", true))
            return SetCityGPSPoint(playerid, 2100.0, 2200.0, 20.0, "Spinybed");
        if (!strcmp(cmdtext[5], "oldventurasstrip", true))
            return SetCityGPSPoint(playerid, 2200.0, 2100.0, 20.0, "Old Venturas Strip");
        if (!strcmp(cmdtext[5], "pilgrim", true))
            return SetCityGPSPoint(playerid, 2600.0, 800.0, 20.0, "Pilgrim");

        // Pengadilan Las Venturas: koordinat asal model bangunan; gunakan sebagai titik area.
        if (!strcmp(cmdtext[5], "courtlv", true))
            return SetCityGPSPoint(playerid, 2416.95, 2472.66, 39.14, "Las Venturas Court House");
        // Come-A-Lot Courthouse: posisi objek bangunan game 8555 vgsEcrthse dari IPL.
        if (!strcmp(cmdtext[5], "courtcomelot", true))
            return SetCityGPSPoint(playerid, 2477.39, 1043.23, 33.16, "Come-A-Lot Courthouse");

        // Pintu luar Planning Department di Come-A-Lot (interior 0).
        if (!strcmp(cmdtext[5], "planninglv", true))
            return SetCityGPSPoint(playerid, 2412.60, 1123.81, 9.85, "City Planning Department LV (pintu luar)");

        // Referensi koordinat bank dari daftar waypoint komunitas; verifikasi pintu/akses runtime masih diperlukan.
        if (!strcmp(cmdtext[5], "bankfortcarson", true))
            return SetCityGPSPoint(playerid, -180.5114, 1133.1048, 19.7421, "Fort Carson Bank (titik referensi)");
        if (!strcmp(cmdtext[5], "banklasbarrancas", true))
            return SetCityGPSPoint(playerid, -828.1237, 1503.1181, 19.6347, "Las Barrancas Bank (titik referensi)");
        if (!strcmp(cmdtext[5], "bankpalomino", true))
            return SetCityGPSPoint(playerid, 2306.333984375, -15.3912973403931, 26.7495651245117, "Palomino Creek Bank (titik referensi)");

        // Bank Las Venturas: pusat model bangunan vegasNbank1 dari data IPL game.
        if (!strcmp(cmdtext[5], "banklv", true))
            return SetCityGPSPoint(playerid, 2458.30, 2386.70, 9.8750, "Bank Las Venturas (titik bangunan)");

        // Bandara Las Venturas: titik objek papan neon bandara dari data IPL game.
        if (!strcmp(cmdtext[5], "bandaralv", true))
            return SetCityGPSPoint(playerid, 1695.99, 1445.79, 13.35, "Bandara Las Venturas (titik area)");

        // Koridor akses gerbang bandara LV: objek gatesB_lvS01 pada IPL asli.
        if (!strcmp(cmdtext[5], "terminalbandarals", true))
            return SetCityGPSPoint(playerid, 1474.41, -2286.80, 26.36, "Bangunan Utama Bandara Los Santos");
        if (!strcmp(cmdtext[5], "terminalbandarasf", true))
            return SetCityGPSPoint(playerid, -1735.23, -580.98, 32.73, "Bangunan Bandara San Fierro");

        if (!strcmp(cmdtext[5], "terminallv", true))
            return SetCityGPSPoint(playerid, 1291.28, 1610.55, 29.94, "Terminal Bandara Las Venturas");

        if (!strcmp(cmdtext[5], "gerbanglv", true))
            return SetCityGPSPoint(playerid, 1583.98, 1516.72, 13.33, "Koridor Akses Gerbang Bandara LV");

        // LVA Freight Depot: titik objek fasilitas depot pada peta asli game.
        if (!strcmp(cmdtext[5], "freightlv", true))
            return SetCityGPSPoint(playerid, 1584.19, 1115.35, 10.21, "LVA Freight Depot (titik area kargo)");

        // Kotak pos model Mpostbox1 (ID 1258), posisi IPL asli San Fierro.
        if (!strcmp(cmdtext[5], "kotakpossf1", true))
            return SetCityGPSPoint(playerid, -2756.44, 698.55, 40.95, "Kotak Pos Palisades San Fierro");
        if (!strcmp(cmdtext[5], "kotakpossf2", true))
            return SetCityGPSPoint(playerid, -2617.40, 817.44, 49.59, "Kotak Pos Paradiso San Fierro");
        if (!strcmp(cmdtext[5], "kotakpossf3", true))
            return SetCityGPSPoint(playerid, -2596.37, 459.02, 14.23, "Kotak Pos Santa Flora San Fierro");
        if (!strcmp(cmdtext[5], "kotakpossf4", true))
            return SetCityGPSPoint(playerid, -2247.36, 700.09, 49.09, "Kotak Pos Chinatown San Fierro");

        if (!strcmp(cmdtext[5], "kotakpossf5", true))
            return SetCityGPSPoint(playerid, -2516.08, 898.78, 64.57, "Kotak Pos Juniper Hill SF 1");
        if (!strcmp(cmdtext[5], "kotakpossf6", true))
            return SetCityGPSPoint(playerid, -2374.53, 678.21, 34.80, "Kotak Pos Juniper Hill SF 2");
        if (!strcmp(cmdtext[5], "kotakpossf7", true))
            return SetCityGPSPoint(playerid, -2374.50, 798.75, 34.80, "Kotak Pos Juniper Hill SF 3");
        if (!strcmp(cmdtext[5], "kotakpossf8", true))
            return SetCityGPSPoint(playerid, -2247.07, 868.65, 66.34, "Kotak Pos Calton Heights SF 1");
        if (!strcmp(cmdtext[5], "kotakpossf9", true))
            return SetCityGPSPoint(playerid, -2243.89, 1163.73, 55.58, "Kotak Pos Calton Heights SF 2");

        // Kotak pos model CJ_POSTBOX (ID 1367), posisi IPL asli Bayside.
        if (!strcmp(cmdtext[5], "kotakposbayside1", true))
            return SetCityGPSPoint(playerid, -2607.55, 2341.27, 7.98, "Kotak Pos Bayside 1");
        if (!strcmp(cmdtext[5], "kotakposbayside2", true))
            return SetCityGPSPoint(playerid, -2499.70, 2434.48, 16.30, "Kotak Pos Bayside 2");
        if (!strcmp(cmdtext[5], "kotakposbayside3", true))
            return SetCityGPSPoint(playerid, -2477.40, 2274.19, 4.60, "Kotak Pos Bayside 3");
        if (!strcmp(cmdtext[5], "kotakposbayside4", true))
            return SetCityGPSPoint(playerid, -2352.94, 2372.55, 5.12, "Kotak Pos Bayside Marina");

        // Kotak pos tambahan model DYN_post_box (ID 1478), posisi IPL asli.
        if (!strcmp(cmdtext[5], "kotakpossfd1", true))
            return SetCityGPSPoint(playerid, -2741.24, 868.27, 65.19, "Kotak Pos Palisades SF D1");
        if (!strcmp(cmdtext[5], "kotakpossfd2", true))
            return SetCityGPSPoint(playerid, -2741.09, 895.70, 66.06, "Kotak Pos Palisades SF D2");
        if (!strcmp(cmdtext[5], "kotakpossfd3", true))
            return SetCityGPSPoint(playerid, -2717.25, 994.79, 54.45, "Kotak Pos Paradiso SF D3");
        if (!strcmp(cmdtext[5], "kotakpossfd4", true))
            return SetCityGPSPoint(playerid, -2689.77, 883.73, 79.41, "Kotak Pos Paradiso SF D4");
        if (!strcmp(cmdtext[5], "kotakpossfd5", true))
            return SetCityGPSPoint(playerid, -2667.80, 908.64, 79.33, "Kotak Pos Paradiso SF D5");
        if (!strcmp(cmdtext[5], "kotakpossfd6", true))
            return SetCityGPSPoint(playerid, -2659.38, 994.54, 64.59, "Kotak Pos Paradiso SF D6");
        if (!strcmp(cmdtext[5], "kotakpossfd7", true))
            return SetCityGPSPoint(playerid, -2658.84, 890.91, 79.26, "Kotak Pos Paradiso SF D7");
        if (!strcmp(cmdtext[5], "kotakpossfd8", true))
            return SetCityGPSPoint(playerid, -2634.53, 914.95, 70.55, "Kotak Pos Paradiso SF D8");

        if (!strcmp(cmdtext[5], "kotakposlvd1", true))
            return SetCityGPSPoint(playerid, 1933.31, 2732.24, 10.45, "Kotak Pos Prickle Pine LV D1");
        if (!strcmp(cmdtext[5], "kotakposlvd2", true))
            return SetCityGPSPoint(playerid, 1950.84, 2732.24, 10.45, "Kotak Pos Prickle Pine LV D2");
        if (!strcmp(cmdtext[5], "kotakposlvd3", true))
            return SetCityGPSPoint(playerid, 1954.25, 2752.20, 10.45, "Kotak Pos Prickle Pine LV D3");
        if (!strcmp(cmdtext[5], "kotakposlvd4", true))
            return SetCityGPSPoint(playerid, 1965.71, 2732.24, 10.45, "Kotak Pos Prickle Pine LV D4");
        if (!strcmp(cmdtext[5], "kotakposlvd5", true))
            return SetCityGPSPoint(playerid, 1996.12, 2752.20, 10.45, "Kotak Pos Prickle Pine LV D5");
        if (!strcmp(cmdtext[5], "kotakposlvd6", true))
            return SetCityGPSPoint(playerid, 1999.81, 2732.24, 10.45, "Kotak Pos Prickle Pine LV D6");
        if (!strcmp(cmdtext[5], "kotakposlvd7", true))
            return SetCityGPSPoint(playerid, 2005.77, 2752.20, 10.45, "Kotak Pos Prickle Pine LV D7");
        if (!strcmp(cmdtext[5], "kotakposlvd8", true))
            return SetCityGPSPoint(playerid, 2018.07, 2732.24, 10.45, "Kotak Pos Prickle Pine LV D8");
        if (!strcmp(cmdtext[5], "kotakposlvd9", true))
            return SetCityGPSPoint(playerid, 2023.01, 2732.24, 10.45, "Kotak Pos Prickle Pine LV D9");
        if (!strcmp(cmdtext[5], "kotakposlvd10", true))
            return SetCityGPSPoint(playerid, 2037.70, 2752.20, 10.45, "Kotak Pos Prickle Pine LV D10");
        if (!strcmp(cmdtext[5], "kotakposlvd11", true))
            return SetCityGPSPoint(playerid, 2045.48, 2752.20, 10.45, "Kotak Pos Prickle Pine LV D11");

        // Kotak pos publik di area LVA Freight Depot.
        if (!strcmp(cmdtext[5], "kotakposlv1", true))
            return SetCityGPSPoint(playerid, 1437.70, 1179.92, 10.41, "Kotak Pos LVA Freight Depot 1");

        if (!strcmp(cmdtext[5], "kotakposlv4", true))
            return SetCityGPSPoint(playerid, 1557.70, 768.63, 10.41, "Kotak Pos Blackfield Chapel Las Venturas");
        if (!strcmp(cmdtext[5], "kotakposlv3", true))
            return SetCityGPSPoint(playerid, 1116.16, 1363.60, 10.43, "Kotak Pos Blackfield Las Venturas");
        if (!strcmp(cmdtext[5], "kotakposlv2", true))
            return SetCityGPSPoint(playerid, 1559.28, 1041.86, 10.41, "Kotak Pos LVA Freight Depot 2");

        // Kotak pos model Mpostbox1 (ID 1258), posisi IPL asli Pershing Square.
        if (!strcmp(cmdtext[5], "kotakposls1", true))
            return SetCityGPSPoint(playerid, 1445.01, -1704.77, 13.70, "Kotak Pos Pershing Square 1");
        if (!strcmp(cmdtext[5], "kotakposls2", true))
            return SetCityGPSPoint(playerid, 1445.01, -1692.23, 13.70, "Kotak Pos Pershing Square 2");
        if (!strcmp(cmdtext[5], "kotakposls3", true))
            return SetCityGPSPoint(playerid, 1510.89, -1607.31, 13.70, "Kotak Pos Pershing Square 3");
        if (!strcmp(cmdtext[5], "kotakposls4", true))
            return SetCityGPSPoint(playerid, 231.28, -1590.05, 32.77, "Kotak Pos Rodeo Los Santos 4");
        if (!strcmp(cmdtext[5], "kotakposls5", true))
            return SetCityGPSPoint(playerid, 300.38, -1645.38, 32.76, "Kotak Pos Rodeo Los Santos 5");
        if (!strcmp(cmdtext[5], "kotakposls6", true))
            return SetCityGPSPoint(playerid, 361.48, -1681.07, 31.47, "Kotak Pos Rodeo Los Santos 6");
        if (!strcmp(cmdtext[5], "kotakposls7", true))
            return SetCityGPSPoint(playerid, 374.62, -1354.26, 14.12, "Kotak Pos Rodeo Los Santos 7");
        if (!strcmp(cmdtext[5], "kotakposls8", true))
            return SetCityGPSPoint(playerid, 455.55, -1327.52, 14.73, "Kotak Pos Rodeo Los Santos 8");
        if (!strcmp(cmdtext[5], "kotakposls9", true))
            return SetCityGPSPoint(playerid, 497.50, -1296.58, 15.21, "Kotak Pos Rodeo Los Santos 9");
        if (!strcmp(cmdtext[5], "kotakposls10", true))
            return SetCityGPSPoint(playerid, 546.70, -1519.86, 14.11, "Kotak Pos Rodeo Los Santos 10");
        if (!strcmp(cmdtext[5], "kotakposls11", true))
            return SetCityGPSPoint(playerid, 642.52, -1262.67, 14.52, "Kotak Pos Rodeo Los Santos 11");

        if (!strcmp(cmdtext[5], "posmerahls1", true))
            return SetCityGPSPoint(playerid, 1602.08, -1293.02, 16.9922, "Kotak Pos Merah Los Santos 1");
        if (!strcmp(cmdtext[5], "posmerahls2", true))
            return SetCityGPSPoint(playerid, 1442.83, -1246.63, 12.9297, "Kotak Pos Merah Los Santos 2");
        if (!strcmp(cmdtext[5], "posmerahls3", true))
            return SetCityGPSPoint(playerid, 1725.18, -1268.90, 13.1250, "Kotak Pos Merah Los Santos 3");
        if (!strcmp(cmdtext[5], "posmerahls4", true))
            return SetCityGPSPoint(playerid, 1445.23, -1166.77, 23.3047, "Kotak Pos Merah Los Santos 4");
        if (!strcmp(cmdtext[5], "posmerahls5", true))
            return SetCityGPSPoint(playerid, 1781.90, -1182.05, 23.3906, "Kotak Pos Merah Los Santos 5");
        if (!strcmp(cmdtext[5], "posmerahls6", true))
            return SetCityGPSPoint(playerid, 1504.75, -1711.88, 13.5938, "Kotak Pos Merah Los Santos 6");
        if (!strcmp(cmdtext[5], "posmerahls7", true))
            return SetCityGPSPoint(playerid, 1700.23, -1719.59, 13.0938, "Kotak Pos Merah Los Santos 7");
        if (!strcmp(cmdtext[5], "posmerahls8", true))
            return SetCityGPSPoint(playerid, 1733.86, -1608.91, 13.0938, "Kotak Pos Merah Los Santos 8");
        if (!strcmp(cmdtext[5], "posmerahls9", true))
            return SetCityGPSPoint(playerid, 401.09, -1338.12, 14.3359, "Kotak Pos Merah Los Santos 9");
        if (!strcmp(cmdtext[5], "posmerahls10", true))
            return SetCityGPSPoint(playerid, 803.92, -1059.77, 24.6250, "Kotak Pos Merah Los Santos 10");
        if (!strcmp(cmdtext[5], "posmerahls11", true))
            return SetCityGPSPoint(playerid, 949.77, -980.16, 38.6875, "Kotak Pos Merah Los Santos 11");
        if (!strcmp(cmdtext[5], "posmerahls12", true))
            return SetCityGPSPoint(playerid, 966.84, -1159.43, 23.3438, "Kotak Pos Merah Los Santos 12");
        if (!strcmp(cmdtext[5], "posmerahls13", true))
            return SetCityGPSPoint(playerid, 1067.97, -1131.09, 23.3047, "Kotak Pos Merah Los Santos 13");
        if (!strcmp(cmdtext[5], "posmerahls14", true))
            return SetCityGPSPoint(playerid, 1073.89, -965.36, 42.0234, "Kotak Pos Merah Los Santos 14");
        if (!strcmp(cmdtext[5], "posmerahls15", true))
            return SetCityGPSPoint(playerid, 1326.72, -1286.73, 13.2031, "Kotak Pos Merah Los Santos 15");
        if (!strcmp(cmdtext[5], "posmerahls16", true))
            return SetCityGPSPoint(playerid, 1144.73, -960.00, 42.3516, "Kotak Pos Merah Los Santos 16");
        if (!strcmp(cmdtext[5], "posmerahls17", true))
            return SetCityGPSPoint(playerid, 1245.43, -944.44, 42.0078, "Kotak Pos Merah Los Santos 17");
        if (!strcmp(cmdtext[5], "posmerahsf1", true))
            return SetCityGPSPoint(playerid, -1978.74, 134.26, 27.2109, "Kotak Pos Merah San Fierro 1");
        if (!strcmp(cmdtext[5], "posmerahsf2", true))
            return SetCityGPSPoint(playerid, -1978.74, 132.69, 27.2109, "Kotak Pos Merah San Fierro 2");
        if (!strcmp(cmdtext[5], "posmerahsf3", true))
            return SetCityGPSPoint(playerid, -1978.74, 142.57, 27.2109, "Kotak Pos Merah San Fierro 3");
        if (!strcmp(cmdtext[5], "posmerahsf4", true))
            return SetCityGPSPoint(playerid, -1978.74, 141.00, 27.2109, "Kotak Pos Merah San Fierro 4");
        if (!strcmp(cmdtext[5], "posmerahsf5", true))
            return SetCityGPSPoint(playerid, -2282.35, 802.51, 48.9922, "Kotak Pos Merah San Fierro 5");

        if (!strcmp(cmdtext[5], "halte1", true))
            return SetCityGPSPoint(playerid, -2292.98, 557.26, 35.0703, "Halte Bus King's San Fierro 1");
        if (!strcmp(cmdtext[5], "halte2", true))
            return SetCityGPSPoint(playerid, 1974.50, 627.23, 11.0781, "Halte Bus Last Dime Las Venturas 2");
        if (!strcmp(cmdtext[5], "halte3", true))
            return SetCityGPSPoint(playerid, 1893.67, 639.25, 11.0781, "Halte Bus Last Dime Las Venturas 3");
        if (!strcmp(cmdtext[5], "halte4", true))
            return SetCityGPSPoint(playerid, 2020.66, 665.80, 11.0781, "Halte Bus Last Dime Las Venturas 4");
        if (!strcmp(cmdtext[5], "halte5", true))
            return SetCityGPSPoint(playerid, 1885.19, 767.16, 11.0781, "Halte Bus Last Dime Las Venturas 5");
        if (!strcmp(cmdtext[5], "halte6", true))
            return SetCityGPSPoint(playerid, 1974.88, 779.28, 11.0781, "Halte Bus Last Dime Las Venturas 6");
        if (!strcmp(cmdtext[5], "halte7", true))
            return SetCityGPSPoint(playerid, 2019.91, 747.18, 11.0781, "Halte Bus Last Dime Las Venturas 7");
        if (!strcmp(cmdtext[5], "halte8", true))
            return SetCityGPSPoint(playerid, 2114.70, 679.34, 11.0781, "Halte Bus Last Dime Las Venturas 8");
        if (!strcmp(cmdtext[5], "halte9", true))
            return SetCityGPSPoint(playerid, 2114.86, 759.27, 11.0781, "Halte Bus Last Dime Las Venturas 9");
        if (!strcmp(cmdtext[5], "halte10", true))
            return SetCityGPSPoint(playerid, 2305.22, 2522.26, 10.7266, "Halte Bus Redsands West Las Venturas 10");
        if (!strcmp(cmdtext[5], "halte11", true))
            return SetCityGPSPoint(playerid, 2580.58, 2122.00, 11.0938, "Halte Bus Redsands West Las Venturas 11");
        if (!strcmp(cmdtext[5], "halte12", true))
            return SetCityGPSPoint(playerid, 2447.29, 2061.76, 11.0938, "Halte Bus Redsands West Las Venturas 12");
        if (!strcmp(cmdtext[5], "halte13", true))
            return SetCityGPSPoint(playerid, 2278.76, 2315.39, 11.0938, "Halte Bus Redsands West Las Venturas 13");
        if (!strcmp(cmdtext[5], "halte14", true))
            return SetCityGPSPoint(playerid, 2418.77, 2285.16, 11.0938, "Halte Bus Redsands West Las Venturas 14");
        if (!strcmp(cmdtext[5], "halte15", true))
            return SetCityGPSPoint(playerid, 2449.64, 2241.37, 11.0938, "Halte Bus Redsands West Las Venturas 15");
        if (!strcmp(cmdtext[5], "halte16", true))
            return SetCityGPSPoint(playerid, 2083.06, 2462.25, 10.7266, "Halte Bus Redsands West Las Venturas 16");
        if (!strcmp(cmdtext[5], "halte17", true))
            return SetCityGPSPoint(playerid, 2391.98, 2422.18, 11.0938, "Halte Bus Redsands West Las Venturas 17");
        if (!strcmp(cmdtext[5], "halte18", true))
            return SetCityGPSPoint(playerid, 1084.53, 1200.01, 11.0547, "Halte Bus Greenglass College Las Venturas 18");
        if (!strcmp(cmdtext[5], "halte19", true))
            return SetCityGPSPoint(playerid, 1324.59, 1186.66, 11.0391, "Halte Bus LVA Freight Depot Las Venturas 19");
        if (!strcmp(cmdtext[5], "halte20", true))
            return SetCityGPSPoint(playerid, 1016.47, 1411.68, 11.0391, "Halte Bus Blackfield Las Venturas 20");
        if (!strcmp(cmdtext[5], "halte21", true))
            return SetCityGPSPoint(playerid, 1603.67, 1124.66, 11.0391, "Halte Bus LVA Freight Depot Las Venturas 21");
        if (!strcmp(cmdtext[5], "halte22", true))
            return SetCityGPSPoint(playerid, 1544.36, 1141.63, 11.0391, "Halte Bus LVA Freight Depot Las Venturas 22");
        if (!strcmp(cmdtext[5], "halte23", true))
            return SetCityGPSPoint(playerid, 1718.60, 1363.21, 11.0391, "Halte Bus Bandara Las Venturas 23");
        if (!strcmp(cmdtext[5], "halte24", true))
            return SetCityGPSPoint(playerid, 1713.95, 1377.95, 11.0391, "Halte Bus Bandara Las Venturas 24");
        if (!strcmp(cmdtext[5], "halte25", true))
            return SetCityGPSPoint(playerid, 1721.13, 1422.05, 10.8750, "Halte Bus Bandara Las Venturas 25");
        if (!strcmp(cmdtext[5], "halte26", true))
            return SetCityGPSPoint(playerid, 1722.88, 1529.35, 11.0391, "Halte Bus Bandara Las Venturas 26");
        if (!strcmp(cmdtext[5], "halte27", true))
            return SetCityGPSPoint(playerid, 1732.72, 1479.75, 11.0469, "Halte Bus Bandara Las Venturas 27");
        if (!strcmp(cmdtext[5], "halte28", true))
            return SetCityGPSPoint(playerid, 1918.75, 2314.40, 11.0938, "Halte Bus Redsands West Las Venturas 28");
        if (!strcmp(cmdtext[5], "halte29", true))
            return SetCityGPSPoint(playerid, 1378.76, 1920.04, 11.0938, "Halte Bus Redsands West Las Venturas 29");
        if (!strcmp(cmdtext[5], "halte30", true))
            return SetCityGPSPoint(playerid, 1503.35, 2304.50, 11.0938, "Halte Bus Redsands West Las Venturas 30");
        if (!strcmp(cmdtext[5], "halte31", true))
            return SetCityGPSPoint(playerid, 1558.38, 2345.54, 11.0938, "Halte Bus Redsands West Las Venturas 31");
        if (!strcmp(cmdtext[5], "halte32", true))
            return SetCityGPSPoint(playerid, 1698.53, 1965.06, 11.0938, "Halte Bus Redsands West Las Venturas 32");
        if (!strcmp(cmdtext[5], "halte33", true))
            return SetCityGPSPoint(playerid, 1636.38, 2182.37, 11.0938, "Halte Bus Redsands West Las Venturas 33");
        if (!strcmp(cmdtext[5], "halte34", true))
            return SetCityGPSPoint(playerid, 1721.27, 2247.54, 11.0938, "Halte Bus Redsands West Las Venturas 34");
        if (!strcmp(cmdtext[5], "halte35", true))
            return SetCityGPSPoint(playerid, 1073.38, 2062.08, 11.0938, "Halte Bus Whitewood Estates Las Venturas 35");
        if (!strcmp(cmdtext[5], "halte36", true))
            return SetCityGPSPoint(playerid, 1335.31, 2061.49, 11.0938, "Halte Bus Redsands West Las Venturas 36");
        if (!strcmp(cmdtext[5], "halte37", true))
            return SetCityGPSPoint(playerid, 1501.78, 2061.77, 11.0938, "Halte Bus Redsands West Las Venturas 37");
        if (!strcmp(cmdtext[5], "halte38", true))
            return SetCityGPSPoint(playerid, 1558.17, 2200.34, 11.0938, "Halte Bus Redsands West Las Venturas 38");
        if (!strcmp(cmdtext[5], "halte39", true))
            return SetCityGPSPoint(playerid, 1918.87, 2115.72, 11.0938, "Halte Bus Redsands East Las Venturas 39");
        if (!strcmp(cmdtext[5], "halte40", true))
            return SetCityGPSPoint(playerid, 1894.53, 2181.98, 11.0938, "Halte Bus Redsands East Las Venturas 40");

        // Stasiun kereta Los Santos: posisi objek tiket asli pada IPL.
        if (!strcmp(cmdtext[5], "marketstation", true))
            return SetCityGPSPoint(playerid, 825.05, -1356.88, 13.60, "Market Station Los Santos");
        if (!strcmp(cmdtext[5], "unitystation", true))
            return SetCityGPSPoint(playerid, 1757.15, -1942.66, 13.61, "Unity Station Los Santos");

        // Stasiun kereta Las Venturas: titik objek tiket resmi pada data peta game.
        if (!strcmp(cmdtext[5], "yellowbell", true))
            return SetCityGPSPoint(playerid, 1438.09, 2656.82, 11.45, "Yellow Bell Station (titik stasiun)");
        if (!strcmp(cmdtext[5], "lindenstation", true))
            return SetCityGPSPoint(playerid, 2842.00, 1303.98, 11.45, "Linden Station (titik stasiun)");
        if (!strcmp(cmdtext[5], "sobell", true))
            return SetCityGPSPoint(playerid, 2778.26, 1730.91, 11.44, "Sobell Rail Yards (titik stasiun)");

        // Balai kota: titik acuan bangunan; belum diverifikasi sebagai pintu masuk server.
        if (!strcmp(cmdtext[5], "cityhallls", true))
            return SetCityGPSPoint(playerid, 1479.34, -1802.29, 12.55, "Balai Kota Los Santos (titik bangunan)");
        if (!strcmp(cmdtext[5], "cityhallsf", true))
            return SetCityGPSPoint(playerid, -2784.63, 375.61, 21.58, "Balai Kota San Fierro (titik acuan)");

        if (!strcmp(cmdtext[5], "bandara", true))
        {
            SetPlayerMapIcon(playerid, 51, 1685.0, -2240.0, 13.5, 0, 0x49D8BAFF);
            gCityGPSMode[playerid] = 1;
            return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS KOTA] {FFFFFF}Penanda Bandara Los Santos dipasang di peta."), 1;
        }
        if (!strcmp(cmdtext[5], "rumah", true) || !strcmp(cmdtext[5], "rumah1", true) ||
            !strcmp(cmdtext[5], "rumah2", true) || !strcmp(cmdtext[5], "rumah3", true))
        {
            new houseId = gHouse[playerid];
            if (!strcmp(cmdtext[5], "rumah1", true)) houseId = 1;
            else if (!strcmp(cmdtext[5], "rumah2", true)) houseId = 2;
            else if (!strcmp(cmdtext[5], "rumah3", true)) houseId = 3;
            else if (houseId < 1 || houseId > 3)
                return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[GPS KOTA] {FFFFFF}Kamu belum memiliki rumah. Gunakan /gps rumah1, rumah2, atau rumah3 untuk melihat lokasi rumah kota."), 1;
            new Float:houseX, Float:houseY, Float:houseZ, Float:houseA;
            if (!GetHouseExterior(houseId, houseX, houseY, houseZ, houseA))
                return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[GPS KOTA] {FFFFFF}Koordinat rumah tidak tersedia."), 1;
            SetPlayerMapIcon(playerid, 51, houseX, houseY, houseZ, 0, 0xE8C477FF);
            gCityGPSMode[playerid] = 3;
            return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS KOTA] {FFFFFF}Penanda rumah dipasang di peta."), 1;
        }
        if (!strcmp(cmdtext[5], "bisnis1", true) || !strcmp(cmdtext[5], "bisnis2", true))
        {
            new businessId = (!strcmp(cmdtext[5], "bisnis1", true)) ? 1 : 2;
            if (!gBusinessLocationConfigured[businessId])
                return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[GPS KOTA] {FFFFFF}Lokasi bisnis ini belum ditetapkan admin. Penanda tidak dibuat."), 1;
            if (gBusinessLocationInterior[businessId] != 0 || gBusinessLocationWorld[businessId] != 0)
                return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[GPS KOTA] {FFFFFF}Bisnis ini berada di interior atau virtual world. Koordinatnya tidak dapat ditampilkan sebagai penanda kota."), 1;
            SetPlayerMapIcon(playerid, 51, gBusinessLocationX[businessId], gBusinessLocationY[businessId], gBusinessLocationZ[businessId], 0, 0x49D8BAFF);
            gCityGPSMode[playerid] = 4;
            return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS KOTA] {FFFFFF}Penanda bisnis dipasang di peta."), 1;
        }
        if (!strcmp(cmdtext[5], "kerja", true))
        {
            new Float:jobX, Float:jobY, Float:jobZ;
            if (!GetJobCheckpointPosition(playerid, jobX, jobY, jobZ))
                return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[GPS KOTA] {FFFFFF}Tidak ada shift kerja aktif. Mulai rute melalui /kerja terlebih dahulu."), 1;
            SetPlayerMapIcon(playerid, 51, jobX, jobY, jobZ, 0, 0x49D8BAFF);
            gCityGPSMode[playerid] = 2;
            return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS KOTA] {FFFFFF}Penanda tujuan shift aktif dipasang. Checkpoint pekerjaan tetap berjalan."), 1;
        }
        return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[GPS KOTA] {FFFFFF}Perintah tidak dikenal. Ketik /gps tanpa parameter untuk membuka direktori lokasi dan layanan yang tersedia."), 1;
    }

    if (!strcmp(cmdtext, "/bank", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[BANK WARGA] {FFFFFF}Login dan selesaikan karakter terlebih dahulu."), 1;
        new bankText[320];
        format(bankText, sizeof bankText,
            "{49D8BA}RINGKASAN KEUANGAN\n\n{FFFFFF}DOMPET\n{72E0B0}$%d\n\n{FFFFFF}REKENING BANK\n{70C8F0}$%d\n\n{E8C477}TRANSAKSI\n{FFFFFF}/deposit JUMLAH - Simpan uang\n/withdraw JUMLAH - Tarik uang\n\n{B8C9DC}Periksa jumlah sebelum transaksi.",
            gCash[playerid], gBank[playerid]);
        ShowRPInfoPanel(playerid, "BANK WARGA", bankText);
        return 1;
    }

    if (!strcmp(cmdtext, "/inv", true) || !strcmp(cmdtext, "/inventory", true))
    {
        if (!gCharacterReady[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan pembuatan karakter terlebih dahulu."), 1;
        ShowInventory(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/trunk", true))
    {
        if (!gCharacterReady[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan pembuatan karakter terlebih dahulu."), 1;
        if (gOwnedVehicleModel[playerid] <= 0) return RP_SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki kendaraan pribadi."), 1;
        new trunkAccess = IsNearOwnVehicleForTrunk(playerid);
        if (trunkAccess == -2) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES BAGASI] {FFFFFF}Panggil kendaraan pribadimu terlebih dahulu melalui /mycar."), 1;
        if (trunkAccess == -1) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES BAGASI] {FFFFFF}Buka kunci kendaraan terlebih dahulu melalui /vlock."), 1;
        if (trunkAccess == 0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LOKASI KENDARAAN] {FFFFFF}Dekati kendaraan pribadimu dalam radius maksimal 5 meter."), 1;
        ShowVehicleTrunk(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/putitem", true) || strfind(cmdtext, "/putitem ", true) == 0)
    {
        if (!gCharacterReady[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan pembuatan karakter terlebih dahulu."), 1;
        new putAccess = IsNearOwnVehicleForTrunk(playerid);
        if (putAccess == -2) return RP_SendClientMessage(playerid, COLOR_RED, "Panggil kendaraan terlebih dahulu dengan /mycar."), 1;
        if (putAccess != 1) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES BAGASI] {FFFFFF}Dekati kendaraan pribadi yang tidak terkunci dalam radius 5 meter."), 1;
        if (ParseInts(cmdtext, model, amount) < 2 || model < 1 || model > 3 || amount < 1 || amount > 30)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PENYIMPANAN BAGASI] {FFFFFF}Format: /putitem ID JUMLAH\n{B8C9DC}Item: 1 Roti | 2 Air Mineral | 3 P3K."), 1;
        if (gInventory[playerid][model] < amount)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[INVENTARIS] {FFFFFF}Jumlah barang di tas tidak mencukupi untuk dipindahkan."), 1;
        if (VehicleTrunkTotal(playerid) + amount > 50)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KAPASITAS BAGASI] {FFFFFF}Penyimpanan penuh. Batas bagasi adalah 50 barang."), 1;
        if (!MoveInventoryToTrunk(playerid, model, amount, true))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI BAGASI GAGAL] {FFFFFF}Barang dikembalikan ke inventaris. Silakan coba kembali."), 1;
        format(msg, sizeof msg, "%d barang ID %d berhasil disimpan ke bagasi.", amount, model);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, playerid, "VEHICLE_TRUNK_STORE", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/takeitem", true) || strfind(cmdtext, "/takeitem ", true) == 0)
    {
        if (!gCharacterReady[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan pembuatan karakter terlebih dahulu."), 1;
        new takeAccess = IsNearOwnVehicleForTrunk(playerid);
        if (takeAccess == -2) return RP_SendClientMessage(playerid, COLOR_RED, "Panggil kendaraan terlebih dahulu dengan /mycar."), 1;
        if (takeAccess != 1) return RP_SendClientMessage(playerid, COLOR_RED, "Dekati kendaraan pribadi yang tidak terkunci maksimal 5 meter."), 1;
        if (ParseInts(cmdtext, model, amount) < 2 || model < 1 || model > 3 || amount < 1 || amount > 30)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PENGAMBILAN BAGASI] {FFFFFF}Format: /takeitem ID JUMLAH\n{B8C9DC}Item: 1 Roti | 2 Air Mineral | 3 P3K."), 1;
        if (gVehicleTrunk[playerid][model] < amount)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[BAGASI] {FFFFFF}Stok barang di bagasi tidak mencukupi."), 1;
        if (InventoryTotal(playerid) + amount > 30)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KAPASITAS INVENTARIS] {FFFFFF}Tas penuh. Batas inventaris adalah 30 barang."), 1;
        if (!MoveInventoryToTrunk(playerid, model, amount, false))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI BAGASI GAGAL] {FFFFFF}Barang dikembalikan ke bagasi. Silakan coba kembali."), 1;
        format(msg, sizeof msg, "%d barang ID %d berhasil diambil dari bagasi.", amount, model);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, playerid, "VEHICLE_TRUNK_TAKE", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/shop", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Login dan selesaikan karakter terlebih dahulu."), 1;
        new shopText[320], shopQuery[160], shopStock[3];
        for (new itemid = 1; itemid <= 3; itemid++)
        {
            format(shopQuery, sizeof shopQuery, "SELECT quantity FROM rp_shop_stock WHERE item_id=%d LIMIT 1", itemid);
            new DBResult:shopResult = db_query(gDatabase, shopQuery);
            if (shopResult == DBResult:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TOKO WARGA] {FFFFFF}Informasi stok belum dapat dimuat. Silakan coba kembali."), 1;
            shopStock[itemid - 1] = db_num_rows(shopResult) ? db_get_field_assoc_int(shopResult, "quantity") : 0;
            db_free_result(shopResult);
        }
        format(shopText, sizeof shopText,
            "{49D8BA}01  {FFFFFF}ROTI {E8C477}| $50 {B8C9DC}| STOK: %d\n{70C8F0}02  {FFFFFF}AIR MINERAL {E8C477}| $25 {B8C9DC}| STOK: %d\n{E8C477}03  {FFFFFF}KOTAK P3K {E8C9DC}| $250 {B8C9DC}| STOK: %d",
            shopStock[0], shopStock[1], shopStock[2]);
        ShowPlayerDialog(playerid, DIALOG_CITIZEN_SHOP, DIALOG_STYLE_LIST,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}MINIMARKET KOTA", shopText, "BELI 1", "TUTUP");
        return 1;
    }
    if (!strcmp(cmdtext, "/buyitem", true) || strfind(cmdtext, "/buyitem ", true) == 0)
    {
        if (!gCharacterReady[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan pembuatan karakter terlebih dahulu."), 1;
        if (ParseInts(cmdtext, model, amount) < 2 || model < 1 || model > 3 || amount < 1 || amount > 10)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[TOKO KEBUTUHAN] {FFFFFF}Format: /buyitem ID JUMLAH\n{B8C9DC}1 Roti | 2 Air Mineral | 3 P3K (maksimal 10)."), 1;
        new price;
        if (model == 1) price = 50;
        else if (model == 2) price = 25;
        else price = 250;
        if (InventoryTotal(playerid) + amount > 30)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[INVENTORI PENUH] {FFFFFF}Kapasitas tas maksimal 30 barang. Kosongkan ruang sebelum membeli."), 1;
        if (gCash[playerid] < price * amount)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN TOKO] {FFFFFF}Uang tunai tidak mencukupi untuk menyelesaikan pembelian."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TOKO WARGA] {FFFFFF}Layanan database toko belum siap. Pembelian belum diproses."), 1;
        new stockQuery[192];
        new DBResult:stockResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (stockResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI TOKO] {FFFFFF}Database sedang sibuk. Pembelian dibatalkan tanpa memotong saldo."), 1;
        db_free_result(stockResult);

        format(stockQuery, sizeof stockQuery, "SELECT quantity FROM rp_shop_stock WHERE item_id=%d LIMIT 1", model);
        stockResult = db_query(gDatabase, stockQuery);
        if (stockResult == DBResult:0)
        {
            stockResult = db_query(gDatabase, "ROLLBACK");
            if (stockResult != DBResult:0) db_free_result(stockResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI TOKO] {FFFFFF}Pemeriksaan stok gagal. Pembelian dibatalkan."), 1;
        }
        new availableStock = db_num_rows(stockResult) ? db_get_field_assoc_int(stockResult, "quantity") : 0;
        db_free_result(stockResult);
        if (availableStock < amount)
        {
            stockResult = db_query(gDatabase, "ROLLBACK");
            if (stockResult != DBResult:0) db_free_result(stockResult);
            format(msg, sizeof msg, "{E8C477}[STOK TOKO] {FFFFFF}Persediaan tidak mencukupi. Stok tersisa: %d.", availableStock);
            return RP_SendClientMessage(playerid, COLOR_RED, msg), 1;
        }

        format(stockQuery, sizeof stockQuery, "UPDATE rp_shop_stock SET quantity=quantity-%d,updated_at=CURRENT_TIMESTAMP WHERE item_id=%d AND quantity>=%d", amount, model, amount);
        stockResult = db_query(gDatabase, stockQuery);
        if (stockResult == DBResult:0)
        {
            stockResult = db_query(gDatabase, "ROLLBACK");
            if (stockResult != DBResult:0) db_free_result(stockResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI TOKO] {FFFFFF}Stok gagal diperbarui. Pembelian dibatalkan."), 1;
        }
        db_free_result(stockResult);
        stockResult = db_query(gDatabase, "SELECT changes() AS affected");
        if (stockResult == DBResult:0 || !db_num_rows(stockResult) || db_get_field_assoc_int(stockResult, "affected") != 1)
        {
            if (stockResult != DBResult:0) db_free_result(stockResult);
            stockResult = db_query(gDatabase, "ROLLBACK");
            if (stockResult != DBResult:0) db_free_result(stockResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI TOKO] {FFFFFF}Pembaruan stok tidak terkonfirmasi. Saldo kamu tetap aman."), 1;
        }
        db_free_result(stockResult);

        new oldCash = gCash[playerid], oldQuantity = gInventory[playerid][model];
        gCash[playerid] -= price * amount;
        gInventory[playerid][model] += amount;
        if (!SaveAccount(playerid) || !SaveInventoryItem(playerid, model))
        {
            stockResult = db_query(gDatabase, "ROLLBACK");
            if (stockResult != DBResult:0) db_free_result(stockResult);
            gCash[playerid] = oldCash;
            gInventory[playerid][model] = oldQuantity;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBELIAN DIBATALKAN] {FFFFFF}Penyimpanan gagal. Saldo, inventaris, dan stok telah dikembalikan."), 1;
        }

        stockResult = db_query(gDatabase, "COMMIT");
        if (stockResult == DBResult:0)
        {
            stockResult = db_query(gDatabase, "ROLLBACK");
            if (stockResult != DBResult:0) db_free_result(stockResult);
            gCash[playerid] = oldCash;
            gInventory[playerid][model] = oldQuantity;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBELIAN DIBATALKAN] {FFFFFF}Konfirmasi gagal. Seluruh data transaksi dikembalikan."), 1;
        }
        db_free_result(stockResult);
        SyncMoney(playerid);
        format(msg, sizeof msg, "{49D8BA}[PEMBELIAN BERHASIL] {FFFFFF}%d barang dibeli. Total pembayaran: $%d.", amount, price * amount);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, playerid, "INVENTORY_PURCHASE", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/useitem", true) || strfind(cmdtext, "/useitem ", true) == 0)
    {
        if (!gCharacterReady[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan pembuatan karakter terlebih dahulu."), 1;
        new Float:itemUserHealth, Float:oldHealth;
        GetPlayerHealth(playerid, itemUserHealth);
        if (itemUserHealth <= 0.0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENGGUNAAN INVENTARIS] {FFFFFF}Barang hanya dapat digunakan saat karaktermu dalam kondisi sadar."), 1;
        if (ParseInts(cmdtext, model, amount) < 1 || model < 1 || model > 3)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PANDUAN INVENTARIS] {FFFFFF}Gunakan /useitem ID\n{B8C9DC}1 Roti | 2 Air Mineral | 3 Kotak P3K."), 1;
        if (gInventory[playerid][model] < 1)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[INVENTARIS KOSONG] {FFFFFF}Barang yang kamu pilih tidak tersedia di dalam tas."), 1;

        new oldQuantity = gInventory[playerid][model];
        new oldHunger = gHunger[playerid];
        new oldThirst = gThirst[playerid];
        new bool:needsChanged = (model != 3);
        GetPlayerHealth(playerid, oldHealth);

        // Validate all item-specific conditions before opening the transaction.
        if (model == 1 && oldHunger >= 100)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[KEBUTUHAN TERPENUHI] {FFFFFF}Kondisi lapar karaktermu masih penuh."), 1;
        if (model == 2 && oldThirst >= 100)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[KEBUTUHAN TERPENUHI] {FFFFFF}Kondisi haus karaktermu masih penuh."), 1;
        if (model == 3 && oldHealth >= 100.0)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[KONDISI SEHAT] {FFFFFF}Karaktermu belum membutuhkan kotak P3K."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[INVENTARIS TERTUNDA] {FFFFFF}Database belum siap. Barang tidak digunakan dan tetap tersimpan."), 1;

        new DBResult:itemResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (itemResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI INVENTARIS GAGAL] {FFFFFF}Proses belum dapat dimulai. Silakan coba kembali."), 1;
        db_free_result(itemResult);

        if (model == 1)
        {
            gHunger[playerid] += 30;
            if (gHunger[playerid] > 100) gHunger[playerid] = 100;
        }
        else if (model == 2)
        {
            gThirst[playerid] += 30;
            if (gThirst[playerid] > 100) gThirst[playerid] = 100;
        }
        else
        {
            oldHealth += 35.0;
            if (oldHealth > 100.0) oldHealth = 100.0;
            SetPlayerHealth(playerid, oldHealth);
        }

        gInventory[playerid][model]--;
        if ((needsChanged && !SaveNeeds(playerid)) || !SaveInventoryItem(playerid, model))
        {
            itemResult = db_query(gDatabase, "ROLLBACK");
            if (itemResult != DBResult:0) db_free_result(itemResult);
            gInventory[playerid][model] = oldQuantity;
            gHunger[playerid] = oldHunger;
            gThirst[playerid] = oldThirst;
            SetPlayerHealth(playerid, itemUserHealth);
            UpdatePlayerHUD(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "PENYIMPANAN GAGAL | Barang dikembalikan dan kondisi karakter dipulihkan."), 1;
        }

        itemResult = db_query(gDatabase, "COMMIT");
        if (itemResult == DBResult:0)
        {
            itemResult = db_query(gDatabase, "ROLLBACK");
            if (itemResult != DBResult:0) db_free_result(itemResult);
            gInventory[playerid][model] = oldQuantity;
            gHunger[playerid] = oldHunger;
            gThirst[playerid] = oldThirst;
            SetPlayerHealth(playerid, itemUserHealth);
            UpdatePlayerHUD(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "KONFIRMASI GAGAL | Barang dikembalikan dan kondisi karakter dipulihkan."), 1;
        }
        db_free_result(itemResult);
        UpdatePlayerHUD(playerid);

        if (model == 1)
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KEBUTUHAN DIPULIHKAN] {FFFFFF}Roti dikonsumsi. Tingkat lapar karaktermu meningkat.");
        else if (model == 2)
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KEBUTUHAN DIPULIHKAN] {FFFFFF}Air mineral diminum. Tingkat haus karaktermu meningkat.");
        else
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PERAWATAN BERHASIL] {FFFFFF}Kotak P3K digunakan. Kondisi kesehatan karaktermu membaik.");
        AuditLog(playerid, playerid, "INVENTORY_USE", "Pemain menggunakan barang dari inventory.");
        ShowInventory(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/giveitem", true) || strfind(cmdtext, "/giveitem ", true) == 0)
    {
        if (!gCharacterReady[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan pembuatan karakter terlebih dahulu."), 1;
        if (ParseInts(cmdtext, id, model) < 2 || id < 0 || id >= MAX_PLAYERS ||
            !IsPlayerConnected(id) || !gLoggedIn[id] || !gCharacterReady[id] ||
            id == playerid || model < 1 || model > 3)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "Gunakan: /giveitem ID_PEMAIN ITEMID (1=Roti, 2=Air, 3=P3K)."), 1;
        new Float:senderHealth, Float:receiverHealth;
        GetPlayerHealth(playerid, senderHealth);
        GetPlayerHealth(id, receiverHealth);
        if (senderHealth <= 0.0 || receiverHealth <= 0.0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSFER BARANG DITOLAK] {FFFFFF}Pengirim dan penerima harus dalam kondisi sadar."), 1;
        if (gInventory[playerid][model] < 1)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[INVENTARIS WARGA] {FFFFFF}Barang yang akan diberikan tidak tersedia di tasmu."), 1;
        if (InventoryTotal(id) >= 30)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSFER BARANG DITOLAK] {FFFFFF}Tas penerima sudah mencapai kapasitas maksimal."), 1;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        if (GetPlayerVirtualWorld(playerid) != GetPlayerVirtualWorld(id) ||
            GetPlayerInterior(playerid) != GetPlayerInterior(id) ||
            !IsPlayerInRangeOfPoint(id, 5.0, px, py, pz))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSFER BARANG DITOLAK] {FFFFFF}Penerima harus berada dalam jarak maksimal 5 meter."), 1;
        if (!MoveInventoryItem(playerid, id, model, 1))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSFER BARANG GAGAL] {FFFFFF}Barang dan inventaris dikembalikan ke kondisi semula. Coba lagi."), 1;
        format(msg, sizeof msg, "Kamu memberikan 1 barang ID %d kepada pemain ID %d.", model, id);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        format(msg, sizeof msg, "Kamu menerima 1 barang ID %d dari pemain ID %d.", model, playerid);
        RP_SendClientMessage(id, COLOR_GREEN, msg);
        AuditLog(playerid, id, "INVENTORY_TRANSFER", "Pemain memberikan satu barang kepada pemain lain.");
        return 1;
    }

    if (!strcmp(cmdtext, "/makan", true))
    {
        if (gHunger[playerid] >= 100)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[KEBUTUHAN WARGA] {FFFFFF}Kondisi lapar masih penuh. Kamu belum perlu makan."), 1;
        if (gCash[playerid] < 50)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN MAKANAN] {FFFFFF}Uang tunai tidak cukup. Harga makanan adalah $50."), 1;
        new oldCash = gCash[playerid], oldHunger = gHunger[playerid];
        new DBResult:foodTransaction = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (foodTransaction == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database sedang sibuk. Pembelian makanan belum diproses."), 1;
        db_free_result(foodTransaction);
        gCash[playerid] -= 50;
        gHunger[playerid] += 35;
        if (gHunger[playerid] > 100) gHunger[playerid] = 100;
        if (!SaveAccount(playerid))
        {
            foodTransaction = db_query(gDatabase, "ROLLBACK");
            if (foodTransaction != DBResult:0) db_free_result(foodTransaction);
            gCash[playerid] = oldCash;
            gHunger[playerid] = oldHunger;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi gagal disimpan. Uang dan kondisi dipulihkan; coba lagi."), 1;
        }
        foodTransaction = db_query(gDatabase, "COMMIT");
        if (foodTransaction == DBResult:0)
        {
            foodTransaction = db_query(gDatabase, "ROLLBACK");
            if (foodTransaction != DBResult:0) db_free_result(foodTransaction);
            gCash[playerid] = oldCash;
            gHunger[playerid] = oldHunger;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Konfirmasi pembelian gagal. Uang dan kondisi dipulihkan."), 1;
        }
        db_free_result(foodTransaction);
        SyncMoney(playerid);
        AuditLog(playerid, playerid, "NEEDS_EAT", "Membeli makanan seharga 50.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "PEMBELIAN BERHASIL | Makanan dikonsumsi. Tingkat lapar bertambah.");
        return 1;
    }
    if (!strcmp(cmdtext, "/minum", true))
    {
        if (gThirst[playerid] >= 100)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[KEBUTUHAN WARGA] {FFFFFF}Kondisi haus masih terpenuhi. Kamu belum perlu minum."), 1;
        if (gCash[playerid] < 25)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN MINUMAN] {FFFFFF}Uang tunai tidak cukup. Harga minuman adalah $25."), 1;
        new oldCash = gCash[playerid], oldThirst = gThirst[playerid];
        new DBResult:drinkTransaction = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (drinkTransaction == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database sedang sibuk. Pembelian minuman belum diproses."), 1;
        db_free_result(drinkTransaction);
        gCash[playerid] -= 25;
        gThirst[playerid] += 35;
        if (gThirst[playerid] > 100) gThirst[playerid] = 100;
        if (!SaveAccount(playerid))
        {
            drinkTransaction = db_query(gDatabase, "ROLLBACK");
            if (drinkTransaction != DBResult:0) db_free_result(drinkTransaction);
            gCash[playerid] = oldCash;
            gThirst[playerid] = oldThirst;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi gagal disimpan. Uang dan kondisi dipulihkan; coba lagi."), 1;
        }
        drinkTransaction = db_query(gDatabase, "COMMIT");
        if (drinkTransaction == DBResult:0)
        {
            drinkTransaction = db_query(gDatabase, "ROLLBACK");
            if (drinkTransaction != DBResult:0) db_free_result(drinkTransaction);
            gCash[playerid] = oldCash;
            gThirst[playerid] = oldThirst;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Konfirmasi pembelian gagal. Uang dan kondisi dipulihkan."), 1;
        }
        db_free_result(drinkTransaction);
        SyncMoney(playerid);
        AuditLog(playerid, playerid, "NEEDS_DRINK", "Membeli minuman seharga 25.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "PEMBELIAN BERHASIL | Minuman dikonsumsi. Tingkat haus bertambah.");
        return 1;
    }
    if (!strcmp(cmdtext, "/deposit", true) || strfind(cmdtext, "/deposit ", true) == 0)
    {
        amount = ParseCommandInteger(cmdtext, 100);
        if (amount < 1 || amount > 100000000)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[LAYANAN BANK] {FFFFFF}Format setor: /deposit JUMLAH\n{B8C9DC}Setoran default $100 | Batas saldo rekening $100.000.000."), 1;
        if (gCash[playerid] < amount)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[SETORAN DITOLAK] {FFFFFF}Uang tunai tidak mencukupi untuk jumlah setoran tersebut."), 1;
        if (gBank[playerid] > 100000000 - amount)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[BATAS REKENING] {FFFFFF}Setoran melebihi kapasitas maksimum saldo bank $100.000.000."), 1;
        new oldCash = gCash[playerid], oldBank = gBank[playerid];
        gCash[playerid] -= amount;
        gBank[playerid] += amount;
        SyncMoney(playerid);
        if (!CommitMoneyChange(playerid, oldCash, oldBank))
            return RP_SendClientMessage(playerid, COLOR_RED, "TRANSAKSI GAGAL | Setoran tidak tersimpan. Saldo telah dipulihkan; silakan coba kembali."), 1;
        format(msg, sizeof msg, "SETORAN BERHASIL | Dana masuk: $%d. Saldo rekening sekarang: $%d.", amount, gBank[playerid]);
        AuditLog(playerid, playerid, "BANK_DEPOSIT", msg);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/withdraw", true) || strfind(cmdtext, "/withdraw ", true) == 0)
    {
        amount = ParseCommandInteger(cmdtext, 100);
        if (amount < 1 || amount > 100000000)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[LAYANAN BANK] {FFFFFF}Format tarik tunai: /withdraw JUMLAH\n{B8C9DC}Penarikan default $100 | Batas uang tunai $100.000.000."), 1;
        if (gBank[playerid] < amount)
            return RP_SendClientMessage(playerid, COLOR_RED, "PENARIKAN DITOLAK | Saldo rekening tidak mencukupi untuk jumlah tersebut."), 1;
        if (gCash[playerid] > 100000000 - amount)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[BATAS DOMPET] {FFFFFF}Penarikan melebihi kapasitas maksimum uang tunai $100.000.000."), 1;
        new oldCash = gCash[playerid], oldBank = gBank[playerid];
        gBank[playerid] -= amount;
        gCash[playerid] += amount;
        SyncMoney(playerid);
        if (!CommitMoneyChange(playerid, oldCash, oldBank))
            return RP_SendClientMessage(playerid, COLOR_RED, "TRANSAKSI GAGAL | Penarikan tidak tersimpan. Saldo telah dipulihkan; silakan coba kembali."), 1;
        format(msg, sizeof msg, "PENARIKAN BERHASIL | Dana diterima: $%d. Uang tunai sekarang: $%d.", amount, gCash[playerid]);
        AuditLog(playerid, playerid, "BANK_WITHDRAW", msg);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/pay", true) || strfind(cmdtext, "/pay ", true) == 0)
    {
        if (ParseInts(cmdtext, id, amount) < 2 || id < 0 || id >= MAX_PLAYERS ||
            !IsPlayerConnected(id) || !gLoggedIn[id] || !gCharacterReady[id] ||
            id == playerid || amount < 1 || amount > 100000000)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[TRANSFER WARGA] {FFFFFF}Format: /pay ID JUMLAH\n{B8C9DC}Penerima harus online dan berada dalam jangkauan."), 1;
        if (!gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan pembuatan karakter terlebih dahulu."), 1;
        if (amount > gCash[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSFER DITOLAK] {FFFFFF}Uang tunai kamu tidak mencukupi untuk transaksi ini."), 1;
        if (gCash[id] > 100000000 - amount)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSFER DITOLAK] {FFFFFF}Dompet penerima sudah mencapai batas maksimum."), 1;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        if (!IsPlayerInRangeOfPoint(id, 5.0, px, py, pz))
            return RP_SendClientMessage(playerid, COLOR_RED, "Penerima harus berada dalam jarak 5 meter."), 1;
        if (!TransferCashSafely(playerid, id, amount))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI GAGAL] {FFFFFF}Transfer dibatalkan. Saldo kedua pemain telah dipulihkan."), 1;
        format(msg, sizeof msg, "TRANSFER BERHASIL | Kamu mengirim $%d kepada warga ID %d.", amount, id);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        format(msg, sizeof msg, "DANA DITERIMA | Kamu menerima $%d dari warga ID %d.", amount, playerid);
        RP_SendClientMessage(id, COLOR_GREEN, msg);
        format(msg, sizeof msg, "Transfer tunai $%d dari ID %d ke ID %d.", amount, playerid, id);
        AuditLog(playerid, id, "PLAYER_CASH_TRANSFER", msg);
        return 1;
    }

    if (!strcmp(cmdtext, "/kerja", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan login dan karakter terlebih dahulu."), 1;
        if (gJailMinutes[playerid] > 0 || gLicenseTestStage[playerid] > 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Tidak dapat memilih pekerjaan saat ditahan atau mengikuti ujian SIM."), 1;
        if (gJobStage[playerid] > 0)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "Shift masih aktif. Selesaikan atau gunakan /batalkerja sebelum mengganti pekerjaan."), 1;
        ShowPlayerDialog(playerid, DIALOG_JOB, DIALOG_STYLE_LIST, "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}PUSAT KARIER",
            "{49D8BA}01  {FFFFFF}KURIR              {6FE1A5}|  UPAH $350\n{70C8F0}02  {FFFFFF}SUPIR BUS          {6FE1A5}|  UPAH $400\n{E8C477}03  {FFFFFF}PEKERJA UMUM       {6FE1A5}|  UPAH $250", "PILIH", "BATAL");
        return 1;
    }
    if (!strcmp(cmdtext, "/kerjastatus", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan login dan karakter terlebih dahulu."), 1;
        new jobName[24], statusLine[144];
        if (gJob[playerid] == 1) format(jobName, sizeof jobName, "Kurir");
        else if (gJob[playerid] == 2) format(jobName, sizeof jobName, "Supir Bus");
        else if (gJob[playerid] == 3) format(jobName, sizeof jobName, "Pekerja Umum");
        else format(jobName, sizeof jobName, "Belum dipilih");
        if (gJobStage[playerid] > 0)
            format(statusLine, sizeof statusLine, "Pekerjaan: %s | SHIFT AKTIF | Checkpoint %d/4", jobName, gJobStage[playerid]);
        else
            format(statusLine, sizeof statusLine, "Pekerjaan: %s | SHIFT TIDAK AKTIF", jobName);
        RP_SendClientMessage(playerid, COLOR_YELLOW, "=== PUSAT KARIER | STATUS PEKERJAAN ===");
        RP_SendClientMessage(playerid, COLOR_WHITE, statusLine);
        RP_SendClientMessage(playerid, COLOR_WHITE, "SISTEM PENGUPAHAN | Upah diberikan setiap checkpoint setelah transaksi tersimpan.");
        return 1;
    }
    if (!strcmp(cmdtext, "/berhentikerja", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan login dan karakter terlebih dahulu."), 1;
        if (gJob[playerid] == 0)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "STATUS KARIER | Kamu belum memilih pekerjaan. Gunakan /kerja untuk melihat lowongan."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Pengunduran diri dibatalkan."), 1;
        new DBResult:resignTxn = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (resignTxn == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "SISTEM KARIER | Database sedang sibuk. Pengunduran diri belum diproses."), 1;
        db_free_result(resignTxn);
        new oldJob = gJob[playerid];
        gJob[playerid] = 0;
        if (!SaveAccount(playerid))
        {
            resignTxn = db_query(gDatabase, "ROLLBACK");
            if (resignTxn != DBResult:0) db_free_result(resignTxn);
            gJob[playerid] = oldJob;
            return RP_SendClientMessage(playerid, COLOR_RED, "TRANSAKSI GAGAL | Pengunduran diri tidak tersimpan. Pekerjaan sebelumnya telah dipulihkan."), 1;
        }
        resignTxn = db_query(gDatabase, "COMMIT");
        if (resignTxn == DBResult:0)
        {
            resignTxn = db_query(gDatabase, "ROLLBACK");
            if (resignTxn != DBResult:0) db_free_result(resignTxn);
            gJob[playerid] = oldJob;
            return RP_SendClientMessage(playerid, COLOR_RED, "VERIFIKASI GAGAL | Perubahan karier dibatalkan dan pekerjaan sebelumnya dipulihkan."), 1;
        }
        db_free_result(resignTxn);
        if (gJobStage[playerid] > 0) CancelJobRoute(playerid);
        RP_SendClientMessage(playerid, COLOR_GREEN, "KARIER DIPERBARUI | Kamu telah berhenti dari pekerjaan. Gunakan /kerja untuk memilih karier baru.");
        AuditLog(playerid, playerid, "JOB_RESIGNED", "Pemain mengundurkan diri dari pekerjaan.");
        return 1;
    }
    if (!strcmp(cmdtext, "/ambilgaji", true))
    {
        if (gJobStage[playerid] > 0)
        {
            format(msg, sizeof msg, "Rute aktif: checkpoint %d/4. Upah dibayar setelah tiap tujuan.", gJobStage[playerid]);
            return RP_SendClientMessage(playerid, COLOR_YELLOW, msg), 1;
        }
        StartJobRoute(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/batalkerja", true))
    {
        CancelJobRoute(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/applypolice", true)) model = 1;
    else if (!strcmp(cmdtext, "/applyems", true)) model = 2;
    else if (!strcmp(cmdtext, "/applymechanic", true)) model = 3;
    else model = -1;
    if (model != -1)
    {
        if (gFaction[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENGAJUAN ORGANISASI] {FFFFFF}Karakter ini sudah menjadi anggota fraksi."), 1;
        SafeName(playerid, name, sizeof name);
        format(query, sizeof query,
            "INSERT OR REPLACE INTO rp_faction_apps (name,faction,status,submitted_at) VALUES ('%s',%d,0,datetime('now','localtime'))",
            name, model);
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENGAJUAN ORGANISASI] {FFFFFF}Database belum siap. Permohonan belum dikirim."), 1;
        new DBResult:application = db_query(gDatabase, query);
        if (application == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENGAJUAN ORGANISASI] {FFFFFF}Permohonan gagal disimpan. Silakan coba kembali."), 1;
        db_free_result(application);
        if (model == 1) format(msg, sizeof msg, "{49D8BA}[PENGAJUAN TERKIRIM] {FFFFFF}Permohonan bergabung dengan Polisi berhasil dikirim untuk ditinjau.");
        else if (model == 2) format(msg, sizeof msg, "{49D8BA}[PENGAJUAN TERKIRIM] {FFFFFF}Permohonan bergabung dengan EMS berhasil dikirim untuk ditinjau.");
        else format(msg, sizeof msg, "{49D8BA}[PENGAJUAN TERKIRIM] {FFFFFF}Permohonan bergabung dengan Mekanik berhasil dikirim untuk ditinjau.");
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        for (new admin; admin < MAX_PLAYERS; admin++)
            if (IsPlayerConnected(admin) && gLoggedIn[admin] && gAdminLevel[admin] >= 3)
                RP_SendClientMessage(admin, COLOR_YELLOW, "{E8C477}[PANEL ADMIN] {FFFFFF}Permohonan organisasi baru masuk. Gunakan /factionapps untuk meninjau.");
        AuditLog(playerid, playerid, "FACTION_APPLICATION_SUBMITTED", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/factionstatus", true))
    {
        SafeName(playerid, name, sizeof name);
        format(query, sizeof query, "SELECT faction,status,submitted_at FROM rp_faction_apps WHERE name='%s' LIMIT 1", name);
        new DBResult:statusRow = db_query(gDatabase, query);
        if (statusRow == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATUS ORGANISASI] {FFFFFF}Database belum dapat membaca status permohonanmu."), 1;
        if (!db_num_rows(statusRow))
        {
            db_free_result(statusRow);
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[STATUS ORGANISASI] {FFFFFF}Belum ada permohonan organisasi yang tercatat atas namamu."), 1;
        }
        new requestedFaction = db_get_field_assoc_int(statusRow, "faction");
        new applicationStatus = db_get_field_assoc_int(statusRow, "status");
        new submittedAt[32], factionLabel[16];
        db_get_field_assoc(statusRow, "submitted_at", submittedAt, sizeof submittedAt);
        db_free_result(statusRow);
        if (requestedFaction == 1) format(factionLabel, sizeof factionLabel, "Polisi");
        else if (requestedFaction == 2) format(factionLabel, sizeof factionLabel, "EMS");
        else format(factionLabel, sizeof factionLabel, "Mekanik");
        if (applicationStatus == 0)
            format(msg, sizeof msg, "{E8C477}[STATUS PENGAJUAN] {FFFFFF}%s: MENUNGGU TINJAUAN | Dikirim: %s", factionLabel, submittedAt);
        else if (applicationStatus == 1)
            format(msg, sizeof msg, "{49D8BA}[PENGAJUAN DISETUJUI] {FFFFFF}%s | Tanggal pengajuan: %s", factionLabel, submittedAt);
        else
            format(msg, sizeof msg, "{E8C477}[PENGAJUAN DITOLAK] {FFFFFF}%s | Tanggal pengajuan: %s", factionLabel, submittedAt);
        RP_SendClientMessage(playerid, COLOR_YELLOW, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/cancelfactionapp", true))
    {
        SafeName(playerid, name, sizeof name);
        format(query, sizeof query, "SELECT name FROM rp_faction_apps WHERE name='%s' AND status=0 LIMIT 1", name);
        new DBResult:pendingRow = db_query(gDatabase, query);
        if (pendingRow == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENGAJUAN ORGANISASI] {FFFFFF}Database gagal memeriksa permohonan yang masih menunggu."), 1;
        new hasPending = db_num_rows(pendingRow);
        db_free_result(pendingRow);
        if (!hasPending)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[PENGAJUAN ORGANISASI] {FFFFFF}Tidak ada permohonan tertunda yang dapat dibatalkan."), 1;
        format(query, sizeof query, "DELETE FROM rp_faction_apps WHERE name='%s' AND status=0", name);
        new DBResult:cancelResult = db_query(gDatabase, query);
        if (cancelResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENGAJUAN ORGANISASI] {FFFFFF}Pembatalan gagal disimpan. Permohonanmu belum berubah."), 1;
        db_free_result(cancelResult);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PENGAJUAN DIBATALKAN] {FFFFFF}Permohonan organisasi berhasil dibatalkan.");
        AuditLog(playerid, playerid, "FACTION_APPLICATION_CANCELLED", "Pemain membatalkan permohonan fraksi yang menunggu.");
        return 1;
    }
    if (!strcmp(cmdtext, "/duty", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Selesaikan login dan karakter terlebih dahulu."), 1;
        if (gFaction[playerid] < 1 || gFaction[playerid] > 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ORGANISASI] {FFFFFF}Karakter ini belum terdaftar sebagai anggota fraksi."), 1;
        if (!gOnDuty[playerid] && (gJailMinutes[playerid] > 0 || gLicenseTestStage[playerid] > 0 || gJobStage[playerid] > 0))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERSIAPAN DINAS] {FFFFFF}Selesaikan status tahanan, ujian SIM, atau shift pekerjaan sebelum bertugas."), 1;
        if (gOnDuty[playerid] && gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATUS DINAS] {FFFFFF}Database tidak tersedia. Tetap ON DUTY sampai pelepasan penugasan dapat disimpan."), 1;
        gOnDuty[playerid] = !gOnDuty[playerid];
        if (gOnDuty[playerid])
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[STATUS DINAS] {FFFFFF}Kamu sekarang ON DUTY. Tugas organisasi telah aktif.");
        else
        {
            new bool:allTicketsReleased = true;
            for (new caller = 0; caller < MAX_PLAYERS; caller++)
            {
                if (gEmergencyCallActive[caller] && gEmergencyAssignedTo[caller] == playerid)
                {
                    RemovePlayerMapIcon(playerid, 50);
                    gEmergencyGPSCaller[playerid] = INVALID_PLAYER_ID;
                    gEmergencyAssignedTo[caller] = INVALID_PLAYER_ID;
                    new bool:ticketReleased = ReleaseEmergencyTicketDB(gEmergencyTicket[caller]);
                    if (!ticketReleased)
                    {
                        allTicketsReleased = false;
                        printf("[RP-DISPATCH] Gagal memverifikasi pelepasan tiket %d saat petugas mengakhiri duty.", gEmergencyTicket[caller]);
                    }
                    if (IsPlayerConnected(caller))
                    {
                        if (ticketReleased)
                            RP_SendClientMessage(caller, COLOR_YELLOW, "{E8C477}[DISPATCH] {FFFFFF}Petugas mengakhiri duty. Laporan daruratmu tersedia bagi petugas lain.");
                        else
                            RP_SendClientMessage(caller, COLOR_RED, "{E8C477}[DISPATCH] {FFFFFF}Petugas mengakhiri duty, tetapi status laporan masih disinkronkan. Hubungi admin bila belum berubah.");
                    }
                }
            }
            if (gDatabase != DB:0)
            {
                new offDutyResponder[MAX_PLAYER_NAME + 1];
                SafeName(playerid, offDutyResponder, sizeof offDutyResponder);
                if (!ReleaseTicketsForResponder(offDutyResponder))
                {
                    allTicketsReleased = false;
                    printf("[RP-DISPATCH] Gagal melepas penugasan tersisa untuk petugas %s saat OFF DUTY.", offDutyResponder);
                }
            }
            if (allTicketsReleased)
                RP_SendClientMessage(playerid, COLOR_GREEN, "{E8C477}[STATUS DINAS] {FFFFFF}Kamu sekarang OFF DUTY. Penugasan laporan darurat telah dilepas.");
            else
                RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[STATUS DINAS] {FFFFFF}Kamu sekarang OFF DUTY, tetapi sebagian tiket belum tersinkron. Periksa log dan lakukan pemulihan.");
        }
        return 1;
    }
    if (strfind(cmdtext, "/setfrank ", true) == 0)
    {
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || amount < 1 || amount > 5)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MANAJEMEN PANGKAT] {FFFFFF}Format: /setfrank ID RANK (1-5). "), 1;
        if (gFaction[playerid] < 1 || gFaction[playerid] > 3 || gFaction[id] != gFaction[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN PANGKAT] {FFFFFF}Pemain tujuan harus menjadi anggota organisasimu."), 1;
        if (gAdminLevel[playerid] < 4 && gFactionRank[playerid] != 5)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI PANGKAT] {FFFFFF}Aksi ini hanya untuk pimpinan organisasi atau admin level 4+."), 1;
        if (gAdminLevel[playerid] < 4 && (id == playerid || amount >= gFactionRank[playerid]))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI PANGKAT] {FFFFFF}Kamu hanya dapat menetapkan pangkat yang lebih rendah dari pangkatmu."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN PANGKAT] {FFFFFF}Database tidak tersedia. Perubahan pangkat dibatalkan."), 1;
        SafeName(id, targetName, sizeof targetName);
        format(query, sizeof query, "INSERT OR REPLACE INTO rp_faction_ranks (name,faction,rank,updated_at) VALUES ('%s',%d,%d,datetime('now','localtime'))",
            targetName, gFaction[id], amount);
        new DBResult:rankResult = db_query(gDatabase, query);
        if (rankResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN PANGKAT] {FFFFFF}Perubahan gagal disimpan. Pangkat tidak diperbarui."), 1;
        db_free_result(rankResult);
        gFactionRank[id] = amount;
        format(msg, sizeof msg, "{49D8BA}[PANGKAT DIPERBARUI] {FFFFFF}%s sekarang memiliki pangkat organisasi level %d.", targetName, amount);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        RP_SendClientMessage(id, COLOR_YELLOW, msg);
        AuditLog(playerid, id, "FACTION_RANK_CHANGED", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/factionhistory", true))
    {
        if (gFaction[playerid] < 1 || gFaction[playerid] > 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES ORGANISASI] {FFFFFF}Karakter ini belum terdaftar sebagai anggota organisasi."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[RIWAYAT ORGANISASI] {FFFFFF}Database riwayat belum tersedia. Silakan coba lagi nanti."), 1;
        new historyQuery[320], historyLine[190], actorName[MAX_PLAYER_NAME + 1], targetHistory[MAX_PLAYER_NAME + 1];
        format(historyQuery, sizeof historyQuery,
            "SELECT event_time,actor,target,action,details FROM server_audit WHERE action LIKE 'FACTION_%%' ORDER BY id DESC LIMIT 5");
        new DBResult:historyRows = db_query(gDatabase, historyQuery);
        if (historyRows == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[RIWAYAT ORGANISASI] {FFFFFF}Aktivitas organisasi belum dapat dimuat."), 1;
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}PUSAT ORGANISASI {E8C477}| {FFFFFF}RIWAYAT AKTIVITAS TERBARU");
        if (!db_num_rows(historyRows))
            RP_SendClientMessage(playerid, COLOR_WHITE, "{B8C9DC}Belum ada aktivitas organisasi yang tercatat.");
        else
        {
            do
            {
                new eventTime[32], actionName[40], detailText[100];
                db_get_field_assoc(historyRows, "event_time", eventTime, sizeof eventTime);
                db_get_field_assoc(historyRows, "actor", actorName, sizeof actorName);
                db_get_field_assoc(historyRows, "target", targetHistory, sizeof targetHistory);
                db_get_field_assoc(historyRows, "action", actionName, sizeof actionName);
                db_get_field_assoc(historyRows, "details", detailText, sizeof detailText);
                format(historyLine, sizeof historyLine, "%s | %s -> %s | %s", eventTime, actorName, targetHistory, actionName);
                RP_SendClientMessage(playerid, COLOR_WHITE, historyLine);
                format(historyLine, sizeof historyLine, "  %s", detailText);
                RP_SendClientMessage(playerid, COLOR_YELLOW, historyLine);
            }
            while (db_next_row(historyRows));
        }
        db_free_result(historyRows);
        return 1;
    }
    if (!strcmp(cmdtext, "/faction", true))
    {
        new factionName[16], dutyName[20], factionText[420];
        if (gFaction[playerid] == 1) format(factionName, sizeof factionName, "Kepolisian");
        else if (gFaction[playerid] == 2) format(factionName, sizeof factionName, "EMS");
        else if (gFaction[playerid] == 3) format(factionName, sizeof factionName, "Mekanik");
        else format(factionName, sizeof factionName, "Warga Sipil");
        if (gOnDuty[playerid]) format(dutyName, sizeof dutyName, "SEDANG BERTUGAS");
        else format(dutyName, sizeof dutyName, "TIDAK BERTUGAS");

        if (gFaction[playerid] >= 1 && gFaction[playerid] <= 3)
            format(factionText, sizeof factionText,
                "{49D8BA}STATUS KEANGGOTAAN\n{FFFFFF}Organisasi: {E8C477}%s\n{FFFFFF}Pangkat: {E8C477}%d / 5\n{FFFFFF}Status: {72E0B0}%s\n\n{49D8BA}LAYANAN ANGGOTA\n{FFFFFF}/factionmembers - Daftar anggota online\n/f PESAN - Radio organisasi\n\n{B8C9DC}Gunakan radio hanya untuk komunikasi tugas organisasi.",
                factionName, gFactionRank[playerid], dutyName);
        else
            format(factionText, sizeof factionText,
                "{49D8BA}STATUS WARGA\n{FFFFFF}Keanggotaan: {E8C477}%s\n\n{49D8BA}PILIHAN ORGANISASI\n{FFFFFF}/applypolice - Ajukan ke Kepolisian\n/applyems - Ajukan ke EMS\n/applymechanic - Ajukan ke Mekanik\n\n{49D8BA}STATUS PENGAJUAN\n{FFFFFF}/factionstatus - Periksa permohonan\n/cancelfactionapp - Batalkan permohonan\n\n{B8C9DC}Penerimaan anggota mengikuti peninjauan petugas.",
                factionName);
        ShowRPInfoPanel(playerid, "PUSAT ORGANISASI", factionText);
        return 1;
    }
    if (!strcmp(cmdtext, "/factionmembers", true))
    {
        new memberCount, onlineCount, memberName[MAX_PLAYER_NAME + 1], factionName[16], dutyName[12], memberLine[96];
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}DIREKTORI ORGANISASI {E8C477}| {FFFFFF}ANGGOTA ONLINE");
        for (new member = 0; member < MAX_PLAYERS; member++)
        {
            if (!IsPlayerConnected(member) || !gLoggedIn[member] || !gCharacterReady[member])
                continue;
            onlineCount++;
            if (gFaction[member] < 1 || gFaction[member] > 3)
                continue;
            GetPlayerName(member, memberName, sizeof memberName);
            if (gFaction[member] == 1) format(factionName, sizeof factionName, "Polisi");
            else if (gFaction[member] == 2) format(factionName, sizeof factionName, "EMS");
            else format(factionName, sizeof factionName, "Mekanik");
            if (gOnDuty[member]) format(dutyName, sizeof dutyName, "ON DUTY");
            else format(dutyName, sizeof dutyName, "OFF DUTY");
            format(memberLine, sizeof memberLine, "%s | %s | %s", memberName, factionName, dutyName);
            RP_SendClientMessage(playerid, COLOR_WHITE, memberLine);
            memberCount++;
        }
        if (!memberCount)
            RP_SendClientMessage(playerid, COLOR_WHITE, "{B8C9DC}Belum ada anggota organisasi yang online saat ini.");
        format(memberLine, sizeof memberLine, "{49D8BA}[DIREKTORI ORGANISASI] {FFFFFF}Karakter online: %d | Anggota organisasi online: %d", onlineCount, memberCount);
        RP_SendClientMessage(playerid, COLOR_GREEN, memberLine);
        return 1;
    }
    if (strfind(cmdtext, "/callinfo ", true) == 0)
    {
        if (strlen(cmdtext) <= 10)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PUSAT KOMANDO] {FFFFFF}Format: /callinfo NOMOR_TIKET untuk melihat rincian laporan."), 1;
        new ticket = strval(cmdtext[10]), callInfoQuery[320];
        if (ticket <= 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[NOMOR TIKET] {FFFFFF}Nomor laporan tidak valid. Periksa kembali ID tiket."), 1;
        format(callInfoQuery, sizeof callInfoQuery,
            "SELECT caller,responder,call_type,description,x,y,z,status,created_at,closed_at FROM rp_emergency_calls WHERE ticket=%d LIMIT 1",
            ticket);
        new DBResult:info = db_query(gDatabase, callInfoQuery);
        if (info == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KOMANDO] {FFFFFF}Detail tiket belum dapat dimuat karena gangguan database."), 1;
        if (!db_num_rows(info))
        {
            db_free_result(info);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KOMANDO] {FFFFFF}Laporan tidak ditemukan atau sudah tidak tersedia."), 1;
        }
        new callerName[MAX_PLAYER_NAME + 1], responderName[MAX_PLAYER_NAME + 1];
        new description[128], createdAt[32], closedAt[32], line[190];
        new callType = db_get_field_assoc_int(info, "call_type");
        new status = db_get_field_assoc_int(info, "status");
        new Float:callX = db_get_field_assoc_float(info, "x");
        new Float:callY = db_get_field_assoc_float(info, "y");
        new Float:callZ = db_get_field_assoc_float(info, "z");
        db_get_field_assoc(info, "caller", callerName, sizeof callerName);
        db_get_field_assoc(info, "responder", responderName, sizeof responderName);
        db_get_field_assoc(info, "description", description, sizeof description);
        db_get_field_assoc(info, "created_at", createdAt, sizeof createdAt);
        db_get_field_assoc(info, "closed_at", closedAt, sizeof closedAt);
        db_free_result(info);

        new viewerName[MAX_PLAYER_NAME + 1];
        SafeName(playerid, viewerName, sizeof viewerName);
        if (strcmp(viewerName, callerName, true) && strcmp(viewerName, responderName, true) &&
            gAdminLevel[playerid] < 3 &&
            !((callType == 911 && gFaction[playerid] == 1 && gOnDuty[playerid]) ||
              (callType == 112 && gFaction[playerid] == 2 && gOnDuty[playerid])))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES DITOLAK] {FFFFFF}Kamu tidak memiliki izin untuk melihat rincian tiket ini."), 1;

        RP_SendClientMessage(playerid, COLOR_YELLOW, "=== PUSAT KOMANDO | DETAIL TIKET ===");
        new callTypeLabel[16];
        if (callType == 911) format(callTypeLabel, sizeof callTypeLabel, "911 POLISI");
        else format(callTypeLabel, sizeof callTypeLabel, "112 EMS");
        new statusLabel[12];
        if (status) format(statusLabel, sizeof statusLabel, "AKTIF");
        else format(statusLabel, sizeof statusLabel, "SELESAI");
        format(line, sizeof line, "Tiket #%d | %s | %s", ticket, callTypeLabel, statusLabel);
        RP_SendClientMessage(playerid, COLOR_WHITE, line);
        if (strlen(responderName))
            format(line, sizeof line, "{49D8BA}Pelapor: %s | Petugas: %s", callerName, responderName);
        else
            format(line, sizeof line, "{E8C477}Pelapor: %s | Petugas: Belum ditugaskan", callerName);
        RP_SendClientMessage(playerid, COLOR_WHITE, line);
        format(line, sizeof line, "Keterangan: %s", description);
        RP_SendClientMessage(playerid, COLOR_WHITE, line);
        format(line, sizeof line, "Lokasi: %.1f, %.1f, %.1f", callX, callY, callZ);
        RP_SendClientMessage(playerid, COLOR_WHITE, line);
        format(line, sizeof line, "{B8C9DC}Waktu laporan: %s", createdAt);
        RP_SendClientMessage(playerid, COLOR_YELLOW, line);
        if (!status && strlen(closedAt))
        {
            format(line, sizeof line, "{B8C9DC}Waktu penyelesaian: %s", closedAt);
            RP_SendClientMessage(playerid, COLOR_YELLOW, line);
        }
        return 1;
    }
    if (!strcmp(cmdtext, "/calls", true))
    {
        if ((gFaction[playerid] != 1 && gFaction[playerid] != 2) || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES PUSAT KOMANDO] {FFFFFF}Daftar panggilan hanya tersedia bagi Polisi dan EMS yang sedang ON DUTY."), 1;
        new callLine[220], callerName[MAX_PLAYER_NAME + 1], responderName[MAX_PLAYER_NAME + 1], description[128], count;
        new requiredCallType = (gFaction[playerid] == 1) ? 911 : 112;
        if (requiredCallType == 911)
            RP_SendClientMessage(playerid, COLOR_YELLOW, "=== PUSAT KOMANDO POLISI | 911 AKTIF ===");
        else
            RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}PUSAT KOMANDO MEDIS {E8C477}| {FFFFFF}LAYANAN 112 AKTIF");
        new callsQuery[256];
        format(callsQuery, sizeof callsQuery, "SELECT ticket,caller,responder,call_type,description FROM rp_emergency_calls WHERE status=1 AND call_type=%d ORDER BY ticket DESC LIMIT 15", requiredCallType);
        new DBResult:callRows = db_query(gDatabase, callsQuery);
        if (callRows == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[SISTEM DISPATCH] {FFFFFF}Data panggilan belum dapat dimuat. Silakan coba kembali."), 1;
        if (db_num_rows(callRows))
        {
            do
            {
                db_get_field_assoc(callRows, "caller", callerName, sizeof callerName);
                db_get_field_assoc(callRows, "responder", responderName, sizeof responderName);
                db_get_field_assoc(callRows, "description", description, sizeof description);
                new callTypeLabel[5];
                if (db_get_field_assoc_int(callRows, "call_type") == 911)
                    format(callTypeLabel, sizeof callTypeLabel, "911");
                else
                    format(callTypeLabel, sizeof callTypeLabel, "112");
                if (strlen(responderName))
                    format(callLine, sizeof callLine, "#%d | %s | %s | PETUGAS %s", db_get_field_assoc_int(callRows, "ticket"),
                        callTypeLabel, callerName, responderName);
                else
                    format(callLine, sizeof callLine, "#%d | %s | %s | BELUM DITANGANI", db_get_field_assoc_int(callRows, "ticket"),
                        callTypeLabel, callerName);
                RP_SendClientMessage(playerid, COLOR_WHITE, callLine);
                format(callLine, sizeof callLine, "Keterangan: %s", description);
                RP_SendClientMessage(playerid, COLOR_YELLOW, callLine);
                count++;
            }
            while (db_next_row(callRows) && count < 15);
        }
        db_free_result(callRows);
        if (!count) RP_SendClientMessage(playerid, COLOR_WHITE, "{A4B7C1}[DISPATCH MEDIS] {FFFFFF}Belum ada panggilan darurat aktif untuk unit EMS-mu.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[TINDAKAN PETUGAS] {FFFFFF}Gunakan /respond NOMOR_TIKET untuk mengambil penugasan laporan.");
        return 1;
    }
    if (strfind(cmdtext, "/respond ", true) == 0)
    {
        if ((gFaction[playerid] != 1 && gFaction[playerid] != 2) || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES DISPATCH] {FFFFFF}Hanya Polisi dan EMS yang sedang ON DUTY dapat mengambil laporan."), 1;
        if (strlen(cmdtext) <= 9)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[RESPONS PETUGAS] {FFFFFF}Format: /respond NOMOR_TIKET untuk mengambil laporan."), 1;
        new ticket = strval(cmdtext[9]), responseQuery[512], callerName[MAX_PLAYER_NAME + 1], existingResponder[MAX_PLAYER_NAME + 1];
        new Float:callX, Float:callY, Float:callZ, callType, description[128], status;
        if (ticket <= 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Nomor tiket tidak valid."), 1;

        // Satu petugas hanya boleh memegang satu tiket aktif agar GPS tidak saling menimpa.
        new safeResponderCheck[MAX_PLAYER_NAME + 1], assignmentQuery[256];
        SafeName(playerid, safeResponderCheck, sizeof safeResponderCheck);
        format(assignmentQuery, sizeof assignmentQuery,
            "SELECT COUNT(*) AS total FROM rp_emergency_calls WHERE status=1 AND responder='%s'",
            safeResponderCheck);
        new DBResult:assignmentResult = db_query(gDatabase, assignmentQuery);
        if (assignmentResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENUGASAN DITAHAN] {FFFFFF}Status tugas aktif gagal diperiksa. Tiket tidak diambil."), 1;
        new activeAssignments;
        if (db_num_rows(assignmentResult))
            activeAssignments = db_get_field_assoc_int(assignmentResult, "total");
        db_free_result(assignmentResult);
        if (activeAssignments > 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENUGASAN AKTIF] {FFFFFF}Selesaikan tiket melalui /closecall NOMOR_TIKET atau akhiri duty sebelum menerima laporan baru."), 1;

        format(responseQuery, sizeof responseQuery, "SELECT caller,responder,call_type,description,x,y,z,status FROM rp_emergency_calls WHERE ticket=%d LIMIT 1", ticket);
        new DBResult:callRow = db_query(gDatabase, responseQuery);
        if (callRow == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT KOMANDO] {FFFFFF}Database gagal membaca laporan. Silakan coba kembali."), 1;
        if (!db_num_rows(callRow))
        {
            db_free_result(callRow);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TIKET TIDAK DITEMUKAN] {FFFFFF}Periksa kembali nomor laporan yang kamu masukkan."), 1;
        }
        db_get_field_assoc(callRow, "caller", callerName, sizeof callerName);
        db_get_field_assoc(callRow, "responder", existingResponder, sizeof existingResponder);
        callType = db_get_field_assoc_int(callRow, "call_type");
        db_get_field_assoc(callRow, "description", description, sizeof description);
        callX = db_get_field_assoc_float(callRow, "x");
        callY = db_get_field_assoc_float(callRow, "y");
        callZ = db_get_field_assoc_float(callRow, "z");
        status = db_get_field_assoc_int(callRow, "status");
        db_free_result(callRow);
        if (!status)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATUS TIKET] {FFFFFF}Laporan ini sudah ditutup dan tidak dapat diambil kembali."), 1;
        if ((callType == 911 && gFaction[playerid] != 1) ||
            (callType == 112 && gFaction[playerid] != 2))
        {
            if (callType == 911)
                return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[UNIT POLISI] {FFFFFF}Laporan 911 hanya dapat ditangani petugas Polisi yang sedang ON DUTY."), 1;
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[RESPONS MEDIS] {FFFFFF}Tiket 112 hanya dapat ditangani petugas EMS yang sedang bertugas."), 1;
        }
        if (strlen(existingResponder))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENUGASAN GAGAL] {FFFFFF}Tiket ini baru saja diterima oleh petugas lain."), 1;
        new responderName[MAX_PLAYER_NAME + 1], safeResponder[MAX_PLAYER_NAME + 1], updateQuery[320], updateText[220];
        GetPlayerName(playerid, responderName, sizeof responderName);
        SafeName(playerid, safeResponder, sizeof safeResponder);
        format(updateQuery, sizeof updateQuery, "UPDATE rp_emergency_calls SET responder='%s',updated_at=datetime('now','localtime') WHERE ticket=%d AND status=1 AND responder=''", safeResponder, ticket);
        new DBResult:updateResult = db_query(gDatabase, updateQuery);
        if (updateResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENUGASAN GAGAL] {FFFFFF}Database tidak dapat menyimpan penugasan. Tiket belum diambil."), 1;
        db_free_result(updateResult);
        // Verifikasi harus membaca tiket yang sama, bukan buffer query umum.
        new DBResult:verifyResult = db_query(gDatabase, responseQuery);
        if (verifyResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI PENUGASAN] {FFFFFF}Penugasan tersimpan tetapi belum dapat diverifikasi. Hubungi administrator."), 1;
        if (!db_num_rows(verifyResult))
        {
            db_free_result(verifyResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI TIKET] {FFFFFF}Pengambilan laporan belum dapat diverifikasi. Silakan coba kembali."), 1;
        }
        db_get_field_assoc(verifyResult, "responder", existingResponder, sizeof existingResponder);
        db_free_result(verifyResult);
        if (strcmp(existingResponder, safeResponder, true))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TIKET TELAH DIAMBIL] {FFFFFF}Petugas lain baru saja menerima laporan ini."), 1;
        new caller = INVALID_PLAYER_ID;
        for (new candidate = 0; candidate < MAX_PLAYERS; candidate++)
        {
            if (!IsPlayerConnected(candidate) || !gLoggedIn[candidate] || !gCharacterReady[candidate]) continue;
            new candidateName[MAX_PLAYER_NAME + 1];
            SafeName(candidate, candidateName, sizeof candidateName);
            if (!strcmp(candidateName, callerName, true))
            {
                caller = candidate;
                break;
            }
        }
        if (caller != INVALID_PLAYER_ID)
        {
            gEmergencyTicket[caller] = ticket;
            gEmergencyCallType[caller] = callType;
            format(gEmergencyCallDescription[caller], sizeof gEmergencyCallDescription[], "%s", description);
            gEmergencyCallX[caller] = callX;
            gEmergencyCallY[caller] = callY;
            gEmergencyCallZ[caller] = callZ;
            gEmergencyCallActive[caller] = true;
            gEmergencyAssignedTo[caller] = playerid;
            gEmergencyGPSCaller[playerid] = caller;
            SetPlayerMapIcon(playerid, 50, callX, callY, callZ, 0, 0xFF3333FF);
            format(updateText, sizeof updateText, "{49D8BA}[PETUGAS DITUGASKAN] {FFFFFF}%s telah menerima laporanmu. Tetap di lokasi jika aman.", responderName);
            RP_SendClientMessage(caller, COLOR_GREEN, updateText);
            format(updateText, sizeof updateText, "{49D8BA}[TIKET DITERIMA] {FFFFFF}#%d dari %s | GPS aktif: %.1f, %.1f, %.1f", ticket, callerName, callX, callY, callZ);
        }
        else
            format(updateText, sizeof updateText, "{49D8BA}[TIKET DITERIMA] {FFFFFF}#%d dari %s berhasil ditugaskan. Pelapor offline; GPS aktif saat ia kembali.", ticket, callerName);
        RP_SendClientMessage(playerid, COLOR_GREEN, updateText);
        AuditLog(playerid, caller, "EMERGENCY_ACCEPTED", "Petugas mengambil tiket laporan darurat.");
        return 1;
    }
    if (!strcmp(cmdtext, "/dispatchstats", true))
    {
        if ((gFaction[playerid] != 1 && gFaction[playerid] != 2) || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATISTIK DISPATCH] {FFFFFF}Akses khusus petugas Polisi dan EMS yang sedang bertugas."), 1;
        new activeCount, closedCount, totalCount, dutyPolice, dutyEMS, statsLine[160];
        new DBResult:stats = db_query(gDatabase, "SELECT COUNT(*) AS total,SUM(CASE WHEN status=1 THEN 1 ELSE 0 END) AS active,SUM(CASE WHEN status=0 THEN 1 ELSE 0 END) AS closed FROM rp_emergency_calls");
        if (stats == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATISTIK DISPATCH] {FFFFFF}Data belum dapat dimuat. Silakan coba kembali."), 1;
        if (db_num_rows(stats))
        {
            totalCount = db_get_field_assoc_int(stats, "total");
            activeCount = db_get_field_assoc_int(stats, "active");
            closedCount = db_get_field_assoc_int(stats, "closed");
        }
        db_free_result(stats);
        for (new member = 0; member < MAX_PLAYERS; member++)
        {
            if (!IsPlayerConnected(member) || !gLoggedIn[member] || !gCharacterReady[member] || !gOnDuty[member]) continue;
            if (gFaction[member] == 1) dutyPolice++;
            else if (gFaction[member] == 2) dutyEMS++;
        }
        RP_SendClientMessage(playerid, COLOR_YELLOW, "=== PUSAT KOMANDO | RINGKASAN OPERASIONAL ===");
        format(statsLine, sizeof statsLine, "Total tiket: %d | Aktif: %d | Selesai: %d", totalCount, activeCount, closedCount);
        RP_SendClientMessage(playerid, COLOR_WHITE, statsLine);
        format(statsLine, sizeof statsLine, "Petugas duty: Polisi %d | EMS %d", dutyPolice, dutyEMS);
        RP_SendClientMessage(playerid, COLOR_WHITE, statsLine);
        format(statsLine, sizeof statsLine, "Laporan belum ditangani online: %d", CountUnassignedEmergencyCalls());
        RP_SendClientMessage(playerid, COLOR_GREEN, statsLine);
        return 1;
    }
    if (!strcmp(cmdtext, "/dispatchhistory", true))
    {
        if ((gFaction[playerid] != 1 && gFaction[playerid] != 2) || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP DISPATCH] {FFFFFF}Akses khusus petugas Polisi dan EMS yang sedang bertugas."), 1;
        new line[220], callerName[MAX_PLAYER_NAME + 1], responderName[MAX_PLAYER_NAME + 1], description[90], created[32], count;
        new requiredHistoryType = (gFaction[playerid] == 1) ? 911 : 112;
        new dispatchQuery[256];
        format(dispatchQuery, sizeof dispatchQuery, "SELECT ticket,caller,call_type,description,status,responder,created_at FROM rp_emergency_calls WHERE call_type=%d ORDER BY ticket DESC LIMIT 10", requiredHistoryType);
        new DBResult:dispatchRows = db_query(gDatabase, dispatchQuery);
        if (dispatchRows == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP DISPATCH] {FFFFFF}Riwayat belum dapat dimuat. Silakan coba kembali."), 1;
        if (requiredHistoryType == 911)
            RP_SendClientMessage(playerid, COLOR_YELLOW, "=== RIWAYAT DISPATCH POLISI | 911 ===");
        else
            RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}ARSIP PANGGILAN MEDIS {E8C477}| {FFFFFF}RIWAYAT 112");
        if (db_num_rows(dispatchRows))
        {
            do
            {
                db_get_field_assoc(dispatchRows, "caller", callerName, sizeof callerName);
                db_get_field_assoc(dispatchRows, "responder", responderName, sizeof responderName);
                db_get_field_assoc(dispatchRows, "description", description, sizeof description);
                db_get_field_assoc(dispatchRows, "created_at", created, sizeof created);
                new dispatchTypeLabel[5];
                if (db_get_field_assoc_int(dispatchRows, "call_type") == 911)
                    format(dispatchTypeLabel, sizeof dispatchTypeLabel, "911");
                else
                    format(dispatchTypeLabel, sizeof dispatchTypeLabel, "112");
                new dispatchStatusLabel[12];
                if (db_get_field_assoc_int(dispatchRows, "status")) format(dispatchStatusLabel, sizeof dispatchStatusLabel, "AKTIF");
                else format(dispatchStatusLabel, sizeof dispatchStatusLabel, "SELESAI");
                format(line, sizeof line, "#%d | %s | %s | %s",
                    db_get_field_assoc_int(dispatchRows, "ticket"), dispatchTypeLabel, dispatchStatusLabel, callerName);
                RP_SendClientMessage(playerid, COLOR_WHITE, line);
                if (strlen(responderName))
                    format(line, sizeof line, "%s | Petugas: %s | %s", description, responderName, created);
                else
                    format(line, sizeof line, "%s | Belum ditangani | %s", description, created);
                RP_SendClientMessage(playerid, COLOR_YELLOW, line);
                count++;
            }
            while (db_next_row(dispatchRows) && count < 10);
        }
        db_free_result(dispatchRows);
        if (!count) RP_SendClientMessage(playerid, COLOR_WHITE, "{B8C9DC}Belum ada laporan yang tercatat dalam arsip pusat dispatch.");
        return 1;
    }
    if (!strcmp(cmdtext, "/callhistory", true))
    {
        new historyName[MAX_PLAYER_NAME + 1], historyQuery[256], line[190], description[100], responder[MAX_PLAYER_NAME + 1], created[32], count;
        SafeName(playerid, historyName, sizeof historyName);
        format(historyQuery, sizeof historyQuery, "SELECT ticket,call_type,description,status,responder,created_at FROM rp_emergency_calls WHERE caller='%s' ORDER BY ticket DESC LIMIT 5", historyName);
        new DBResult:history = db_query(gDatabase, historyQuery);
        if (history == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database riwayat laporan sedang bermasalah. Coba lagi nanti."), 1;
        RP_SendClientMessage(playerid, COLOR_YELLOW, "=== RIWAYAT PELAPOR | 5 LAPORAN TERAKHIR ===");
        if (db_num_rows(history))
        {
            do
            {
                db_get_field_assoc(history, "description", description, sizeof description);
                db_get_field_assoc(history, "responder", responder, sizeof responder);
                db_get_field_assoc(history, "created_at", created, sizeof created);
                new historyTypeLabel[5];
                if (db_get_field_assoc_int(history, "call_type") == 911)
                    format(historyTypeLabel, sizeof historyTypeLabel, "911");
                else
                    format(historyTypeLabel, sizeof historyTypeLabel, "112");
                new historyStatusLabel[12];
                if (db_get_field_assoc_int(history, "status")) format(historyStatusLabel, sizeof historyStatusLabel, "AKTIF");
                else format(historyStatusLabel, sizeof historyStatusLabel, "SELESAI");
                format(line, sizeof line, "#%d | %s | %s | %s",
                    db_get_field_assoc_int(history, "ticket"), historyTypeLabel, historyStatusLabel, description);
                RP_SendClientMessage(playerid, COLOR_WHITE, line);
                if (strlen(responder))
                    format(line, sizeof line, "Petugas: %s | %s", responder, created);
                else
                    format(line, sizeof line, "Petugas: belum ditugaskan | %s", created);
                RP_SendClientMessage(playerid, COLOR_YELLOW, line);
                count++;
            }
            while (db_next_row(history) && count < 5);
        }
        db_free_result(history);
        if (!count) RP_SendClientMessage(playerid, COLOR_WHITE, "{A4B7C1}Belum ada riwayat laporan darurat pada akunmu.");
        return 1;
    }
    if (!strcmp(cmdtext, "/callstatus", true))
    {
        new caller = playerid, responder = INVALID_PLAYER_ID;
        if (!gEmergencyCallActive[caller])
        {
            caller = gEmergencyGPSCaller[playerid];
            if (caller < 0 || caller >= MAX_PLAYERS || !gEmergencyCallActive[caller] ||
                gEmergencyAssignedTo[caller] != playerid)
                return RP_SendClientMessage(playerid, COLOR_RED, "Kamu tidak memiliki laporan darurat aktif atau tugas dispatch."), 1;
            responder = playerid;
        }
        else responder = gEmergencyAssignedTo[caller];

        new statusText[180], callerName[MAX_PLAYER_NAME + 1], responderName[MAX_PLAYER_NAME + 1];
        GetPlayerName(caller, callerName, sizeof callerName);
        new activeCallTypeLabel[5];
        if (gEmergencyCallType[caller] == 911)
            format(activeCallTypeLabel, sizeof activeCallTypeLabel, "911");
        else
            format(activeCallTypeLabel, sizeof activeCallTypeLabel, "112");
        if (responder == INVALID_PLAYER_ID)
            format(statusText, sizeof statusText, "{E8C477}[STATUS DISPATCH] {FFFFFF}Laporan %s dari %s masih menunggu petugas.", activeCallTypeLabel, callerName);
        else
        {
            GetPlayerName(responder, responderName, sizeof responderName);
            format(statusText, sizeof statusText, "{49D8BA}[STATUS DISPATCH] {FFFFFF}%s | Pelapor: %s | Petugas: %s", activeCallTypeLabel, callerName, responderName);
        }
        RP_SendClientMessage(playerid, COLOR_YELLOW, statusText);
        format(statusText, sizeof statusText, "{49D8BA}NOMOR TIKET: #%d", gEmergencyTicket[caller]);
        RP_SendClientMessage(playerid, COLOR_WHITE, statusText);
        format(statusText, sizeof statusText, "Keterangan: %s", gEmergencyCallDescription[caller]);
        RP_SendClientMessage(playerid, COLOR_WHITE, statusText);
        format(statusText, sizeof statusText, "{B8C9DC}LOKASI: %.1f, %.1f, %.1f", gEmergencyCallX[caller], gEmergencyCallY[caller], gEmergencyCallZ[caller]);
        RP_SendClientMessage(playerid, COLOR_WHITE, statusText);
        return 1;
    }
    if (!strcmp(cmdtext, "/callgps", true))
    {
        new caller = gEmergencyGPSCaller[playerid];
        if (caller < 0 || caller >= MAX_PLAYERS || !gEmergencyCallActive[caller] ||
            gEmergencyAssignedTo[caller] != playerid)
            return RP_SendClientMessage(playerid, COLOR_RED, "Tidak ada laporan aktif yang ditugaskan kepadamu."), 1;
        SetPlayerMapIcon(playerid, 50, gEmergencyCallX[caller], gEmergencyCallY[caller], gEmergencyCallZ[caller], 0, 0xFF3333FF);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GPS DISPATCH] {FFFFFF}Penanda lokasi laporan berhasil diaktifkan kembali.");
        return 1;
    }
    if (!strcmp(cmdtext, "/stopcallgps", true))
    {
        RemovePlayerMapIcon(playerid, 50);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{E8C477}[GPS DISPATCH] {FFFFFF}Penanda disembunyikan. Gunakan /callgps untuk mengaktifkannya kembali.");
        return 1;
    }
    if (strfind(cmdtext, "/closecall ", true) == 0)
    {
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENUTUPAN TIKET] {FFFFFF}Database sedang tidak tersedia. Tiket belum diubah; coba kembali nanti."), 1;
        if (strlen(cmdtext) <= 11)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PENUTUPAN LAPORAN] {FFFFFF}Format: /closecall NOMOR_TIKET."), 1;
        new ticket = strval(cmdtext[11]), closeCallQuery[512], callerName[MAX_PLAYER_NAME + 1], responderName[MAX_PLAYER_NAME + 1];
        if (ticket <= 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Nomor tiket tidak valid."), 1;
        format(closeCallQuery, sizeof closeCallQuery, "SELECT caller,responder,status FROM rp_emergency_calls WHERE ticket=%d LIMIT 1", ticket);
        new DBResult:callRow = db_query(gDatabase, closeCallQuery);
        if (callRow == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal membaca tiket. Tiket belum ditutup."), 1;
        if (!db_num_rows(callRow))
        {
            db_free_result(callRow);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TIKET TIDAK DITEMUKAN] {FFFFFF}Periksa kembali nomor laporan yang dimasukkan."), 1;
        }
        db_get_field_assoc(callRow, "caller", callerName, sizeof callerName);
        db_get_field_assoc(callRow, "responder", responderName, sizeof responderName);
        new status = db_get_field_assoc_int(callRow, "status");
        db_free_result(callRow);
        if (!status)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATUS TIKET] {FFFFFF}Laporan ini sudah berstatus selesai dan tidak dapat ditutup kembali."), 1;
        new actorName[MAX_PLAYER_NAME + 1];
        SafeName(playerid, actorName, sizeof actorName);
        if (strcmp(actorName, callerName, true) && strcmp(actorName, responderName, true) && gAdminLevel[playerid] < 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI TIKET] {FFFFFF}Penutupan hanya dapat dilakukan pelapor, petugas penanggung jawab, atau admin level 3+."), 1;
        new closeQuery[256];
        format(closeQuery, sizeof closeQuery, "UPDATE rp_emergency_calls SET status=0,closed_at=datetime('now','localtime'),updated_at=datetime('now','localtime') WHERE ticket=%d AND status=1", ticket);
        new DBResult:closeResult = db_query(gDatabase, closeQuery);
        if (closeResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENUTUPAN TIKET] {FFFFFF}Database gagal menyimpan perubahan. Laporan belum ditutup."), 1;
        db_free_result(closeResult);
        closeResult = db_query(gDatabase, "SELECT changes() AS affected");
        if (closeResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI PENUTUPAN] {FFFFFF}Perubahan tiket belum dapat diverifikasi. Periksa status laporan sebelum mencoba kembali."), 1;
        new bool:ticketClosed = (db_num_rows(closeResult) && db_get_field_assoc_int(closeResult, "affected") == 1);
        db_free_result(closeResult);
        if (!ticketClosed)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATUS TIKET] {FFFFFF}Tiket berubah atau sudah ditutup oleh proses lain. Muat ulang status laporan."), 1;
        new caller = INVALID_PLAYER_ID, responder = INVALID_PLAYER_ID;
        for (new candidate = 0; candidate < MAX_PLAYERS; candidate++)
        {
            if (!IsPlayerConnected(candidate) || !gLoggedIn[candidate]) continue;
            new candidateName[MAX_PLAYER_NAME + 1];
            SafeName(candidate, candidateName, sizeof candidateName);
            if (!strcmp(candidateName, callerName, true)) caller = candidate;
            if (strlen(responderName) && !strcmp(candidateName, responderName, true)) responder = candidate;
        }
        if (caller != INVALID_PLAYER_ID && gEmergencyTicket[caller] == ticket)
        {
            gEmergencyCallActive[caller] = false;
            gEmergencyAssignedTo[caller] = INVALID_PLAYER_ID;
            gEmergencyCallDescription[caller][0] = '\0';
            gEmergencyTicket[caller] = 0;
            RP_SendClientMessage(caller, COLOR_GREEN, "{49D8BA}[LAPORAN SELESAI] {FFFFFF}Laporan daruratmu telah berhasil ditutup.");
        }
        if (responder != INVALID_PLAYER_ID)
        {
            RemovePlayerMapIcon(responder, 50);
            gEmergencyGPSCaller[responder] = INVALID_PLAYER_ID;
            if (responder != playerid)
                RP_SendClientMessage(responder, COLOR_YELLOW, "{E8C477}[TUGAS SELESAI] {FFFFFF}Tiket darurat yang kamu tangani telah ditutup.");
        }
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[LAPORAN DITUTUP] {FFFFFF}Tiket berhasil diselesaikan dan status laporan diperbarui.");
        AuditLog(playerid, caller, "EMERGENCY_CLOSED", "Tiket laporan darurat ditutup.");
        return 1;
    }
    if (!strcmp(cmdtext, "/911", true) || strfind(cmdtext, "/911 ", true) == 0 ||
        !strcmp(cmdtext, "/112", true) || strfind(cmdtext, "/112 ", true) == 0)
    {
        if (strlen(cmdtext) <= 5)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[LAYANAN DARURAT] {FFFFFF}Format: /911 DESKRIPSI atau /112 DESKRIPSI KEJADIAN."), 1;
        new activeTicket = GetActiveEmergencyTicket(playerid);
        if (activeTicket < 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database laporan darurat tidak dapat diperiksa. Laporan tidak dikirim demi mencegah tiket ganda."), 1;
        if (gEmergencyCallActive[playerid] || activeTicket > 0)
        {
            new activeTicketMessage[144];
            if (activeTicket > 0)
                format(activeTicketMessage, sizeof activeTicketMessage, "Kamu masih memiliki laporan aktif #%d. Gunakan /callstatus dan tunggu laporan ditutup.", activeTicket);
            else
                format(activeTicketMessage, sizeof activeTicketMessage, "{E8C477}[LAPORAN AKTIF] {FFFFFF}Kamu masih memiliki laporan darurat. Selesaikan laporan tersebut sebelum mengirim yang baru.");
            return RP_SendClientMessage(playerid, COLOR_RED, activeTicketMessage), 1;
        }
        new currentTime = gettime();
        if (gEmergencyCallTime[playerid] > 0 && currentTime - gEmergencyCallTime[playerid] < 60)
        {
            new remaining = 60 - (currentTime - gEmergencyCallTime[playerid]), cooldownText[96];
            format(cooldownText, sizeof cooldownText, "{E8C477}[BATAS PENGIRIMAN] {FFFFFF}Tunggu %d detik sebelum mengirim laporan darurat berikutnya.", remaining);
            return RP_SendClientMessage(playerid, COLOR_RED, cooldownText), 1;
        }
        new callerName[MAX_PLAYER_NAME + 1], dispatchMessage[220], ticketAudit[256], callType[8];
        new Float:callX, Float:callY, Float:callZ;
        GetPlayerName(playerid, callerName, sizeof callerName);
        GetPlayerPos(playerid, callX, callY, callZ);
        if (cmdtext[1] == '9') format(callType, sizeof callType, "911");
        else format(callType, sizeof callType, "112");
        format(dispatchMessage, sizeof dispatchMessage, "[DARURAT %s] %s (ID %d): %s | Lokasi: %.1f, %.1f, %.1f",
            callType, callerName, playerid, cmdtext[5], callX, callY, callZ);
        new responders;
        gEmergencyCallType[playerid] = (cmdtext[1] == '9') ? 911 : 112;
        new requiredFaction = (gEmergencyCallType[playerid] == 911) ? 1 : 2;
        for (new receiver = 0; receiver < MAX_PLAYERS; receiver++)
        {
            if (!IsPlayerConnected(receiver) || !gLoggedIn[receiver] || !gCharacterReady[receiver]) continue;
            if (gFaction[receiver] != requiredFaction || !gOnDuty[receiver]) continue;
            responders++;
        }
        if (!responders)
        {
            if (requiredFaction == 1)
                return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[911 BELUM TERKIRIM] {FFFFFF}Belum ada petugas Polisi yang sedang ON DUTY untuk menerima laporan."), 1;
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[112 BELUM TERKIRIM] {FFFFFF}Belum ada petugas EMS yang sedang ON DUTY untuk menerima laporan."), 1;
        }
        gEmergencyCallActive[playerid] = true;
        gEmergencyAssignedTo[playerid] = INVALID_PLAYER_ID;
        format(gEmergencyCallDescription[playerid], 128, "%s", cmdtext[5]);
        gEmergencyCallX[playerid] = callX;
        gEmergencyCallY[playerid] = callY;
        gEmergencyCallZ[playerid] = callZ;
        gEmergencyTicket[playerid] = 0;
        if (!SaveEmergencyCall(playerid))
        {
            gEmergencyCallActive[playerid] = false;
            gEmergencyCallDescription[playerid][0] = '\0';
            gEmergencyTicket[playerid] = 0;
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAPORAN GAGAL] {FFFFFF}Laporan belum tersimpan. Petugas tidak menerima notifikasi. Silakan coba kembali."), 1;
        }
        gEmergencyCallTime[playerid] = currentTime;
        for (new receiver = 0; receiver < MAX_PLAYERS; receiver++)
        {
            if (!IsPlayerConnected(receiver) || !gLoggedIn[receiver] || !gCharacterReady[receiver]) continue;
            if (gFaction[receiver] != requiredFaction || !gOnDuty[receiver]) continue;
            RP_SendClientMessage(receiver, COLOR_RED, dispatchMessage);
        }
        format(ticketAudit, sizeof ticketAudit, "[TIKET #%d] %s", gEmergencyTicket[playerid], dispatchMessage);
        AuditLog(playerid, -1, "EMERGENCY_DISPATCH", ticketAudit);
        new ticketMessage[96];
        format(ticketMessage, sizeof ticketMessage, "{49D8BA}[LAPORAN TERKIRIM] {FFFFFF}Laporan tersimpan. Nomor tiket kamu: #%d", gEmergencyTicket[playerid]);
        RP_SendClientMessage(playerid, COLOR_GREEN, ticketMessage);
        return 1;
    }
    if (!strcmp(cmdtext, "/f", true) || strfind(cmdtext, "/f ", true) == 0)
    {
        if (gFaction[playerid] < 1 || gFaction[playerid] > 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KANAL ORGANISASI] {FFFFFF}Fitur ini hanya tersedia bagi anggota organisasi."), 1;
        if (strlen(cmdtext) <= 3)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[KANAL ORGANISASI] {FFFFFF}Format pesan: /f PESAN."), 1;
        new senderName[MAX_PLAYER_NAME + 1], factionMessage[180], factionLabel[16];
        GetPlayerName(playerid, senderName, sizeof senderName);
        if (gFaction[playerid] == 1) format(factionLabel, sizeof factionLabel, "POLISI");
        else if (gFaction[playerid] == 2) format(factionLabel, sizeof factionLabel, "EMS");
        else format(factionLabel, sizeof factionLabel, "MEKANIK");
        format(factionMessage, sizeof factionMessage, "[RADIO %s] %s: %s", factionLabel, senderName, cmdtext[3]);
        new recipients;
        for (new member = 0; member < MAX_PLAYERS; member++)
        {
            if (!IsPlayerConnected(member) || !gLoggedIn[member] || !gCharacterReady[member]) continue;
            if (gFaction[member] != gFaction[playerid]) continue;
            RP_SendClientMessage(member, COLOR_BLUE, factionMessage);
            recipients++;
        }
        if (!recipients)
            RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KANAL ORGANISASI] {FFFFFF}Tidak ada anggota organisasi online yang dapat menerima pesan.");
        return 1;
    }
    if (!strcmp(cmdtext, "/factionapps", true))
    {
        if (gAdminLevel[playerid] < 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Senior Admin (level 3) atau lebih tinggi."), 1;
        new appList[1200], appLine[112], applicant[MAX_PLAYER_NAME + 1], onlineName[MAX_PLAYER_NAME + 1], appFaction, count;
        appList[0] = '\0';
        new DBResult:appRows = db_query(gDatabase, "SELECT name,faction FROM rp_faction_apps WHERE status=0 ORDER BY submitted_at LIMIT 20");
        if (appRows == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Daftar pengajuan gagal dimuat. Silakan coba kembali."), 1;
        while (db_num_rows(appRows) && count < 20)
        {
            db_get_field_assoc(appRows, "name", applicant, sizeof applicant);
            appFaction = db_get_field_assoc_int(appRows, "faction");
            new applicantId = INVALID_PLAYER_ID;
            for (new online = 0; online < MAX_PLAYERS; online++)
            {
                if (!IsPlayerConnected(online) || !gLoggedIn[online] || !gCharacterReady[online]) continue;
                GetPlayerName(online, onlineName, sizeof onlineName);
                if (!strcmp(onlineName, applicant, true))
                {
                    applicantId = online;
                    break;
                }
            }
            new factionLabel[16];
            if (appFaction == 1) format(factionLabel, sizeof factionLabel, "Polisi");
            else if (appFaction == 2) format(factionLabel, sizeof factionLabel, "EMS");
            else format(factionLabel, sizeof factionLabel, "Mekanik");
            if (applicantId == INVALID_PLAYER_ID)
                format(appLine, sizeof appLine, "%02d | %s | %s | OFFLINE\n", count + 1, applicant, factionLabel);
            else
                format(appLine, sizeof appLine, "%02d | %s | %s | ID %d\n", count + 1, applicant, factionLabel, applicantId);
            if (strlen(appList) + strlen(appLine) < sizeof appList - 1) strcat(appList, appLine);
            count++;
            if (!db_next_row(appRows)) break;
        }
        db_free_result(appRows);
        if (!count) format(appList, sizeof appList, "{B8C9DC}Belum ada permohonan organisasi yang menunggu peninjauan.");
        else strcat(appList, "\nFORMAT: NO. | NAMA WARGA | ORGANISASI | STATUS\nTinjau status online sebelum memakai /approvefaction ID atau /rejectfaction ID.");
        ShowRPInfoPanel(playerid, "PENERIMAAN ORGANISASI", appList);
        return 1;
    }
    if (!strcmp(cmdtext, "/approvefaction", true))
    {
        if (gAdminLevel[playerid] < 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Senior Admin (level 3) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || id < 0 || id >= MAX_PLAYERS ||
            !IsPlayerConnected(id) || !gLoggedIn[id] || !gCharacterReady[id])
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PANEL ORGANISASI] {FFFFFF}Format: /approvefaction ID_PEMAIN"), 1;
        if (gFaction[id] != 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Pemain tersebut sudah menjadi anggota organisasi."), 1;
        SafeName(id, targetName, sizeof targetName);
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Database belum siap. Persetujuan dibatalkan."), 1;
        new DBResult:appTxn = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (appTxn == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Sistem sedang memproses transaksi lain. Coba kembali."), 1;
        db_free_result(appTxn);
        format(query, sizeof query, "SELECT faction FROM rp_faction_apps WHERE name='%s' AND status=0 LIMIT 1", targetName);
        new DBResult:appCheck = db_query(gDatabase, query), requestedFaction = 0;
        if (appCheck == DBResult:0)
        {
            appTxn = db_query(gDatabase, "ROLLBACK");
            if (appTxn != DBResult:0) db_free_result(appTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Status pengajuan gagal diperiksa. Tidak ada perubahan dilakukan."), 1;
        }
        if (db_num_rows(appCheck)) requestedFaction = db_get_field_assoc_int(appCheck, "faction");
        db_free_result(appCheck);
        if (requestedFaction < 1 || requestedFaction > 3)
        {
            appTxn = db_query(gDatabase, "ROLLBACK");
            if (appTxn != DBResult:0) db_free_result(appTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Tidak ditemukan pengajuan aktif untuk pemain tersebut."), 1;
        }
        format(query, sizeof query, "UPDATE rp_faction_apps SET status=1 WHERE name='%s' AND status=0", targetName);
        appTxn = db_query(gDatabase, query);
        if (appTxn == DBResult:0)
        {
            appTxn = db_query(gDatabase, "ROLLBACK");
            if (appTxn != DBResult:0) db_free_result(appTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Database gagal diperbarui. Pengajuan belum disetujui."), 1;
        }
        db_free_result(appTxn);
        new oldFaction = gFaction[id];
        new bool:oldOnDuty = gOnDuty[id];
        gFaction[id] = requestedFaction;
        gOnDuty[id] = false;
        if (!SaveAccount(id))
        {
            appTxn = db_query(gDatabase, "ROLLBACK");
            if (appTxn != DBResult:0) db_free_result(appTxn);
            gFaction[id] = oldFaction;
            gOnDuty[id] = oldOnDuty;
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Persetujuan gagal disimpan. Data akun dan pengajuan telah dipulihkan."), 1;
        }
        appTxn = db_query(gDatabase, "COMMIT");
        if (appTxn == DBResult:0)
        {
            appTxn = db_query(gDatabase, "ROLLBACK");
            if (appTxn != DBResult:0) db_free_result(appTxn);
            gFaction[id] = oldFaction;
            gOnDuty[id] = oldOnDuty;
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Konfirmasi gagal. Seluruh perubahan dibatalkan."), 1;
        }
        db_free_result(appTxn);
        new factionName[16];
        if (requestedFaction == 1) format(factionName, sizeof factionName, "Polisi");
        else if (requestedFaction == 2) format(factionName, sizeof factionName, "EMS");
        else format(factionName, sizeof factionName, "Mekanik");
        format(msg, sizeof msg, "Permohonan %s ID %d disetujui.", factionName, id);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        RP_SendClientMessage(id, COLOR_GREEN, "{49D8BA}[STATUS ORGANISASI] {FFFFFF}Pengajuanmu telah disetujui. Gunakan /faction untuk melihat status.");
        AuditLog(playerid, id, "FACTION_APPLICATION_APPROVED", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/rejectfaction", true))
    {
        if (gAdminLevel[playerid] < 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Senior Admin (level 3) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || id < 0 || id >= MAX_PLAYERS ||
            !IsPlayerConnected(id) || !gLoggedIn[id])
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PANEL ORGANISASI] {FFFFFF}Format: /rejectfaction ID_PEMAIN"), 1;
        SafeName(id, targetName, sizeof targetName);
        format(query, sizeof query, "UPDATE rp_faction_apps SET status=2 WHERE name='%s' AND status=0", targetName);
        new DBResult:appReject = db_query(gDatabase, query);
        if (appReject == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PANEL ORGANISASI] {FFFFFF}Penolakan gagal disimpan. Status pengajuan tidak berubah."), 1;
        db_free_result(appReject);
        format(msg, sizeof msg, "Permohonan fraksi pemain ID %d ditolak atau tidak ditemukan.", id);
        RP_SendClientMessage(playerid, COLOR_YELLOW, msg);
        RP_SendClientMessage(id, COLOR_RED, "{E8C477}[STATUS ORGANISASI] {FFFFFF}Pengajuanmu ditolak atau sudah tidak aktif.");
        AuditLog(playerid, id, "FACTION_APPLICATION_REJECTED", msg);
        return 1;
    }

    if (!strcmp(cmdtext, "/houseinfo", true))
    {
        new line[160];
        for (new houseid = 1; houseid <= 3; houseid++)
        {
            GetHouseOwner(houseid, targetName, sizeof targetName);
            if (!strlen(targetName)) format(targetName, sizeof targetName, "TERSEDIA");
            new price = houseid == 1 ? 25000 : (houseid == 2 ? 40000 : 65000);
            format(line, sizeof line, "Rumah #%d | $%d | Pemilik: %s", houseid, price, targetName);
            RP_SendClientMessage(playerid, COLOR_YELLOW, line);
            new Float:doorX, Float:doorY, Float:doorZ, Float:doorA;
            GetHouseExterior(houseid, doorX, doorY, doorZ, doorA);
            format(line, sizeof line, "Pintu #%d: %.1f, %.1f, %.1f", houseid, doorX, doorY, doorZ);
            RP_SendClientMessage(playerid, COLOR_WHITE, line);
        }
        RP_SendClientMessage(playerid, COLOR_WHITE, "Dekati pintu rumah lalu gunakan /buyhouse ID atau /enter.");
        return 1;
    }
    if (!strcmp(cmdtext, "/buyhouse", true))
    {
        if (ParseInts(cmdtext, id, amount) < 1)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "FORMAT PEMBELIAN | /buyhouse ID (1-3)"), 1;
        if (id < 1 || id > 3 || gHouse[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBELIAN PROPERTI] {FFFFFF}ID rumah tidak valid atau akunmu sudah memiliki rumah."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "TRANSAKSI RUMAH | Database belum siap. Pembelian belum dapat diproses."), 1;
        if (gInsideHouse[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Keluar dari interior rumah terlebih dahulu."), 1;

        new Float:doorX, Float:doorY, Float:doorZ, Float:doorA;
        GetHouseExterior(id, doorX, doorY, doorZ, doorA);
        if (GetPlayerDistanceFromPoint(playerid, doorX, doorY, doorZ) > 5.0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LOKASI PROPERTI] {FFFFFF}Dekati pintu rumah dalam radius maksimal 5 meter untuk membeli."), 1;

        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM houses WHERE id=%d LIMIT 1", id);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa data rumah."), 1;
        if (!db_num_rows(r))
        {
            db_free_result(r);
            return RP_SendClientMessage(playerid, COLOR_RED, "ASET RUMAH | Data rumah tidak ditemukan atau sudah tidak tersedia."), 1;
        }
        db_get_field_assoc(r, "owner", targetName, sizeof targetName);
        db_free_result(r);
        if (strlen(targetName))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATUS PROPERTI] {FFFFFF}Rumah ini sudah memiliki pemilik terdaftar."), 1;

        new price = id == 1 ? 25000 : (id == 2 ? 40000 : 65000);
        if (gBank[playerid] < price)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN PROPERTI] {FFFFFF}Saldo rekening tidak mencukupi untuk menyelesaikan pembelian rumah."), 1;
        SafeName(playerid, name, sizeof name);

        new DBResult:houseBuyTxn = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (houseBuyTxn == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database tidak dapat memulai pembelian rumah. Coba lagi."), 1;
        db_free_result(houseBuyTxn);

        format(query, sizeof query, "UPDATE houses SET owner='%s' WHERE id=%d AND owner=''", name, id);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            houseBuyTxn = db_query(gDatabase, "ROLLBACK");
            if (houseBuyTxn != DBResult:0) db_free_result(houseBuyTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyimpan kepemilikan rumah. Transaksi dibatalkan."), 1;
        }
        db_free_result(r);

        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM houses WHERE id=%d LIMIT 1", id);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            houseBuyTxn = db_query(gDatabase, "ROLLBACK");
            if (houseBuyTxn != DBResult:0) db_free_result(houseBuyTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memverifikasi pembelian rumah. Transaksi dibatalkan."), 1;
        }
        if (db_num_rows(r)) db_get_field_assoc(r, "owner", targetName, sizeof targetName);
        db_free_result(r);
        if (strcmp(targetName, name, false))
        {
            houseBuyTxn = db_query(gDatabase, "ROLLBACK");
            if (houseBuyTxn != DBResult:0) db_free_result(houseBuyTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "Pembelian gagal: rumah sudah dibeli pemain lain atau kepemilikan tidak berubah."), 1;
        }

        new oldBank = gBank[playerid], oldHouse = gHouse[playerid];
        gBank[playerid] -= price;
        gHouse[playerid] = id;
        if (!SaveAssets(playerid) || !SaveAccount(playerid))
        {
            houseBuyTxn = db_query(gDatabase, "ROLLBACK");
            if (houseBuyTxn != DBResult:0) db_free_result(houseBuyTxn);
            gBank[playerid] = oldBank;
            gHouse[playerid] = oldHouse;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Pembelian rumah gagal disimpan. Transaksi dibatalkan; saldo dan kepemilikan dipulihkan."), 1;
        }

        houseBuyTxn = db_query(gDatabase, "COMMIT");
        if (houseBuyTxn == DBResult:0)
        {
            houseBuyTxn = db_query(gDatabase, "ROLLBACK");
            if (houseBuyTxn != DBResult:0) db_free_result(houseBuyTxn);
            gBank[playerid] = oldBank;
            gHouse[playerid] = oldHouse;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Konfirmasi pembelian rumah gagal. Transaksi dibatalkan dan saldo dipulihkan."), 1;
        }
        db_free_result(houseBuyTxn);

        SyncMoney(playerid);
        AuditLog(playerid, playerid, "HOUSE_PURCHASED", "Membeli rumah dan menyimpan kepemilikan.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "PEMBELIAN BERHASIL | Rumah resmi menjadi milikmu. Atur akses pintu dan kunci tamu melalui perintah rumah.");
        return 1;
    }
    if (!strcmp(cmdtext, "/sellhouse", true))
    {
        if (!gHouse[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "ASET RUMAH | Akunmu belum memiliki rumah untuk dijual."), 1;
        if (gHouse[playerid] < 1 || gHouse[playerid] > 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "Data ID rumah tidak valid. Hubungi administrator."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Rumah tidak dijual."), 1;
        if (gInsideHouse[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "PENJUALAN RUMAH | Keluar dari interior sebelum memproses penjualan."), 1;

        new houseId = gHouse[playerid];
        new Float:doorX, Float:doorY, Float:doorZ, Float:doorA;
        GetHouseExterior(houseId, doorX, doorY, doorZ, doorA);
        if (GetPlayerDistanceFromPoint(playerid, doorX, doorY, doorZ) > 5.0)
            return RP_SendClientMessage(playerid, COLOR_RED, "LOKASI PENJUALAN | Datangi pintu rumah milikmu (maksimal 5 meter)."), 1;

        SafeName(playerid, name, sizeof name);
        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM houses WHERE id=%d LIMIT 1", houseId);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kepemilikan rumah."), 1;
        if (!db_num_rows(r))
        {
            db_free_result(r);
            return RP_SendClientMessage(playerid, COLOR_RED, "Data rumah tidak ditemukan. Hubungi administrator."), 1;
        }
        db_get_field_assoc(r, "owner", targetName, sizeof targetName);
        db_free_result(r);
        if (strcmp(targetName, name, false))
            return RP_SendClientMessage(playerid, COLOR_RED, "Rumah ini tidak lagi terdaftar atas namamu. Tidak ada uang yang dikembalikan."), 1;

        new refund = houseId == 1 ? 12500 : (houseId == 2 ? 20000 : 32500);
        if (gBank[playerid] > 100000000 - refund)
            return RP_SendClientMessage(playerid, COLOR_RED, "Saldo bank mencapai batas maksimum untuk menerima hasil penjualan rumah."), 1;

        new DBResult:houseSellTxn = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (houseSellTxn == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database tidak dapat memulai penjualan rumah. Coba lagi."), 1;
        db_free_result(houseSellTxn);

        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM houses WHERE id=%d LIMIT 1", houseId);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            houseSellTxn = db_query(gDatabase, "ROLLBACK");
            if (houseSellTxn != DBResult:0) db_free_result(houseSellTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kepemilikan rumah."), 1;
        }
        if (!db_num_rows(r))
        {
            db_free_result(r);
            houseSellTxn = db_query(gDatabase, "ROLLBACK");
            if (houseSellTxn != DBResult:0) db_free_result(houseSellTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "Data rumah tidak ditemukan. Hubungi administrator."), 1;
        }
        db_get_field_assoc(r, "owner", targetName, sizeof targetName);
        db_free_result(r);
        if (strcmp(targetName, name, false))
        {
            houseSellTxn = db_query(gDatabase, "ROLLBACK");
            if (houseSellTxn != DBResult:0) db_free_result(houseSellTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "Rumah ini tidak lagi terdaftar atas namamu. Tidak ada uang yang dikembalikan."), 1;
        }

        format(query, sizeof query, "UPDATE houses SET owner='' WHERE id=%d AND owner='%s'", houseId, name);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            houseSellTxn = db_query(gDatabase, "ROLLBACK");
            if (houseSellTxn != DBResult:0) db_free_result(houseSellTxn);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memproses penjualan rumah."), 1;
        }
        db_free_result(r);

        new oldBank = gBank[playerid], oldHouse = gHouse[playerid];
        gBank[playerid] += refund;
        gHouse[playerid] = 0;
        if (!SaveAssets(playerid) || !SaveAccount(playerid))
        {
            houseSellTxn = db_query(gDatabase, "ROLLBACK");
            if (houseSellTxn != DBResult:0) db_free_result(houseSellTxn);
            gBank[playerid] = oldBank;
            gHouse[playerid] = oldHouse;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Penjualan rumah gagal disimpan. Transaksi dibatalkan; saldo dan kepemilikan dipulihkan."), 1;
        }

        // Cabut seluruh akses tamu dalam transaksi penjualan yang sama.
        format(query, sizeof query, "UPDATE rp_house_locks SET locked=0 WHERE house_id=%d", houseId);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            houseSellTxn = db_query(gDatabase, "ROLLBACK");
            if (houseSellTxn != DBResult:0) db_free_result(houseSellTxn);
            gBank[playerid] = oldBank;
            gHouse[playerid] = oldHouse;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Gagal membersihkan status kunci rumah. Penjualan dibatalkan."), 1;
        }
        db_free_result(r);
        format(query, sizeof query, "DELETE FROM rp_house_keys WHERE house_id=%d", houseId);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            houseSellTxn = db_query(gDatabase, "ROLLBACK");
            if (houseSellTxn != DBResult:0) db_free_result(houseSellTxn);
            gBank[playerid] = oldBank;
            gHouse[playerid] = oldHouse;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Gagal mencabut kunci tamu. Penjualan dibatalkan."), 1;
        }
        db_free_result(r);

        houseSellTxn = db_query(gDatabase, "COMMIT");
        if (houseSellTxn == DBResult:0)
        {
            houseSellTxn = db_query(gDatabase, "ROLLBACK");
            if (houseSellTxn != DBResult:0) db_free_result(houseSellTxn);
            gBank[playerid] = oldBank;
            gHouse[playerid] = oldHouse;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Konfirmasi penjualan rumah gagal. Transaksi dibatalkan dan saldo dipulihkan."), 1;
        }
        db_free_result(houseSellTxn);

        SyncMoney(playerid);
        AuditLog(playerid, playerid, "HOUSE_SOLD", "Rumah dijual kembali dengan pengembalian 50 persen dan akses kunci tamu dibersihkan.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PROPERTI TERJUAL] {FFFFFF}Rumah berhasil dilepas dengan pengembalian 50%. Seluruh akses kunci tamu telah dicabut.");
        return 1;
    }
    if (!strcmp(cmdtext, "/enter", true))
    {
        if (gInsideHouse[playerid]) return RP_SendClientMessage(playerid, COLOR_YELLOW, "Kamu sudah berada di dalam rumah. Gunakan /exit."), 1;
        new houseid = FindNearbyHouse(playerid, 3.5);
        if (!houseid) return RP_SendClientMessage(playerid, COLOR_RED, "Tidak ada pintu rumah di dekatmu."), 1;
        new houseOwner[MAX_PLAYER_NAME + 1], playerName[MAX_PLAYER_NAME + 1], queryLock[128];
        if (!GetHouseOwner(houseid, houseOwner, sizeof houseOwner))
            return RP_SendClientMessage(playerid, COLOR_RED, "Data rumah tidak ditemukan atau database gagal membacanya."), 1;
        SafeName(playerid, playerName, sizeof playerName);
        new locked;
        format(queryLock, sizeof queryLock, "SELECT locked FROM rp_house_locks WHERE house_id=%d LIMIT 1", houseid);
        new DBResult:lockResult = db_query(gDatabase, queryLock);
        if (lockResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kunci rumah. Akses ditolak sementara."), 1;
        if (!db_num_rows(lockResult))
        {
            db_free_result(lockResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Data kunci rumah tidak ditemukan. Akses ditolak sementara."), 1;
        }
        locked = db_get_field_assoc_int(lockResult, "locked");
        db_free_result(lockResult);
        if (locked && strcmp(houseOwner, playerName, false) && !IsHouseKey(playerid, houseid, houseOwner))
            return RP_SendClientMessage(playerid, COLOR_RED, "Pintu rumah terkunci. Kamu tidak memiliki kunci."), 1;
        new interior, Float:insideX, Float:insideY, Float:insideZ, Float:insideA;
        GetHouseInterior(houseid, interior, insideX, insideY, insideZ, insideA);
        SetPlayerInterior(playerid, interior);
        SetPlayerVirtualWorld(playerid, 100 + houseid);
        SetPlayerPos(playerid, insideX, insideY, insideZ);
        SetPlayerFacingAngle(playerid, insideA);
        gInsideHouse[playerid] = true;
        gInsideHouseId[playerid] = houseid;
        AuditLog(playerid, playerid, "HOUSE_ENTER", "Memasuki interior rumah.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PROPERTI] {FFFFFF}Kamu berhasil memasuki rumah. Gunakan /exit untuk kembali ke luar.");
        return 1;
    }
    if (!strcmp(cmdtext, "/exit", true))
    {
        if (!gInsideHouse[playerid] || gInsideHouseId[playerid] < 1 || gInsideHouseId[playerid] > 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "Kamu tidak sedang berada di dalam rumah."), 1;
        new Float:doorX, Float:doorY, Float:doorZ, Float:doorA;
        GetHouseExterior(gInsideHouseId[playerid], doorX, doorY, doorZ, doorA);
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, doorX + 1.2, doorY, doorZ);
        SetPlayerFacingAngle(playerid, doorA);
        gInsideHouse[playerid] = false;
        gInsideHouseId[playerid] = 0;
        SaveLastLocation(playerid);
        AuditLog(playerid, playerid, "HOUSE_EXIT", "Keluar dari interior rumah.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PROPERTI] {FFFFFF}Kamu telah meninggalkan rumah dan kembali ke luar.");
        return 1;
    }
    if (!strcmp(cmdtext, "/lockhouse", true))
    {
        if (!gHouse[playerid] || !IsHouseOwner(playerid, gHouse[playerid]))
            return RP_SendClientMessage(playerid, COLOR_RED, "Perintah ini hanya untuk pemilik rumah."), 1;
        format(query, sizeof query, "SELECT locked FROM rp_house_locks WHERE house_id=%d LIMIT 1", gHouse[playerid]);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal membaca status kunci rumah."), 1;
        if (!db_num_rows(r))
        {
            db_free_result(r);
            return RP_SendClientMessage(playerid, COLOR_RED, "Data kunci rumah tidak ditemukan. Hubungi administrator."), 1;
        }
        new locked = db_get_field_assoc_int(r, "locked");
        db_free_result(r);
        locked = locked ? 0 : 1;
        format(query, sizeof query, "UPDATE rp_house_locks SET locked=%d WHERE house_id=%d", locked, gHouse[playerid]);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Perubahan kunci gagal disimpan. Status tidak diubah."), 1;
        db_free_result(r);
        if (locked)
        {
            AuditLog(playerid, playerid, "HOUSE_LOCKED", "Pemilik mengunci pintu rumah.");
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KEAMANAN PROPERTI] {FFFFFF}Pintu rumah berhasil dikunci.");
        }
        else
        {
            AuditLog(playerid, playerid, "HOUSE_UNLOCKED", "Pemilik membuka kunci pintu rumah.");
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KEAMANAN PROPERTI] {FFFFFF}Pintu rumah berhasil dibuka.");
        }
        return 1;
    }
    if (!strcmp(cmdtext, "/givehousekey", true))
    {
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id) || !gLoggedIn[id])
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[AKSES TAMU] {FFFFFF}Format: /givehousekey ID_PEMAIN"), 1;
        if (!gHouse[playerid] || !IsHouseOwner(playerid, gHouse[playerid]))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI PROPERTI] {FFFFFF}Hanya pemilik terdaftar yang dapat mengelola akses rumah."), 1;
        if (id == playerid) return RP_SendClientMessage(playerid, COLOR_RED, "Kamu sudah memiliki akses sebagai pemilik."), 1;
        SafeName(playerid, name, sizeof name);
        SafeName(id, targetName, sizeof targetName);
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES TAMU] {FFFFFF}Database belum siap. Pemberian kunci dibatalkan."), 1;
        format(query, sizeof query,
            "INSERT OR REPLACE INTO rp_house_keys (house_id,owner,guest,granted_at) VALUES (%d,'%s','%s',datetime('now','localtime'))",
            gHouse[playerid], name, targetName);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Kunci rumah gagal disimpan. Coba lagi."), 1;
        db_free_result(r);
        AuditLog(playerid, id, "HOUSE_KEY_GIVEN", "Pemilik memberikan kunci rumah kepada pemain.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[AKSES TAMU] {FFFFFF}Kunci rumah berhasil diberikan kepada pemain.");
        RP_SendClientMessage(id, COLOR_YELLOW, "Kamu menerima kunci rumah. Kamu dapat masuk saat pintu rumah terkunci.");
        return 1;
    }
    if (!strcmp(cmdtext, "/removehousekey", true))
    {
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id))
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[AKSES TAMU] {FFFFFF}Format: /removehousekey ID_PEMAIN"), 1;
        if (!gHouse[playerid] || !IsHouseOwner(playerid, gHouse[playerid]))
            return RP_SendClientMessage(playerid, COLOR_RED, "Kamu bukan pemilik rumah."), 1;
        SafeName(playerid, name, sizeof name);
        SafeName(id, targetName, sizeof targetName);
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES TAMU] {FFFFFF}Database belum siap. Pencabutan kunci dibatalkan."), 1;
        format(query, sizeof query,
            "DELETE FROM rp_house_keys WHERE house_id=%d AND owner='%s' AND guest='%s'",
            gHouse[playerid], name, targetName);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pencabutan kunci gagal disimpan. Coba lagi."), 1;
        db_free_result(r);
        AuditLog(playerid, id, "HOUSE_KEY_REMOVED", "Pemilik mencabut kunci rumah pemain.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[AKSES TAMU] {FFFFFF}Hak akses kunci rumah pemain telah dicabut.");
        RP_SendClientMessage(id, COLOR_YELLOW, "Akses kunci rumahmu telah dicabut.");
        return 1;
    }
    if (!strcmp(cmdtext, "/businessinfo", true))
    {
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Informasi bisnis tidak tersedia."), 1;
        new ownerName[MAX_PLAYER_NAME + 1], locationState[16], infoLine[192], businessPrice;
        RP_SendClientMessage(playerid, COLOR_YELLOW, "=== PUSAT ASET | INFORMASI BISNIS ===");
        for (new businessId = 1; businessId <= 2; businessId++)
        {
            ownerName[0] = '\0';
            businessPrice = businessId == 1 ? 75000 : 120000;
            format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", businessId);
            new DBResult:businessRow = db_query(gDatabase, query);
            if (businessRow == DBResult:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal membaca informasi bisnis."), 1;
            if (db_num_rows(businessRow)) db_get_field_assoc(businessRow, "owner", ownerName, sizeof ownerName);
            db_free_result(businessRow);
            if (gBusinessLocationConfigured[businessId]) format(locationState, sizeof locationState, "SIAP");
            else format(locationState, sizeof locationState, "BELUM DIATUR");
            format(infoLine, sizeof infoLine, "Bisnis #%d | Harga $%d | Pemilik: %s | Lokasi: %s",
                businessId, businessPrice, strlen(ownerName) ? ownerName : "Belum dimiliki", locationState);
            RP_SendClientMessage(playerid, COLOR_WHITE, infoLine);
        }
        RP_SendClientMessage(playerid, COLOR_YELLOW, "/buybiz ID | /bizstock | /restockbiz ID JUMLAH | /buyfrombiz BISNIS ITEM JUMLAH | /collectbiz | /sellbiz");
        return 1;
    }
    if (!strcmp(cmdtext, "/buybiz", true))
    {
        if (ParseInts(cmdtext, id, amount) < 1)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "Gunakan: /buybiz 1-2"), 1;
        if (id < 1 || id > 2 || gBusiness[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "ID tidak valid atau kamu sudah punya bisnis."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Pembelian bisnis dibatalkan."), 1;

        new price = id == 1 ? 75000 : 120000;
        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", id);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa data bisnis."), 1;
        if (!db_num_rows(r))
        {
            db_free_result(r);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[DATA BISNIS] {FFFFFF}Bisnis tidak ditemukan atau sudah tidak tersedia."), 1;
        }
        db_get_field_assoc(r, "owner", targetName, sizeof targetName);
        db_free_result(r);
        if (strlen(targetName))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[STATUS BISNIS] {FFFFFF}Aset ini sudah memiliki pemilik terdaftar."), 1;
        if (gBank[playerid] < price)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN BISNIS] {FFFFFF}Saldo rekening tidak mencukupi untuk menyelesaikan pembelian bisnis."), 1;

        SafeName(playerid, name, sizeof name);
        new DBResult:transactionResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (transactionResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Pembelian bisnis sedang diproses. Coba lagi."), 1;
        db_free_result(transactionResult);
        format(query, sizeof query, "UPDATE businesses SET owner='%s' WHERE id=%d AND owner=''", name, id);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyimpan kepemilikan bisnis."), 1;
        }
        db_free_result(r);

        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", id);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memverifikasi pembelian. Transaksi dibatalkan."), 1;
        }
        if (db_num_rows(r)) db_get_field_assoc(r, "owner", targetName, sizeof targetName);
        db_free_result(r);
        if (strcmp(targetName, name, false))
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Pembelian gagal: bisnis sudah dibeli pemain lain atau kepemilikan tidak berubah."), 1;
        }

        new oldBank = gBank[playerid], oldBusiness = gBusiness[playerid];
        gBank[playerid] -= price;
        gBusiness[playerid] = id;
        if (!SaveAssets(playerid) || !SaveAccount(playerid))
        {
            gBank[playerid] = oldBank;
            gBusiness[playerid] = oldBusiness;
            db_query(gDatabase, "ROLLBACK");
            SaveAssets(playerid);
            SaveAccount(playerid);
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Pembelian bisnis gagal disimpan. Saldo dan kepemilikan dipulihkan; silakan coba lagi."), 1;
        }
        transactionResult = db_query(gDatabase, "COMMIT");
        if (transactionResult == DBResult:0)
        {
            gBank[playerid] = oldBank;
            gBusiness[playerid] = oldBusiness;
            db_query(gDatabase, "ROLLBACK");
            SaveAssets(playerid);
            SaveAccount(playerid);
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Pembelian bisnis gagal dikonfirmasi. Data pemain dipulihkan."), 1;
        }
        db_free_result(transactionResult);
        SyncMoney(playerid);
        AuditLog(playerid, playerid, "BUSINESS_PURCHASED", "Membeli bisnis dan menyimpan kepemilikan.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "PEMBELIAN BERHASIL | Bisnis resmi menjadi milikmu.");
        return 1;
    }
    if (!strcmp(cmdtext, "/sellbiz", true))
    {
        if (!gBusiness[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ASET BISNIS] {FFFFFF}Akunmu belum memiliki bisnis terdaftar."), 1;
        if (gBusiness[playerid] < 1 || gBusiness[playerid] > 2)
            return RP_SendClientMessage(playerid, COLOR_RED, "Data ID bisnis tidak valid. Hubungi administrator."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Bisnis tidak dijual."), 1;

        new businessId = gBusiness[playerid];
        new refund = businessId == 1 ? 37500 : 60000;
        if (gBank[playerid] > 100000000 - refund)
            return RP_SendClientMessage(playerid, COLOR_RED, "Saldo bank mencapai batas maksimum untuk menerima hasil penjualan bisnis."), 1;

        SafeName(playerid, name, sizeof name);
        format(query, sizeof query, "BEGIN IMMEDIATE");
        new DBResult:transactionResult = db_query(gDatabase, query);
        if (transactionResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal mengunci transaksi penjualan. Coba lagi."), 1;
        db_free_result(transactionResult);

        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", businessId);
        new DBResult:r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kepemilikan bisnis."), 1;
        }
        if (!db_num_rows(r))
        {
            db_free_result(r);
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Data bisnis tidak ditemukan. Hubungi administrator."), 1;
        }
        db_get_field_assoc(r, "owner", targetName, sizeof targetName);
        db_free_result(r);
        if (strcmp(targetName, name, false))
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Bisnis ini tidak lagi terdaftar atas namamu. Tidak ada uang yang dikembalikan."), 1;
        }

        format(query, sizeof query, "SELECT balance FROM rp_business_wallet WHERE business_id=%d LIMIT 1", businessId);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kas bisnis. Penjualan dibatalkan."), 1;
        }
        if (!db_num_rows(r))
        {
            db_free_result(r);
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Data kas bisnis tidak ditemukan. Hubungi administrator."), 1;
        }
        new businessBalance = db_get_field_assoc_int(r, "balance");
        db_free_result(r);
        if (businessBalance > 0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Ambil seluruh uang kas bisnis dengan /collectbiz sebelum menjual bisnis."), 1;
        }

        format(query, sizeof query, "UPDATE businesses SET owner='' WHERE id=%d AND owner='%s'", businessId, name);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memproses penjualan bisnis."), 1;
        }
        db_free_result(r);

        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", businessId);
        r = db_query(gDatabase, query);
        if (r == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memverifikasi penjualan. Transaksi dibatalkan."), 1;
        }
        if (!db_num_rows(r))
        {
            db_free_result(r);
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Data bisnis hilang saat verifikasi. Tidak ada pengembalian saldo."), 1;
        }
        db_get_field_assoc(r, "owner", targetName, sizeof targetName);
        db_free_result(r);
        if (strlen(targetName))
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Penjualan bisnis gagal. Saldo tidak berubah."), 1;
        }

        new oldBank = gBank[playerid], oldBusiness = gBusiness[playerid];
        gBank[playerid] += refund;
        gBusiness[playerid] = 0;
        if (!SaveAssets(playerid) || !SaveAccount(playerid))
        {
            gBank[playerid] = oldBank;
            gBusiness[playerid] = oldBusiness;
            db_query(gDatabase, "ROLLBACK");
            SaveAssets(playerid);
            SaveAccount(playerid);
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Penjualan bisnis gagal disimpan. Transaksi dibatalkan dan saldo dipulihkan."), 1;
        }

        format(query, sizeof query, "COMMIT");
        transactionResult = db_query(gDatabase, query);
        if (transactionResult == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            gBank[playerid] = oldBank;
            gBusiness[playerid] = oldBusiness;
            SaveAssets(playerid);
            SaveAccount(playerid);
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyelesaikan transaksi. Saldo dan bisnis dipulihkan."), 1;
        }
        db_free_result(transactionResult);

        SyncMoney(playerid);
        AuditLog(playerid, playerid, "BUSINESS_SOLD", "Bisnis dijual kembali dengan pengembalian 50 persen.");
        format(msg, sizeof msg, "Bisnis berhasil dijual. Pengembalian $%d masuk ke bank.", refund);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/bizstock", true))
    {
        if (!gBusiness[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "ASET BISNIS | Akunmu belum memiliki bisnis."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "INFORMASI STOK | Database belum siap. Data stok belum dapat ditampilkan."), 1;
        SafeName(playerid, name, sizeof name);
        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", gBusiness[playerid]);
        new DBResult:ownerResult = db_query(gDatabase, query);
        if (ownerResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI BISNIS] {FFFFFF}Data kepemilikan gagal diverifikasi. Silakan coba kembali."), 1;
        if (!db_num_rows(ownerResult))
        {
            db_free_result(ownerResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Data bisnis tidak ditemukan."), 1;
        }
        db_get_field_assoc(ownerResult, "owner", targetName, sizeof targetName);
        db_free_result(ownerResult);
        if (strcmp(targetName, name, false))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES BISNIS] {FFFFFF}Kamu bukan pemilik terdaftar dari bisnis ini."), 1;
        new stockText[640], stockQuery[192], stockQty[3], businessBalance = 0;
        for (new itemid = 1; itemid <= 3; itemid++)
        {
            format(stockQuery, sizeof stockQuery, "SELECT quantity FROM rp_business_stock WHERE business_id=%d AND item_id=%d LIMIT 1", gBusiness[playerid], itemid);
            new DBResult:stockResult = db_query(gDatabase, stockQuery);
            if (stockResult == DBResult:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[INFORMASI STOK] {FFFFFF}Data persediaan bisnis gagal dimuat. Coba kembali."), 1;
            stockQty[itemid - 1] = db_num_rows(stockResult) ? db_get_field_assoc_int(stockResult, "quantity") : 0;
            db_free_result(stockResult);
        }
        format(stockQuery, sizeof stockQuery, "SELECT balance FROM rp_business_wallet WHERE business_id=%d LIMIT 1", gBusiness[playerid]);
        new DBResult:walletResult = db_query(gDatabase, stockQuery);
        if (walletResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KAS BISNIS] {FFFFFF}Saldo kas penjualan gagal dimuat. Coba kembali."), 1;
        if (db_num_rows(walletResult)) businessBalance = db_get_field_assoc_int(walletResult, "balance");
        db_free_result(walletResult);
        format(stockText, sizeof stockText,
            "{49D8BA}PANEL OPERASIONAL BISNIS\n{B8C9DC}Ringkasan persediaan dan keuangan usaha\n\n{49D8BA}01 | PERSEDIAAN BARANG\n{FFFFFF}ROTI                  {E8C477}%d UNIT\n{FFFFFF}AIR MINERAL      {70C8F0}%d UNIT\n{FFFFFF}KOTAK P3K         {72E0B0}%d UNIT\n\n{49D8BA}02 | KAS PENJUALAN\n{E8C477}$%d\n\n{49D8BA}03 | PERINTAH PEMILIK\n{FFFFFF}Restok barang: {E8C477}/restockbiz ID JUMLAH\n{FFFFFF}Ambil pendapatan: {E8C477}/collectbiz\n\n{B8C9DC}Pastikan stok tersedia agar layanan bisnis tetap berjalan.",
            stockQty[0], stockQty[1], stockQty[2], businessBalance);
        ShowRPInfoPanel(playerid, "PANEL STOK & KAS", stockText);
        return 1;
    }
    if (!strcmp(cmdtext, "/restockbiz", true) || strfind(cmdtext, "/restockbiz ", true) == 0)
    {
        if (!gBusiness[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "ASET BISNIS | Akunmu belum memiliki bisnis."), 1;
        if (gBusiness[playerid] < 1 || gBusiness[playerid] > 2)
            return RP_SendClientMessage(playerid, COLOR_RED, "ID bisnis tidak valid. Hubungi administrator."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Restok dibatalkan."), 1;
        SafeName(playerid, name, sizeof name);
        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", gBusiness[playerid]);
        new DBResult:ownerResult = db_query(gDatabase, query);
        if (ownerResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI BISNIS] {FFFFFF}Data pemilik gagal diperiksa. Silakan coba kembali."), 1;
        if (!db_num_rows(ownerResult))
        {
            db_free_result(ownerResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Data bisnis tidak ditemukan."), 1;
        }
        db_get_field_assoc(ownerResult, "owner", targetName, sizeof targetName);
        db_free_result(ownerResult);
        if (strcmp(targetName, name, false))
            return RP_SendClientMessage(playerid, COLOR_RED, "AKSES DITOLAK | Bisnis ini tidak terdaftar atas namamu."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || id < 1 || id > 3 || amount < 1 || amount > 100)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PUSAT BISNIS] {FFFFFF}Format: /restockbiz ITEM JUMLAH\n{B8C9DC}01 Roti | 02 Air Mineral | 03 P3K\nMaksimal 100 unit per transaksi."), 1;
        if (!gBusinessLocationConfigured[gBusiness[playerid]])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LOKASI BISNIS] {FFFFFF}Lokasi belum ditetapkan administrator. Fitur restok belum tersedia."), 1;
        if (GetPlayerInterior(playerid) != gBusinessLocationInterior[gBusiness[playerid]] ||
            GetPlayerVirtualWorld(playerid) != gBusinessLocationWorld[gBusiness[playerid]] ||
            !IsPlayerInRangeOfPoint(playerid, 5.0, gBusinessLocationX[gBusiness[playerid]], gBusinessLocationY[gBusiness[playerid]], gBusinessLocationZ[gBusiness[playerid]]))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[RESTOK BISNIS] {FFFFFF}Datangi lokasi bisnismu dalam radius maksimal 5 meter."), 1;
        new wholesalePrice = id == 1 ? 40 : (id == 2 ? 20 : 200);
        new totalCost = wholesalePrice * amount;
        if (gBank[playerid] < totalCost)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN RESTOK] {FFFFFF}Saldo rekening tidak mencukupi untuk membeli persediaan."), 1;
        new DBResult:transactionResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (transactionResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI STOK] {FFFFFF}Persediaan sedang diperbarui. Tunggu sebentar lalu coba lagi."), 1;
        db_free_result(transactionResult);
        new stockQuery[256], currentStock = 0;
        format(stockQuery, sizeof stockQuery, "SELECT quantity FROM rp_business_stock WHERE business_id=%d AND item_id=%d LIMIT 1", gBusiness[playerid], id);
        new DBResult:stockResult = db_query(gDatabase, stockQuery);
        if (stockResult == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[DATA PERSEDIAAN] {FFFFFF}Stok bisnis gagal dibaca. Transaksi dibatalkan."), 1;
        }
        if (db_num_rows(stockResult)) currentStock = db_get_field_assoc_int(stockResult, "quantity");
        db_free_result(stockResult);
        if (currentStock < 0 || currentStock > 500 - amount)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KAPASITAS STOK] {FFFFFF}Batas persediaan adalah 500 unit untuk setiap jenis barang."), 1;
        }
        format(stockQuery, sizeof stockQuery,
            "UPDATE rp_business_stock SET quantity=quantity+%d,updated_at=CURRENT_TIMESTAMP WHERE business_id=%d AND item_id=%d",
            amount, gBusiness[playerid], id);
        stockResult = db_query(gDatabase, stockQuery);
        if (stockResult == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[RESTOK BISNIS] {FFFFFF}Persediaan gagal diperbarui. Saldo rekening tetap aman."), 1;
        }
        db_free_result(stockResult);
        new DBResult:restockVerify = db_query(gDatabase, "SELECT changes() AS affected");
        if (restockVerify == DBResult:0 || !db_num_rows(restockVerify) || db_get_field_assoc_int(restockVerify, "affected") != 1)
        {
            if (restockVerify != DBResult:0) db_free_result(restockVerify);
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Baris stok bisnis tidak ditemukan atau gagal diperbarui. Saldo tidak dipotong."), 1;
        }
        db_free_result(restockVerify);
        new oldBank = gBank[playerid];
        gBank[playerid] -= totalCost;
        if (!SaveAccount(playerid))
        {
            gBank[playerid] = oldBank;
            db_query(gDatabase, "ROLLBACK");
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Restok gagal disimpan. Saldo dan stok dipulihkan; coba lagi."), 1;
        }
        transactionResult = db_query(gDatabase, "COMMIT");
        if (transactionResult == DBResult:0)
        {
            gBank[playerid] = oldBank;
            db_query(gDatabase, "ROLLBACK");
            SyncMoney(playerid);
            SaveAccount(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "Restok gagal dikonfirmasi. Saldo dan stok dipulihkan."), 1;
        }
        db_free_result(transactionResult);
        SyncMoney(playerid);
        format(msg, sizeof msg, "RESTOK BERHASIL | Persediaan bertambah %d unit. Total biaya grosir: $%d.", amount, totalCost);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, playerid, "BUSINESS_STOCK_RESTOCKED", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/setbizloc", true) || strfind(cmdtext, "/setbizloc ", true) == 0)
    {
        if (gAdminLevel[playerid] < 3)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Senior Admin (level 3) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || id < 1 || id > 2)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PENGATURAN BISNIS] {FFFFFF}Format: /setbizloc ID - berdiri di lokasi bisnis sebelum menjalankan perintah."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Lokasi tidak disimpan."), 1;
        new Float:locX, Float:locY, Float:locZ;
        GetPlayerPos(playerid, locX, locY, locZ);
        new locInterior = GetPlayerInterior(playerid), locWorld = GetPlayerVirtualWorld(playerid);
        format(query, sizeof query,
            "UPDATE rp_business_locations SET x=%.4f,y=%.4f,z=%.4f,interior=%d,world=%d,configured=1 WHERE business_id=%d",
            locX, locY, locZ, locInterior, locWorld, id);
        new DBResult:locationUpdate = db_query(gDatabase, query);
        if (locationUpdate == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal menyimpan lokasi bisnis."), 1;
        db_free_result(locationUpdate);
        gBusinessLocationX[id] = locX;
        gBusinessLocationY[id] = locY;
        gBusinessLocationZ[id] = locZ;
        gBusinessLocationInterior[id] = locInterior;
        gBusinessLocationWorld[id] = locWorld;
        gBusinessLocationConfigured[id] = true;
        RefreshBusinessLocation(id);
        format(msg, sizeof msg, "Lokasi bisnis #%d disimpan di posisi %.1f, %.1f, %.1f.", id, locX, locY, locZ);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, -1, "BUSINESS_LOCATION_SET", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/buyfrombiz", true) || strfind(cmdtext, "/buyfrombiz ", true) == 0)
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Login dan selesaikan karakter terlebih dahulu."), 1;
        new businessId, itemId, buyAmount;
        if (ParseThreeInts(cmdtext, businessId, itemId, buyAmount) < 3 ||
            businessId < 1 || businessId > 2 || itemId < 1 || itemId > 3 || buyAmount < 1 || buyAmount > 10)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[TOKO BISNIS] {FFFFFF}Format: /buyfrombiz BISNIS ITEM JUMLAH\n{B8C9DC}Item: 01=Roti, 02=Air Mineral, 03=P3K\nMaksimal 10 unit per transaksi."), 1;
        if (!gBusinessLocationConfigured[businessId])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TOKO BISNIS] {FFFFFF}Lokasi belum diatur administrator. Pembelian belum tersedia."), 1;
        if (GetPlayerInterior(playerid) != gBusinessLocationInterior[businessId] ||
            GetPlayerVirtualWorld(playerid) != gBusinessLocationWorld[businessId] ||
            !IsPlayerInRangeOfPoint(playerid, 5.0, gBusinessLocationX[businessId], gBusinessLocationY[businessId], gBusinessLocationZ[businessId]))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[JANGKAUAN TOKO] {FFFFFF}Dekati lokasi bisnis dalam radius maksimal 5 meter untuk membeli."), 1;
        if (InventoryTotal(playerid) + buyAmount > 30)
            return RP_SendClientMessage(playerid, COLOR_RED, "Tas penuh. Kapasitas maksimal 30 barang."), 1;
        new retailPrice = itemId == 1 ? 50 : (itemId == 2 ? 25 : 250);
        new totalPrice = retailPrice * buyAmount;
        if (gCash[playerid] < totalPrice)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN TOKO] {FFFFFF}Uang tunai tidak mencukupi untuk transaksi ini."), 1;
        SafeName(playerid, name, sizeof name);
        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", businessId);
        new DBResult:ownerResult = db_query(gDatabase, query);
        if (ownerResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI TOKO] {FFFFFF}Data bisnis gagal diperiksa. Coba kembali."), 1;
        if (!db_num_rows(ownerResult))
        {
            db_free_result(ownerResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Bisnis tidak ditemukan."), 1;
        }
        db_get_field_assoc(ownerResult, "owner", targetName, sizeof targetName);
        db_free_result(ownerResult);
        if (!strlen(targetName))
            return RP_SendClientMessage(playerid, COLOR_RED, "Bisnis belum memiliki pemilik."), 1;
        if (!strcmp(targetName, name, false))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[TRANSAKSI BISNIS] {FFFFFF}Pemilik tidak dapat membeli persediaan dari bisnis miliknya sendiri."), 1;
        new DBResult:transactionResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (transactionResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi sedang sibuk. Coba lagi."), 1;
        db_free_result(transactionResult);
        new stockQuery[256], currentStock = 0;
        format(stockQuery, sizeof stockQuery, "SELECT quantity FROM rp_business_stock WHERE business_id=%d AND item_id=%d LIMIT 1", businessId, itemId);
        new DBResult:stockResult = db_query(gDatabase, stockQuery);
        if (stockResult == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[INFORMASI STOK] {FFFFFF}Persediaan toko gagal dimuat. Pembelian dibatalkan."), 1;
        }
        if (db_num_rows(stockResult)) currentStock = db_get_field_assoc_int(stockResult, "quantity");
        db_free_result(stockResult);
        if (currentStock < buyAmount)
        {
            db_query(gDatabase, "ROLLBACK");
            format(msg, sizeof msg, "Stok bisnis tidak cukup. Tersedia: %d.", currentStock);
            return RP_SendClientMessage(playerid, COLOR_RED, msg), 1;
        }
        format(stockQuery, sizeof stockQuery,
            "UPDATE rp_business_stock SET quantity=quantity-%d,updated_at=CURRENT_TIMESTAMP WHERE business_id=%d AND item_id=%d AND quantity>=%d",
            buyAmount, businessId, itemId, buyAmount);
        stockResult = db_query(gDatabase, stockQuery);
        if (stockResult == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Stok gagal diproses. Pembelian dibatalkan."), 1;
        }
        db_free_result(stockResult);
        new DBResult:buyStockVerify = db_query(gDatabase, "SELECT changes() AS affected");
        if (buyStockVerify == DBResult:0 || !db_num_rows(buyStockVerify) || db_get_field_assoc_int(buyStockVerify, "affected") != 1)
        {
            if (buyStockVerify != DBResult:0) db_free_result(buyStockVerify);
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Stok bisnis tidak berhasil dikurangi. Pembelian dibatalkan."), 1;
        }
        db_free_result(buyStockVerify);
        format(stockQuery, sizeof stockQuery,
            "UPDATE rp_business_wallet SET balance=balance+%d,updated_at=CURRENT_TIMESTAMP WHERE business_id=%d",
            totalPrice, businessId);
        stockResult = db_query(gDatabase, stockQuery);
        if (stockResult == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KAS BISNIS] {FFFFFF}Pendapatan penjualan gagal dicatat. Transaksi dibatalkan."), 1;
        }
        db_free_result(stockResult);
        new DBResult:buyWalletVerify = db_query(gDatabase, "SELECT changes() AS affected");
        if (buyWalletVerify == DBResult:0 || !db_num_rows(buyWalletVerify) || db_get_field_assoc_int(buyWalletVerify, "affected") != 1)
        {
            if (buyWalletVerify != DBResult:0) db_free_result(buyWalletVerify);
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Kas bisnis tidak tersedia. Pembelian dibatalkan tanpa memotong uang."), 1;
        }
        db_free_result(buyWalletVerify);
        new oldCash = gCash[playerid], oldQuantity = gInventory[playerid][itemId];
        gCash[playerid] -= totalPrice;
        gInventory[playerid][itemId] += buyAmount;
        if (!SaveAccount(playerid) || !SaveInventoryItem(playerid, itemId))
        {
            gCash[playerid] = oldCash;
            gInventory[playerid][itemId] = oldQuantity;
            SyncMoney(playerid);
            db_query(gDatabase, "ROLLBACK");
            SaveAccount(playerid);
            SaveInventoryItem(playerid, itemId);
            return RP_SendClientMessage(playerid, COLOR_RED, "Pembelian gagal disimpan. Saldo, stok, dan kas bisnis dipulihkan."), 1;
        }
        transactionResult = db_query(gDatabase, "COMMIT");
        if (transactionResult == DBResult:0)
        {
            gCash[playerid] = oldCash;
            gInventory[playerid][itemId] = oldQuantity;
            SyncMoney(playerid);
            db_query(gDatabase, "ROLLBACK");
            SaveAccount(playerid);
            SaveInventoryItem(playerid, itemId);
            return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi gagal dikonfirmasi. Data pemain dipulihkan."), 1;
        }
        db_free_result(transactionResult);
        SyncMoney(playerid);
        format(msg, sizeof msg, "Pembelian dari bisnis #%d berhasil: %d barang, total $%d.", businessId, buyAmount, totalPrice);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, playerid, "BUSINESS_ITEM_PURCHASED", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/collectbiz", true))
    {
        if (!gBusiness[playerid] || gBusiness[playerid] < 1 || gBusiness[playerid] > 2)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[DASHBOARD BISNIS] {FFFFFF}Tidak ditemukan aset bisnis valid pada akunmu."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "PENARIKAN PENDAPATAN | Database belum siap. Transaksi belum dapat diproses."), 1;
        SafeName(playerid, name, sizeof name);
        targetName[0] = '\0';
        format(query, sizeof query, "SELECT owner FROM businesses WHERE id=%d LIMIT 1", gBusiness[playerid]);
        new DBResult:ownerResult = db_query(gDatabase, query);
        if (ownerResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database gagal memeriksa kepemilikan bisnis."), 1;
        if (!db_num_rows(ownerResult))
        {
            db_free_result(ownerResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "Data bisnis tidak ditemukan."), 1;
        }
        db_get_field_assoc(ownerResult, "owner", targetName, sizeof targetName);
        db_free_result(ownerResult);
        if (strcmp(targetName, name, false))
            return RP_SendClientMessage(playerid, COLOR_RED, "Akses ditolak: bisnis bukan milikmu."), 1;
        new incomeQuery[192], balance = 0;
        format(incomeQuery, sizeof incomeQuery, "SELECT balance FROM rp_business_wallet WHERE business_id=%d LIMIT 1", gBusiness[playerid]);
        new DBResult:incomeResult = db_query(gDatabase, incomeQuery);
        if (incomeResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "KAS BISNIS | Gagal membaca saldo kas penjualan."), 1;
        if (db_num_rows(incomeResult)) balance = db_get_field_assoc_int(incomeResult, "balance");
        db_free_result(incomeResult);
        if (balance <= 0)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[KAS BISNIS] {FFFFFF}Belum ada pendapatan penjualan yang dapat dicairkan."), 1;
        if (balance > 100000000 - gBank[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENARIKAN PENDAPATAN] {FFFFFF}Saldo rekening mencapai batas maksimum untuk menerima dana."), 1;
        new DBResult:transactionResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (transactionResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Kas bisnis sedang diproses. Coba lagi."), 1;
        db_free_result(transactionResult);
        format(incomeQuery, sizeof incomeQuery,
            "UPDATE rp_business_wallet SET balance=0,updated_at=CURRENT_TIMESTAMP WHERE business_id=%d AND balance=%d",
            gBusiness[playerid], balance);
        incomeResult = db_query(gDatabase, incomeQuery);
        if (incomeResult == DBResult:0)
        {
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Kas bisnis gagal diproses."), 1;
        }
        db_free_result(incomeResult);
        new DBResult:collectVerify = db_query(gDatabase, "SELECT changes() AS affected");
        if (collectVerify == DBResult:0 || !db_num_rows(collectVerify) || db_get_field_assoc_int(collectVerify, "affected") != 1)
        {
            if (collectVerify != DBResult:0) db_free_result(collectVerify);
            db_query(gDatabase, "ROLLBACK");
            return RP_SendClientMessage(playerid, COLOR_RED, "Kas bisnis berubah atau tidak berhasil dikunci. Tidak ada uang yang dibayarkan."), 1;
        }
        db_free_result(collectVerify);
        new oldBank = gBank[playerid];
        gBank[playerid] += balance;
        if (!SaveAccount(playerid))
        {
            gBank[playerid] = oldBank;
            db_query(gDatabase, "ROLLBACK");
            SyncMoney(playerid);
            SaveAccount(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "PENARIKAN GAGAL | Pendapatan tidak tersimpan. Saldo dan kas bisnis dipulihkan."), 1;
        }
        transactionResult = db_query(gDatabase, "COMMIT");
        if (transactionResult == DBResult:0)
        {
            gBank[playerid] = oldBank;
            db_query(gDatabase, "ROLLBACK");
            SyncMoney(playerid);
            SaveAccount(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "PENARIKAN GAGAL | Konfirmasi transaksi gagal. Saldo dan kas bisnis dipulihkan."), 1;
        }
        db_free_result(transactionResult);
        SyncMoney(playerid);
        format(msg, sizeof msg, "Pendapatan penjualan $%d berhasil masuk ke rekening bank.", balance);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, playerid, "BUSINESS_SALES_COLLECTED", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/buycar", true) || !strcmp(cmdtext, "/dealer", true))
    {
        if (gOwnedVehicleModel[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "PEMBELIAN DITOLAK | Kamu masih memiliki kendaraan pribadi. Gunakan /sellcar untuk menjualnya terlebih dahulu."), 1;
        if (gJailMinutes[playerid] > 0 || GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "AKSES DEALER DITOLAK | Keluar dari interior dan selesaikan masa tahanan sebelum membeli kendaraan."), 1;
        ShowPlayerDialog(playerid, DIALOG_VEHICLE_DEALER, DIALOG_STYLE_LIST,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}SHOWROOM KENDARAAN",
            "{FFFFFF}INFERNUS       {E8C477}| $10.000\n{FFFFFF}SULTAN         {E8C477}| $15.000\n{FFFFFF}BANSHEE        {E8C477}| $18.000\n{FFFFFF}ELEGY          {E8C477}| $20.000\n{FFFFFF}SENTINEL       {E8C477}| $12.000\n{FFFFFF}PREMIER        {E8C477}| $14.000\n{FFFFFF}CHEETAH        {E8C477}| $22.000\n{FFFFFF}JESTER         {E8C477}| $24.000",
            "BELI", "TUTUP");
        return 1;
    }
    if (!strcmp(cmdtext, "/garage", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Login dan selesaikan karakter terlebih dahulu."), 1;
        ShowPlayerDialog(playerid, DIALOG_GARAGE, DIALOG_STYLE_LIST,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}GARASI PRIBADI",
            "{72E0B0}PANGGIL KENDARAAN\n{E8C477}PARKIR & SIMPAN\n{70C8F0}LIHAT STATUS KENDARAAN",
            "PILIH", "TUTUP");
        return 1;
    }
    if (!strcmp(cmdtext, "/mycar", true))
    {
        if (!gOwnedVehicleModel[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[GARASI PRIBADI] {FFFFFF}Belum ada kendaraan terdaftar pada akunmu."), 1;
        if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Panggil kendaraan dari luar interior dan dunia privat."), 1;
        if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "KENDARAAN SUDAH AKTIF | Gunakan /vlock untuk mengunci atau /parkcar untuk menyimpan."), 1;
        if (!SpawnOwnedVehicle(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "KENDARAAN BELUM DAPAT DIPANGGIL | Pastikan titik parkir aman dan coba kembali."), 1;
        // Spawn hanya membuat objek dunia pada koordinat yang sudah tersimpan.
        // Tidak perlu menulis ulang database di sini; data kendaraan sudah persisten.
        AuditLog(playerid, playerid, "VEHICLE_SPAWNED", "Memanggil kendaraan pribadi dari lokasi parkir tersimpan.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GARASI] {FFFFFF}Kendaraan dipanggil ke lokasi parkir terakhir.");
        return 1;
    }
    if (!strcmp(cmdtext, "/parkcar", true))
    {
        if (gVehicle[playerid] == INVALID_VEHICLE_ID || !IsValidVehicle(gVehicle[playerid]) ||
            !IsPlayerInVehicle(playerid, gVehicle[playerid]) || GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
            return RP_SendClientMessage(playerid, COLOR_RED, "PARKIR DITOLAK | Duduk sebagai pengemudi kendaraan pribadimu terlebih dahulu."), 1;
        if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Kendaraan hanya dapat diparkir di dunia luar."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Kendaraan tidak diparkir."), 1;

        new bool:oldEngineState = gVehicleEngineOn[playerid];
        new DBResult:parkResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (parkResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PARKIR KENDARAAN] {FFFFFF}Database sedang memproses transaksi lain. Kendaraan tetap aktif."), 1;
        db_free_result(parkResult);

        SetOwnedVehicleEngine(playerid, false);
        if (!SaveVehicleData(playerid))
        {
            parkResult = db_query(gDatabase, "ROLLBACK");
            if (parkResult != DBResult:0) db_free_result(parkResult);
            SetOwnedVehicleEngine(playerid, oldEngineState);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PARKIR DIBATALKAN] {FFFFFF}Data kendaraan gagal disimpan. Kendaraan tetap berada di lokasi."), 1;
        }

        parkResult = db_query(gDatabase, "COMMIT");
        if (parkResult == DBResult:0)
        {
            parkResult = db_query(gDatabase, "ROLLBACK");
            if (parkResult != DBResult:0) db_free_result(parkResult);
            SetOwnedVehicleEngine(playerid, oldEngineState);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PARKIR DIBATALKAN] {FFFFFF}Konfirmasi penyimpanan gagal. Kendaraan tetap berada di lokasi."), 1;
        }
        db_free_result(parkResult);

        RemovePlayerFromVehicle(playerid);
        DestroyVehicle(gVehicle[playerid]);
        gVehicle[playerid] = INVALID_VEHICLE_ID;
        AuditLog(playerid, playerid, "VEHICLE_PARKED", "Memarkir kendaraan dan menyimpan koordinat, bahan bakar, dan kondisi.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[GARASI] {FFFFFF}Kendaraan berhasil diparkir. Lokasi, BBM, dan kondisi tersimpan.");
        return 1;
    }
    if (!strcmp(cmdtext, "/engine", true))
    {
        if (!IsPlayerInAnyVehicle(playerid) || GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
            return RP_SendClientMessage(playerid, COLOR_RED, "AKSES KENDARAAN | Duduk di kursi pengemudi untuk mengatur mesin."), 1;
        new currentVehicle = GetPlayerVehicleID(playerid);
        if (currentVehicle == gVehicle[playerid] && IsValidVehicle(currentVehicle))
        {
            if (!gVehicleEngineOn[playerid])
            {
                new Float:health;
                GetVehicleHealth(currentVehicle, health);
                if (gVehicleFuel[playerid] <= 0.0) return RP_SendClientMessage(playerid, COLOR_RED, "BBM HABIS | Kunjungi pom bensin dan gunakan /refuel sebelum menyalakan mesin."), 1;
                if (health <= 250.0) return RP_SendClientMessage(playerid, COLOR_RED, "MESIN TIDAK DAPAT DINYALAKAN | Kondisi kendaraan kritis. Hubungi mekanik."), 1;
                SetOwnedVehicleEngine(playerid, true);
                RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KENDARAAN] {FFFFFF}Mesin kendaraan pribadi berhasil dinyalakan.");
            }
            else
            {
                SetOwnedVehicleEngine(playerid, false);
                if (!SaveVehicleData(playerid)) ReportVehicleSaveFailure(playerid, "perintah /engine");
                RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[KENDARAAN] {FFFFFF}Mesin kendaraan pribadi dimatikan.");
            }
        }
        else
        {
            new engine, lights, alarm, doors, bonnet, boot, objective;
            GetVehicleParamsEx(currentVehicle, engine, lights, alarm, doors, bonnet, boot, objective);
            if (engine == 1)
            {
                SetVehicleParamsEx(currentVehicle, 0, lights, alarm, doors, bonnet, boot, objective);
                RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[KENDARAAN DINAS] {FFFFFF}Mesin kendaraan berhasil dimatikan.");
            }
            else
            {
                SetVehicleParamsEx(currentVehicle, 1, lights, alarm, doors, bonnet, boot, objective);
                RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KENDARAAN DINAS] {FFFFFF}Mesin kendaraan berhasil dinyalakan.");
            }
        }
        return 1;
    }
    if (!strcmp(cmdtext, "/vlock", true))
    {
        if (gVehicle[playerid] == INVALID_VEHICLE_ID || !IsValidVehicle(gVehicle[playerid]))
            return RP_SendClientMessage(playerid, COLOR_RED, "GARASI PRIBADI | Panggil kendaraanmu terlebih dahulu dengan /mycar."), 1;
        if (!IsPlayerInVehicle(playerid, gVehicle[playerid]))
        {
            new Float:carX, Float:carY, Float:carZ;
            GetVehiclePos(gVehicle[playerid], carX, carY, carZ);
            if (GetPlayerDistanceFromPoint(playerid, carX, carY, carZ) > 5.0)
                return RP_SendClientMessage(playerid, COLOR_RED, "KEAMANAN KENDARAAN | Dekati kendaraan maksimal 5 meter untuk mengubah kunci."), 1;
        }
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "SISTEM KEAMANAN TERTUNDA | Database belum siap; status kunci tetap."), 1;

        new bool:oldLockedState = gVehicleLocked[playerid];
        new DBResult:lockResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (lockResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "SISTEM KEAMANAN SIBUK | Status kunci tidak berubah. Coba kembali."), 1;
        db_free_result(lockResult);

        gVehicleLocked[playerid] = !oldLockedState;
        ApplyOwnedVehicleLock(playerid);
        if (!SaveVehicleData(playerid))
        {
            lockResult = db_query(gDatabase, "ROLLBACK");
            if (lockResult != DBResult:0) db_free_result(lockResult);
            gVehicleLocked[playerid] = oldLockedState;
            ApplyOwnedVehicleLock(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "PENYIMPANAN KUNCI GAGAL | Perubahan dibatalkan dan status awal dipulihkan."), 1;
        }

        lockResult = db_query(gDatabase, "COMMIT");
        if (lockResult == DBResult:0)
        {
            lockResult = db_query(gDatabase, "ROLLBACK");
            if (lockResult != DBResult:0) db_free_result(lockResult);
            gVehicleLocked[playerid] = oldLockedState;
            ApplyOwnedVehicleLock(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "KONFIRMASI KUNCI GAGAL | Perubahan dibatalkan dan status awal dipulihkan."), 1;
        }
        db_free_result(lockResult);

        if (gVehicleLocked[playerid])
        {
            AuditLog(playerid, playerid, "VEHICLE_LOCKED", "Mengunci kendaraan pribadi.");
            RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KEAMANAN] {FFFFFF}Kendaraan berhasil dikunci. Akses masuk dibatasi.");
        }
        else
        {
            AuditLog(playerid, playerid, "VEHICLE_UNLOCKED", "Membuka kunci kendaraan pribadi.");
            RP_SendClientMessage(playerid, COLOR_GREEN, "{E8C477}[KEAMANAN] {FFFFFF}Kunci kendaraan dibuka. Akses masuk tersedia.");
        }
        return 1;
    }
    if (!strcmp(cmdtext, "/fuel", true))
    {
        if (!gOwnedVehicleModel[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki kendaraan."), 1;
        format(msg, sizeof msg, "{49D8BA}[STATUS KENDARAAN] {FFFFFF}BBM: %.1f/100 | Kondisi: %.0f/1000",
            gVehicleFuel[playerid], gVehicleStoredHealth[playerid] / 10.0);
        if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
        {
            new Float:health; GetVehicleHealth(gVehicle[playerid], health);
            if (gVehicleEngineOn[playerid])
                format(msg, sizeof msg, "{49D8BA}[STATUS KENDARAAN] {FFFFFF}BBM: %.1f/100 | Kondisi: %.0f%% | Mesin: {72E0B0}MENYALA",
                    gVehicleFuel[playerid], health / 10.0);
            else
                format(msg, sizeof msg, "{49D8BA}[STATUS KENDARAAN] {FFFFFF}BBM: %.1f/100 | Kondisi: %.0f%% | Mesin: {E8C477}MATI",
                    gVehicleFuel[playerid], health / 10.0);
        }
        RP_SendClientMessage(playerid, COLOR_YELLOW, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/refuel", true) || strfind(cmdtext, "/refuel ", true) == 0)
    {
        if (!gOwnedVehicleModel[playerid] || gVehicle[playerid] == INVALID_VEHICLE_ID ||
            !IsValidVehicle(gVehicle[playerid]) || !IsPlayerInVehicle(playerid, gVehicle[playerid]) ||
            GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
            return RP_SendClientMessage(playerid, COLOR_RED, "PENGISIAN BBM | Masuk ke kendaraan pribadi sebagai pengemudi terlebih dahulu."), 1;
        if (!IsNearFuelStation(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "LOKASI TIDAK SESUAI | Dekati area pom bensin untuk mengisi BBM."), 1;
        if (gVehicleEngineOn[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "KEAMANAN PENGISIAN | Matikan mesin menggunakan /engine terlebih dahulu."), 1;
        new litres = ParseCommandInteger(cmdtext, 20);
        if (litres < 1)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "PANDUAN PENGISIAN | Jumlah minimum adalah 1 liter."), 1;
        if (litres > 100)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "PANDUAN PENGISIAN | Maksimum 100 liter dalam satu transaksi."), 1;
        new available = floatround(100.0 - gVehicleFuel[playerid], floatround_floor);
        if (available <= 0) return RP_SendClientMessage(playerid, COLOR_YELLOW, "TANGKI PENUH | Kendaraan tidak membutuhkan tambahan BBM."), 1;
        if (litres > available) litres = available;
        new cost = litres * 10;
        if (gCash[playerid] < cost)
            return RP_SendClientMessage(playerid, COLOR_RED, "PEMBAYARAN DITOLAK | Uang tunai tidak cukup untuk pengisian BBM."), 1;
        new oldCash = gCash[playerid];
        new Float:oldFuel = gVehicleFuel[playerid];
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "LAYANAN POM BENSIN TERTUNDA | Database belum siap; pengisian dibatalkan."), 1;
        new DBResult:refuelResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (refuelResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "TRANSAKSI PENGISIAN GAGAL | Proses tidak dapat dimulai. Coba kembali."), 1;
        db_free_result(refuelResult);

        gCash[playerid] -= cost;
        gVehicleFuel[playerid] += float(litres);
        if (gVehicleFuel[playerid] > 100.0) gVehicleFuel[playerid] = 100.0;

        if (!SaveVehicleData(playerid) || !SaveAccount(playerid))
        {
            refuelResult = db_query(gDatabase, "ROLLBACK");
            if (refuelResult != DBResult:0) db_free_result(refuelResult);
            gCash[playerid] = oldCash;
            gVehicleFuel[playerid] = oldFuel;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "PENYIMPANAN PENGISIAN GAGAL | Transaksi dibatalkan; uang dan BBM dipulihkan."), 1;
        }

        refuelResult = db_query(gDatabase, "COMMIT");
        if (refuelResult == DBResult:0)
        {
            refuelResult = db_query(gDatabase, "ROLLBACK");
            if (refuelResult != DBResult:0) db_free_result(refuelResult);
            gCash[playerid] = oldCash;
            gVehicleFuel[playerid] = oldFuel;
            SyncMoney(playerid);
            return RP_SendClientMessage(playerid, COLOR_RED, "KONFIRMASI PENGISIAN GAGAL | Transaksi dibatalkan; saldo dan BBM dipulihkan."), 1;
        }
        db_free_result(refuelResult);
        SyncMoney(playerid);
        format(msg, sizeof msg, "{49D8BA}[POM BENSIN] {FFFFFF}%d liter ditambahkan | Biaya: $%d | Isi tangki: %.1f/100.", litres, cost, gVehicleFuel[playerid]);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        AuditLog(playerid, playerid, "VEHICLE_REFUELED", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/carcolor", true))
    {
        if (!gOwnedVehicleModel[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki kendaraan."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || id < 0 || id > 255 || amount < 0 || amount > 255)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[KUSTOMISASI KENDARAAN] {FFFFFF}Format: /carcolor WARNA1 WARNA2\n{B8C9DC}Rentang setiap warna: 0-255."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Perubahan warna dibatalkan."), 1;

        new oldColor1 = gVehicleColor1[playerid];
        new oldColor2 = gVehicleColor2[playerid];
        new DBResult:colorResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (colorResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KUSTOMISASI KENDARAAN] {FFFFFF}Database sedang sibuk. Warna kendaraan tidak diubah."), 1;
        db_free_result(colorResult);

        gVehicleColor1[playerid] = id;
        gVehicleColor2[playerid] = amount;
        if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
            ChangeVehicleColor(gVehicle[playerid], id, amount);

        if (!SaveVehicleData(playerid))
        {
            colorResult = db_query(gDatabase, "ROLLBACK");
            if (colorResult != DBResult:0) db_free_result(colorResult);
            gVehicleColor1[playerid] = oldColor1;
            gVehicleColor2[playerid] = oldColor2;
            if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
                ChangeVehicleColor(gVehicle[playerid], oldColor1, oldColor2);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KUSTOMISASI DIBATALKAN] {FFFFFF}Warna baru gagal disimpan. Tampilan kendaraan dikembalikan ke warna sebelumnya."), 1;
        }

        colorResult = db_query(gDatabase, "COMMIT");
        if (colorResult == DBResult:0)
        {
            colorResult = db_query(gDatabase, "ROLLBACK");
            if (colorResult != DBResult:0) db_free_result(colorResult);
            gVehicleColor1[playerid] = oldColor1;
            gVehicleColor2[playerid] = oldColor2;
            if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
                ChangeVehicleColor(gVehicle[playerid], oldColor1, oldColor2);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KUSTOMISASI DIBATALKAN] {FFFFFF}Konfirmasi perubahan gagal. Warna sebelumnya telah dipulihkan."), 1;
        }
        db_free_result(colorResult);
        AuditLog(playerid, playerid, "VEHICLE_COLOR_CHANGED", "Mengubah warna kendaraan pribadi.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KENDARAAN] {FFFFFF}Warna kendaraan berhasil diperbarui dan disimpan.");
        return 1;
    }
    if (!strcmp(cmdtext, "/sellcar", true))
    {
        if (!gOwnedVehicleModel[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki kendaraan."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Kendaraan tidak dijual."), 1;

        if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
        {
            for (new target; target < MAX_PLAYERS; target++)
                if (target != playerid && IsPlayerConnected(target) && IsPlayerInVehicle(target, gVehicle[playerid]))
                    return RP_SendClientMessage(playerid, COLOR_RED, "Keluarkan penumpang dari kendaraan sebelum menjualnya."), 1;
        }

        new oldModel = gOwnedVehicleModel[playerid];
        new oldBank = gBank[playerid];
        new refund = GetVehiclePurchasePrice(oldModel) / 2;
        if (refund <= 0) refund = 5000;
        if (oldBank > 100000000 - refund)
            return RP_SendClientMessage(playerid, COLOR_RED, "Saldo bank mencapai batas maksimum untuk menerima hasil penjualan."), 1;

        // Penjualan adalah satu transaksi SQLite: kendaraan dihapus, aset diperbarui,
        // dan saldo bank dikreditkan bersama-sama atau semuanya dibatalkan.
        SafeName(playerid, name, sizeof name);
        new DBResult:sellResult = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (sellResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database tidak dapat memulai transaksi penjualan. Kendaraan tetap aman."), 1;
        db_free_result(sellResult);

        format(query, sizeof query, "DELETE FROM rp_owned_vehicles WHERE owner='%s'", name);
        sellResult = db_query(gDatabase, query);
        if (sellResult == DBResult:0)
        {
            sellResult = db_query(gDatabase, "ROLLBACK");
            if (sellResult != DBResult:0) db_free_result(sellResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENJUALAN DIBATALKAN] {FFFFFF}Data kendaraan gagal dihapus. Saldo bank tidak berubah."), 1;
        }
        db_free_result(sellResult);

        // Pastikan tepat satu kendaraan benar-benar terhapus sebelum refund diberikan.
        // Jika baris kendaraan hilang/tidak cocok, batalkan agar tidak terjadi refund gratis.
        sellResult = db_query(gDatabase, "SELECT changes() AS affected");
        if (sellResult == DBResult:0 || !db_num_rows(sellResult) || db_get_field_assoc_int(sellResult, "affected") != 1)
        {
            if (sellResult != DBResult:0) db_free_result(sellResult);
            sellResult = db_query(gDatabase, "ROLLBACK");
            if (sellResult != DBResult:0) db_free_result(sellResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI PENJUALAN] {FFFFFF}Data kendaraan tidak sesuai. Transaksi dibatalkan tanpa mengubah saldo."), 1;
        }
        db_free_result(sellResult);

        format(query, sizeof query,
            "INSERT OR REPLACE INTO rp_assets (name,house_id,business_id,vehicle_model) VALUES ('%s',%d,%d,0)",
            name, gHouse[playerid], gBusiness[playerid]);
        sellResult = db_query(gDatabase, query);
        if (sellResult == DBResult:0)
        {
            sellResult = db_query(gDatabase, "ROLLBACK");
            if (sellResult != DBResult:0) db_free_result(sellResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENJUALAN DIBATALKAN] {FFFFFF}Pembaruan aset gagal. Kendaraan dan saldo tetap aman."), 1;
        }
        db_free_result(sellResult);

        format(query, sizeof query, "UPDATE accounts SET bank=%d WHERE name='%s'", oldBank + refund, name);
        sellResult = db_query(gDatabase, query);
        if (sellResult == DBResult:0)
        {
            sellResult = db_query(gDatabase, "ROLLBACK");
            if (sellResult != DBResult:0) db_free_result(sellResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENJUALAN DIBATALKAN] {FFFFFF}Saldo bank gagal diperbarui. Kendaraan tetap aman."), 1;
        }
        db_free_result(sellResult);

        sellResult = db_query(gDatabase, "SELECT changes() AS affected");
        if (sellResult == DBResult:0 || !db_num_rows(sellResult) || db_get_field_assoc_int(sellResult, "affected") != 1)
        {
            if (sellResult != DBResult:0) db_free_result(sellResult);
            sellResult = db_query(gDatabase, "ROLLBACK");
            if (sellResult != DBResult:0) db_free_result(sellResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI BANK] {FFFFFF}Rekening tidak ditemukan. Penjualan dibatalkan dan kendaraan tetap aman."), 1;
        }
        db_free_result(sellResult);

        sellResult = db_query(gDatabase, "COMMIT");
        if (sellResult == DBResult:0)
        {
            sellResult = db_query(gDatabase, "ROLLBACK");
            if (sellResult != DBResult:0) db_free_result(sellResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENJUALAN BELUM TERKONFIRMASI] {FFFFFF}Database gagal mengonfirmasi transaksi. Periksa garasi dan saldo sebelum mencoba kembali."), 1;
        }
        db_free_result(sellResult);

        gBank[playerid] = oldBank + refund;
        gOwnedVehicleModel[playerid] = 0;
        gVehicleLocked[playerid] = false;
        gVehicleEngineOn[playerid] = false;
        if (gVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gVehicle[playerid]))
        {
            if (IsPlayerInVehicle(playerid, gVehicle[playerid])) RemovePlayerFromVehicle(playerid);
            DestroyVehicle(gVehicle[playerid]);
        }
        gVehicle[playerid] = INVALID_VEHICLE_ID;
        SyncMoney(playerid);
        format(msg, sizeof msg, "{49D8BA}[SHOWROOM] {FFFFFF}Kendaraan berhasil dijual. Dana pengembalian $%d telah masuk ke rekening bank.", refund);
        AuditLog(playerid, playerid, "VEHICLE_SOLD", msg);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/heal", true))
    {
        if (gFaction[playerid] != 2 || !gOnDuty[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN MEDIS] {FFFFFF}Akses khusus petugas EMS yang sedang bertugas."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id) || !gLoggedIn[id]) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PERAWATAN EMS] {FFFFFF}Format: /heal ID_PASIEN"), 1;
        if (!IsPlayerInRangeOfPoint(playerid, 5.0, 0.0, 0.0, 0.0) && !IsPlayerInRangeOfPoint(id, 5.0, 0.0, 0.0, 0.0))
        { /* Jarak diverifikasi di bawah menggunakan posisi aktual. */ }
        new Float:px, Float:py, Float:pz; GetPlayerPos(playerid, px, py, pz);
        if (!IsPlayerInRangeOfPoint(id, 5.0, px, py, pz)) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[JANGKAUAN MEDIS] {FFFFFF}Pasien harus berada maksimal 5 meter dari petugas."), 1;
        SetPlayerHealth(id, 100.0); RP_SendClientMessage(id, COLOR_GREEN, "{49D8BA}[PERAWATAN EMS] {FFFFFF}Petugas medis telah memulihkan kesehatanmu hingga 100%."); RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[LAYANAN EMS] {FFFFFF}Perawatan berhasil. Kondisi pasien telah dipulihkan."); return 1;
    }
    if (!strcmp(cmdtext, "/servicehistory", true))
    {
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "Login dan selesaikan karakter terlebih dahulu."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Riwayat servis tidak dapat dibuka."), 1;

        new serviceOwnerName[MAX_PLAYER_NAME + 1], serviceQuery[256];
        SafeName(playerid, serviceOwnerName, sizeof serviceOwnerName);
        format(serviceQuery, sizeof serviceQuery,
            "SELECT mechanic,cost,health_before,serviced_at FROM rp_service_history WHERE owner='%s' ORDER BY id DESC LIMIT 5",
            serviceOwnerName);
        new DBResult:history = db_query(gDatabase, serviceQuery);
        new historyText[1024], mechanicName[MAX_PLAYER_NAME + 1], servicedAt[32], rowCount;
        format(historyText, sizeof historyText, "{49D8BA}MEKANIK\t{E8C477}BIAYA\t{70C8F0}KONDISI AWAL\t{B8C9DC}WAKTU SERVIS\n");
        if (history == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[RIWAYAT SERVIS] {FFFFFF}Data perawatan gagal dimuat. Silakan coba kembali."), 1;
        if (db_num_rows(history) == 0)
            strcat(historyText, "{B8C9DC}Belum ada catatan perawatan.\t-\t-\t-");
        else
        {
            do
            {
                db_get_field(history, 0, mechanicName, sizeof mechanicName);
                db_get_field(history, 3, servicedAt, sizeof servicedAt);
                new cost = db_get_field_int(history, 1);
                new healthBefore = db_get_field_int(history, 2);
                new rowText[192];
                format(rowText, sizeof rowText, "%s{FFFFFF}%s\t{E8C477}$%d\t{70C8F0}%d/1000\t{B8C9DC}%s",
                    rowCount ? ("\n") : (""), mechanicName, cost, healthBefore, servicedAt);
                if (strlen(historyText) + strlen(rowText) >= sizeof historyText)
                    break;
                strcat(historyText, rowText);
                rowCount++;
            }
            while (db_next_row(history) && rowCount < 5);
        }
        db_free_result(history);
        ShowPlayerDialog(playerid, DIALOG_SERVICE_HISTORY, DIALOG_STYLE_TABLIST_HEADERS,
            "{49D8BA}REPUBLIK ROLEPLAY {E8C477}| {FFFFFF}ARSIP PERAWATAN KENDARAAN", historyText, "TUTUP", "");
        return 1;
    }
    if (!strcmp(cmdtext, "/repair", true))
    {
        if (gFaction[playerid] != 3 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[BENGKEL REPUBLIK] {FFFFFF}Perintah ini khusus mekanik yang sedang aktif bertugas."), 1;
        if (IsPlayerInAnyVehicle(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "PROSEDUR BENGKEL | Turun dari kendaraan sebelum memulai perbaikan."), 1;

        new repairedVehicle = INVALID_VEHICLE_ID;
        new Float:nearestDistance = 5.0;
        for (new vehicleid = 1; vehicleid < MAX_VEHICLES; vehicleid++)
        {
            if (!IsValidVehicle(vehicleid)) continue;
            if (GetVehicleVirtualWorld(vehicleid) != GetPlayerVirtualWorld(playerid)) continue;

            new Float:vehicleX, Float:vehicleY, Float:vehicleZ;
            GetVehiclePos(vehicleid, vehicleX, vehicleY, vehicleZ);
            new Float:distance = GetPlayerDistanceFromPoint(playerid, vehicleX, vehicleY, vehicleZ);
            if (distance <= nearestDistance)
            {
                repairedVehicle = vehicleid;
                nearestDistance = distance;
            }
        }
        if (repairedVehicle == INVALID_VEHICLE_ID)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AREA BENGKEL] {FFFFFF}Tidak ada kendaraan dalam jangkauan 5 meter."), 1;

        for (new target; target < MAX_PLAYERS; target++)
        {
            if (IsPlayerConnected(target) && IsPlayerInVehicle(target, repairedVehicle))
                return RP_SendClientMessage(playerid, COLOR_RED, "KESELAMATAN SERVIS | Pastikan seluruh penumpang keluar dari kendaraan."), 1;
        }

        new Float:currentVehicleHealth;
        GetVehicleHealth(repairedVehicle, currentVehicleHealth);
        if (currentVehicleHealth >= 999.0)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}[PEMERIKSAAN BENGKEL] {FFFFFF}Kendaraan masih dalam kondisi prima. Servis belum diperlukan."), 1;

        new repairedOwner = INVALID_PLAYER_ID;
        for (new owner; owner < MAX_PLAYERS; owner++)
        {
            if (!IsPlayerConnected(owner) || !gLoggedIn[owner]) continue;
            if (gVehicle[owner] != repairedVehicle) continue;
            repairedOwner = owner;
            break;
        }

        // Biaya dihitung dari tingkat kerusakan: minimum $100, maksimum $500.
        new repairCost = floatround((1000.0 - currentVehicleHealth) * 0.5) + 100;
        if (repairCost < 100) repairCost = 100;
        if (repairCost > 500) repairCost = 500;

        if (repairedOwner != INVALID_PLAYER_ID && gCash[repairedOwner] < repairCost)
        {
            new paymentMessage[144];
            format(paymentMessage, sizeof paymentMessage,
                "PEMBAYARAN BENGKEL | Pemilik perlu menyiapkan uang tunai $%d untuk servis.", repairCost);
            return RP_SendClientMessage(playerid, COLOR_RED, paymentMessage), 1;
        }

        if (repairedOwner != INVALID_PLAYER_ID)
        {
            if (gDatabase == DB:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "SISTEM BENGKEL | Database belum siap. Servis kendaraan pribadi dibatalkan demi keamanan transaksi."), 1;

            new oldCash = gCash[repairedOwner];
            new Float:oldStoredHealth = gVehicleStoredHealth[repairedOwner];
            new DBResult:repairResult = db_query(gDatabase, "BEGIN IMMEDIATE");
            if (repairResult == DBResult:0)
                return RP_SendClientMessage(playerid, COLOR_RED, "SISTEM BENGKEL | Database sedang sibuk. Silakan ulangi servis beberapa saat lagi."), 1;
            db_free_result(repairResult);

            RepairVehicle(repairedVehicle);
            gCash[repairedOwner] -= repairCost;
            gVehicleStoredHealth[repairedOwner] = 1000.0;
            if (!SaveAccount(repairedOwner) || !SaveVehicleData(repairedOwner))
            {
                repairResult = db_query(gDatabase, "ROLLBACK");
                if (repairResult != DBResult:0) db_free_result(repairResult);
                gCash[repairedOwner] = oldCash;
                gVehicleStoredHealth[repairedOwner] = oldStoredHealth;
                SetVehicleHealth(repairedVehicle, currentVehicleHealth);
                SyncMoney(repairedOwner);
                return RP_SendClientMessage(playerid, COLOR_RED, "TRANSAKSI GAGAL | Servis dibatalkan. Pembayaran dan kondisi kendaraan telah dipulihkan."), 1;
            }

            repairResult = db_query(gDatabase, "COMMIT");
            if (repairResult == DBResult:0)
            {
                repairResult = db_query(gDatabase, "ROLLBACK");
                if (repairResult != DBResult:0) db_free_result(repairResult);
                gCash[repairedOwner] = oldCash;
                gVehicleStoredHealth[repairedOwner] = oldStoredHealth;
                SetVehicleHealth(repairedVehicle, currentVehicleHealth);
                SyncMoney(repairedOwner);
                return RP_SendClientMessage(playerid, COLOR_RED, "TRANSAKSI GAGAL | Penyelesaian servis gagal. Pembayaran dan kondisi kendaraan telah dipulihkan."), 1;
            }
            db_free_result(repairResult);
            SyncMoney(repairedOwner);

            new ownerName[MAX_PLAYER_NAME + 1], mechanicName[MAX_PLAYER_NAME + 1], serviceQuery[512];
            SafeName(repairedOwner, ownerName, sizeof ownerName);
            SafeName(playerid, mechanicName, sizeof mechanicName);
            format(serviceQuery, sizeof serviceQuery,
                "INSERT INTO rp_service_history (owner,mechanic,model,cost,health_before) VALUES ('%s','%s',%d,%d,%d)",
                ownerName, mechanicName, gOwnedVehicleModel[repairedOwner], repairCost, floatround(currentVehicleHealth));
            new DBResult:serviceResult = db_query(gDatabase, serviceQuery);
            new bool:historySaved = (serviceResult != DBResult:0);
            if (historySaved) db_free_result(serviceResult);

            new receipt[192], ownerNotice[160], mechanicNotice[160];
            format(receipt, sizeof receipt,
                "NOTA SERVIS | Biaya $%d dihitung dari tingkat kerusakan. Kondisi kendaraan dipulihkan sepenuhnya.", repairCost);
            AuditLog(playerid, repairedOwner, "PERSONAL_VEHICLE_REPAIRED", receipt);
            format(ownerNotice, sizeof ownerNotice,
                "LAYANAN SELESAI | Kendaraanmu telah diperbaiki. Biaya $%d dipotong dari uang tunai.", repairCost);
            format(mechanicNotice, sizeof mechanicNotice,
                "SERVIS BERHASIL | Kendaraan pelanggan telah pulih. Pembayaran diterima: $%d.", repairCost);
            RP_SendClientMessage(repairedOwner, COLOR_GREEN, ownerNotice);
            RP_SendClientMessage(playerid, COLOR_GREEN, mechanicNotice);
            if (!historySaved)
            {
                RP_SendClientMessage(repairedOwner, COLOR_YELLOW, "Catatan riwayat servis gagal disimpan. Perbaikan dan pembayaran tetap berhasil.");
                RP_SendClientMessage(playerid, COLOR_YELLOW, "Perbaikan berhasil, tetapi catatan riwayat servis gagal disimpan.");
            }
        }
        else
        {
            RepairVehicle(repairedVehicle);
            AuditLog(playerid, -1, "FACTION_VEHICLE_REPAIRED", "Mekanik memperbaiki kendaraan non-pribadi tanpa biaya pemilik.");
            RP_SendClientMessage(playerid, COLOR_GREEN, "SERVIS FASILITAS | Kendaraan non-pribadi berhasil diperbaiki tanpa membebankan biaya kepada mekanik.");
        }
        return 1;
    }
    if (!strcmp(cmdtext, "/evidence", true) || strfind(cmdtext, "/evidence ", true) == 0)
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT BUKTI] {FFFFFF}Akses khusus petugas kepolisian yang sedang bertugas."), 1;
        new detail[160], evidenceType[32], caseID, target;
        if (ParsePlayerRemainder(cmdtext, target, detail, sizeof detail) < 2 ||
            !IsPlayerConnected(target) || !gLoggedIn[target] || !gCharacterReady[target] || target == playerid)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}FORMAT PENCATATAN BUKTI\n{FFFFFF}/evidence ID JENIS_BUKTI DESKRIPSI\n{A4B7C1}Contoh: /evidence 2 Senjata Pistol ditemukan di bagasi."), 1;
        new split = strfind(detail, " ", true);
        if (split <= 0 || split >= sizeof evidenceType)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "Contoh: /evidence 2 Senjata Pistol ditemukan di bagasi."), 1;
        strmid(evidenceType, detail, 0, split, sizeof evidenceType);
        new evidenceDetail[128];
        format(evidenceDetail, sizeof evidenceDetail, "%s", detail[split + 1]);
        if (!strlen(evidenceDetail)) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[DATA BUKTI] {FFFFFF}Deskripsi temuan wajib diisi agar perkara dapat diproses."), 1;
        caseID = CreatePoliceCase(playerid, target, "BUKTI", evidenceDetail);
        if (caseID <= 0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT BUKTI] {FFFFFF}Berkas perkara gagal dibuat. Coba kembali."), 1;
        new officerName[MAX_PLAYER_NAME + 1], safeType[32], safeDetail[160], evidenceQuery[512];
        SafeName(playerid, officerName, sizeof officerName);
        SQLSafeText(evidenceType, safeType, sizeof safeType);
        SQLSafeText(evidenceDetail, safeDetail, sizeof safeDetail);
        format(evidenceQuery, sizeof evidenceQuery,
            "INSERT INTO rp_police_evidence (case_id,evidence_type,details,submitted_by) VALUES (%d,'%s','%s','%s')",
            caseID, safeType, safeDetail, officerName);
        new DBResult:evidenceResult = db_query(gDatabase, evidenceQuery);
        if (evidenceResult == DBResult:0)
        {
            format(evidenceQuery, sizeof evidenceQuery, "DELETE FROM rp_police_cases WHERE id=%d", caseID);
            new DBResult:cleanup = db_query(gDatabase, evidenceQuery);
            if (cleanup != DBResult:0) db_free_result(cleanup);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PUSAT BUKTI] {FFFFFF}Penyimpanan bukti gagal. Berkas perkara dibatalkan."), 1;
        }
        db_free_result(evidenceResult);
        new evidenceMessage[128];
        format(evidenceMessage, sizeof evidenceMessage, "BUKTI TERCATAT | Perkara #%d | Kategori: %s.", caseID, safeType);
        RP_SendClientMessage(playerid, COLOR_GREEN, evidenceMessage);
        AuditLog(playerid, target, "POLICE_EVIDENCE_ADDED", evidenceMessage);
        return 1;
    }
    if (!strcmp(cmdtext, "/ticket", true) || strfind(cmdtext, "/ticket ", true) == 0)
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN TILANG] {FFFFFF}Hanya petugas kepolisian yang sedang bertugas dapat menerbitkan tilang."), 1;
        new reason[160], target, fineAmount, caseID, suspect[MAX_PLAYER_NAME + 1], officer[MAX_PLAYER_NAME + 1], safeReason[160], ticketQuery[512];
        if (ParsePlayerAmountReason(cmdtext, target, fineAmount, reason, sizeof reason) < 3 ||
            !IsPlayerConnected(target) || !gLoggedIn[target] || !gCharacterReady[target] || target == playerid ||
            fineAmount < 1 || fineAmount > 50000 || !strlen(reason))
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}PENERBITAN SURAT TILANG\n{FFFFFF}/ticket ID DENDA ALASAN\n{A4B7C1}Maksimum denda $50000. Cantumkan alasan secara jelas."), 1;
        SafeName(target, suspect, sizeof suspect);
        SafeName(playerid, officer, sizeof officer);
        SQLSafeText(reason, safeReason, sizeof safeReason);
        caseID = CreatePoliceCase(playerid, target, "TILANG", safeReason);
        if (caseID <= 0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN TILANG] {FFFFFF}Berkas tilang gagal dibuat. Tidak ada denda yang diterbitkan."), 1;
        format(ticketQuery, sizeof ticketQuery,
            "INSERT INTO rp_police_tickets (case_id,suspect,officer,amount,status,reason) VALUES (%d,'%s','%s',%d,1,'%s')",
            caseID, suspect, officer, fineAmount, safeReason);
        new DBResult:ticketResult = db_query(gDatabase, ticketQuery);
        if (ticketResult == DBResult:0)
        {
            format(ticketQuery, sizeof ticketQuery, "DELETE FROM rp_police_cases WHERE id=%d", caseID);
            new DBResult:cleanup = db_query(gDatabase, ticketQuery);
            if (cleanup != DBResult:0) db_free_result(cleanup);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN TILANG] {FFFFFF}Data tilang gagal disimpan. Penerbitan dibatalkan."), 1;
        }
        db_free_result(ticketResult);
        new notice[160];
        new ticketID = GetLastPoliceInsertID();
        if (ticketID <= 0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN TILANG] {FFFFFF}Tilang tersimpan, tetapi nomor ID tidak terbaca. Hubungi administrator."), 1;
        format(notice, sizeof notice, "Kamu menerima tilang $%d. ID tilang #%d. Bayar dengan /payticket %d.", fineAmount, ticketID, ticketID);
        RP_SendClientMessage(target, COLOR_RED, notice);
        format(notice, sizeof notice, "Tilang $%d diterbitkan. Perkara #%d.", fineAmount, caseID);
        RP_SendClientMessage(playerid, COLOR_GREEN, notice);
        AuditLog(playerid, target, "POLICE_TICKET_ISSUED", notice);
        return 1;
    }
    if (!strcmp(cmdtext, "/payticket", true) || strfind(cmdtext, "/payticket ", true) == 0)
    {
        new ticketID = ParseCommandInteger(cmdtext, 0), owner[MAX_PLAYER_NAME + 1], payQuery[384], fineAmount;
        if (ticketID <= 0 || gDatabase == DB:0 || !gLoggedIn[playerid])
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}PEMBAYARAN DENDA\n{FFFFFF}/payticket ID_TILANG\n{A4B7C1}Gunakan nomor ID yang tercantum pada surat tilangmu."), 1;
        SafeName(playerid, owner, sizeof owner);
        new DBResult:transaction = db_query(gDatabase, "BEGIN IMMEDIATE TRANSACTION");
        if (transaction == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN TILANG] {FFFFFF}Sistem sedang memproses transaksi lain. Silakan coba kembali."), 1;
        db_free_result(transaction);
        format(payQuery, sizeof payQuery, "SELECT amount FROM rp_police_tickets WHERE id=%d AND suspect='%s' AND status=1 LIMIT 1", ticketID, owner);
        new DBResult:payResult = db_query(gDatabase, payQuery);
        if (payResult == DBResult:0)
        {
            transaction = db_query(gDatabase, "ROLLBACK");
            if (transaction != DBResult:0) db_free_result(transaction);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN TILANG] {FFFFFF}Data tagihan gagal dimuat. Saldo belum dipotong."), 1;
        }
        if (!db_num_rows(payResult))
        {
            db_free_result(payResult);
            transaction = db_query(gDatabase, "ROLLBACK");
            if (transaction != DBResult:0) db_free_result(transaction);
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[STATUS TILANG] {FFFFFF}Data tidak ditemukan, bukan milik karaktermu, atau sudah lunas."), 1;
        }
        fineAmount = db_get_field_assoc_int(payResult, "amount");
        db_free_result(payResult);
        if (fineAmount <= 0 || gCash[playerid] < fineAmount)
        {
            transaction = db_query(gDatabase, "ROLLBACK");
            if (transaction != DBResult:0) db_free_result(transaction);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN TILANG] {FFFFFF}Uang tunai tidak mencukupi. Periksa saldo dan coba kembali."), 1;
        }
        new oldCash = gCash[playerid];
        gCash[playerid] -= fineAmount;
        if (!SaveAccount(playerid))
        {
            gCash[playerid] = oldCash;
            transaction = db_query(gDatabase, "ROLLBACK");
            if (transaction != DBResult:0) db_free_result(transaction);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN TILANG] {FFFFFF}Pembayaran gagal disimpan. Saldo tetap aman."), 1;
        }
        format(payQuery, sizeof payQuery, "UPDATE rp_police_tickets SET status=0,paid_at=datetime('now','localtime') WHERE id=%d AND suspect='%s' AND status=1", ticketID, owner);
        payResult = db_query(gDatabase, payQuery);
        if (payResult == DBResult:0)
        {
            gCash[playerid] = oldCash;
            transaction = db_query(gDatabase, "ROLLBACK");
            if (transaction != DBResult:0) db_free_result(transaction);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN TILANG] {FFFFFF}Status tagihan gagal diperbarui. Transaksi dibatalkan."), 1;
        }
        db_free_result(payResult);
        transaction = db_query(gDatabase, "COMMIT");
        if (transaction == DBResult:0)
        {
            gCash[playerid] = oldCash;
            transaction = db_query(gDatabase, "ROLLBACK");
            if (transaction != DBResult:0) db_free_result(transaction);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PEMBAYARAN TILANG] {FFFFFF}Konfirmasi pembayaran gagal. Transaksi dibatalkan dan saldo dipulihkan."), 1;
        }
        db_free_result(transaction);
        SyncMoney(playerid);
        new paidNotice[120];
        format(paidNotice, sizeof paidNotice, "PEMBAYARAN TILANG BERHASIL | Tagihan #%d sebesar $%d telah dilunasi.", ticketID, fineAmount);
        RP_SendClientMessage(playerid, COLOR_GREEN, paidNotice);
        AuditLog(playerid, playerid, "POLICE_TICKET_PAID", paidNotice);
        return 1;
    }
    if (!strcmp(cmdtext, "/warrant", true) || strfind(cmdtext, "/warrant ", true) == 0)
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[SURAT PENANGKAPAN] {FFFFFF}Akses khusus petugas kepolisian yang sedang bertugas."), 1;
        new reason[160], target, caseID, suspect[MAX_PLAYER_NAME + 1], officer[MAX_PLAYER_NAME + 1], safeReason[160], warrantQuery[512];
        if (ParsePlayerRemainder(cmdtext, target, reason, sizeof reason) < 2 ||
            !IsPlayerConnected(target) || !gLoggedIn[target] || !gCharacterReady[target] || target == playerid || !strlen(reason))
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}PENERBITAN SURAT PENANGKAPAN\n{FFFFFF}/warrant ID ALASAN\n{A4B7C1}Wajib sertakan alasan yang jelas dan dapat dipertanggungjawabkan."), 1;
        SafeName(target, suspect, sizeof suspect);
        SafeName(playerid, officer, sizeof officer);
        SQLSafeText(reason, safeReason, sizeof safeReason);
        caseID = CreatePoliceCase(playerid, target, "SURAT PENANGKAPAN", safeReason);
        if (caseID <= 0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[SURAT PENANGKAPAN] {FFFFFF}Berkas perkara gagal dibuat. Surat tidak diterbitkan."), 1;
        format(warrantQuery, sizeof warrantQuery,
            "INSERT INTO rp_police_warrants (case_id,suspect,officer,reason,status) VALUES (%d,'%s','%s','%s',1)",
            caseID, suspect, officer, safeReason);
        new DBResult:warrantResult = db_query(gDatabase, warrantQuery);
        if (warrantResult == DBResult:0)
        {
            format(warrantQuery, sizeof warrantQuery, "DELETE FROM rp_police_cases WHERE id=%d", caseID);
            new DBResult:cleanup = db_query(gDatabase, warrantQuery);
            if (cleanup != DBResult:0) db_free_result(cleanup);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[SURAT PENANGKAPAN] {FFFFFF}Surat gagal disimpan. Penerbitan dibatalkan."), 1;
        }
        db_free_result(warrantResult);
        new warrantNotice[144];
        new warrantID = GetLastPoliceInsertID();
        if (warrantID <= 0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[SURAT PENANGKAPAN] {FFFFFF}Surat tersimpan, tetapi nomor ID tidak terbaca. Hubungi administrator."), 1;
        format(warrantNotice, sizeof warrantNotice, "SURAT PENANGKAPAN TERBIT | Nomor #%d | Subjek: %s.", warrantID, gCharacterName[target]);
        RP_SendClientMessage(playerid, COLOR_GREEN, warrantNotice);
        RP_SendClientMessage(target, COLOR_RED, "{E8C477}[PEMBERITAHUAN KEPOLISIAN] {FFFFFF}Surat penangkapan resmi telah diterbitkan atas nama karaktermu.");
        AuditLog(playerid, target, "POLICE_WARRANT_ISSUED", warrantNotice);
        return 1;
    }
    if (!strcmp(cmdtext, "/warrants", true))
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP KEPOLISIAN] {FFFFFF}Daftar surat penangkapan hanya dapat dibuka petugas Polisi yang sedang bertugas."), 1;
        new warrantQuery[256], warrantLine[160], suspectName[MAX_PLAYER_NAME + 1], officerName[MAX_PLAYER_NAME + 1], reason[72], issuedAt[32], rows;
        format(warrantQuery, sizeof warrantQuery, "SELECT id,suspect,officer,reason,status,issued_at FROM rp_police_warrants ORDER BY id DESC LIMIT 10");
        new DBResult:warrantRows = db_query(gDatabase, warrantQuery);
        if (warrantRows == DBResult:0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP KEPOLISIAN] {FFFFFF}Daftar surat penangkapan gagal dimuat. Coba kembali."), 1;
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}ARSIP KEPOLISIAN {E8C477}| {FFFFFF}10 SURAT PENANGKAPAN TERBARU");
        if (!db_num_rows(warrantRows)) RP_SendClientMessage(playerid, COLOR_WHITE, "{A4B7C1}Belum ada surat penangkapan yang tercatat.");
        else
        {
            do
            {
                new warrantID = db_get_field_assoc_int(warrantRows, "id");
                new status = db_get_field_assoc_int(warrantRows, "status");
                db_get_field_assoc(warrantRows, "suspect", suspectName, sizeof suspectName);
                db_get_field_assoc(warrantRows, "officer", officerName, sizeof officerName);
                db_get_field_assoc(warrantRows, "reason", reason, sizeof reason);
                db_get_field_assoc(warrantRows, "issued_at", issuedAt, sizeof issuedAt);
                new statusText[16];
                if (status) format(statusText, sizeof statusText, "AKTIF");
                else format(statusText, sizeof statusText, "DILAKSANAKAN");
                format(warrantLine, sizeof warrantLine, "#%d %s | %s | %s | %s", warrantID, suspectName, statusText, reason, issuedAt);
                RP_SendClientMessage(playerid, COLOR_WHITE, warrantLine);
                rows++;
            }
            while (db_next_row(warrantRows) && rows < 10);
        }
        db_free_result(warrantRows);
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{A4B7C1}Untuk melihat kronologi dan bukti, gunakan /casedetail ID_PERKARA.");
        return 1;
    }
    if (!strcmp(cmdtext, "/mytickets", true))
    {
        if (!gLoggedIn[playerid] || gDatabase == DB:0) return 1;
        new owner[MAX_PLAYER_NAME + 1], ticketQuery[256], ticketLine[160], reason[72], issuedAt[32], rows;
        SafeName(playerid, owner, sizeof owner);
        format(ticketQuery, sizeof ticketQuery, "SELECT id,amount,status,reason,issued_at FROM rp_police_tickets WHERE suspect='%s' ORDER BY id DESC LIMIT 10", owner);
        new DBResult:ticketRows = db_query(gDatabase, ticketQuery);
        if (ticketRows == DBResult:0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP LALU LINTAS] {FFFFFF}Riwayat tilang gagal dimuat. Coba kembali."), 1;
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}ARSIP LALU LINTAS {E8C477}| {FFFFFF}RIWAYAT TILANG");
        if (!db_num_rows(ticketRows)) RP_SendClientMessage(playerid, COLOR_WHITE, "{A4B7C1}Tidak ada catatan tilang untuk karaktermu.");
        else
        {
            do
            {
                new ticketID = db_get_field_assoc_int(ticketRows, "id");
                new ticketAmount = db_get_field_assoc_int(ticketRows, "amount");
                new status = db_get_field_assoc_int(ticketRows, "status");
                db_get_field_assoc(ticketRows, "reason", reason, sizeof reason);
                db_get_field_assoc(ticketRows, "issued_at", issuedAt, sizeof issuedAt);
                new statusText[12];
                if (status) format(statusText, sizeof statusText, "BELUM BAYAR");
                else format(statusText, sizeof statusText, "LUNAS");
                format(ticketLine, sizeof ticketLine, "#%d $%d %s | %s | %s", ticketID, ticketAmount, statusText, reason, issuedAt);
                RP_SendClientMessage(playerid, COLOR_WHITE, ticketLine);
                rows++;
            }
            while (db_next_row(ticketRows) && rows < 10);
        }
        db_free_result(ticketRows);
        return 1;
    }
    if (!strcmp(cmdtext, "/policecases", true))
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP PERKARA] {FFFFFF}Daftar hanya dapat diakses polisi yang sedang bertugas."), 1;
        new caseQuery[256], line[180], suspectName[MAX_PLAYER_NAME + 1], officerName[MAX_PLAYER_NAME + 1], typeName[32], summary[80], createdAt[32], rows;
        format(caseQuery, sizeof caseQuery, "SELECT id,suspect,officer,case_type,summary,created_at,status FROM rp_police_cases ORDER BY id DESC LIMIT 10");
        new DBResult:caseRows = db_query(gDatabase, caseQuery);
        if (caseRows == DBResult:0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP PERKARA] {FFFFFF}Data perkara gagal dimuat. Silakan coba kembali."), 1;
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}PUSAT PERKARA {E8C477}| {FFFFFF}10 BERKAS TERBARU");
        if (!db_num_rows(caseRows)) RP_SendClientMessage(playerid, COLOR_WHITE, "{A4B7C1}Belum ada berkas perkara yang tercatat.");
        else
        {
            do
            {
                new caseID = db_get_field_assoc_int(caseRows, "id"), status = db_get_field_assoc_int(caseRows, "status");
                db_get_field_assoc(caseRows, "suspect", suspectName, sizeof suspectName);
                db_get_field_assoc(caseRows, "officer", officerName, sizeof officerName);
                db_get_field_assoc(caseRows, "case_type", typeName, sizeof typeName);
                db_get_field_assoc(caseRows, "summary", summary, sizeof summary);
                db_get_field_assoc(caseRows, "created_at", createdAt, sizeof createdAt);
                new caseStatusText[12];
                if (status) format(caseStatusText, sizeof caseStatusText, "AKTIF");
                else format(caseStatusText, sizeof caseStatusText, "SELESAI");
                format(line, sizeof line, "#%d %s | %s | %s | %s", caseID, typeName, suspectName, caseStatusText, createdAt);
                RP_SendClientMessage(playerid, COLOR_WHITE, line);
                rows++;
            }
            while (db_next_row(caseRows) && rows < 10);
        }
        db_free_result(caseRows);
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{A4B7C1}Gunakan /casedetail ID untuk membuka ringkasan dan bukti perkara.");
        return 1;
    }
    if (!strcmp(cmdtext, "/casedetail", true) || strfind(cmdtext, "/casedetail ", true) == 0)
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[DETAIL PERKARA] {FFFFFF}Akses khusus polisi yang sedang bertugas."), 1;
        new caseID = ParseCommandInteger(cmdtext, 0), caseQuery[384], suspectName[MAX_PLAYER_NAME + 1], officerName[MAX_PLAYER_NAME + 1], typeName[32], summary[160], createdAt[32], detailLine[180];
        if (caseID <= 0) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[DETAIL PERKARA] {FFFFFF}Format: /casedetail ID_PERKARA"), 1;
        format(caseQuery, sizeof caseQuery, "SELECT suspect,officer,case_type,summary,created_at,status FROM rp_police_cases WHERE id=%d LIMIT 1", caseID);
        new DBResult:caseRow = db_query(gDatabase, caseQuery);
        if (caseRow == DBResult:0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[DETAIL PERKARA] {FFFFFF}Data perkara gagal dimuat. Silakan coba kembali."), 1;
        if (!db_num_rows(caseRow)) { db_free_result(caseRow); return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[DETAIL PERKARA] {FFFFFF}Nomor perkara tidak ditemukan dalam arsip."), 1; }
        db_get_field_assoc(caseRow, "suspect", suspectName, sizeof suspectName);
        db_get_field_assoc(caseRow, "officer", officerName, sizeof officerName);
        db_get_field_assoc(caseRow, "case_type", typeName, sizeof typeName);
        db_get_field_assoc(caseRow, "summary", summary, sizeof summary);
        db_get_field_assoc(caseRow, "created_at", createdAt, sizeof createdAt);
        format(detailLine, sizeof detailLine, "{49D8BA}BERKAS #%d | %s | Terlapor: %s | Penyidik: %s", caseID, typeName, suspectName, officerName);
        RP_SendClientMessage(playerid, COLOR_YELLOW, detailLine);
        format(detailLine, sizeof detailLine, "{FFFFFF}RINGKASAN: %s | TANGGAL: %s", summary, createdAt);
        RP_SendClientMessage(playerid, COLOR_WHITE, detailLine);
        db_free_result(caseRow);
        format(caseQuery, sizeof caseQuery, "SELECT evidence_type,details,submitted_by,submitted_at FROM rp_police_evidence WHERE case_id=%d ORDER BY id ASC LIMIT 5", caseID);
        caseRow = db_query(gDatabase, caseQuery);
        if (caseRow != DBResult:0)
        {
            while (db_num_rows(caseRow))
            {
                new evidenceType[32], evidenceText[100], submitter[25], submittedAt[32];
                db_get_field_assoc(caseRow, "evidence_type", evidenceType, sizeof evidenceType);
                db_get_field_assoc(caseRow, "details", evidenceText, sizeof evidenceText);
                db_get_field_assoc(caseRow, "submitted_by", submitter, sizeof submitter);
                db_get_field_assoc(caseRow, "submitted_at", submittedAt, sizeof submittedAt);
                format(detailLine, sizeof detailLine, "BUKTI: %s | %s | %s | %s", evidenceType, evidenceText, submitter, submittedAt);
                RP_SendClientMessage(playerid, COLOR_WHITE, detailLine);
                if (!db_next_row(caseRow)) break;
            }
            db_free_result(caseRow);
        }
        format(caseQuery, sizeof caseQuery, "SELECT id,amount,status,reason,issued_at,paid_at FROM rp_police_tickets WHERE case_id=%d ORDER BY id DESC LIMIT 5", caseID);
        caseRow = db_query(gDatabase, caseQuery);
        if (caseRow != DBResult:0)
        {
            while (db_num_rows(caseRow))
            {
                new ticketID = db_get_field_assoc_int(caseRow, "id");
                new ticketAmount = db_get_field_assoc_int(caseRow, "amount");
                new ticketStatus = db_get_field_assoc_int(caseRow, "status");
                new ticketReason[80], ticketDate[32], paidDate[32], ticketLine[180], ticketStatusText[16];
                db_get_field_assoc(caseRow, "reason", ticketReason, sizeof ticketReason);
                db_get_field_assoc(caseRow, "issued_at", ticketDate, sizeof ticketDate);
                db_get_field_assoc(caseRow, "paid_at", paidDate, sizeof paidDate);
                if (ticketStatus) format(ticketStatusText, sizeof ticketStatusText, "BELUM BAYAR");
                else format(ticketStatusText, sizeof ticketStatusText, "LUNAS");
                if (ticketStatus) format(ticketLine, sizeof ticketLine, "TILANG #%d $%d %s | %s | %s", ticketID, ticketAmount, ticketStatusText, ticketReason, ticketDate);
                else format(ticketLine, sizeof ticketLine, "TILANG #%d $%d %s | %s | Lunas: %s", ticketID, ticketAmount, ticketStatusText, ticketReason, paidDate);
                RP_SendClientMessage(playerid, COLOR_WHITE, ticketLine);
                if (!db_next_row(caseRow)) break;
            }
            db_free_result(caseRow);
        }
        format(caseQuery, sizeof caseQuery, "SELECT id,status,reason,issued_at,executed_at FROM rp_police_warrants WHERE case_id=%d ORDER BY id DESC LIMIT 5", caseID);
        caseRow = db_query(gDatabase, caseQuery);
        if (caseRow != DBResult:0)
        {
            while (db_num_rows(caseRow))
            {
                new warrantID = db_get_field_assoc_int(caseRow, "id");
                new warrantStatus = db_get_field_assoc_int(caseRow, "status");
                new warrantReason[80], warrantDate[32], warrantExecuted[32], warrantLine[180], warrantStatusText[16];
                db_get_field_assoc(caseRow, "reason", warrantReason, sizeof warrantReason);
                db_get_field_assoc(caseRow, "issued_at", warrantDate, sizeof warrantDate);
                db_get_field_assoc(caseRow, "executed_at", warrantExecuted, sizeof warrantExecuted);
                if (warrantStatus) format(warrantStatusText, sizeof warrantStatusText, "AKTIF");
                else format(warrantStatusText, sizeof warrantStatusText, "DILAKSANAKAN");
                if (warrantStatus) format(warrantLine, sizeof warrantLine, "SURAT #%d %s | %s | %s", warrantID, warrantStatusText, warrantReason, warrantDate);
                else format(warrantLine, sizeof warrantLine, "SURAT #%d %s | %s | Eksekusi: %s", warrantID, warrantStatusText, warrantReason, warrantExecuted);
                RP_SendClientMessage(playerid, COLOR_WHITE, warrantLine);
                if (!warrantStatus)
                {
                    new recordQuery[256], recordLine[160], arrestOfficer[MAX_PLAYER_NAME + 1], releasedBy[MAX_PLAYER_NAME + 1], arrestDate[32], releaseDate[32], recordRows;
                    format(recordQuery, sizeof recordQuery, "SELECT officer,minutes,status,arrested_at,released_by,released_at FROM rp_criminal_records WHERE suspect='%s' AND reason='Penahanan berdasarkan surat #%d' ORDER BY id DESC LIMIT 3", suspectName, warrantID);
                    new DBResult:recordResult = db_query(gDatabase, recordQuery);
                    if (recordResult != DBResult:0)
                    {
                        while (db_num_rows(recordResult) && recordRows < 3)
                        {
                            new jailMinutes = db_get_field_assoc_int(recordResult, "minutes");
                            new recordStatus = db_get_field_assoc_int(recordResult, "status");
                            db_get_field_assoc(recordResult, "officer", arrestOfficer, sizeof arrestOfficer);
                            db_get_field_assoc(recordResult, "released_by", releasedBy, sizeof releasedBy);
                            db_get_field_assoc(recordResult, "arrested_at", arrestDate, sizeof arrestDate);
                            db_get_field_assoc(recordResult, "released_at", releaseDate, sizeof releaseDate);
                            if (recordStatus) format(recordLine, sizeof recordLine, "RIWAYAT: %d menit | Petugas %s | %s | MASIH AKTIF", jailMinutes, arrestOfficer, arrestDate);
                            else format(recordLine, sizeof recordLine, "RIWAYAT: %d menit | Petugas %s | %s | Bebas %s (%s)", jailMinutes, arrestOfficer, arrestDate, releasedBy, releaseDate);
                            RP_SendClientMessage(playerid, COLOR_YELLOW, recordLine);
                            recordRows++;
                            if (!db_next_row(recordResult)) break;
                        }
                        db_free_result(recordResult);
                    }
                }
                if (!db_next_row(caseRow)) break;
            }
            db_free_result(caseRow);
        }
        return 1;
    }
    if (!strcmp(cmdtext, "/arrest", true) || strfind(cmdtext, "/arrest ", true) == 0)
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES KEPOLISIAN] {FFFFFF}Layanan ini khusus petugas Polisi yang sedang bertugas."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || !gLoggedIn[id] || !gCharacterReady[id] || id == playerid || amount < 1 || amount > 60)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PROSEDUR PENAHANAN] {FFFFFF}Format: /arrest ID MENIT (1-60)"), 1;
        if (!gCuffed[id]) return RP_SendClientMessage(playerid, COLOR_RED, "Borgol target terlebih dahulu dengan /cuff ID."), 1;
        if (gJailMinutes[id] > 0) return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[STATUS TAHANAN] {FFFFFF}Target sedang menjalani hukuman penjara."), 1;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        if (!IsPlayerInRangeOfPoint(id, 5.0, px, py, pz) || GetPlayerInterior(id) != GetPlayerInterior(playerid) || GetPlayerVirtualWorld(id) != GetPlayerVirtualWorld(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[JANGKAUAN PENAHANAN] {FFFFFF}Target harus berada maksimal 5 meter, di interior dan dunia yang sama."), 1;
        new officerName[MAX_PLAYER_NAME + 1], suspectName[MAX_PLAYER_NAME + 1], arrestQuery[512];
        SafeName(playerid, officerName, sizeof officerName);
        SafeName(id, suspectName, sizeof suspectName);
        new DBResult:jailResult = db_query(gDatabase, "BEGIN IMMEDIATE TRANSACTION");
        if (jailResult == DBResult:0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[SISTEM PENAHANAN] {FFFFFF}Database sedang memproses transaksi lain. Silakan ulangi."), 1;
        db_free_result(jailResult);
        format(arrestQuery, sizeof arrestQuery, "SELECT id FROM rp_police_warrants WHERE suspect='%s' AND status=1 ORDER BY id ASC LIMIT 1", suspectName);
        jailResult = db_query(gDatabase, arrestQuery);
        if (jailResult == DBResult:0)
        {
            new DBResult:rollbackResult = db_query(gDatabase, "ROLLBACK");
            if (rollbackResult != DBResult:0) db_free_result(rollbackResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI HUKUM] {FFFFFF}Arsip surat penangkapan gagal diperiksa."), 1;
        }
        if (!db_num_rows(jailResult))
        {
            db_free_result(jailResult);
            new DBResult:rollbackResult = db_query(gDatabase, "ROLLBACK");
            if (rollbackResult != DBResult:0) db_free_result(rollbackResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[VERIFIKASI HUKUM] {FFFFFF}Tidak ditemukan surat aktif. Terbitkan /warrant ID ALASAN sebelum penahanan."), 1;
        }
        new warrantID = db_get_field_assoc_int(jailResult, "id");
        db_free_result(jailResult);
        format(arrestQuery, sizeof arrestQuery, "INSERT OR REPLACE INTO rp_jail_state (name,release_at) VALUES ('%s',datetime('now','localtime','+%d minutes'))", suspectName, amount);
        jailResult = db_query(gDatabase, arrestQuery);
        if (jailResult == DBResult:0)
        {
            new DBResult:rollbackResult = db_query(gDatabase, "ROLLBACK");
            if (rollbackResult != DBResult:0) db_free_result(rollbackResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PROSEDUR PENAHANAN] {FFFFFF}Waktu hukuman gagal disimpan. Transaksi dibatalkan."), 1;
        }
        db_free_result(jailResult);
        format(arrestQuery, sizeof arrestQuery, "INSERT INTO rp_criminal_records (suspect,officer,minutes,reason,status) VALUES ('%s','%s',%d,'Penahanan berdasarkan surat #%d',1)", suspectName, officerName, amount, warrantID);
        jailResult = db_query(gDatabase, arrestQuery);
        if (jailResult == DBResult:0)
        {
            new DBResult:rollbackResult = db_query(gDatabase, "ROLLBACK");
            if (rollbackResult != DBResult:0) db_free_result(rollbackResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP HUKUM] {FFFFFF}Riwayat kriminal gagal disimpan. Penahanan dibatalkan."), 1;
        }
        db_free_result(jailResult);
        format(arrestQuery, sizeof arrestQuery, "UPDATE rp_police_warrants SET status=0,executed_at=datetime('now','localtime') WHERE id=%d AND status=1", warrantID);
        jailResult = db_query(gDatabase, arrestQuery);
        if (jailResult == DBResult:0)
        {
            new DBResult:rollbackResult = db_query(gDatabase, "ROLLBACK");
            if (rollbackResult != DBResult:0) db_free_result(rollbackResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[SURAT PENANGKAPAN] {FFFFFF}Status surat gagal diperbarui. Penahanan dibatalkan."), 1;
        }
        db_free_result(jailResult);
        format(arrestQuery, sizeof arrestQuery, "UPDATE rp_profiles SET jail=%d WHERE name='%s'", amount, suspectName);
        jailResult = db_query(gDatabase, arrestQuery);
        if (jailResult == DBResult:0)
        {
            new DBResult:rollbackResult = db_query(gDatabase, "ROLLBACK");
            if (rollbackResult != DBResult:0) db_free_result(rollbackResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[DATA TAHANAN] {FFFFFF}Profil tahanan gagal diperbarui. Transaksi dibatalkan."), 1;
        }
        db_free_result(jailResult);
        jailResult = db_query(gDatabase, "COMMIT");
        if (jailResult == DBResult:0)
        {
            new DBResult:rollbackResult = db_query(gDatabase, "ROLLBACK");
            if (rollbackResult != DBResult:0) db_free_result(rollbackResult);
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PROSEDUR PENAHANAN] {FFFFFF}Konfirmasi transaksi gagal. Penahanan dibatalkan."), 1;
        }
        db_free_result(jailResult);
        gJailMinutes[id] = amount;
        SetPlayerInterior(id, 3);
        SetPlayerVirtualWorld(id, 0);
        SetPlayerPos(id, 197.6, 173.4, 1003.0);
        if (gJailTimer[id]) KillTimer(gJailTimer[id]);
        gJailTimer[id] = SetTimerEx("JailTick", 60000, true, "i", id);
        gCuffed[id] = false;
        TogglePlayerControllable(id, 1);
        AuditLog(playerid, id, "PRISON_ARREST", "Penahanan polisi dicatat ke riwayat kriminal.");
        new arrestMessage[128];
        format(arrestMessage, sizeof arrestMessage, "Kamu ditahan selama %d menit. Gunakan /jailstatus untuk melihat sisa hukuman.", amount);
        RP_SendClientMessage(id, COLOR_RED, arrestMessage);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PROSEDUR PENAHANAN] {FFFFFF}Penahanan berhasil dicatat dalam arsip hukum.");
        return 1;
    }
    if (!strcmp(cmdtext, "/release", true) || strfind(cmdtext, "/release ", true) == 0)
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid]) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN TAHANAN] {FFFFFF}Pembebasan tahanan hanya dapat dilakukan petugas Polisi yang sedang bertugas."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id) || !gLoggedIn[id] || gJailMinutes[id] <= 0)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[LAYANAN TAHANAN] {FFFFFF}Format: /release ID_TAHANAN"), 1;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        if (!IsPlayerInRangeOfPoint(id, 8.0, px, py, pz) || GetPlayerInterior(id) != GetPlayerInterior(playerid) || GetPlayerVirtualWorld(id) != GetPlayerVirtualWorld(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[JANGKAUAN LAYANAN] {FFFFFF}Tahanan harus berada maksimal 8 meter, di interior dan dunia yang sama."), 1;
        if (!CompleteJailSentence(id, playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN TAHANAN] {FFFFFF}Pembebasan gagal disimpan. Status tahanan tetap aktif."), 1;
        return 1;
    }
    if (!strcmp(cmdtext, "/jailstatus", true))
    {
        if (!gLoggedIn[playerid]) return 1;
        if (gJailMinutes[playerid] <= 0) return RP_SendClientMessage(playerid, COLOR_GREEN, "Status hukum: tidak sedang menjalani hukuman."), 1;
        new statusMessage[100];
        format(statusMessage, sizeof statusMessage, "Status: TAHANAN | Sisa hukuman: %d menit.", gJailMinutes[playerid]);
        RP_SendClientMessage(playerid, COLOR_RED, statusMessage);
        return 1;
    }
    if (!strcmp(cmdtext, "/jailhistory", true))
    {
        if (!gLoggedIn[playerid] || gDatabase == DB:0) return 1;
        new suspectName[MAX_PLAYER_NAME + 1], historyQuery[320], line[180];
        SafeName(playerid, suspectName, sizeof suspectName);
        format(historyQuery, sizeof historyQuery, "SELECT officer,minutes,reason,status,arrested_at,released_by FROM rp_criminal_records WHERE suspect='%s' ORDER BY id DESC LIMIT 10", suspectName);
        new DBResult:historyResult = db_query(gDatabase, historyQuery);
        if (historyResult == DBResult:0) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[ARSIP HUKUM WARGA] {FFFFFF}Riwayat kriminal gagal dimuat. Silakan coba kembali."), 1;
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}ARSIP HUKUM WARGA {E8C477}| {FFFFFF}10 CATATAN TERAKHIR");
        if (!db_num_rows(historyResult)) RP_SendClientMessage(playerid, COLOR_WHITE, "{A4B7C1}Belum ada catatan hukum yang tercatat atas karaktermu.");
        else
        {
            do
            {
                new officerName[MAX_PLAYER_NAME + 1], reasonText[64], arrestedAt[32], releasedBy[MAX_PLAYER_NAME + 1];
                new minutes, status;
                db_get_field_assoc(historyResult, "officer", officerName, sizeof officerName);
                db_get_field_assoc(historyResult, "reason", reasonText, sizeof reasonText);
                db_get_field_assoc(historyResult, "arrested_at", arrestedAt, sizeof arrestedAt);
                db_get_field_assoc(historyResult, "released_by", releasedBy, sizeof releasedBy);
                minutes = db_get_field_assoc_int(historyResult, "minutes");
                status = db_get_field_assoc_int(historyResult, "status");
                format(line, sizeof line, "%s | %d menit | %s | %s", arrestedAt, minutes, officerName, reasonText);
                RP_SendClientMessage(playerid, COLOR_WHITE, line);
                if (status == 0)
                {
                    format(line, sizeof line, "Status: selesai/dibebaskan oleh %s", releasedBy);
                    RP_SendClientMessage(playerid, COLOR_GREEN, line);
                }
                else RP_SendClientMessage(playerid, COLOR_RED, "Status: hukuman masih aktif/tercatat.");
            }
            while (db_next_row(historyResult));
        }
        db_free_result(historyResult);
        return 1;
    }
    if (!strcmp(cmdtext, "/lihat", true) || strfind(cmdtext, "/lihat ", true) == 0)
    {
        if (ParseInts(cmdtext, id, amount) < 1 || id == playerid || !IsPlayerConnected(id) ||
            !gLoggedIn[id] || !gCharacterReady[id])
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PROFIL WARGA] {FFFFFF}Format: /lihat ID - pemain harus online dan karakternya aktif."), 1;
        if (!gLoggedIn[playerid] || !gCharacterReady[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PROFIL WARGA] {FFFFFF}Selesaikan login dan pembuatan karakter untuk menggunakan fitur ini."), 1;

        new Float:viewerX, Float:viewerY, Float:viewerZ;
        GetPlayerPos(playerid, viewerX, viewerY, viewerZ);
        if (!IsPlayerInRangeOfPoint(id, 5.0, viewerX, viewerY, viewerZ) ||
            GetPlayerInterior(id) != GetPlayerInterior(playerid) ||
            GetPlayerVirtualWorld(id) != GetPlayerVirtualWorld(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[JANGKAUAN INTERAKSI] {FFFFFF}Warga harus berada maksimal 5 meter, di interior dan dunia yang sama."), 1;

        new profileText[640], accountName[MAX_PLAYER_NAME + 1], jobName[24], factionName[24];
        new genderName[16], statusName[24];
        GetPlayerName(id, accountName, sizeof accountName);
        switch (gJob[id])
        {
            case 1: format(jobName, sizeof jobName, "Kurir");
            case 2: format(jobName, sizeof jobName, "Supir Bus");
            case 3: format(jobName, sizeof jobName, "Pekerja Umum");
            default: format(jobName, sizeof jobName, "Belum ada");
        }
        switch (gFaction[id])
        {
            case 1: format(factionName, sizeof factionName, "Kepolisian");
            case 2: format(factionName, sizeof factionName, "EMS");
            case 3: format(factionName, sizeof factionName, "Mekanik");
            default: format(factionName, sizeof factionName, "Warga Sipil");
        }
        if (gCharacterGender[id] == 0) format(genderName, sizeof genderName, "Pria");
        else format(genderName, sizeof genderName, "Wanita");
        if (gOnDuty[id]) format(statusName, sizeof statusName, "Sedang bertugas");
        else format(statusName, sizeof statusName, "Online");

        format(profileText, sizeof profileText,
            "{49D8BA}IDENTITAS WARGA\n{FFFFFF}Nama karakter : %s\n{A4B7C1}Nama akun     : @%s\n{E9C879}ID warga      : %d  {FFFFFF}|  Level: %d\n{A4B7C1}Usia          : %d tahun  |  Gender: %s\n\n{49D8BA}PEKERJAAN\n{FFFFFF}%s\n{49D8BA}ORGANISASI\n{FFFFFF}%s\n{49D8BA}STATUS ONLINE\n{FFFFFF}%s\n\n{8297A5}Informasi ini merupakan profil publik warga.",
            gCharacterName[id], accountName, id, gLevel[id], gCharacterAge[id], genderName,
            jobName, factionName, statusName);
        ShowRPInfoPanel(playerid, "IDENTITAS PUBLIK WARGA", profileText);
        AuditLog(playerid, id, "PLAYER_PROFILE_VIEW", "Melihat profil publik pemain di sekitar.");
        return 1;
    }
    if (!strcmp(cmdtext, "/id", true) || strfind(cmdtext, "/id ", true) == 0)
    {
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id) || !gLoggedIn[id] || !gCharacterReady[id])
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[CEK IDENTITAS] {FFFFFF}Format: /id ID_PEMAIN."), 1;
        new identity[180], genderName[12];
        if (gCharacterGender[id] == 0) format(genderName, sizeof genderName, "Pria");
        else format(genderName, sizeof genderName, "Wanita");
        format(identity, sizeof identity, "{49D8BA}[IDENTITAS WARGA] {FFFFFF}%s | Usia: %d tahun | Gender: %s | Organisasi ID: %d", gCharacterName[id], gCharacterAge[id], genderName, gFaction[id]);
        RP_SendClientMessage(playerid, COLOR_YELLOW, identity);
        AuditLog(playerid, id, "IDENTITY_CHECK", "Identitas karakter diperiksa.");
        return 1;
    }
    if (!strcmp(cmdtext, "/cuff", true) || !strcmp(cmdtext, "/uncuff", true))
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES KEPOLISIAN] {FFFFFF}Perintah ini hanya tersedia bagi petugas Polisi yang sedang bertugas."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id) || !gLoggedIn[id] || !gCharacterReady[id] || id == playerid)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[KENDALI TAHANAN] {FFFFFF}Format: /cuff ID atau /uncuff ID."), 1;
        if (gJailMinutes[id] > 0)
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[STATUS TAHANAN] {FFFFFF}Target sedang menjalani hukuman penjara."), 1;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        if (!IsPlayerInRangeOfPoint(id, 3.0, px, py, pz) ||
            GetPlayerInterior(id) != GetPlayerInterior(playerid) ||
            GetPlayerVirtualWorld(id) != GetPlayerVirtualWorld(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[JANGKAUAN PETUGAS] {FFFFFF}Target harus berada maksimal 3 meter, di interior dan dunia yang sama."), 1;
        if (!strcmp(cmdtext, "/cuff", true))
        {
            if (gCuffed[id]) return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[STATUS BORGOL] {FFFFFF}Target sudah dalam kondisi diborgol."), 1;
            gCuffed[id] = true;
            TogglePlayerControllable(id, 0);
            RP_SendClientMessage(id, COLOR_RED, "{E8C477}[PENEGAKAN HUKUM] {FFFFFF}Kamu telah diborgol oleh petugas Kepolisian.");
            AuditLog(playerid, id, "POLICE_CUFF", "Pemain diborgol.");
        }
        else
        {
            if (!gCuffed[id]) return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[STATUS BORGOL] {FFFFFF}Target tidak sedang diborgol."), 1;
            gCuffed[id] = false;
            TogglePlayerControllable(id, 1);
            RP_SendClientMessage(id, COLOR_GREEN, "{49D8BA}[PENEGAKAN HUKUM] {FFFFFF}Borgol telah dilepas oleh petugas Kepolisian.");
            AuditLog(playerid, id, "POLICE_UNCUFF", "Borgol dilepas.");
        }
        return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PENEGAKAN HUKUM] {FFFFFF}Prosedur borgol berhasil dijalankan."), 1;
    }
    if (!strcmp(cmdtext, "/seize", true))
    {
        if (gFaction[playerid] != 1 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[AKSES KEPOLISIAN] {FFFFFF}Perintah ini hanya tersedia bagi petugas Polisi yang sedang bertugas."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || !gLoggedIn[id] || id == playerid || amount < 1 || amount > 3)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "Gunakan: /seize ID ITEM (1=Roti, 2=Air, 3=P3K)"), 1;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        if (!IsPlayerInRangeOfPoint(id, 3.0, px, py, pz) ||
            GetPlayerInterior(id) != GetPlayerInterior(playerid) ||
            GetPlayerVirtualWorld(id) != GetPlayerVirtualWorld(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "Target harus berjarak maksimal 3 meter dan berada di interior/world yang sama."), 1;
        if (gInventory[id][amount] <= 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENYITAAN BARANG] {FFFFFF}Karakter target tidak memiliki item dalam kategori tersebut."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENYITAAN BARANG] {FFFFFF}Database belum siap. Penyitaan dibatalkan."), 1;
        new DBResult:seizeTxn = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (seizeTxn == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENYITAAN BARANG] {FFFFFF}Sistem sedang memproses transaksi lain. Coba kembali."), 1;
        db_free_result(seizeTxn);
        new oldQuantity = gInventory[id][amount];
        gInventory[id][amount] = 0;
        if (!SaveInventoryItem(id, amount))
        {
            seizeTxn = db_query(gDatabase, "ROLLBACK");
            if (seizeTxn != DBResult:0) db_free_result(seizeTxn);
            gInventory[id][amount] = oldQuantity;
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENYITAAN BARANG] {FFFFFF}Penyimpanan gagal. Item target telah dipulihkan."), 1;
        }
        seizeTxn = db_query(gDatabase, "COMMIT");
        if (seizeTxn == DBResult:0)
        {
            seizeTxn = db_query(gDatabase, "ROLLBACK");
            if (seizeTxn != DBResult:0) db_free_result(seizeTxn);
            gInventory[id][amount] = oldQuantity;
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PENYITAAN BARANG] {FFFFFF}Konfirmasi gagal. Item target telah dikembalikan."), 1;
        }
        db_free_result(seizeTxn);
        RP_SendClientMessage(id, COLOR_RED, "{E8C477}[PENYITAAN BARANG] {FFFFFF}Petugas Kepolisian telah menyita seluruh stok item dalam kategori tersebut.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PENYITAAN BARANG] {FFFFFF}Proses penyitaan berhasil dicatat.");
        AuditLog(playerid, id, "POLICE_SEIZE", "Seluruh stok satu kategori item disita.");
        return 1;
    }
    if (!strcmp(cmdtext, "/medic", true))
    {
        if (gFaction[playerid] != 2 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN MEDIS] {FFFFFF}Aksi ini hanya tersedia bagi petugas EMS yang sedang bertugas."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id) || !gLoggedIn[id])
            return RP_SendClientMessage(playerid, COLOR_WHITE, "Gunakan: /medic ID"), 1;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        if (!IsPlayerInRangeOfPoint(id, 5.0, px, py, pz))
            return RP_SendClientMessage(playerid, COLOR_RED, "Pasien harus berjarak maksimal 5 meter."), 1;
        if (gInventory[playerid][3] <= 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLENGKAPAN MEDIS] {FFFFFF}Stok P3K habis. Ambil perlengkapan dinas melalui /fgear."), 1;
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database belum siap. Perawatan dibatalkan."), 1;
        new DBResult:medicTxn = db_query(gDatabase, "BEGIN IMMEDIATE");
        if (medicTxn == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "Database sedang sibuk. Perawatan belum diproses."), 1;
        db_free_result(medicTxn);
        gInventory[playerid][3]--;
        if (!SaveInventoryItem(playerid, 3))
        {
            medicTxn = db_query(gDatabase, "ROLLBACK");
            if (medicTxn != DBResult:0) db_free_result(medicTxn);
            gInventory[playerid][3]++;
            return RP_SendClientMessage(playerid, COLOR_RED, "P3K gagal disimpan. Perawatan dibatalkan."), 1;
        }
        medicTxn = db_query(gDatabase, "COMMIT");
        if (medicTxn == DBResult:0)
        {
            medicTxn = db_query(gDatabase, "ROLLBACK");
            if (medicTxn != DBResult:0) db_free_result(medicTxn);
            gInventory[playerid][3]++;
            return RP_SendClientMessage(playerid, COLOR_RED, "Transaksi perawatan gagal dikonfirmasi. P3K dikembalikan."), 1;
        }
        db_free_result(medicTxn);
        SetPlayerHealth(id, 75.0);
        gLastHealthPercent[id] = -1;
        RP_SendClientMessage(id, COLOR_GREEN, "{49D8BA}[PERTOLONGAN MEDIS] {FFFFFF}Petugas EMS memberikan perawatan. Kondisi kesehatan pulih menjadi 75%.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[LAYANAN EMS] {FFFFFF}Pertolongan selesai. Satu kotak P3K telah digunakan.");
        AuditLog(playerid, id, "EMS_TREATMENT", "Perawatan medis diberikan.");
        return 1;
    }
    if (!strcmp(cmdtext, "/medcall", true) || !strcmp(cmdtext, "/mechaniccall", true) || !strcmp(cmdtext, "/towcall", true))
    {
        if (strlen(cmdtext) < 10)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PANGGILAN LAYANAN] {FFFFFF}Format: /medcall DESKRIPSI, /mechaniccall DESKRIPSI, atau /towcall DESKRIPSI."), 1;
        new Float:cx, Float:cy, Float:cz, serviceMsg[220], serviceKind[16], requiredFaction;
        GetPlayerPos(playerid, cx, cy, cz);
        if (!strcmp(cmdtext, "/medcall", true)) { format(serviceKind, sizeof serviceKind, "EMS"); requiredFaction = 2; }
        else if (!strcmp(cmdtext, "/towcall", true)) { format(serviceKind, sizeof serviceKind, "DEREK"); requiredFaction = 3; }
        else { format(serviceKind, sizeof serviceKind, "MEKANIK"); requiredFaction = 3; }
        new description[128];
        if (strfind(cmdtext, " ", true) == -1)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{E8C477}[PANGGILAN LAYANAN] {FFFFFF}Masukkan deskripsi agar petugas memahami kebutuhanmu."), 1;
        format(description, sizeof description, "%s", cmdtext[strfind(cmdtext, " ", true) + 1]);
        format(serviceMsg, sizeof serviceMsg, "[PANGGILAN %s] %s (ID %d): %s | Lokasi %.1f %.1f %.1f", serviceKind, gCharacterName[playerid], playerid, description, cx, cy, cz);
        new receivers;
        for (new receiver; receiver < MAX_PLAYERS; receiver++)
        {
            if (!IsPlayerConnected(receiver) || !gLoggedIn[receiver] || gFaction[receiver] != requiredFaction || !gOnDuty[receiver]) continue;
            RP_SendClientMessage(receiver, COLOR_YELLOW, serviceMsg);
            receivers++;
        }
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PANGGILAN LAYANAN] {FFFFFF}Panggilan berhasil dikirim kepada petugas yang sedang bertugas.");
        if (!receivers) RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[PANGGILAN LAYANAN] {FFFFFF}Belum ada petugas terkait yang sedang bertugas. Coba kembali nanti.");
        AuditLog(playerid, -1, "SERVICE_CALL", serviceMsg);
        return 1;
    }
    if (!strcmp(cmdtext, "/tow", true))
    {
        if (gFaction[playerid] != 3 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN DEREK] {FFFFFF}Fitur derek hanya dapat digunakan mekanik yang sedang ON DUTY."), 1;
        if (!IsPlayerInAnyVehicle(playerid))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN DEREK] {FFFFFF}Masuk ke kendaraan derek terlebih dahulu."), 1;
        new truck = GetPlayerVehicleID(playerid);
        if (GetVehicleModel(truck) != 525 || GetPlayerVehicleSeat(playerid) != 0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[LAYANAN DEREK] {FFFFFF}Kamu harus berada di kursi pengemudi kendaraan Towtruck."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || id < 1 || id >= MAX_VEHICLES || !IsValidVehicle(id) || id == truck)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[LAYANAN DEREK] {FFFFFF}Format: /tow ID_KENDARAAN"), 1;
        for (new occupant; occupant < MAX_PLAYERS; occupant++)
        {
            if (IsPlayerConnected(occupant) && IsPlayerInVehicle(occupant, id))
                return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KESELAMATAN DEREK] {FFFFFF}Pastikan seluruh kursi kendaraan target kosong."), 1;
        }
        new Float:tx, Float:ty, Float:tz;
        GetVehiclePos(id, tx, ty, tz);
        if (GetPlayerDistanceFromPoint(playerid, tx, ty, tz) > 10.0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[JANGKAUAN DEREK] {FFFFFF}Dekati kendaraan target dalam radius maksimal 10 meter."), 1;
        AttachTrailerToVehicle(id, truck);
        AuditLog(playerid, -1, "MECHANIC_TOW", "Kendaraan berhasil dipasang pada Towtruck.");
        return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[LAYANAN DEREK] {FFFFFF}Kendaraan berhasil dikaitkan. Antar ke bengkel atau lokasi tujuan."), 1;
    }
    if (!strcmp(cmdtext, "/fgear", true))
    {
        if (gFaction[playerid] < 1 || gFaction[playerid] > 3 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLENGKAPAN FRAKSI] {FFFFFF}Akses hanya untuk anggota organisasi yang sedang bertugas."), 1;
        if (gFaction[playerid] == 1)
        {
            GivePlayerWeapon(playerid, 3, 1);
            GivePlayerWeapon(playerid, 24, 50);
        }
        else if (gFaction[playerid] == 2)
        {
            if (gInventory[playerid][3] < 5) gInventory[playerid][3] = 5;
            SaveInventoryItem(playerid, 3);
        }
        else GivePlayerWeapon(playerid, 41, 100);
        AuditLog(playerid, playerid, "FACTION_EQUIPMENT", "{49D8BA}[PERLENGKAPAN DINAS] {FFFFFF}{49D8BA}[PERLENGKAPAN FRAKSI] {FFFFFF}Perlengkapan dinas berhasil diberikan.");
        return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PERLENGKAPAN FRAKSI] {FFFFFF}Perlengkapan dinas berhasil diberikan."), 1;
    }
    if (!strcmp(cmdtext, "/fvehicle", true))
    {
        if (gFaction[playerid] < 1 || gFaction[playerid] > 3 || !gOnDuty[playerid])
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KENDARAAN DINAS] {FFFFFF}Akses kendaraan khusus anggota organisasi yang sedang ON DUTY."), 1;
        if (gFactionVehicle[playerid] != INVALID_VEHICLE_ID && IsValidVehicle(gFactionVehicle[playerid]))
            return RP_SendClientMessage(playerid, COLOR_YELLOW, "{E8C477}[KENDARAAN DINAS] {FFFFFF}Kendaraan dinasmu masih aktif. Kembalikan sebelum mengambil kendaraan lain."), 1;
        new Float:vx, Float:vy, Float:vz, Float:va, vehicleModel;
        GetPlayerPos(playerid, vx, vy, vz);
        GetPlayerFacingAngle(playerid, va);
        if (gFaction[playerid] == 1) vehicleModel = 596;
        else if (gFaction[playerid] == 2) vehicleModel = 416;
        else vehicleModel = 525;
        gFactionVehicle[playerid] = CreateVehicle(vehicleModel, vx + 3.0, vy, vz, va, 1, 1, -1);
        if (gFactionVehicle[playerid] == INVALID_VEHICLE_ID)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KENDARAAN DINAS] {FFFFFF}Kendaraan gagal dikeluarkan. Periksa ketersediaan slot kendaraan."), 1;
        PutPlayerInVehicle(playerid, gFactionVehicle[playerid], 0);
        AuditLog(playerid, playerid, "FACTION_VEHICLE_SPAWN", "Kendaraan dinas dikeluarkan.");
        return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KENDARAAN DINAS] {FFFFFF}Kendaraan dinas berhasil dikeluarkan. Gunakan dengan tanggung jawab."), 1;
    }
    if (!strcmp(cmdtext, "/fvehiclepark", true))
    {
        if (gFactionVehicle[playerid] == INVALID_VEHICLE_ID || !IsValidVehicle(gFactionVehicle[playerid]))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[KENDARAAN DINAS] {FFFFFF}Tidak ada kendaraan dinas aktif yang perlu dikembalikan."), 1;
        if (IsPlayerInVehicle(playerid, gFactionVehicle[playerid])) RemovePlayerFromVehicle(playerid);
        DestroyVehicle(gFactionVehicle[playerid]);
        gFactionVehicle[playerid] = INVALID_VEHICLE_ID;
        AuditLog(playerid, playerid, "FACTION_VEHICLE_PARK", "Kendaraan dinas dikembalikan.");
        return RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[KENDARAAN DINAS] {FFFFFF}Kendaraan dinas berhasil dikembalikan ke garasi organisasi."), 1;
    }
    if (!strcmp(cmdtext, "/admin", true))
    {
        new adminTitle[32], adminText[520];
        if (gAdminLevel[playerid] == 0) format(adminTitle, sizeof adminTitle, "WARGA");
        else if (gAdminLevel[playerid] == 1) format(adminTitle, sizeof adminTitle, "MODERATOR");
        else if (gAdminLevel[playerid] == 2) format(adminTitle, sizeof adminTitle, "JUNIOR ADMIN");
        else if (gAdminLevel[playerid] == 3) format(adminTitle, sizeof adminTitle, "SENIOR ADMIN");
        else if (gAdminLevel[playerid] == 4) format(adminTitle, sizeof adminTitle, "HEAD ADMIN");
        else format(adminTitle, sizeof adminTitle, "OWNER");

        if (gAdminLevel[playerid] == 0)
            format(adminText, sizeof adminText,
                "{E8C477}STATUS AKUN\n{FFFFFF}Kamu terdaftar sebagai warga biasa.\n\n{49D8BA}PUSAT BANTUAN\n{FFFFFF}Gunakan /menu untuk fitur warga dan /help untuk daftar perintah.");
        else
            format(adminText, sizeof adminText,
                "{49D8BA}STATUS AKSES\n{FFFFFF}Jabatan: {E8C477}%s\n{FFFFFF}Level: {E8C477}%d / 5\n\n{49D8BA}PERINTAH ADMINISTRASI\n{FFFFFF}/admins - Daftar petugas online\n/a PESAN - Chat internal admin\n/goto ID dan /gethere ID - Bantuan lokasi\n/freeze ID dan /unfreeze ID - Moderasi pemain\n\n{E8C477}AKSES TAMBAHAN SESUAI JABATAN\n{FFFFFF}Perintah senior, head admin, dan owner memiliki pembatasan level tersendiri.\nGunakan hanya kewenangan sesuai tugas dan ikuti prosedur server.",
                adminTitle, gAdminLevel[playerid]);
        ShowRPInfoPanel(playerid, "PANEL ADMINISTRASI", adminText);
        return 1;
    }
    if (!strcmp(cmdtext, "/announce", true) || strfind(cmdtext, "/announce ", true) == 0)
    {
        if (gAdminLevel[playerid] < 4) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Akses ini memerlukan jabatan Head Admin (level 4)."), 1;
        if (strlen(cmdtext) < 11) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[PENGUMUMAN SERVER] {FFFFFF}Format: /announce PESAN"), 1;
        format(msg, sizeof msg, "[PENGUMUMAN] %s", cmdtext[10]);
        RP_SendClientMessageToAll(COLOR_YELLOW, msg);
        AuditLog(playerid, -1, "ADMIN_ANNOUNCE", cmdtext[10]);
        return 1;
    }
    if (!strcmp(cmdtext, "/setadmin", true) || strfind(cmdtext, "/setadmin ", true) == 0)
    {
        if (gAdminLevel[playerid] < 5) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Perintah ini hanya dapat digunakan Owner (level 5)."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || amount < 0 || amount > 4)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MANAJEMEN ADMIN] {FFFFFF}Format: /setadmin ID LEVEL (0-4). Level 5 hanya dapat diatur melalui RCON."), 1;
        SafeName(id, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true))
        {
            AuditLog(playerid, id, "OWNER_PROTECTION_BLOCK", "Percobaan mengubah level admin akun OWNER Azamzuki.");
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLINDUNGAN AKUN] {FFFFFF}Akun Owner dilindungi. Level aksesnya tidak dapat diubah melalui perintah ini."), 1;
        }
        if (amount == 0) format(query, sizeof query, "DELETE FROM admin_levels WHERE name='%s'", targetName);
        else format(query, sizeof query, "INSERT OR REPLACE INTO admin_levels (name,level,granted_by) VALUES ('%s',%d,'OWNER')", targetName, amount);
        if (gDatabase == DB:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}Database belum siap. Tidak ada perubahan level admin."), 1;
        new DBResult:setAdminResult = db_query(gDatabase, query);
        if (setAdminResult == DBResult:0)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN ADMIN] {FFFFFF}Perubahan level admin gagal disimpan. Data tetap seperti semula."), 1;
        db_free_result(setAdminResult);
        gAdminLevel[id] = amount;
        format(msg, sizeof msg, "Level admin %s diperbarui menjadi %d.", targetName, amount);
        RP_SendClientMessage(playerid, COLOR_GREEN, msg);
        RP_SendClientMessage(id, COLOR_YELLOW, "{49D8BA}[MANAJEMEN ADMIN] {FFFFFF}Level akses administrasimu telah diperbarui.");
        format(msg, sizeof msg, "Level admin diubah menjadi %d.", amount);
        AuditLog(playerid, id, "ADMIN_SET_LEVEL", msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/admins", true))
    {
        new count;
        RP_SendClientMessage(playerid, COLOR_YELLOW, "{49D8BA}PUSAT ADMINISTRASI {E8C477}| {FFFFFF}DAFTAR ADMIN ONLINE");
        for (new i; i < MAX_PLAYERS; i++)
        {
            if (IsPlayerConnected(i) && gLoggedIn[i] && gAdminLevel[i] > 0)
            {
                new adminName[MAX_PLAYER_NAME + 1], line[96];
                GetPlayerName(i, adminName, sizeof adminName);
                format(line, sizeof line, "%s | Level %d", adminName, gAdminLevel[i]);
                RP_SendClientMessage(playerid, COLOR_WHITE, line);
                count++;
            }
        }
        if (!count) RP_SendClientMessage(playerid, COLOR_WHITE, "{B8C9DC}Belum ada petugas administrasi yang online.");
        return 1;
    }
    if (!strcmp(cmdtext, "/a", true) || strfind(cmdtext, "/a ", true) == 0)
    {
        if (gAdminLevel[playerid] < 1) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Perintah ini khusus petugas administrasi."), 1;
        if (strlen(cmdtext) < 4) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[CHAT ADMIN] {FFFFFF}Format: /a PESAN"), 1;
        new sender[MAX_PLAYER_NAME + 1], adminChat[180];
        GetPlayerName(playerid, sender, sizeof sender);
        format(adminChat, sizeof adminChat, "[ADMIN] %s (L%d): %s", sender, gAdminLevel[playerid], cmdtext[3]);
        for (new i; i < MAX_PLAYERS; i++) if (IsPlayerConnected(i) && gAdminLevel[i] > 0) RP_SendClientMessage(i, COLOR_YELLOW, adminChat);
        return 1;
    }
    if (!strcmp(cmdtext, "/goto", true) || strfind(cmdtext, "/goto ", true) == 0)
    {
        if (gAdminLevel[playerid] < 2) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Junior Admin (level 2) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id)) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MODERASI ADMIN] {FFFFFF}Format: /goto ID_PEMAIN"), 1;
        new Float:x, Float:y, Float:z; GetPlayerPos(id, x, y, z); SetPlayerInterior(playerid, GetPlayerInterior(id)); SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(id)); SetPlayerPos(playerid, x + 1.0, y, z);
        AuditLog(playerid, id, "ADMIN_GOTO", "Admin teleport ke lokasi pemain.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[MODERASI ADMIN] {FFFFFF}Kamu berhasil berpindah ke lokasi pemain."); return 1;
    }
    if (!strcmp(cmdtext, "/gethere", true) || strfind(cmdtext, "/gethere ", true) == 0)
    {
        if (gAdminLevel[playerid] < 2) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Junior Admin (level 2) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id)) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MODERASI ADMIN] {FFFFFF}Format: /gethere ID_PEMAIN"), 1;
        new Float:x, Float:y, Float:z; GetPlayerPos(playerid, x, y, z); SetPlayerInterior(id, GetPlayerInterior(playerid)); SetPlayerVirtualWorld(id, GetPlayerVirtualWorld(playerid)); SetPlayerPos(id, x + 1.0, y, z);
        AuditLog(playerid, id, "ADMIN_GETHERE", "Admin memindahkan pemain ke lokasinya.");
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[MODERASI ADMIN] {FFFFFF}Pemain berhasil dipindahkan ke lokasimu."); RP_SendClientMessage(id, COLOR_YELLOW, "{E8C477}[MODERASI ADMIN] {FFFFFF}Kamu dipindahkan oleh petugas administrasi."); return 1;
    }
    if (!strcmp(cmdtext, "/freeze", true) || strfind(cmdtext, "/freeze ", true) == 0 ||
        !strcmp(cmdtext, "/unfreeze", true) || strfind(cmdtext, "/unfreeze ", true) == 0)
    {
        if (gAdminLevel[playerid] < 1) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Perintah ini hanya dapat digunakan petugas administrasi."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id)) return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MODERASI ADMIN] {FFFFFF}Format: /freeze ID atau /unfreeze ID"), 1;
        if (strfind(cmdtext, "/freeze", true) == 0)
        {
            TogglePlayerControllable(id, 0);
            AuditLog(playerid, id, "ADMIN_FREEZE", "Admin membekukan pemain.");
            RP_SendClientMessage(id, COLOR_RED, "{E8C477}[MODERASI ADMIN] {FFFFFF}Karakter kamu sementara dibekukan oleh petugas administrasi.");
        }
        else
        {
            TogglePlayerControllable(id, 1);
            AuditLog(playerid, id, "ADMIN_UNFREEZE", "Admin membebaskan pemain.");
            RP_SendClientMessage(id, COLOR_GREEN, "{49D8BA}[MODERASI ADMIN] {FFFFFF}Karakter kamu telah dibebaskan dari status freeze.");
        }
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[MODERASI ADMIN] {FFFFFF}Perintah berhasil dijalankan."); return 1;
    }
    if (!strcmp(cmdtext, "/setlevel", true) || strfind(cmdtext, "/setlevel ", true) == 0)
    {
        if (gAdminLevel[playerid] < 3) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Senior Admin (level 3) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || amount < 1 || amount > 100)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MANAJEMEN KARAKTER] {FFFFFF}Format: /setlevel ID LEVEL (1-100)"), 1;
        new oldCash = gCash[id], oldBank = gBank[id], oldLevel = gLevel[id], oldFaction = gFaction[id];
        new bool:oldOnDuty = gOnDuty[id];
        gLevel[id] = amount; SetPlayerScore(id, amount);
        if (!CommitAdminAccountChange(id, oldCash, oldBank, oldLevel, oldFaction, oldOnDuty))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN KARAKTER] {FFFFFF}Perubahan level gagal disimpan. Data pemain telah dipulihkan."), 1;
        format(msg, sizeof msg, "Level roleplay diatur menjadi %d.", amount);
        AuditLog(playerid, id, "ADMIN_SET_PLAYER_LEVEL", msg);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[PROFIL WARGA] {FFFFFF}Level roleplay pemain berhasil diperbarui."); RP_SendClientMessage(id, COLOR_YELLOW, "{E8C477}[PROFIL WARGA] {FFFFFF}Level roleplay karaktermu telah diperbarui admin."); return 1;
    }
    if (!strcmp(cmdtext, "/setbank", true) || strfind(cmdtext, "/setbank ", true) == 0)
    {
        if (gAdminLevel[playerid] < 3) return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Senior Admin (level 3) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || amount < 0 || amount > 100000000)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MANAJEMEN BANK] {FFFFFF}Format: /setbank ID JUMLAH"), 1;
        new oldCash = gCash[id], oldBank = gBank[id], oldLevel = gLevel[id], oldFaction = gFaction[id];
        new bool:oldOnDuty = gOnDuty[id];
        gBank[id] = amount;
        if (!CommitAdminAccountChange(id, oldCash, oldBank, oldLevel, oldFaction, oldOnDuty))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN BANK] {FFFFFF}Perubahan saldo gagal disimpan. Data pemain telah dipulihkan."), 1;
        format(msg, sizeof msg, "Saldo bank diatur menjadi %d.", amount);
        AuditLog(playerid, id, "ADMIN_SET_BANK", msg);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[MANAJEMEN BANK] {FFFFFF}Saldo bank pemain berhasil diperbarui."); RP_SendClientMessage(id, COLOR_YELLOW, "{E8C477}[MANAJEMEN BANK] {FFFFFF}Saldo rekeningmu telah diperbarui oleh admin."); return 1;
    }
    if (!strcmp(cmdtext, "/kick", true) || strfind(cmdtext, "/kick ", true) == 0)
    {
        if (!IsPlayerAdmin(playerid) && gAdminLevel[playerid] < 2)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Junior Admin (level 2) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 1 || !IsPlayerConnected(id))
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MODERASI ADMIN] {FFFFFF}Format: /kick ID_PEMAIN"), 1;
        GetPlayerName(id, targetName, sizeof targetName);
        if (!strcmp(targetName, "Azamzuki", true) && gAdminLevel[playerid] < 5)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[PERLINDUNGAN AKUN] {FFFFFF}Akun Owner tidak dapat dikeluarkan oleh petugas administrasi lain."), 1;
        AuditLog(playerid, id, "ADMIN_KICK", "Admin mengeluarkan pemain dari server.");
        Kick(id);
        return 1;
    }
    if (!strcmp(cmdtext, "/setcash", true) || strfind(cmdtext, "/setcash ", true) == 0)
    {
        if (!IsPlayerAdmin(playerid) && gAdminLevel[playerid] < 2)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Junior Admin (level 2) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || amount < 0 || amount > 100000000)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MANAJEMEN KEUANGAN] {FFFFFF}Format: /setcash ID JUMLAH"), 1;
        new oldCash = gCash[id], oldBank = gBank[id], oldLevel = gLevel[id], oldFaction = gFaction[id];
        new bool:oldOnDuty = gOnDuty[id];
        gCash[id] = amount;
        if (!CommitAdminAccountChange(id, oldCash, oldBank, oldLevel, oldFaction, oldOnDuty))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN KEUANGAN] {FFFFFF}Perubahan uang gagal disimpan. Data pemain telah dipulihkan."), 1;
        format(msg, sizeof msg, "Uang tunai diatur menjadi %d.", amount);
        AuditLog(playerid, id, "ADMIN_SET_CASH", msg);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[MANAJEMEN KEUANGAN] {FFFFFF}Saldo tunai pemain berhasil diperbarui.");
        return 1;
    }
    if (!strcmp(cmdtext, "/setfaction", true) || strfind(cmdtext, "/setfaction ", true) == 0)
    {
        if (!IsPlayerAdmin(playerid) && gAdminLevel[playerid] < 2)
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[OTORISASI ADMIN] {FFFFFF}Memerlukan jabatan Junior Admin (level 2) atau lebih tinggi."), 1;
        if (ParseInts(cmdtext, id, amount) < 2 || !IsPlayerConnected(id) || amount < 0 || amount > 3)
            return RP_SendClientMessage(playerid, COLOR_WHITE, "{49D8BA}[MANAJEMEN FRAKSI] {FFFFFF}Format: /setfaction ID 0-3"), 1;
        new oldCash = gCash[id], oldBank = gBank[id], oldLevel = gLevel[id], oldFaction = gFaction[id];
        new bool:oldOnDuty = gOnDuty[id];
        gFaction[id] = amount;
        gOnDuty[id] = false;
        if (!CommitAdminAccountChange(id, oldCash, oldBank, oldLevel, oldFaction, oldOnDuty))
            return RP_SendClientMessage(playerid, COLOR_RED, "{E8C477}[MANAJEMEN FRAKSI] {FFFFFF}Perubahan gagal disimpan. Data keanggotaan telah dipulihkan."), 1;
        format(msg, sizeof msg, "Fraksi diatur menjadi %d.", amount);
        AuditLog(playerid, id, "ADMIN_SET_FACTION", msg);
        RP_SendClientMessage(playerid, COLOR_GREEN, "{49D8BA}[MANAJEMEN FRAKSI] {FFFFFF}Keanggotaan organisasi pemain berhasil diperbarui.");
        return 1;
    }
    return 0;
}
// Br9lo rollout marker: simplified HUD labels.