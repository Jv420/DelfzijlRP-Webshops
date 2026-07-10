Config = {}

-- Zet op 'esx', 'qb' of 'standalone'.
-- Voor nu werkt deze resource vooral via database en identifiers, dus standalone is ook prima.
Config.Framework = 'standalone'

-- Alleen deze ACE principal mag de delivery commands gebruiken.
-- Tebex draait commands via server console, dat is toegestaan.
Config.AdminAce = 'dlrp.tebex'

-- Supporter tiers die toegestaan zijn.
Config.SupporterTiers = {
    bronze = true,
    silver = true,
    gold = true,
    diamond = true
}

-- Cosmetische voertuigen die je via Tebex mag geven.
-- Belangrijk: hou handling normaal, geen pay-to-win.
Config.AllowedVehicles = {
    taxi_deluxe = true,
    vito_rp = true,
    transporter_rp = true,
    jumbo_caddy = true,
    tow_rp = true
}

-- Resources/scripts die je verkoopt of gratis aanbiedt.
Config.AllowedResources = {
    delfzijlrp_bank_free = true,
    delfzijlrp_bank_premium = true,
    delfzijlrp_garage = true,
    delfzijlrp_housing = true
}

-- Database tabellen worden automatisch aangemaakt bij start.
Config.AutoCreateTables = true

-- Log naar server console.
Config.ConsoleLogs = true
