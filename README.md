# HoloCom

Communications holographiques longue distance pour Arma 3, façon Star Wars. Chaque participant voit l'autre en hologramme bleu, en direct : tenue, arme, posture et animations.

Dépendance : **CBA_A3**. Facultatifs : ACE3 (menu d'interaction), TFAR beta (voix).

## En jeu

| Élément | Nom de classe | Usage |
| --- | --- | --- |
| Communicateur holographique | `brg_holocom_comm_communicator` | Objet d'inventaire. Tenu dans la main gauche avec un hologramme miniature, ou plus grand une fois le projecteur posé au sol |
| Table holographique | `brg_holocom_comm_table` | Objet Eden / Zeus. Hologramme taille réelle |

- **Appeler** : `Ctrl + Maj + H`, le menu ACE sur soi (HoloCom), ou la molette près d'une table. Choisir un contact, puis « Appeler ».
- **Répondre, refuser, raccrocher, poser le projecteur** : molette, menu ACE ou terminal.
- **Table ou communicateur** : à côté d'une table, `Ctrl + Maj + H` et le menu ACE utilisent le communicateur personnel, la molette utilise la table. Le bouton « Appareil » du terminal permet de changer. Un appel reçu en personne se prend sur le communicateur, ou sur la table avec « Répondre sur la table ».
- **Autour de la table** : les correspondants se tiennent debout autour de la table, tournés vers son centre, à l'écart des personnes présentes et des murs. Tout le monde les voit au même endroit.
- **Conférence** : appeler un autre contact pendant une communication l'ajoute à l'appel.
- **Rejoindre un appel** : près d'une table déjà en communication, « Rejoindre l'appel » (molette, menu ACE ou terminal). Tous ceux qui rejoignent apparaissent chez les correspondants.
- **En véhicule** : tout marche avec le communicateur, à n'importe quelle place. L'hologramme flotte devant les yeux et suit le regard ; en vue extérieure ou dans une optique, il passe en bas à gauche de l'écran. Le projecteur revient dans la main à la descente. Le correspondant voit une silhouette assise.
- **Carte holographique** : près d'une table, « Afficher la carte holographique » (molette ou menu ACE). Le terrain apparaît en relief, orienté au nord réel, avec les routes, les bâtiments et les marqueurs de la carte. Tous les joueurs autour de la table voient la même vue et peuvent la changer : « Carte : zoomer », « dézoomer » (de 250 m à 8 km de rayon) et « centrer ici », à l'endroit regardé. Cônes : hommes à pied, flèches : véhicules ; orange : soi-même, vert : son groupe, bleu : les autres alliés. Les ennemis ne sont pas affichés. La carte reste allumée pendant un appel sur la table.
- S'éloigner de plus de 8 m du projecteur coupe la communication.

Chaque joueur doit activer l'option vidéo **Image dans l'image (PiP)**.

## Pour les créateurs de missions

Table Eden : attributs « Nom du contact » et « Taille de l'hologramme ».

Utiliser un objet d'un autre mod comme projecteur : module **HoloCom > Projecteur holographique** synchronisé à l'objet, ou côté serveur :

```sqf
// objet, nom du contact, taille (1 = réelle), hauteur de projection en mètres
[maTable, "Passerelle", 1.5, 0.9] call brg_holocom_comm_fnc_registerProjector;
```

Donner un communicateur à un PNJ sans l'objet (les IA répondent au bout de 3 s) :

```sqf
officier setVariable ["brg_holocom_comm_forceCommunicator", true, true];
```

Déclencher un appel ou y mettre fin par script :

```sqf
["brg_holocom_comm_call", [officier, joueur]] call CBA_fnc_serverEvent;
["brg_holocom_comm_join", [joueur, maTable]] call CBA_fnc_serverEvent; // appel déjà en cours sur cette table
["brg_holocom_comm_hangup", [joueur]] call CBA_fnc_serverEvent;
```

Piloter la carte d'une table (`"on"`, `"off"`, `"in"`, `"out"` ou `"center"`) :

```sqf
["brg_holocom_comm_map", [maTable, "on", [4300, 3900], 1000]] call CBA_fnc_serverEvent; // centre, rayon en mètres
["brg_holocom_comm_map", [maTable, "off"]] call CBA_fnc_serverEvent;
```

## Réglages (Options > Addons > HoloCom)

Nombre maximal d'hologrammes, luminosité, contacts alliés uniquement, réponse des IA, correspondants autour des tables (sinon au-dessus de la table, à la place de la carte), voix pendant les appels.

## Limites

- Le jeu ne peut pas filmer un hologramme quand une caméra scriptée est la vue principale : pas d'hologramme en spectateur ACE. Avant une cinématique, mettre `brg_holocom_comm_disabled = true` sur les clients. Zeus n'est pas concerné.
- En véhicule, chacun ne voit que son propre hologramme à l'intérieur de la cabine : les autres passagers ne le voient pas. Une table n'est utilisable depuis un véhicule que si elle est attachée à ce véhicule (`attachTo`).
- Voix : avec TFAR beta, les participants partagent un intercom privé ; sans TFAR ni ACRE, un canal radio du jeu nommé « HoloCom » est créé. ACRE n'est pas pris en charge.

## Développement

```
hemtt check
hemtt launch
hemtt release
python tools/build_assets.py   # régénère modèles, matériaux, textures et sons (Pillow requis)
python tools/build_poses.py    # régénère les poses du bras qui tient le communicateur
```

Le projet doit rester dans un chemin court : l'outil de compilation des modèles d'Arma échoue au-delà de 260 caractères.

Projet de fan non officiel, sans lien avec Lucasfilm ou Disney.
