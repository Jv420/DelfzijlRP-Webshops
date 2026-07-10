# Delfzijl RP Tebex Delivery Installatie

Deze resource geeft veilige Tebex rewards zoals supporterstatus, custom kenteken, custom telefoonnummer, cosmetische voertuigtoegang en resource-toegang.

## Vereisten

- FiveM server
- oxmysql
- Database connectie werkend
- Tebex gekoppeld aan je server

## Installatie

1. Zet de map in je server resources:

```text
resources/[delfzijlrp]/dlrp_tebex_delivery
```

2. Voeg toe aan `server.cfg`:

```cfg
ensure oxmysql
ensure dlrp_tebex_delivery
```

3. Voeg permissie toe aan `server.cfg`:

```cfg
add_ace resource.dlrp_tebex_delivery dlrp.tebex allow
add_ace group.admin dlrp.tebex allow
```

Tebex commands draaien via de server console, dus die mogen automatisch uitgevoerd worden.

## Tebex command voorbeelden

### Supporter Brons

```text
dlrp_addsupporter {username} bronze {transaction}
```

### Supporter Zilver

```text
dlrp_addsupporter {username} silver {transaction}
```

### Supporter Goud

```text
dlrp_addsupporter {username} gold {transaction}
```

### Supporter Diamond

```text
dlrp_addsupporter {username} diamond {transaction}
```

### Custom kenteken

```text
dlrp_addplate {username} DZIJL01 {transaction}
```

### Custom telefoonnummer

```text
dlrp_addphone {username} 0612345678 {transaction}
```

### Cosmetisch voertuigslot

```text
dlrp_addvehicle {username} taxi_deluxe {transaction}
```

### Resource toegang

```text
dlrp_addresource {username} delfzijlrp_bank_premium {transaction}
```

## Belangrijk over `{username}`

Voor automatische levering is het beste dat spelers bij aankoop hun FiveM license invullen.

Voorbeeld:

```text
license:123456789abcdef
```

De resource accepteert ook zonder `license:` ervoor, dan zet hij het automatisch ervoor.

## Speler command

Spelers kunnen in-game dit typen:

```text
/dlrp_rewards
```

Dan zien ze welke rewards openstaan.

## Waarom handmatige verwerking?

Custom kentekens, telefoonnummers en voertuigen moeten vaak gecontroleerd worden door staff. Daarom zet deze resource rewards netjes in de database, zodat je veilig kunt verwerken zonder misbruik.

## Niet gebruiken voor

- In-game geld verkopen
- Pay-to-win voertuigen
- Wapens verkopen
- Lootboxes/kanspakketten
