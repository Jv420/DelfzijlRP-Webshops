local function log(msg)
    if Config.ConsoleLogs then
        print(('[Delfzijl RP Tebex] %s'):format(msg))
    end
end

local function hasPermission(source)
    if source == 0 then
        return true
    end

    return IsPlayerAceAllowed(source, Config.AdminAce)
end

local function deny(source)
    if source == 0 then
        log('Command geweigerd.')
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {'Delfzijl RP', 'Geen permissie.'}
        })
    end
end

local function normalizeLicense(input)
    if not input or input == '' then return nil end

    input = tostring(input)

    if input:find('license:') == 1 then
        return input
    end

    return 'license:' .. input
end

local function isSafePlate(plate)
    if not plate then return false end
    plate = tostring(plate):upper()
    return plate:match('^[A-Z0-9%- ]+$') ~= nil and #plate >= 2 and #plate <= 8
end

local function isSafePhone(number)
    if not number then return false end
    number = tostring(number)
    return number:match('^[0-9%+]+$') ~= nil and #number >= 6 and #number <= 14
end

local function insertReward(license, rewardType, rewardValue, transactionId)
    MySQL.insert.await([[
        INSERT INTO dlrp_tebex_rewards (license, reward_type, reward_value, transaction_id)
        VALUES (?, ?, ?, ?)
    ]], { license, rewardType, rewardValue, transactionId or 'manual' })
end

CreateThread(function()
    if not Config.AutoCreateTables then return end

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS dlrp_tebex_rewards (
            id INT NOT NULL AUTO_INCREMENT,
            license VARCHAR(80) NOT NULL,
            reward_type VARCHAR(60) NOT NULL,
            reward_value VARCHAR(120) NOT NULL,
            transaction_id VARCHAR(120) DEFAULT 'manual',
            claimed TINYINT(1) DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            INDEX idx_license (license),
            INDEX idx_claimed (claimed)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS dlrp_supporters (
            license VARCHAR(80) NOT NULL,
            tier VARCHAR(30) NOT NULL,
            transaction_id VARCHAR(120) DEFAULT 'manual',
            active TINYINT(1) DEFAULT 1,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (license)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    log('Database tabellen gecontroleerd/aangemaakt.')
end)

RegisterCommand('dlrp_addsupporter', function(source, args)
    if not hasPermission(source) then return deny(source) end

    local license = normalizeLicense(args[1])
    local tier = args[2] and args[2]:lower() or nil
    local transactionId = args[3] or 'manual'

    if not license or not tier or not Config.SupporterTiers[tier] then
        log('Gebruik: dlrp_addsupporter license tier transactionId')
        return
    end

    MySQL.update.await([[
        INSERT INTO dlrp_supporters (license, tier, transaction_id, active)
        VALUES (?, ?, ?, 1)
        ON DUPLICATE KEY UPDATE tier = VALUES(tier), transaction_id = VALUES(transaction_id), active = 1
    ]], { license, tier, transactionId })

    insertReward(license, 'supporter', tier, transactionId)
    log(('Supporter %s gegeven aan %s'):format(tier, license))
end, true)

RegisterCommand('dlrp_addplate', function(source, args)
    if not hasPermission(source) then return deny(source) end

    local license = normalizeLicense(args[1])
    local plate = args[2] and args[2]:upper() or nil
    local transactionId = args[3] or 'manual'

    if not license or not isSafePlate(plate) then
        log('Gebruik: dlrp_addplate license KENTEKEN transactionId')
        return
    end

    insertReward(license, 'custom_plate', plate, transactionId)
    log(('Custom kenteken %s toegevoegd voor %s'):format(plate, license))
end, true)

RegisterCommand('dlrp_addphone', function(source, args)
    if not hasPermission(source) then return deny(source) end

    local license = normalizeLicense(args[1])
    local number = args[2]
    local transactionId = args[3] or 'manual'

    if not license or not isSafePhone(number) then
        log('Gebruik: dlrp_addphone license nummer transactionId')
        return
    end

    insertReward(license, 'custom_phone', number, transactionId)
    log(('Custom telefoonnummer %s toegevoegd voor %s'):format(number, license))
end, true)

RegisterCommand('dlrp_addvehicle', function(source, args)
    if not hasPermission(source) then return deny(source) end

    local license = normalizeLicense(args[1])
    local vehicle = args[2] and args[2]:lower() or nil
    local transactionId = args[3] or 'manual'

    if not license or not vehicle or not Config.AllowedVehicles[vehicle] then
        log('Gebruik: dlrp_addvehicle license voertuig transactionId')
        return
    end

    insertReward(license, 'vehicle_access', vehicle, transactionId)
    log(('Voertuig toegang %s toegevoegd voor %s'):format(vehicle, license))
end, true)

RegisterCommand('dlrp_addresource', function(source, args)
    if not hasPermission(source) then return deny(source) end

    local license = normalizeLicense(args[1])
    local resource = args[2] and args[2]:lower() or nil
    local transactionId = args[3] or 'manual'

    if not license or not resource or not Config.AllowedResources[resource] then
        log('Gebruik: dlrp_addresource license resource transactionId')
        return
    end

    insertReward(license, 'resource_access', resource, transactionId)
    log(('Resource toegang %s toegevoegd voor %s'):format(resource, license))
end, true)

RegisterCommand('dlrp_rewards', function(source)
    if source == 0 then
        log('Deze command is alleen voor spelers in-game.')
        return
    end

    local playerLicense

    for _, identifier in ipairs(GetPlayerIdentifiers(source)) do
        if identifier:find('license:') == 1 then
            playerLicense = identifier
            break
        end
    end

    if not playerLicense then
        TriggerClientEvent('chat:addMessage', source, {
            args = {'Delfzijl RP', 'Geen license identifier gevonden.'}
        })
        return
    end

    local rewards = MySQL.query.await([[
        SELECT id, reward_type, reward_value, created_at
        FROM dlrp_tebex_rewards
        WHERE license = ? AND claimed = 0
        ORDER BY id ASC
    ]], { playerLicense })

    if not rewards or #rewards == 0 then
        TriggerClientEvent('chat:addMessage', source, {
            args = {'Delfzijl RP', 'Je hebt geen openstaande shop rewards.'}
        })
        return
    end

    TriggerClientEvent('chat:addMessage', source, {
        args = {'Delfzijl RP', ('Je hebt %s openstaande reward(s). Maak een ticket aan voor handmatige verwerking.'):format(#rewards)}
    })

    for _, reward in ipairs(rewards) do
        TriggerClientEvent('chat:addMessage', source, {
            args = {'Reward', ('%s: %s'):format(reward.reward_type, reward.reward_value)}
        })
    end
end, false)
